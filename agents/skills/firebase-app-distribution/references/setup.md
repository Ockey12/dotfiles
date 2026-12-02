# アプリごとの準備

このファイルは、アプリに開発ビルドの配布のしくみを初めて用意するときに読む。準備は、アプリごとに一度だけ行う。

準備の多くは、ユーザーにしかできない。Firebaseのコンソール、Googleアカウント、Appleのアカウント、鍵の作成は、ユーザーのアカウントで行うからである。エージェントは、ユーザーに作業を頼み、アプリのリポジトリを変える。

## 準備の流れ

| 手順 | 担当 | 作業 | 節 |
| --- | --- | --- | --- |
| 1 | エージェント | 使うツールがMacにあるかを確かめる | 使うツール |
| 2 | ユーザー | 開発用のBundle IDを決める | 開発用のBundle ID |
| 3 | エージェント | 配る構成のBundle IDを変え、ビルド番号を受け取れるかを確かめる | 開発用のBundle ID、ビルド番号の設定 |
| 4 | ユーザー | Firebaseのプロジェクトを用意し、アプリを登録する | Firebaseのプロジェクトとアプリ |
| 5 | ユーザー | テスターのグループを作る | テスターのグループ |
| 6 | ユーザー | サービスアカウントを作り、鍵を置く | サービスアカウントの鍵 |
| 7 | エージェント | `ExportOptions.plist`と`distribution.mk`を足す | exportの設定、Makefileの部品 |
| 8 | ユーザー | XcodeのAccountsを確かめ、実機を登録する | Appleのアカウントと実機 |
| 9 | エージェント | ユーザーの承認を受けて、最初の1回を配る | 最初の配布 |
| 10 | ユーザー | 実機で招待を受け、ビルドを入れる | テスターの端末での作業 |

手順3と手順7はアプリのリポジトリの変更なので、作業用のブランチでコミットする。push、PRの作成、マージは、ユーザーが承認したときだけ行う。

## 使うツール

次のツールがあるかを、`command -v`で確かめる。

- `xcodebuild`: Xcodeに入っている
- `firebase`: Firebase CLIである。なければ、Homebrewの`firebase-cli`か、npmの`firebase-tools`で入れる。Macの全体に入るツールなので、入れる前にユーザーに確かめる。
- `jq`: テスターの人数と端末を数えるときに使う
- `unzip`、`plutil`、`security`: IPAの中のプロファイルを読むときに使う。macOSに入っている。
- `make`: XcodeのGNU Make 3.81で動くことを確かめた
- `rg`: 後片付けの確かめと、`scripts/test-distribution-mk.sh`で使う

## 開発用のBundle ID

配る構成のBundle IDを、ストア版と違うIDにする。例えば、ストア版が`com.example.app`なら、`com.example.app.dev`にする。ストア版と違うIDにすると、配ったビルドがストア版を上書きせず、両方を同じ端末に入れられる。

### 変える構成

- `distribution.mk`は、既定でDebug構成をアーカイブする。Debug構成の`PRODUCT_BUNDLE_IDENTIFIER`だけを変え、Release構成のIDは変えない。
- Debug構成で配ると、Swift Packageにも`DEBUG`が付く。そのため、`#if DEBUG`でダミーデータを使うアプリは、コードを変えずにダミーデータで動く。LiMEは、この形で配っている。
- Debug以外の構成で配るときは、`DIST_CONFIGURATION`にその構成を書き、その構成のBundle IDを変える

### Bundle IDに頼る設定

IDを変える前に、Bundle IDに頼る設定を探す。次のものがあれば、開発用のIDに合わせた設定も用意する。

- App Groupと、Keychainのアクセスグループ
- iCloudのコンテナ
- プッシュ通知とAssociated Domains
- アプリの拡張(extension)のBundle ID。拡張のIDは、アプリのIDで始まる必要がある。

### IDを変えた後に起きること

- Xcodeから実行するDebugビルドも、開発用のIDになる
- 前のIDで入れたDebugビルドは、端末に別のアプリとして残る。表示名が同じだと見分けにくいので、ユーザーに伝える。

## ビルド番号の設定

`distribution.mk`は、アーカイブのときに`CURRENT_PROJECT_VERSION`を渡して、ビルド番号を日時にする。そのため、アプリと拡張のInfo.plistの`CFBundleVersion`を`$(CURRENT_PROJECT_VERSION)`にしておく。

- `GENERATE_INFOPLIST_FILE`が`YES`のターゲットは、既定でこの形である
- Info.plistに数字を直接書いているターゲットは、`$(CURRENT_PROJECT_VERSION)`に変える
- `distribute-archive`は、アーカイブのビルド番号が渡した番号と違えば止まるので、最初の配布で確かめられる
- `project.pbxproj`の`CURRENT_PROJECT_VERSION`は変えなくてよい。Xcodeから実行するビルドは、これまでの番号のままになる。

## Firebaseのプロジェクトとアプリ

ユーザーに、Firebaseのコンソールで次の作業を頼む。

