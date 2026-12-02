---
name: firebase-app-distribution
description: iOSアプリの開発ビルドを、Firebase App Distributionでテスターの実機へ配る手順と決まり。「配布して」「確認用ビルドを配って」「実機で確かめたいのでビルドを送って」「Firebaseに上げて」と頼まれたとき、アプリに開発ビルドの配布のしくみ(Makefileのターゲット、ExportOptions.plist、サービスアカウントの鍵)を初めて用意するとき、配布が認証、署名、プロビジョニング、端末の登録で失敗したときに使う。リリースノートの書き方と、トークン入りのリンク、テスターのメールアドレス、端末のUDIDを残さない決まりも扱う。TestFlightやApp Storeへの提出には使わない。
---

# Firebase App Distribution

iOSアプリの開発ビルドを、Firebase App Distributionでテスターの実機へ配る。配布は、アーカイブ、export、IPAの確認、アップロードの4つの段階からなり、アプリのリポジトリに写した`distribution.mk`のターゲットで実行する。このスキルは、LiMEで使っている配布のしくみを、ほかのアプリでも使える形にしたものである。

## 使う場面

- iOSやiPadOSのアプリの開発ビルドを、Firebase App Distributionでテスターに配る
- アプリに配布のしくみを初めて用意する。[アプリごとの準備](references/setup.md)を読む。
- 配布が失敗した。[失敗したときの確かめ方](references/troubleshooting.md)を読む。

## 使わない場面

- TestFlightやApp Storeへの提出は、App Store Connectの別のしくみなので、このスキルを使わない
- macOSのアプリは配れない。Firebase CLIの`appdistribution:distribute`が受け付けるのは`.ipa`、`.apk`、`.aab`だけで(firebase-tools 15.37.0の`lib/appdistribution/distribution.js`)、macOSのアプリのexportは`.ipa`にならないからである。
- watchOS、tvOS、visionOSのアプリを配れるかは、確かめていない
- Androidアプリは、CLIは受け付けるが、このスキルの手順と部品がXcodeのアーカイブを前提にしているので、使わない

## ファイル構成

パスはこのスキルのディレクトリを基準とする。

- `SKILL.md`: 配布の決まりと、毎回の配布の手順
- `references/setup.md`: アプリごとに一度だけ行う準備
- `references/troubleshooting.md`: 失敗したときの確かめ方
- `assets/distribution.mk`: アプリのリポジトリに写すMakefileの部品
- `assets/ExportOptions.plist`: 開発用の署名でexportする設定
- `assets/release-notes-template.txt`: リリースノートのひな形
- `scripts/test-distribution-mk.sh`: `distribution.mk`を、偽の`xcodebuild`と`firebase`で確かめる。`distribution.mk`を直したら、`bash scripts/test-distribution-mk.sh`で実行する。

## 配布の決まり

どのアプリでも、次の決まりを守る。

### 配るのは頼まれたときだけにする

ユーザーが配布を頼んだときだけ配る。Firebaseは、配るたびにテスターへ知らせのメールを送るからである。

### 配る前に、何を配るかを確かめる

- 配るブランチとコミットを確かめ、報告に書く
- 頼まれたブランチと違うとき、または頼まれた後に新しいコミットが入っていたときは、アーカイブの前に止めてユーザーに確かめる。リリースノートの中身が変わるからである。
- 未コミットの変更と追跡していないファイルがあれば、`make distribute`は止まる。未コミットの変更ごと配るよう頼まれたときだけ、`DIST_ALLOW_DIRTY=1`を渡す。
- push、PRの作成、マージは、配布とは別の作業である。ユーザーが承認したときだけ行い、配るためにpushしない。

### リリースノートを必ず付ける

- リリースノートには、何のブランチやPRのビルドか、変わったこと、確かめてほしいことを書く。書き方は「リリースノートの書き方」の節にある。
- ファイルは、gitに入らない`.build/`の下に置き、`.build/Distribution/`の下には置かない。`.build/Distribution/`は、配るたびに消したり書き換えたりするからである。
- ファイルのパスは、`make distribute RELEASE_NOTES_FILE=<パス>`で渡す
- リリースノートのファイルがない、または空のときは、`distribute`と`distribute-upload`がFirebaseを呼ぶ前に止まる。止まったら、リリースノートを書いてからやり直す。既定の文言で配らない。

