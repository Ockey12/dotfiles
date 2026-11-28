# 失敗したときの確かめ方

このファイルは、配布が失敗したときと、テスターがビルドを入れられないときに読む。症状ごとに、原因の確かめ方と直し方を書く。

最初に、どの段階で失敗したかを確かめる。`make distribute`は段階ごとにサブのmakeを呼ぶので、最後に出た`make[1]: *** [<ターゲット>]`の行のターゲットが、失敗した段階である。

どの症状でも、次のことはしない。

- `firebase login`でログインし直さない。鍵での認証に戻すことが直し方である。
- 鍵のファイルを開かない。鍵に問題がありそうなときは、ユーザーに確かめてもらう。
- 調べるために、テスターや端末の一覧をファイルに保存しない

## 配る前にmakeが止まる

`distribution.mk`の確認のターゲットは、`xcodebuild`と`firebase`を呼ぶ前に止まる。メッセージごとの直し方は、次のとおりである。

| メッセージ | 直し方 |
| --- | --- |
| `distribution.mkのアプリごとの値が空である: <変数>` | [アプリごとの準備](setup.md)の「Makefileの部品」に従って、値を書く |
| `DIST_WORKSPACEとDIST_PROJECTの、どちらか一方だけを書く` | `.xcworkspace`があれば`DIST_WORKSPACE`だけを、なければ`DIST_PROJECT`だけを書く |
| `RELEASE_NOTES_FILEで、リリースノートのファイルのパスを渡していない` | リリースノートを書き、`RELEASE_NOTES_FILE=<パス>`を渡す |
| `RELEASE_NOTES_FILEのファイルがない`、`空か空白だけである` | パスと中身を確かめる |
| `RELEASE_NOTES_FILEを.build/Distributionの外に置く` | `.build/release-notes.txt`のような、`.build/Distribution/`の外へ移す |
| `FIREBASE_CREDENTIALSのサービスアカウントの鍵のファイルがない` | ユーザーに、鍵の場所を確かめてもらう |
| `サービスアカウントの鍵が、リポジトリの中にある` | 下の「鍵がリポジトリの中にある」を読む |
| `未コミットの変更か、追跡していないファイルがある` | 表示されたファイルを確かめる。リポジトリの直下の`firebase-debug.log`なら、下の「リポジトリの直下にfirebase-debug.logがある」を読む。 |

### 鍵がリポジトリの中にある

ユーザーに、鍵をリポジトリの外へ移してもらう。そのうえで、鍵がコミットされていないかを、ファイル名だけで確かめる。

```sh
git log --all --oneline -- '<鍵のファイル名>'
```

コミットが出たら、鍵が履歴に残っている。ユーザーに伝え、Google Cloudのコンソールでその鍵を無効にして、新しい鍵を作ってもらう。履歴から消しても、pushした後なら、鍵はすでに外へ出ているからである。

## Firebase CLIの認証

### `Failed to authenticate, have you run firebase login?`

Firebase CLIが、鍵で認証できなかった。

- `make distribute-check-firebase-credentials`で、鍵のファイルがあるかを確かめる
- ファイルがあれば、ユーザーに、Google Cloudのコンソールでその鍵が無効になっていないかを確かめてもらう

### `Your credentials are no longer valid. Please run firebase login --reauth`

Firebase CLIが、鍵ではなく`firebase login`の保存済みのログインで認証した。保存済みのログインは、鍵より優先されるからである(firebase-toolsの`lib/requireAuth.js`)。

- `firebase`を直接実行していたら、makeのターゲットから実行し直す
- makeのターゲットでも出るときは、Firebase CLIの更新で、保存済みのログインの置き場所が変わった見込みがある。firebase-tools 15.37.0では、`XDG_CONFIG_HOME`の下の`configstore/firebase-tools.json`にあった。
- `make distribute-count-firebase-logins`で、`distribution.mk`の前置きを付けたCLIが、保存済みのログインを何件見ているかを数える。0件なら、保存済みのログインは見えていない。`login:list`の出力にはメールアドレスが入るので、このターゲットは件数だけを出す。