1. プロジェクトを作るか、既存のプロジェクトを選ぶ
2. プロジェクトに、開発用のBundle IDでiOSアプリを登録する
3. App Distributionのページでアプリを選び、「Get started」を押す
4. 「プロジェクトの設定」で、プロジェクトIDと、アプリのApp ID(`1:<数字>:ios:<英数字>`の形)を確かめ、エージェントに伝える

App Distributionだけを使うなら、FirebaseのSDKの追加と`GoogleService-Info.plist`は要らない。アプリのコードは変わらない。LiMEは、Firebaseの文書をもとにこの形にした。

伝えてもらった値は、`distribution.mk`の`FIREBASE_PROJECT`と`FIREBASE_APP_ID`に書く。

## テスターのグループ

ユーザーに、App Distributionの「テスターとグループ」で、テスターのグループを作ってもらう。

- テスターのメールアドレスは、ユーザーが自分で入れる。エージェントは、メールアドレスを外部のサービスへ送るコマンドに入れないからである。
- エージェントは、グループの別名(alias)だけを使う。ユーザーに別名を教えてもらい、`FIREBASE_GROUPS`に書く。
- Firebaseは、グループに入れた人に招待のメールを送る

## サービスアカウントの鍵

Firebase CLIは、サービスアカウントの鍵で認証する。`firebase login`のログインは、期限が切れると対話でログインし直す必要があり、エージェントだけでは配布を続けられないからである。LiMEでは、ログインが切れて配布が止まったので、鍵に切り替えた。

### ユーザーに頼む作業

1. Google Cloudのコンソールで、Firebaseのプロジェクトにサービスアカウントを作る
2. サービスアカウントに、次の2つの権限を含むロールを付ける
   - アップロードと配布(`appdistribution:distribute`)のために、App Distributionへアップロードし、グループへ配る権限
   - テスターの人数(`appdistribution:testers:list`)のために、テスターを読む権限と、`resourcemanager.projects.get`の権限
3. JSONの鍵を作り、リポジトリの外に置く。例えば、`~/.config/firebase/`の下に置き、`chmod 600`で持ち主だけが読めるようにする。
4. 鍵のパスを、エージェントに伝える

### ロールについて分かっていること

- ロールの名前は、このスキルでは確かめていない。ユーザーに、コンソールで上の権限を含むロールを選んでもらう。
- `testers:list`は、最初にCloud Resource Managerでプロジェクトを調べる(firebase-toolsの`lib/projectUtils.js`)。そのため、`resourcemanager.projects.get`がないと、`The caller does not have permission`の403で失敗する。LiMEでは、この権限を足して通った。

### エージェントの扱い

- 鍵の中身を開かない。鍵のファイルの作成、移動、削除は、ユーザーが行う。
- 鍵のパスは、`FIREBASE_CREDENTIALS`に書く。パスに`~`を書くと展開されないので、`$(HOME)`を使う。
- 公開するリポジトリでは、鍵のパスを`distribution.mk`に書かず、環境変数の`FIREBASE_CREDENTIALS`で渡す。パスに鍵のファイル名が入るからである。`FIREBASE_CREDENTIALS`は`?=`で定義しているので、環境変数の値を使う。

## exportの設定

`assets/ExportOptions.plist`を、アプリのリポジトリのルートに写す。

- `method`の`debugging`は、開発用の署名である。以前の名前は`development`だった。
- `signingStyle`の`automatic`は、自動署名である。自動署名のアプリでは、`-allowProvisioningUpdates`を渡したexportで、Xcodeがプロファイルを作る。
- `teamID`は、アーカイブのチームが既定になるので書かない
- Ad Hocの署名で配るときは、`method`を`release-testing`にする。以前の名前は`ad-hoc`だった。LiMEは`debugging`で配り、Firebaseが受け付けて実機に入ることを確かめた。
- 手動署名のアプリは、`provisioningProfiles`も書く必要がある。このスキルでは確かめていない。

## Makefileの部品

### 写して読み込む

1. `assets/distribution.mk`を、アプリのリポジトリのルートに写す
2. アプリの`Makefile`に、アプリごとの値と`include distribution.mk`を書く。`Makefile`がなければ作る。
3. `include distribution.mk`は、アプリの`Makefile`の最後に置く。`make`だけを実行したときに動くのは、最初に書いたターゲットだからである。アプリのターゲットがない`Makefile`では、`make`だけで`distribute`を実行し、リリースノートの確認で止まる。

次の例の`<...>`は、アプリの値に置き換える。

```make
DIST_WORKSPACE := <アプリ>.xcworkspace
DIST_SCHEME := <スキーム>
DIST_BUNDLE_ID := <開発用のBundle ID>
FIREBASE_PROJECT := <FirebaseのプロジェクトID>
FIREBASE_APP_ID := <FirebaseのApp ID>
FIREBASE_GROUPS := <グループの別名>
FIREBASE_CREDENTIALS ?= $(HOME)/.config/firebase/<鍵のファイル名>.json

include distribution.mk
```

### 必要に応じて書く値

