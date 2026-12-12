# Firebase App Distributionで、iOSアプリの開発ビルドをテスターへ配るためのMakefileの部品
#
# firebase-app-distributionスキルのassets/distribution.mkを、アプリのリポジトリのルートに写して使う。
# 準備の手順は、スキルのreferences/setup.mdにある。
#
# 読み込み方: アプリのMakefileに `include distribution.mk` を書く。
# 「アプリごとの値」は、このファイルで書き換えるか、includeより前にアプリのMakefileで定義する。
#
# 主なターゲット:
#   make distribute RELEASE_NOTES_FILE=.build/release-notes.txt  アーカイブ、export、IPAの確認、アップロードを順に行う
#   make distribute-count-testers                                配るグループのテスターの人数だけを表示する
#   make distribute-check-ipa DEVICE_SEARCH=<機種名など>         IPAのプロファイルに、このMacが知っている端末が入っているかを表示する
#   make distribute-clean                                        端末のUDIDやチームIDを含む成果物を消す

# アップロードの出力をフィルターに通しても、Firebase CLIの終了コードを捨てないように、pipefailを使えるbashで実行する
SHELL := /bin/bash

.PHONY: distribute distribute-archive distribute-export distribute-check-ipa distribute-upload \
	distribute-count-testers distribute-count-firebase-logins distribute-clean distribute-check-config distribute-check-worktree \
	distribute-check-release-notes distribute-check-firebase-credentials

# ---- アプリごとの値(必須) ----

# -workspaceで開くアプリはDIST_WORKSPACEに、-projectで開くアプリはDIST_PROJECTに書く。どちらか一方だけを書く。
DIST_WORKSPACE ?=
DIST_PROJECT ?=
DIST_SCHEME ?=
# アーカイブのBundle ID。ストア版と違うIDにして、配ったビルドがストア版を上書きしないようにする。
DIST_BUNDLE_ID ?=
FIREBASE_PROJECT ?=
# FirebaseのコンソールのプロジェクトのApp ID(1:<数字>:ios:<英数字>の形)
FIREBASE_APP_ID ?=
# 配るグループの別名(alias)。複数のときはカンマで区切る。
FIREBASE_GROUPS ?=
# サービスアカウントの鍵のパス。リポジトリの外に置く。例: $(HOME)/.config/firebase/<鍵のファイル名>.json
# 鍵の中身は読まず、パスだけをGOOGLE_APPLICATION_CREDENTIALSでFirebase CLIへ渡す。
FIREBASE_CREDENTIALS ?=

# ---- アプリごとの値(任意) ----

DIST_CONFIGURATION ?= Debug
DIST_DESTINATION ?= generic/platform=iOS
DIST_EXPORT_OPTIONS ?= ExportOptions.plist
# xcodebuildに足す引数。例: -skipMacroValidation -skipPackagePluginValidation
DIST_XCODEBUILD_FLAGS ?=
# リリースノートの最後に足す行の説明。例: ダミーデータで動く。
DIST_RELEASE_NOTES_FOOTER ?=

# ---- 配るたびに渡す値 ----

# 何のブランチやPRのビルドか、変わったこと、確かめてほしいことを書いたファイルのパス。渡さなければ失敗する。
# ファイルは、gitに入らない.build/の下に置く。.build/Distribution/の下は配るたびに消したり書き換えたりするので、置かない。
RELEASE_NOTES_FILE ?=
# 最初の1回、端末を足したとき、プロファイルの期限が切れたときに PROVISIONING_FLAGS=-allowProvisioningUpdates を渡す
PROVISIONING_FLAGS ?=
# distribute-check-ipaで、プロファイルに入っているかを確かめる端末の検索語。xcrun devicectl list devices --searchへ渡す。
DEVICE_SEARCH ?=
# 未コミットの変更があっても配るときだけ、DIST_ALLOW_DIRTY=1を渡す
DIST_ALLOW_DIRTY ?=

# ---- 変えなくてよい値 ----

DIST_DIR := .build/Distribution
DIST_ARCHIVE := $(DIST_DIR)/App.xcarchive
DIST_EXPORT := $(DIST_DIR)/Export
DIST_RELEASE_NOTES := $(DIST_DIR)/ReleaseNotes.txt
DIST_BUILD_COMMIT := $(DIST_DIR)/BuildCommit.txt
DIST_UPLOAD_LOG := $(DIST_DIR)/upload.log
DIST_DERIVED_DATA := .build/DerivedData
FIREBASE_CLI_HOME := $(CURDIR)/.build/FirebaseCLI