### Firebase CLIはサービスアカウントの鍵で認証する

- `firebase login`、`firebase login --reauth`、`firebase logout`は使わない。保存済みのログインは、消さずに残してよい。
- `distribution.mk`は、Firebase CLIを呼ぶときに、鍵のパスを`GOOGLE_APPLICATION_CREDENTIALS`で渡す
- 同時に、`XDG_CONFIG_HOME`と`FIREBASE_DEBUG_PATH`を作業用の`.build/FirebaseCLI/`に向け、`FIREBASE_TOKEN`を環境から外す。保存済みのログインと`FIREBASE_TOKEN`は、鍵より優先されるからである(firebase-toolsの`lib/requireAuth.js`)。
- `firebase`コマンドを直接実行せず、makeのターゲットを使う。直接実行すると、保存済みのログインで認証し、リポジトリの直下に`firebase-debug.log`を書く。

### 鍵の中身を表示、コピー、記録しない

- 鍵のファイルを、`cat`、`jq`、エディターなどで開かない
- `distribution.mk`は、鍵のファイルがあることと、リポジトリの外にあることだけを確かめる
- 報告には鍵のパスを書かず、「サービスアカウントの鍵で認証した」とだけ書く。ファイル名にプロジェクトIDや鍵の識別子が入ることがあるからである。

### トークン、メールアドレス、端末の情報を残さない

次の情報は、ファイル、報告、リリースノート、コミット、ノートに残さない。

- トークン入りのダウンロードのリンク
  - `distribute-upload`が、画面とファイルに出す前に、リンクの行を除く。リンクを除いた出力は`.build/Distribution/upload.log`に残る。
  - テスター向けのリンクとコンソールのリンクは、トークンを含まないので残る
- テスターのメールアドレス
  - `make distribute-count-testers`で、グループごとの人数だけを数える
  - `appdistribution:testers:list`の一覧を、画面やファイルに出さない
- 端末の一覧とUDID
  - `make distribute-check-ipa`で、プロファイルの端末の台数と、特定の端末が入っているかだけを確かめる
  - `xcrun devicectl list devices`の一覧や、プロファイルを取り出したplistを、ファイルに残さない。調べるために作ったファイルは、作業が終わったら消す。
  - 端末の名前には、持ち主の名前が入ることがある。報告には機種名だけを書く。

## 毎回の配布の手順

### 手順1: 準備ができているかを確かめる

アプリのリポジトリの状態によって、次のどれかを行う。

- `distribution.mk`がある: 次のコマンドで、アプリごとの値と鍵のファイルを確かめる

  ```sh
  make distribute-check-config distribute-check-firebase-credentials
  ```

- `distribution.mk`はないが、アプリのMakefileに独自の配布のターゲットがある: 「distribution.mkを使っていないアプリ」の節に従う
- 配布のしくみがない: [アプリごとの準備](references/setup.md)に従って用意する。用意はアプリのリポジトリの変更なので、ユーザーに確かめてから行う。

### 手順2: 何を配るかを確かめる

```sh
git status --short
git branch --show-current
git log -1 --oneline
```

「最新の`develop`を配って」のように頼まれたときは、`git fetch`の後に、手元のブランチが`origin`のブランチと同じコミットであることを確かめる。

### 手順3: リリースノートを書く

`assets/release-notes-template.txt`を元に、`.build/release-notes.txt`のような`.build/`の下のファイルへ書く。書き方は「リリースノートの書き方」の節にある。

### 手順4: テスターの人数を数える

```sh
make distribute-count-testers
```

人数が想定と違えば、配らずにユーザーに確かめる。想定は、ユーザーが伝えた人数か、前に配ったときの人数である。グループに想定外の人がいると、その人にもビルドと知らせのメールが届く。

### 手順5: 配る

```sh
make distribute RELEASE_NOTES_FILE=.build/release-notes.txt
```

次の場面では、`PROVISIONING_FLAGS=-allowProvisioningUpdates`も渡す。