- `.xcworkspace`がないアプリは、`DIST_WORKSPACE`の代わりに`DIST_PROJECT := <アプリ>.xcodeproj`を書く
- `DIST_XCODEBUILD_FLAGS`には、`xcodebuild`に足す引数を書く
  - Swiftのマクロやパッケージのプラグインを使うアプリは、`-skipMacroValidation -skipPackagePluginValidation`を書く。`xcodebuild`は、Xcodeで信頼すると決めていないマクロとプラグインがあると、ビルドを止めるからである。
  - この引数は、マクロとプラグインの確認を飛ばす。チームが信頼しているパッケージだけを使うアプリで書く。
- `DIST_RELEASE_NOTES_FOOTER`には、リリースノートの最後の行に足す説明を書く。例えば、ダミーデータで動くビルドなら`ダミーデータで動く。`と書く。
- `DIST_CONFIGURATION`、`DIST_DESTINATION`、`DIST_EXPORT_OPTIONS`は、既定の値と違うときだけ書く

### 確かめること

- `.gitignore`に`.build/`があるかを、`git check-ignore -v .build/Distribution`で確かめる。なければ、足す変更を別のコミットにする。
- アプリの`Makefile`に、`distribute`で始まる名前のターゲットがすでにないかを確かめる
- `distribution.mk`は、`SHELL := /bin/bash`で`Makefile`の全体のシェルをbashにする。アップロードの出力をフィルターに通しても、Firebase CLIの終了コードを捨てないように、`pipefail`を使うからである。
- 次のコマンドで、値と鍵のファイルを確かめ、実行するコマンドを表示する。`make -n`は、`xcodebuild`と`firebase`を実行しない。

  ```sh
  make distribute-check-config distribute-check-firebase-credentials
  make -n distribute RELEASE_NOTES_FILE=.build/release-notes.txt
  ```

## Appleのアカウントと実機

### XcodeのAccounts

ユーザーに、XcodeのSettingsのAccountsで、Apple Developer Programのアカウントにログインしていることを確かめてもらう。`-allowProvisioningUpdates`は、Accountsのアカウントを使ってAppleのアカウントと通信するからである。LiMEでは、エージェントのターミナルから実行した`xcodebuild`も、Accountsのログインを使えた。

### App IDとプロファイル

自動署名のアプリでは、最初の配布で`PROVISIONING_FLAGS=-allowProvisioningUpdates`を渡すと、`xcodebuild`が開発用のBundle IDのApp IDとプロファイルを作る。Appleのアカウントを変える操作なので、ユーザーの承認を受けてから行う。

### 端末の登録

開発用の署名のビルドは、プロファイルに入っている端末にだけ入る。新しい端末は、次のどちらかの方法で、ユーザーがAppleのアカウントに登録する。

- Apple Developerのサイトの「Certificates, Identifiers & Profiles」の「Devices」で、端末の名前とUDIDを入れる。UDIDは、テスターがFirebaseのプロファイルを入れた後に、Firebaseがプロジェクトのメンバーへ送るメールにある。
- 端末をMacにつなぎ、Xcodeからアプリを実行する。自動署名なら、Xcodeが端末を登録する。

端末の登録について、次のことが分かっている。

- 登録できる端末は、製品の種類ごとに、メンバーシップの1年につき100台までである(Appleのヘルプ)。端末を無効にしても、その年に登録できる台数は増えない。
- 開発者サイトで端末を登録できる役割は、Account HolderかAdminである
- 登録した後は、`PROVISIONING_FLAGS=-allowProvisioningUpdates`を渡して配り直し、プロファイルに新しい端末を入れる

### Developer Mode

開発用の署名のビルドを起動するには、端末のDeveloper Modeが要る。Appleの文書の手順は、次のとおりである。項目の名前は英語の画面のもので、日本語の画面での名前は確かめていない。

1. 設定アプリのPrivacy & Securityで、Developer Modeのスイッチを入れる
2. 警告に出るRestartのボタンを押す
3. 再起動の後に出る確認で有効にして、端末のパスコードを入れる

Developer Modeの項目は、Macとペアリングしたことのある端末にだけ出ることがある。出なければ、端末をMacにつなぐ。

## 最初の配布

最初の配布は、ユーザーの承認を受けてから行う。Appleのアカウントにプロファイルを作り、テスターにメールが届くからである。

1. `make distribute-count-testers`で、鍵での認証とロールを確かめ、テスターの人数を数える
2. リリースノートを書き、`make distribute RELEASE_NOTES_FILE=.build/release-notes.txt PROVISIONING_FLAGS=-allowProvisioningUpdates`を実行する
3. ユーザーに、実機で入れて起動できたかを確かめてもらう

## テスターの端末での作業

ユーザーとテスターに、次の作業を頼む。手順1から手順3は、端末ごとに最初の1回だけ行う。

1. 端末のSafariで、Firebaseから届いた招待のメールを開く。招待は30日で期限が切れる。
2. Googleアカウントでログインして、招待を受ける。メールが届いたアドレスと同じアカウントで受ける。
3. 画面の案内に従って、Firebaseのプロファイルを入れる。Firebaseは、このプロファイルで端末のUDIDを集める。ホーム画面に、Firebase App DistributionのWebクリップが増える。
4. 配るたびに、メールかWebクリップから、新しいビルドを入れる