# ビルド番号は、アーカイブを始めた日時(年月日時分)にする。Firebaseは、バージョンとビルド番号が前と同じだと、新しいリリースを作らない。
ifeq ($(origin DIST_BUILD_NUMBER),undefined)
DIST_BUILD_NUMBER := $(shell date +%Y%m%d%H%M)
endif

DIST_REQUIRED_VARS := DIST_SCHEME DIST_BUNDLE_ID FIREBASE_PROJECT FIREBASE_APP_ID FIREBASE_GROUPS FIREBASE_CREDENTIALS
DIST_MISSING_VARS = $(strip $(foreach v,$(DIST_REQUIRED_VARS),$(if $(strip $($(v))),,$(v))))
DIST_CONTAINER_FLAGS = $(if $(strip $(DIST_WORKSPACE)),-workspace "$(DIST_WORKSPACE)",-project "$(DIST_PROJECT)")

# Firebase CLIを呼ぶときの前置き
# - firebase loginで保存したログインは、GOOGLE_APPLICATION_CREDENTIALSより優先される(firebase-toolsのlib/requireAuth.js)。
#   CLIの設定を読み書きする場所(XDG_CONFIG_HOME)を.build/FirebaseCLI/に移し、保存済みのログインを見せない。
# - FIREBASE_TOKENは、保存済みのログインよりさらに優先されるので、環境から外す
# - CLIのデバッグログにはAPIの応答の本文(テスターのメールアドレスなど)が入るので、gitに入らない.build/FirebaseCLI/に書かせる
FIREBASE = env -u FIREBASE_TOKEN GOOGLE_APPLICATION_CREDENTIALS="$(FIREBASE_CREDENTIALS)" XDG_CONFIG_HOME="$(FIREBASE_CLI_HOME)" FIREBASE_DEBUG_PATH="$(FIREBASE_CLI_HOME)/" firebase

# アップロードの出力から、トークン入りのダウンロードのリンクの行を除くフィルター
# Firebase CLIは、アップロードが済むと「Download the release binary (link expires in 1 hour): <URL>」の行を出す(lib/appdistribution/distribution.js)。
DIST_LINK_FILTER := sed -E '/Download the release binary|[?&](token|X-Goog-Signature|Signature)=/d'

