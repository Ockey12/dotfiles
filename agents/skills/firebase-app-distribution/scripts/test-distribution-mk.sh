#!/bin/bash
# assets/distribution.mkを、偽のxcodebuild、firebase、security、xcrunで確かめる。
# 本物のビルド、署名、Firebaseへの通信はしない。一時ディレクトリに使い捨てのgitリポジトリを作り、終わったら消す。
#
# 使い方: bash <このスキルのディレクトリ>/scripts/test-distribution-mk.sh
# 終了コード: すべて通れば0、1つでも失敗すれば1

set -u

skill_dir=$(cd "$(dirname "$0")/.." && pwd)
mk="$skill_dir/assets/distribution.mk"
export_options="$skill_dir/assets/ExportOptions.plist"

work=$(mktemp -d "${TMPDIR:-/tmp}/distribution-mk-test.XXXXXX")
trap 'rm -rf "$work"' EXIT

# 空白を含むパスでも動くことを確かめるため、リポジトリと鍵とリリースノートのパスに空白を入れる
repo="$work/app repo"
bin="$work/bin"
calls="$work/calls.log"
key="$work/keys/dummy key.json"
notes="$repo/.build/release notes.txt"
fake_email_1="tester1@example.com"
fake_email_2="tester2@example.com"
fake_udid_in="00000000-000A000000000001"
fake_udid_out="00000000-000A000000000002"

mkdir -p "$repo" "$bin" "$(dirname "$key")"
: > "$key"
: > "$calls"

# ---- 偽のコマンド ----

cat > "$bin/xcodebuild" <<'FAKE'
#!/bin/bash
echo "xcodebuild $*" >> "$FAKE_CALLS"
archive_path= export_path= build=
mode=
while test $# -gt 0; do
  case "$1" in
    archive) mode=archive ;;
    -exportArchive) mode=export ;;
    -archivePath) archive_path=$2; shift ;;
    -exportPath) export_path=$2; shift ;;
    CURRENT_PROJECT_VERSION=*) build=${1#CURRENT_PROJECT_VERSION=} ;;
  esac
  shift
done
test "${FAKE_XCODEBUILD_EXIT:-0}" = 0 || exit "$FAKE_XCODEBUILD_EXIT"
if test "$mode" = archive; then
  mkdir -p "$archive_path"
  plist="$archive_path/Info.plist"
  plutil -create xml1 "$plist"
  plutil -insert ApplicationProperties -dictionary "$plist"
  plutil -insert ApplicationProperties.CFBundleIdentifier -string "${FAKE_BUNDLE_ID:-com.example.dummy.dev}" "$plist"
  plutil -insert ApplicationProperties.CFBundleVersion -string "${FAKE_BUILD:-$build}" "$plist"
elif test "$mode" = export; then
  staging=$(mktemp -d)
  app="$staging/Payload/Dummy.app"
  mkdir -p "$app"
  plutil -create xml1 "$app/Info.plist"
  plutil -insert CFBundleIdentifier -string "$(/usr/libexec/PlistBuddy -c 'Print :ApplicationProperties:CFBundleIdentifier' "$archive_path/Info.plist")" "$app/Info.plist"
  plutil -insert CFBundleVersion -string "$(/usr/libexec/PlistBuddy -c 'Print :ApplicationProperties:CFBundleVersion' "$archive_path/Info.plist")" "$app/Info.plist"
  plutil -convert binary1 "$app/Info.plist"
  # 偽のsecurityは入力をそのまま返すので、プロファイルは署名しないplistにする
  profile="$app/embedded.mobileprovision"
  plutil -create xml1 "$profile"
  plutil -insert ExpirationDate -date "${FAKE_PROFILE_EXPIRES:-2099-01-01T00:00:00Z}" "$profile"
  plutil -insert ProvisionedDevices -array "$profile"
  plutil -insert ProvisionedDevices -string "$FAKE_UDID_IN" -append "$profile"
  plutil -insert ProvisionedDevices -string "00000000-000A00000000000F" -append "$profile"
  # 中のアプリのプロファイルを外側のものと取り違えないことを確かめるため、入れ子のアプリも入れる
  mkdir -p "$app/Watch/Nested.app"
  printf 'not a plist' > "$app/Watch/Nested.app/embedded.mobileprovision"
  mkdir -p "$export_path"
  export_abs=$(cd "$export_path" && pwd)
  (cd "$staging" && zip -qr "$export_abs/Dummy.ipa" Payload)
  rm -rf "$staging"
fi
FAKE

cat > "$bin/security" <<'FAKE'
#!/bin/bash
echo "security $*" >> "$FAKE_CALLS"
test "$1 $2" = "cms -D" && exec cat
exit 1
FAKE

cat > "$bin/xcrun" <<'FAKE'
#!/bin/bash
echo "xcrun $*" >> "$FAKE_CALLS"
test "$1 $2 $3" = "devicectl list devices" || exit 1
search=
while test $# -gt 0; do
  case "$1" in --search) search=$2; shift ;; esac
  shift