- アプリで最初に配るとき
- Appleのアカウントに端末を足したとき
- プロファイルの期限が切れたとき

このフラグを渡すと、`xcodebuild`がAppleのアカウントのApp IDとプロファイルを作ったり作り直したりする。アカウントを普段の配布で変えないため、上の場面だけで渡す。

段階ごとに実行するときは、「ターゲットの一覧」の節の順に実行する。

### 手順6: 結果を確かめる

`make distribute`の出力で、次の4つを確かめる。

- `アーカイブ:`の行に、開発用のBundle ID、ビルド番号、コミットが出ている
- `IPA:`の行に、プロファイルの期限と端末の台数が出ている
- `uploaded new release <バージョン> (<ビルド番号>) successfully!`が出ている
- `distributed to testers/groups successfully`が出ている

`re-uploaded already existing release`が出たときは、Firebaseが新しいリリースを作っていない。[失敗したときの確かめ方](references/troubleshooting.md)の「新しいリリースにならない」を読む。

新しい端末で入れてもらう予定のときは、その端末がプロファイルに入っているかを確かめる。`DEVICE_SEARCH`には、`iPhone 17`のような機種名を渡す。

```sh
make distribute-check-ipa DEVICE_SEARCH="<機種名>"
```

### 手順7: 後片付けをする

- 調べるために作った端末の一覧やテスターの一覧のファイルがあれば、消す
- 配布の作業が書いたファイルに、トークンとメールアドレスの形の文字列が残っていないかを、件数だけで確かめる。対象は、`.build/Distribution/`、`.build/FirebaseCLI/`、リリースノートのファイルである。`.build/`の全体は探さない。Swift Packageのリポジトリでは、`.build/`にSwiftPMが取ってきたパッケージが入り、そのメールアドレスまで数えてしまうからである。

  ```sh
  rg -c --no-ignore --hidden -e 'token=' -e 'X-Goog-Signature' -e '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' .build/Distribution .build/FirebaseCLI .build/release-notes.txt
  ```

  リリースノートのパスは、渡したものに置き換える。何も出なければ、残っていない。ファイル名と件数が出たら、中身を表示せずに、そのファイルを消してよいかをユーザーに確かめる。`.build/FirebaseCLI`がないという表示は、`distribute-clean`で消した後なので、気にしなくてよい。

- 配ったビルドを入れ終え、同じIPAを配り直さないと決めたら、`make distribute-clean`を実行する。アーカイブ、IPA、exportのログには、端末のUDIDとチームIDが入っているからである。
- `.build/DerivedData`にも、同じプロファイルが入っている。worktreeごと消すと、一緒に消える。

### 手順8: 報告する

報告には、次のことを書く。

- 配ったブランチとコミット
- Firebaseが作ったリリースのバージョンとビルド番号
- 配ったグループと、テスターの人数
- リリースノートの中身
- プロファイルの端末の台数と、確かめた端末が入っているか

トークン入りのリンク、メールアドレス、UDID、端末の名前、鍵のパスと中身は、報告に書かない。

## リリースノートの書き方

リリースノートは、テスターが端末でビルドを選ぶときに読む。テスターが、何のビルドで、何を確かめればよいかを、リリースノートだけで分かるように書く。

- 1行目に、何のビルドかを書く。ブランチ名、PRの番号、pushしたかどうかを入れる。
- 「変わったこと」に、テスターから見て変わったことを書く
- 「確かめてほしいこと」には、1項目に1つずつ、端末、操作、期待する結果を書く
- まだ直していない問題があれば、「分かっている問題」に書く。なければ、「分かっている問題」の見出しごと消す。
- Markdownの記法は使わず、平文で書く
- コミットのハッシュは書かなくてよい。`distribution.mk`が、最後に`<コミット>: <構成>構成のビルド。<DIST_RELEASE_NOTES_FOOTER>`の1行を足すからである。
- メールアドレス、UDID、端末の名前、トークン、鍵のパスを書かない

例を次に示す。最後の行は`distribution.mk`が足した行で、ハッシュの値は架空である。