# DIST_EXPORTの中のIPAを1つだけ探し、シェルの変数ipaに入れる
DIST_FIND_IPA = ipa=; \
	for f in "$(DIST_EXPORT)"/*.ipa; do \
		test -f "$$f" || continue; \
		test -z "$$ipa" || { echo "$(DIST_EXPORT)に、IPAが2つ以上ある" >&2; exit 1; }; \
		ipa=$$f; \
	done; \
	test -n "$$ipa" || { echo "$(DIST_EXPORT)に、IPAがない。make distribute-exportを先に実行する" >&2; exit 1; }

# IPAの中の、いちばん外側のアプリのディレクトリ名を、シェルの変数appに入れる。unzipの*は/も含めて合うので、一覧から探す。
DIST_FIND_APP = app=$$(unzip -Z1 "$$ipa" | awk -F/ 'NF == 3 && $$1 == "Payload" && $$3 == "Info.plist" && $$2 ~ /[.]app$$/ { print $$2; exit }'); \
	test -n "$$app" || { echo "IPAの中に、Payload/<アプリ>.app/Info.plistがない: $$ipa" >&2; exit 1; }

# distribute-check-ipaで、devicectlの端末の一覧と、プロファイルの端末のUDIDを照らし合わせるjqのプログラム。UDIDそのものは出さない。
# devicectlはシミュレーターも返すので、実機だけを見る。端末の名前は持ち主の名前を含むことがあるので、機種名だけを出す。
# 新しいpropertiesと、古いhardwarePropertiesの両方を読む。
DIST_DEVICE_JQ := [.result.devices[] \
	| select((.properties.hardware.reality // .hardwareProperties.reality // "physical") != "simulated") | { \
	model: (.properties.hardware.marketingName // .hardwareProperties.marketingName // "機種の分からない端末"), \
	os: (.properties.software.osVersionNumber.stringValue // .deviceProperties.osVersionNumber // "?"), \
	udid: (.properties.hardware.udid // .hardwareProperties.udid) \
	}] \
	| if length == 0 then error("DEVICE_SEARCHに合う端末を、xcrun devicectl list devicesで見つけられなかった") else .[] end \
	| .udid as $$u \
	| "\(.model)(OS \(.os)): " + ( \
		if $$u == null then "UDIDが分からない" \
		elif ($$provisioned | any(.[]; ascii_upcase == ($$u | ascii_upcase))) then "プロファイルに入っている" \
		else "プロファイルに入っていない" end)

# ---- 配布 ----

# 段階をレシピの中で1つずつ呼ぶのは、make -jでも同時に走らせず、make -kでも前の段階が失敗したら止めるためである
distribute: distribute-check-config distribute-check-release-notes distribute-check-firebase-credentials distribute-check-worktree
	$(MAKE) -f $(firstword $(MAKEFILE_LIST)) distribute-archive
	$(MAKE) -f $(firstword $(MAKEFILE_LIST)) distribute-export
	$(MAKE) -f $(firstword $(MAKEFILE_LIST)) distribute-check-ipa
	$(MAKE) -f $(firstword $(MAKEFILE_LIST)) distribute-upload

# 前のアーカイブとIPAを消してから、どのコミットのビルドかを記録し、アーカイブする
# -IDEBuildLocationStyle=Uniqueは、Xcodeの設定でビルドの場所を変えていても、成果物をDIST_DERIVED_DATAの下に作るために付ける
distribute-archive: distribute-check-config
	rm -rf "$(DIST_ARCHIVE)" "$(DIST_EXPORT)"
	@mkdir -p "$(DIST_DIR)"
	@commit=$$(git rev-parse --short HEAD) || exit 1; \
		test -z "$$(git status --porcelain)" || commit="$$commit(未コミットの変更あり)"; \
		printf '%s\n' "$$commit" > "$(DIST_BUILD_COMMIT)"
	xcodebuild archive $(DIST_CONTAINER_FLAGS) -scheme "$(DIST_SCHEME)" -configuration "$(DIST_CONFIGURATION)" \
		-destination "$(DIST_DESTINATION)" -archivePath "$(DIST_ARCHIVE)" \
		-derivedDataPath "$(DIST_DERIVED_DATA)" -IDEBuildLocationStyle=Unique \
		$(DIST_XCODEBUILD_FLAGS) $(PROVISIONING_FLAGS) \
		CURRENT_PROJECT_VERSION=$(DIST_BUILD_NUMBER)
	@plist="$(DIST_ARCHIVE)/Info.plist"; \
		bundle_id=$$(/usr/libexec/PlistBuddy -c 'Print :ApplicationProperties:CFBundleIdentifier' "$$plist") || exit 1; \
		test "$$bundle_id" = "$(DIST_BUNDLE_ID)" || { echo "アーカイブのBundle IDが$(DIST_BUNDLE_ID)ではない: $$bundle_id" >&2; exit 1; }; \
		build=$$(/usr/libexec/PlistBuddy -c 'Print :ApplicationProperties:CFBundleVersion' "$$plist") || exit 1; \
		test "$$build" = "$(DIST_BUILD_NUMBER)" || { echo "アーカイブのビルド番号(CFBundleVersion)が$(DIST_BUILD_NUMBER)ではない: $${build}。Info.plistのCFBundleVersionを"'$$(CURRENT_PROJECT_VERSION)'"にする" >&2; exit 1; }; \
		echo "アーカイブ: Bundle ID $${bundle_id}、ビルド番号$${build}、コミット$$(cat "$(DIST_BUILD_COMMIT)")"

distribute-export: distribute-check-config
	@test -f "$(DIST_EXPORT_OPTIONS)" || { echo "exportの設定のファイルがない: $(DIST_EXPORT_OPTIONS)" >&2; exit 1; }
	rm -rf "$(DIST_EXPORT)"
	xcodebuild -exportArchive -archivePath "$(DIST_ARCHIVE)" -exportPath "$(DIST_EXPORT)" \
		-exportOptionsPlist "$(DIST_EXPORT_OPTIONS)" $(PROVISIONING_FLAGS)
	@$(DIST_FIND_IPA); echo "IPA: $$ipa"

# IPAのBundle ID、ビルド番号、埋め込まれたプロファイルの期限と端末の台数を表示する。UDIDは表示せず、ファイルにも書かない。
# DEVICE_SEARCHを渡すと、このMacが知っている端末のうち検索語に合うものが、プロファイルに入っているかを表示する。
distribute-check-ipa: distribute-check-config
	@$(DIST_FIND_IPA); $(DIST_FIND_APP); \
		bundle_id=$$(unzip -p "$$ipa" "Payload/$$app/Info.plist" | plutil -extract CFBundleIdentifier raw -o - -) || exit 1; \
		build=$$(unzip -p "$$ipa" "Payload/$$app/Info.plist" | plutil -extract CFBundleVersion raw -o - -) || exit 1; \
		test "$$bundle_id" = "$(DIST_BUNDLE_ID)" || { echo "IPAのBundle IDが$(DIST_BUNDLE_ID)ではない: $$bundle_id" >&2; exit 1; }; \
		profile=$$(unzip -p "$$ipa" "Payload/$$app/embedded.mobileprovision" | security cms -D 2>/dev/null); \
		test -n "$$profile" || { echo "IPAに、読めるembedded.mobileprovisionがない: $$ipa" >&2; exit 1; }; \
		expires=$$(printf '%s' "$$profile" | plutil -extract ExpirationDate raw -o - -) || exit 1; \
		test "$$expires" \> "$$(date -u +%Y-%m-%dT%H:%M:%SZ)" || { echo "IPAのプロファイルの期限が切れている: $${expires}。PROVISIONING_FLAGS=-allowProvisioningUpdatesを渡して作り直す" >&2; exit 1; }; \
		devices=$$(printf '%s' "$$profile" | plutil -extract ProvisionedDevices json -o - - 2>/dev/null) || { echo "IPAのプロファイルに、端末の一覧(ProvisionedDevices)がない" >&2; exit 1; }; \
		echo "IPA: Bundle ID $${bundle_id}、ビルド番号$${build}、プロファイルの期限$${expires}、プロファイルの端末$$(printf '%s' "$$devices" | jq length)台"; \
		test -z "$(DEVICE_SEARCH)" || { xcrun devicectl list devices --search "$(DEVICE_SEARCH)" --json-output - --quiet 2>/dev/null \
			| jq -er --argjson provisioned "$$devices" '$(DIST_DEVICE_JQ)' || { echo "DEVICE_SEARCHの端末が、プロファイルに入っているかを確かめられなかった" >&2; exit 1; }; }

# リリースノートのファイルの最後に、どのコミットのビルドかを表す1行を足して、Firebaseへ渡す
# 出力は、トークン入りのリンクの行を除いてから画面とDIST_UPLOAD_LOGに出す。CLIのデバッグログは、終わったら消す。
distribute-upload: distribute-check-config distribute-check-release-notes distribute-check-firebase-credentials
	@test -f "$(DIST_BUILD_COMMIT)" || { echo "どのコミットのアーカイブかの記録がない: $(DIST_BUILD_COMMIT)。make distribute-archiveからやり直す" >&2; exit 1; }
	@$(DIST_FIND_IPA)
	printf '%s\n%s\n' "$$(cat "$(RELEASE_NOTES_FILE)")" "$$(cat "$(DIST_BUILD_COMMIT)"): $(DIST_CONFIGURATION)構成のビルド。$(DIST_RELEASE_NOTES_FOOTER)" > "$(DIST_RELEASE_NOTES)"
	@mkdir -p "$(FIREBASE_CLI_HOME)"
	@set -o pipefail; $(DIST_FIND_IPA); \
		echo "Firebaseへアップロードし、グループ$(FIREBASE_GROUPS)へ配る: $$ipa"; \
		$(FIREBASE) appdistribution:distribute "$$ipa" --app "$(FIREBASE_APP_ID)" --groups "$(FIREBASE_GROUPS)" \
			--release-notes-file "$(DIST_RELEASE_NOTES)" 2>&1 | $(DIST_LINK_FILTER) | tee "$(DIST_UPLOAD_LOG)"; \
		status=$$?; rm -f "$(FIREBASE_CLI_HOME)"/firebase-debug*.log; exit $$status

# グループごとに、テスターの人数だけを表示する。distributeからは呼ばないので、配る前に実行する。
# 一覧にはメールアドレスが入るので、--jsonの出力はjqへ直接渡し、失敗したときもエラーの文だけを表示する。エラーの文の中のメールアドレスの形の語も伏せる。
# testers:listは最初にプロジェクトを調べるので、サービスアカウントにresourcemanager.projects.getの権限が要る(lib/projectUtils.js)。
# 1人が2つのグループにいると、グループごとに1人ずつ数える。
distribute-count-testers: distribute-check-config distribute-check-firebase-credentials
	@mkdir -p "$(FIREBASE_CLI_HOME)"
	@set -o pipefail; status=0; \
		for group in $$(printf '%s' "$(FIREBASE_GROUPS)" | tr ',' ' '); do \
			$(FIREBASE) appdistribution:testers:list "$$group" --project "$(FIREBASE_PROJECT)" --json \
				| jq -er --arg group "$$group" 'if .status == "success" then "グループ\($$group)のテスター: \(.result.testers | length)人" else error("グループ\($$group)のテスターの一覧を取得できなかった: \(.error | tostring | gsub("[^[:space:]@]+@[^[:space:]@]+"; "<メールアドレス>"))") end' \
				|| status=1; \
		done; \
		rm -f "$(FIREBASE_CLI_HOME)"/firebase-debug*.log; exit $$status

# Firebase CLIに、上のFIREBASEの前置きを付けたときに見えている、保存済みのログインの件数だけを表示する。
# 0件なら、CLIは保存済みのログインを使わず、鍵で認証する。一覧にはメールアドレスが入るので、件数だけを出す。
distribute-count-firebase-logins:
	@mkdir -p "$(FIREBASE_CLI_HOME)"
	@set -o pipefail; $(FIREBASE) login:list --json | jq -er '"保存済みのログイン: \(.result // [] | length)件"'; \
		status=$$?; rm -f "$(FIREBASE_CLI_HOME)"/firebase-debug*.log; exit $$status

# アーカイブ、IPA、exportのログには、端末のUDIDとチームIDが入る。配ったビルドを入れ終え、同じIPAを配り直さないと決めたら消す。
# リリースノート、コミットの記録、リンクを除いたアップロードの出力は残す。
distribute-clean:
	rm -rf "$(DIST_ARCHIVE)" "$(DIST_EXPORT)" "$(FIREBASE_CLI_HOME)"

# ---- 確認 ----

distribute-check-config:
	@test -z "$(DIST_MISSING_VARS)" || { echo "distribution.mkのアプリごとの値が空である: $(DIST_MISSING_VARS)" >&2; exit 1; }
	@test -n "$(strip $(DIST_WORKSPACE)$(DIST_PROJECT))" -a -z "$(and $(strip $(DIST_WORKSPACE)),$(strip $(DIST_PROJECT)))" || { echo "DIST_WORKSPACEとDIST_PROJECTの、どちらか一方だけを書く" >&2; exit 1; }

# どのコミットを配るかをはっきりさせるため、未コミットの変更と追跡していないファイルがあれば止める
distribute-check-worktree:
	@test -z "$$(git status --porcelain)" || { \
		if test -n "$(DIST_ALLOW_DIRTY)"; then echo "未コミットの変更があるが、DIST_ALLOW_DIRTYを渡したので続ける" >&2; \
		else git status --short >&2; echo "未コミットの変更か、追跡していないファイルがある。コミットするか、DIST_ALLOW_DIRTY=1を渡す" >&2; exit 1; fi; }

distribute-check-release-notes:
	@test -n "$(RELEASE_NOTES_FILE)" || { echo "RELEASE_NOTES_FILEで、リリースノートのファイルのパスを渡していない。例: make distribute RELEASE_NOTES_FILE=.build/release-notes.txt" >&2; exit 1; }
	@test -f "$(RELEASE_NOTES_FILE)" || { echo "RELEASE_NOTES_FILEのファイルがない: $(RELEASE_NOTES_FILE)" >&2; exit 1; }
	@test -n "$$(tr -d '[:space:]' < "$(RELEASE_NOTES_FILE)")" || { echo "RELEASE_NOTES_FILEのファイルが、空か空白だけである: $(RELEASE_NOTES_FILE)" >&2; exit 1; }
	@notes_dir=$$(cd "$$(dirname "$(RELEASE_NOTES_FILE)")" && pwd -P) || exit 1; \
		dist_dir=$$(cd "$(DIST_DIR)" 2>/dev/null && pwd -P); \
		test -z "$$dist_dir" || case "$$notes_dir/" in "$$dist_dir"/*) echo "RELEASE_NOTES_FILEを$(DIST_DIR)の外に置く。$(DIST_DIR)の下は配るたびに消したり書き換えたりする: $(RELEASE_NOTES_FILE)" >&2; exit 1;; esac

# 鍵のファイルがあるかと、リポジトリの外にあるかだけを確かめ、中身は読まない
distribute-check-firebase-credentials:
	@test -f "$(FIREBASE_CREDENTIALS)" || { echo "FIREBASE_CREDENTIALSのサービスアカウントの鍵のファイルがない: $(FIREBASE_CREDENTIALS)" >&2; exit 1; }
	@key_dir=$$(cd "$$(dirname "$(FIREBASE_CREDENTIALS)")" && pwd -P) || exit 1; \
		top=$$(git rev-parse --show-toplevel 2>/dev/null) && top=$$(cd "$$top" && pwd -P); \
		test -z "$$top" || case "$$key_dir/" in "$$top"/*) echo "サービスアカウントの鍵が、リポジトリの中にある。リポジトリの外へ移す: $(FIREBASE_CREDENTIALS)" >&2; exit 1;; esac