done
# 新しいpropertiesの形の端末と、古いhardwarePropertiesだけの形の端末を返す。片方のUDIDは小文字にする。
jq -n --arg search "$search" --arg udid_in "$(printf '%s' "$FAKE_UDID_IN" | tr 'A-Z' 'a-z')" --arg udid_out "$FAKE_UDID_OUT" '
  {result: {devices: [
    {properties: {hardware: {marketingName: "iPhone 99", udid: $udid_in}, software: {osVersionNumber: {stringValue: "99.1"}}}, deviceProperties: {name: "持ち主の名前のiPhone"}},
    {hardwareProperties: {marketingName: "iPad 99", udid: $udid_out}, deviceProperties: {name: "持ち主の名前のiPad", osVersionNumber: "99.2"}},
    {properties: {hardware: {marketingName: "iPhone 99 Simulator", udid: $udid_in, reality: "simulated"}, software: {osVersionNumber: {stringValue: "99.3"}}}}
  ] | map(select(($search == "") or ((.properties.hardware.marketingName // .hardwareProperties.marketingName) | ascii_downcase | contains($search | ascii_downcase))))}}'
FAKE

cat > "$bin/firebase" <<'FAKE'
#!/bin/bash
{
  echo "firebase $*"
  echo "  GOOGLE_APPLICATION_CREDENTIALS=${GOOGLE_APPLICATION_CREDENTIALS-<unset>}"
  echo "  XDG_CONFIG_HOME=${XDG_CONFIG_HOME-<unset>}"
  echo "  FIREBASE_DEBUG_PATH=${FIREBASE_DEBUG_PATH-<unset>}"
  echo "  FIREBASE_TOKEN=${FIREBASE_TOKEN-<unset>}"
} >> "$FAKE_CALLS"
# 本物のCLIと同じく、デバッグログにAPIの応答を書く
test -n "${FIREBASE_DEBUG_PATH-}" && mkdir -p "$FIREBASE_DEBUG_PATH" && echo "response: $FAKE_EMAIL_1" > "$FIREBASE_DEBUG_PATH/firebase-debug.log"
case "$1" in
  appdistribution:distribute)
    while test $# -gt 0; do
      case "$1" in --release-notes-file) cp "$2" "$FAKE_NOTES_SEEN"; shift ;; esac
      shift
    done
    echo "i  uploading binary..."
    echo "✔  uploaded new release 1.0 (1) successfully!"
    echo "✔  View this release in the Firebase console: https://console.firebase.google.com/project/dummy/appdistribution/app/ios:dummy/releases/r1"
    echo "✔  Share this release with testers who have access: https://appdistribution.firebase.google.com/testerapps/1:0:ios:0/releases/r1"
    echo "✔  Download the release binary (link expires in 1 hour): https://firebaseappdistribution.googleapis.com/app-binary-downloads/x.ipa?token=FAKE_SECRET_TOKEN"
    echo "⚠  https://storage.example.com/x.ipa?X-Goog-Signature=FAKE_SECRET_SIGNATURE" >&2
    echo "✔  distributed to testers/groups successfully"
    exit "${FAKE_FIREBASE_EXIT:-0}"
    ;;
  login:list)
    if test "${FAKE_LOGINS:-0}" = 0; then
      printf '{"status":"success"}\n'
    else
      printf '{"status":"success","result":[{"user":{"email":"%s"}}]}\n' "$FAKE_EMAIL_1"
    fi
    ;;
  appdistribution:testers:list)
    if test "${FAKE_TESTERS:-ok}" = ok; then
      printf '{"status":"success","result":{"testers":[{"name":"projects/0/testers/%s"},{"name":"projects/0/testers/%s"}]}}\n' "$FAKE_EMAIL_1" "$FAKE_EMAIL_2"
    else
      printf '{"status":"error","error":"Failed to list testers. %s"}\n' "$FAKE_EMAIL_1"
      exit 1
    fi
    ;;
esac
FAKE

chmod +x "$bin"/*

export PATH="$bin:$PATH"
export FAKE_CALLS="$calls" FAKE_NOTES_SEEN="$work/notes-seen.txt"
export FAKE_EMAIL_1="$fake_email_1" FAKE_EMAIL_2="$fake_email_2"
export FAKE_UDID_IN="$fake_udid_in" FAKE_UDID_OUT="$fake_udid_out"
# 呼び出し元の環境の値を拾わない
unset RELEASE_NOTES_FILE FIREBASE_CREDENTIALS GOOGLE_APPLICATION_CREDENTIALS PROVISIONING_FLAGS DEVICE_SEARCH DIST_ALLOW_DIRTY DIST_BUILD_NUMBER MAKEFLAGS MFLAGS

for c in xcodebuild firebase security xcrun; do
  test "$(command -v "$c")" = "$bin/$c" || { echo "偽の${c}が使われない: $(command -v "$c")" >&2; exit 1; }
done

# ---- 使い捨てのアプリのリポジトリ ----

cp "$mk" "$repo/distribution.mk"
cp "$export_options" "$repo/ExportOptions.plist"
cat > "$repo/Makefile" <<EOF
DIST_PROJECT := Dummy.xcodeproj
DIST_SCHEME := Dummy
DIST_BUNDLE_ID := com.example.dummy.dev
FIREBASE_PROJECT := dummy-project
FIREBASE_APP_ID := 1:000000000000:ios:0000000000000000
FIREBASE_GROUPS := testers
FIREBASE_CREDENTIALS := $key
DIST_RELEASE_NOTES_FOOTER := ダミーデータで動く。

include distribution.mk
EOF
printf '.build/\n' > "$repo/.gitignore"
git -C "$repo" init -q
git -C "$repo" add -A
git -C "$repo" -c user.name=test -c user.email=test@example.invalid commit -qm init
mkdir -p "$repo/.build"
printf 'テスト用のビルド\n変わったこと\n- なし\n' > "$notes"

# ---- 確かめる仕組み ----

passed=0
failed=0
out=
code=

run() {
  : > "$calls"
  rm -f "$FAKE_NOTES_SEEN"
  out=$(cd "$repo" && "$@" 2>&1)
  code=$?
}

check() {
  local name=$1 condition=$2
  if eval "$condition"; then
    passed=$((passed + 1))
  else
    failed=$((failed + 1))
    echo "失敗: $name"
    echo "  条件: $condition"
    echo "  終了コード: $code"
    printf '%s\n' "$out" | sed 's/^/  | /'
  fi
}

calls_of() { local n; n=$(rg -c "^$1 " "$calls" 2>/dev/null) || n=0; echo "$n"; }
no_calls() { test "$(calls_of xcodebuild)" = 0 && test "$(calls_of firebase)" = 0; }
no_secrets() {
  ! printf '%s' "$out" | rg -q -e 'FAKE_SECRET' -e 'Download the release binary' -e "$fake_email_1" -e "$fake_email_2" -e "$fake_udid_in" -e "$fake_udid_out" -i
}

# ---- 必須の値 ----

run make distribute RELEASE_NOTES_FILE="$notes" DIST_SCHEME=
check "DIST_SCHEMEが空なら止める" '[ $code -ne 0 ] && no_calls && [[ $out == *DIST_SCHEME* ]]'

run make distribute RELEASE_NOTES_FILE="$notes" DIST_WORKSPACE=Dummy.xcworkspace
check "DIST_WORKSPACEとDIST_PROJECTの両方があれば止める" '[ $code -ne 0 ] && no_calls'

run make distribute RELEASE_NOTES_FILE="$notes" DIST_PROJECT=
check "DIST_WORKSPACEとDIST_PROJECTのどちらもなければ止める" '[ $code -ne 0 ] && no_calls'

# ---- リリースノート ----

mkdir -p "$repo/.build/notes dir" "$repo/.build/Distribution"
: > "$repo/.build/empty.txt"
printf ' \n\t\n' > "$repo/.build/blank.txt"
printf 'ノート\n' > "$repo/.build/Distribution/notes.txt"

run make distribute
check "リリースノートを渡さなければ止める" '[ $code -ne 0 ] && no_calls && [[ $out == *RELEASE_NOTES_FILE* ]]'
for case_path in "" "$repo/.build/none.txt" "$repo/.build/empty.txt" "$repo/.build/blank.txt" "$repo/.build/notes dir" "$repo/.build/Distribution/notes.txt"; do
  run make distribute RELEASE_NOTES_FILE="$case_path"
  check "distribute: 使えないリリースノート($case_path)なら止める" '[ $code -ne 0 ] && no_calls'
  run make distribute-upload RELEASE_NOTES_FILE="$case_path"
  check "distribute-upload: 使えないリリースノート($case_path)なら止める" '[ $code -ne 0 ] && no_calls'
done
run make -k -j4 distribute
check "make -k -j4でも、リリースノートがなければ何も呼ばない" '[ $code -ne 0 ] && no_calls'

# ---- 鍵 ----

run make distribute RELEASE_NOTES_FILE="$notes" FIREBASE_CREDENTIALS="$work/keys/none.json"
check "鍵のファイルがなければ止める" '[ $code -ne 0 ] && no_calls'
: > "$repo/.build/key.json"
run make distribute-upload RELEASE_NOTES_FILE="$notes" FIREBASE_CREDENTIALS="$repo/.build/key.json"
check "鍵がリポジトリの中にあれば止める" '[ $code -ne 0 ] && no_calls && [[ $out == *リポジトリの中* ]]'
run make distribute-count-testers FIREBASE_CREDENTIALS=
check "distribute-count-testers: 鍵のパスが空なら止める" '[ $code -ne 0 ] && no_calls'

# ---- 作業ツリー ----

printf 'x\n' > "$repo/untracked.txt"
run make distribute RELEASE_NOTES_FILE="$notes"
check "追跡していないファイルがあれば止める" '[ $code -ne 0 ] && no_calls && [[ $out == *untracked.txt* ]]'
run make distribute RELEASE_NOTES_FILE="$notes" DIST_ALLOW_DIRTY=1
check "DIST_ALLOW_DIRTY=1なら続け、未コミットの変更ありと記録する" '[ $code -eq 0 ] && rg -q "未コミットの変更あり" "$FAKE_NOTES_SEEN"'
rm -f "$repo/untracked.txt"

# ---- 通しの配布 ----

commit=$(git -C "$repo" rev-parse --short HEAD)
run env FIREBASE_TOKEN=dummy-token GOOGLE_APPLICATION_CREDENTIALS=/elsewhere.json make distribute RELEASE_NOTES_FILE="$notes" PROVISIONING_FLAGS=-allowProvisioningUpdates
check "make distributeが通る" '[ $code -eq 0 ]'
check "xcodebuildを2回、firebaseを1回呼ぶ" '[ "$(calls_of xcodebuild)" = 2 ] && [ "$(calls_of firebase)" = 1 ]'
check "アーカイブとexportにPROVISIONING_FLAGSを渡す" '[ "$(rg -c -- "-allowProvisioningUpdates" "$calls")" = 2 ]'
check "鍵のパスをGOOGLE_APPLICATION_CREDENTIALSで渡す" 'rg -qF "GOOGLE_APPLICATION_CREDENTIALS=$key" "$calls"'
check "XDG_CONFIG_HOMEとFIREBASE_DEBUG_PATHを.build/FirebaseCLIに向ける" 'rg -qF "XDG_CONFIG_HOME=$repo/.build/FirebaseCLI" "$calls" && rg -qF "FIREBASE_DEBUG_PATH=$repo/.build/FirebaseCLI/" "$calls"'
check "FIREBASE_TOKENを外す" 'rg -qF "FIREBASE_TOKEN=<unset>" "$calls"'
check "画面の出力に、トークン、メールアドレス、UDIDを出さない" 'no_secrets'
check "アップロードの出力を、リンクの行を除いて保存する" 'test -f "$repo/.build/Distribution/upload.log" && rg -q "distributed to testers/groups successfully" "$repo/.build/Distribution/upload.log" && ! rg -q -e FAKE_SECRET -e "Download the release binary" "$repo/.build/Distribution/upload.log"'
check "テスター向けのリンクの行は残す" 'rg -q "Share this release with testers" "$repo/.build/Distribution/upload.log"'
check "デバッグログを消す" '! ls "$repo/.build/FirebaseCLI"/firebase-debug*.log >/dev/null 2>&1'
expected_notes=$(printf '%s\n%s' "$(cat "$notes")" "$commit: Debug構成のビルド。ダミーデータで動く。")
check "リリースノートの最後に、コミットの1行を足して渡す" '[ "$(cat "$FAKE_NOTES_SEEN")" = "$expected_notes" ]'
check "IPAの確認で、プロファイルの端末の台数を出す" '[[ $out == *プロファイルの端末2台* ]]'

# ---- アーカイブの確認 ----

run env FAKE_BUILD=1 make distribute-archive
check "ビルド番号がCURRENT_PROJECT_VERSIONに従わなければ止める" '[ $code -ne 0 ] && [[ $out == *CURRENT_PROJECT_VERSION* ]]'
run env FAKE_BUNDLE_ID=com.example.other make distribute-archive
check "アーカイブのBundle IDが違えば止める" '[ $code -ne 0 ] && [[ $out == *com.example.other* ]]'
run env FAKE_XCODEBUILD_EXIT=65 make distribute RELEASE_NOTES_FILE="$notes"
check "アーカイブに失敗したら、exportとアップロードをしない" '[ $code -ne 0 ] && [ "$(calls_of xcodebuild)" = 1 ] && [ "$(calls_of firebase)" = 0 ]'
run make distribute-upload RELEASE_NOTES_FILE="$notes"
check "アーカイブに失敗した後は、前のIPAをアップロードしない" '[ $code -ne 0 ] && [ "$(calls_of firebase)" = 0 ]'

# ---- IPAの確認 ----

run make distribute-archive
run make distribute-export
run make distribute-check-ipa DEVICE_SEARCH=9
check "DEVICE_SEARCHの端末が入っているかを、UDIDを出さずに表示する" '[ $code -eq 0 ] && [[ $out == *"iPhone 99(OS 99.1): プロファイルに入っている"* ]] && [[ $out == *"iPad 99(OS 99.2): プロファイルに入っていない"* ]] && no_secrets'
check "端末の名前を出さない" '[[ $out != *持ち主の名前* ]]'
check "シミュレーターを含めない" '[[ $out != *Simulator* ]]'
run make distribute-check-ipa DEVICE_SEARCH=Watch
check "DEVICE_SEARCHに合う端末がなければ失敗する" '[ $code -ne 0 ]'
run make distribute-check-ipa DIST_BUNDLE_ID=com.example.other
check "IPAのBundle IDが違えば止める" '[ $code -ne 0 ]'
run env FAKE_PROFILE_EXPIRES=2000-01-01T00:00:00Z make distribute-export
run make distribute-check-ipa
check "プロファイルの期限が切れていれば止める" '[ $code -ne 0 ] && [[ $out == *期限が切れている* ]]'

# ---- アップロードの失敗 ----

run make distribute-export
run env FAKE_FIREBASE_EXIT=1 make distribute-upload RELEASE_NOTES_FILE="$notes"
check "firebaseが失敗したら、makeも失敗する" '[ $code -ne 0 ] && [ "$(calls_of firebase)" = 1 ]'
check "失敗したときも、トークンを出さない" 'no_secrets'
check "失敗したときも、デバッグログを消す" '! ls "$repo/.build/FirebaseCLI"/firebase-debug*.log >/dev/null 2>&1'

# ---- テスターの人数 ----

run make distribute-count-testers
check "テスターの人数だけを表示する" '[ $code -eq 0 ] && [[ $out == *"グループtestersのテスター: 2人"* ]] && no_secrets'
run make distribute-count-testers FIREBASE_GROUPS=testers,qa
check "グループごとに数える" '[ $code -eq 0 ] && [[ $out == *"グループtestersのテスター: 2人"* ]] && [[ $out == *"グループqaのテスター: 2人"* ]] && [ "$(calls_of firebase)" = 2 ]'
run env FAKE_TESTERS=error make distribute-count-testers
check "一覧を取得できなければ失敗し、メールアドレスを出さない" '[ $code -ne 0 ] && [[ $out == *取得できなかった* ]] && [[ $out != *"$fake_email_1"* ]]'

# ---- 保存済みのログイン ----

run make distribute-count-firebase-logins
check "保存済みのログインがなければ0件と表示する" '[ $code -eq 0 ] && [[ $out == *"保存済みのログイン: 0件"* ]]'
check "保存済みのログインを数えるときも、XDG_CONFIG_HOMEを.build/FirebaseCLIに向ける" 'rg -qF "XDG_CONFIG_HOME=$repo/.build/FirebaseCLI" "$calls"'
run env FAKE_LOGINS=1 make distribute-count-firebase-logins
check "保存済みのログインの件数だけを表示し、メールアドレスを出さない" '[ $code -eq 0 ] && [[ $out == *"保存済みのログイン: 1件"* ]] && no_secrets'
check "保存済みのログインを数えた後に、デバッグログを消す" '! ls "$repo/.build/FirebaseCLI"/firebase-debug*.log >/dev/null 2>&1'

# ---- make -n ----

run make -n distribute RELEASE_NOTES_FILE="$notes"
check "make -n distributeは、xcodebuildとfirebaseを呼ばない" '[ $code -eq 0 ] && no_calls && [[ $out == *"appdistribution:distribute"* ]]'

# ---- 後片付け ----

run make distribute-clean
check "distribute-cleanで、アーカイブとIPAとCLIの作業場所を消す" '[ $code -eq 0 ] && [ ! -e "$repo/.build/Distribution/App.xcarchive" ] && [ ! -e "$repo/.build/Distribution/Export" ] && [ ! -e "$repo/.build/FirebaseCLI" ]'
check "distribute-cleanで、リンクを除いたアップロードの出力は残す" 'test -f "$repo/.build/Distribution/upload.log"'
check "配布の作業で、リポジトリの追跡しているファイルを変えない" '[ -z "$(git -C "$repo" status --porcelain)" ]'

echo "通った: ${passed}、失敗: $failed"
test "$failed" = 0