```text
PR #12の確認用ビルド(feature-timeline、まだpushしていない)
変わったこと
- タイムラインの記録を長押しすると、編集のメニューを表示する
確かめてほしいこと
- iPhoneの縦の画面で記録を長押しすると、編集のメニューが出ること
- iPadの横の画面でも、同じメニューが出ること
分かっている問題
- 編集のメニューの項目は、まだ英語だけである
abc1234: Debug構成のビルド。
```

## ビルド番号

`distribution.mk`は、アーカイブを始めた日時を、`202611211550`のような年月日時分のビルド番号にする。Firebaseは、バージョンとビルド番号が前と同じだと、新しいリリースを作らないからである。

- 日時を使うので、配るたびにgitの差分を作らず、ブランチが違っても番号が重ならない
- 同じ分に2回アーカイブした場合だけ、同じ番号になる
- 番号を決めて配るときは、`DIST_BUILD_NUMBER=<番号>`を渡す

## ターゲットの一覧

`make distribute`は、上から4つのターゲットを順に実行する。前の段階が失敗したら、後の段階を実行しない。

| ターゲット | 何をするか |
| --- | --- |
| `distribute-archive` | 前のアーカイブとIPAを消し、どのコミットのビルドかを記録してからアーカイブする。Bundle IDとビルド番号を確かめる。 |
| `distribute-export` | `ExportOptions.plist`でexportし、IPAを作る |
| `distribute-check-ipa` | IPAのBundle ID、ビルド番号、プロファイルの期限と端末の台数を表示する。`DEVICE_SEARCH`を渡すと、その端末がプロファイルに入っているかも表示する。 |
| `distribute-upload` | リリースノートにコミットの1行を足し、IPAをアップロードしてグループへ配る |
| `distribute-count-testers` | グループごとに、テスターの人数だけを表示する。`distribute`からは呼ばない。 |
| `distribute-count-firebase-logins` | Firebase CLIに見えている保存済みのログインの件数だけを表示する。認証の失敗を調べるときに使う。 |
| `distribute-clean` | アーカイブ、IPA、`.build/FirebaseCLI/`を消す。リリースノートと、リンクを除いたアップロードの出力は残す。 |

## distribution.mkを使っていないアプリ

アプリのMakefileに、`distribution.mk`より前に作った独自の配布のターゲットがあるときは、そのターゲットで配る。LiMEは、この状態である。ターゲットの名前と使い方は、そのMakefileのコメントを読んで確かめる。

独自のターゲットが行わないことは、次のように手で補う。どれも「配布の決まり」を守るためである。

### アップロードの出力からリンクの行を除く

アップロードのターゲットがリンクの行を除かないなら、出力をフィルターに通してから画面とファイルに出す。`pipefail`は、フィルターを通してもアップロードの終了コードを捨てないために付ける。`distribution.mk`の`DIST_LINK_FILTER`と同じフィルターである。

```sh
mkdir -p .build/Distribution
bash -o pipefail -c 'make distribute RELEASE_NOTES_FILE=.build/release-notes.txt 2>&1 | sed -E "/Download the release binary|[?&](token|X-Goog-Signature|Signature)=/d" | tee .build/Distribution/upload.log'
```

### 端末の台数を数える

IPAのプロファイルの端末の台数を、UDIDを表示せずに数える。`<IPA>`と`<アプリ>`は、exportしたIPAのパスと、IPAの中のアプリの名前に置き換える。

```sh
unzip -p <IPA> 'Payload/<アプリ>.app/embedded.mobileprovision' | security cms -D | plutil -extract ProvisionedDevices json -o - - | jq length
```

### デバッグログを消す

ターゲットが`FIREBASE_DEBUG_PATH`を作業用の場所に向けていれば、`firebase`を呼んだ後に、その場所の`firebase-debug*.log`を消す。向けていなければ、リポジトリの直下に書かれるので、[失敗したときの確かめ方](references/troubleshooting.md)の「リポジトリの直下にfirebase-debug.logがある」に従う。

### distribution.mkへの移行

`distribution.mk`へ移ると、上の作業が要らなくなる。移るのはアプリのリポジトリの変更なので、ユーザーが望んだときだけ、配布とは別の作業として行う。