### `Authenticating with FIREBASE_TOKEN is deprecated`

`FIREBASE_TOKEN`で認証した。`distribution.mk`は`FIREBASE_TOKEN`を外すので、`firebase`を直接実行したときだけ出る。makeのターゲットから実行し直す。

## Firebaseの権限とアプリ

### テスターの人数を数えるときの403

`distribute-count-testers`で、`cloudresourcemanager.googleapis.com`への要求が`HTTP Error: 403, The caller does not have permission`で失敗した。サービスアカウントに、`resourcemanager.projects.get`の権限がない。

ユーザーに、この権限を含むロールをサービスアカウントに足してもらう。`testers:list`は、最初にCloud Resource Managerでプロジェクトを調べるからである(firebase-toolsの`lib/projectUtils.js`)。

### アップロードのときの403

`distribute-upload`で、`Failed to upload release.`に403が続いたときは、サービスアカウントに、App Distributionへアップロードする権限がない。ユーザーに、App Distributionの権限を含むロールを足してもらう。ロールの名前は、このスキルでは確かめていない。

### `App Distribution could not find your app`

Firebase CLIが、`FIREBASE_APP_ID`のアプリを見つけられなかった(firebase-toolsの`lib/appdistribution/distribution.js`)。

- `FIREBASE_APP_ID`が、Firebaseのコンソールの「プロジェクトの設定」にあるApp IDと同じかを確かめる
- ユーザーに、App Distributionのページでアプリを選び、「Get started」を押してもらう

## 署名とプロビジョニング

### プロファイルが見つからない

`distribute-archive`か`distribute-export`で、`No profiles for '<Bundle ID>' were found`のような、プロファイルが見つからないというエラーが出た。

- `PROVISIONING_FLAGS=-allowProvisioningUpdates`を渡して実行し直す。Appleのアカウントにプロファイルを作る操作なので、最初の1回、端末を足したとき、プロファイルの期限が切れたときのどれに当たるかを確かめてから渡す。
- フラグを渡しても失敗するときは、ユーザーに、XcodeのSettingsのAccountsでログインしているかを確かめてもらう

### `Your development team has reached the maximum number of registered iPhone devices.`

Appleが、端末の登録を断った。

- 登録できる端末は、製品の種類ごとに、メンバーシップの1年につき100台までである。端末を無効にしても、その年に登録できる台数は増えない。
- LiMEでは、Apple Developer Programのメンバーシップの期限切れが原因で、このエラーが出た。ユーザーがメンバーシップを更新した後は、登録できた。
- ユーザーに、メンバーシップの期限と、登録済みの端末の台数を確かめてもらう

### アーカイブのBundle IDが違う

`アーカイブのBundle IDが<ID>ではない`は、アーカイブした構成のBundle IDが、`DIST_BUNDLE_ID`と違うことを示す。

- `DIST_SCHEME`と`DIST_CONFIGURATION`が、開発用のBundle IDの構成を指しているかを確かめる
- 配る構成の`PRODUCT_BUNDLE_IDENTIFIER`を開発用のIDにしたかを、`xcodebuild -showBuildSettings`で確かめる

### アーカイブのビルド番号が違う

`アーカイブのビルド番号(CFBundleVersion)が<番号>ではない`は、Info.plistの`CFBundleVersion`が`CURRENT_PROJECT_VERSION`に従っていないことを示す。[アプリごとの準備](setup.md)の「ビルド番号の設定」に従って直す。

### プロファイルの期限が切れている

`IPAのプロファイルの期限が切れている`は、開発用のプロファイルの期限が切れたことを示す。プロファイルの期限は1年である。`PROVISIONING_FLAGS=-allowProvisioningUpdates`を渡して配り直す。

### マクロやプラグインを有効にする必要がある

`xcodebuild`が、マクロやパッケージのプラグインを有効にする必要があるというエラーで止まった。アプリが使うマクロとプラグインをチームが信頼しているなら、`DIST_XCODEBUILD_FLAGS`に`-skipMacroValidation -skipPackagePluginValidation`を書く。

## 新しい端末が入っていない

テスターの端末に`Device registered, you're all set!`で始まる表示が出て、ビルドを入れられないときは、配ったビルドのプロファイルに、その端末が入っていない。Firebaseに端末を登録しただけでは、Appleのプロファイルに端末は入らない。

### 確かめ方

端末がMacとペアリング済みなら、端末がプロファイルに入っているかを、UDIDを表示せずに確かめる。

```sh
make distribute-check-ipa DEVICE_SEARCH="<機種名>"
```

- `DEVICE_SEARCH`は`xcrun devicectl list devices --search`に渡すので、機種名の一部でよい
- 出力の`プロファイルに入っていない`の行が、プロファイルに入っていない端末である
- シミュレーターは除く

Macとペアリングしたことのない端末は、`devicectl`の一覧に出ない。その場合は、`distribute-check-ipa`が出すプロファイルの端末の台数を、端末を登録する前と後で比べる。

### 直し方

1. ユーザーに、端末をAppleのアカウントに登録してもらう。方法は、[アプリごとの準備](setup.md)の「端末の登録」にある。
2. `PROVISIONING_FLAGS=-allowProvisioningUpdates`を渡して配り直す
3. `distribute-check-ipa`で、端末が入ったことか、台数が増えたことを確かめる
4. テスターに、ビルドを入れ直してもらう

## 新しいリリースにならない

アップロードの出力が`uploaded new release`ではなく、次のどちらかだったときは、Firebaseが新しいリリースを作っていない(firebase-toolsの`lib/appdistribution/distribution.js`)。

- `re-uploaded already existing release`: 同じバイナリーのリリースがすでにある
- `uploaded update to existing release`: 同じバージョンとビルド番号のリリースを更新した

`distribution.mk`はビルド番号を日時にするので、次の場合に起きる。

- 同じ分に2回アーカイブした
- 同じ`DIST_BUILD_NUMBER`を渡した
- 前と同じIPAを、`distribute-upload`だけで上げ直した

新しいリリースにするには、`make distribute`でアーカイブからやり直す。

## 端末でビルドを起動できない

### `Developer Mode Required`

開発用の署名のビルドは、端末のDeveloper Modeが要る。[アプリごとの準備](setup.md)の「Developer Mode」に従って、ユーザーに有効にしてもらう。

### 招待のメールが届かない、期限が切れた

招待は30日で期限が切れる。ユーザーに、Firebaseのコンソールで招待を送り直してもらう。

### 前に配ったビルドが入れられない

Firebaseのリリースは、アップロードから150日で消える。端末に入れたアプリは、リリースが消えた後も動く。消えたビルドが要るときは、配り直す。

## 秘密の値が残った

### リポジトリの直下にfirebase-debug.logがある

`firebase`を、`FIREBASE_DEBUG_PATH`を付けずに実行したときに、Firebase CLIが書いたデバッグログである。APIの応答の本文や、ログインのURLとメールアドレスが入ることがある。

- 中身を表示せずに消す。`git status`に出ていても、コミットしない。
- Firebase CLIは、正常に終わるとデバッグログを消すが、途中で止まったときは残す

### .build/の下にトークンやメールアドレスがある

SKILL.mdの「手順7: 後片付けをする」のコマンドで、ファイル名と件数を確かめる。中身を表示せずに、そのファイルを消してよいかをユーザーに確かめる。

`.build/`の外にも、同じ値が残ることがある。エージェントの会話の記録やバックアップには、画面に出た値が残る。そのため、トークンやメールアドレスは画面にも出さない。
