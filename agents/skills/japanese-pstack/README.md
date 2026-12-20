# pstack

僕は[poteto](https://x.com/poteto)だ。社長でもCEOでもないが、Meta、Netflix、Cursorで何百万行ものコードを扱ってきた。Reactのコアチームにもいて、React Compilerの開発と保守を手伝っている。

AIはスロップなコードを書きすぎる、という感覚が広がっている。僕もそう思う。20人のスロップ職人のチームのようにリリースしたくはない。品質のないスループットは、僕が目指すゴールではない。速く進みたいなら、まず深く掘ることだ。

pstackが僕の答えだ。これは、僕がCursorで質の高いコードをリリースするために毎日使っているのと同じスキルだ。これがCursorを本物のエンジニアリングチームに変える。目標はコードの行数を最大にすることではなく、むしろその逆だ。pstackを使えば、書くコードは減り、質は上がる。

pstackは、恐れずに並列化できるようにする。1つのエージェントで深く掘り下げ、良い、検証できるコードを書くと信頼できれば、本当に自信を持って並列化できる。`poteto-mode`で複数のエージェントを起動し、それぞれが厳密なエンジニアリングの原則を作業に適用すると信頼すればいい。

Cursorなら、すべてのいいとこ取りができる。どのフロンティアモデルにも長所と短所がある。pstackではどのモデルを使ってもいい。実際、僕のスキルの多くは、各モデル独自の長所を活かすために、複数のモデルを使うワークフローを使っている。

フォークしよう。改良しよう。自分のものにしよう。PRは歓迎する！

## インストール

```bash
/add-plugin pstack
```

Claude Codeでは、次を実行する。

```bash
/plugin marketplace add cursor/plugins
/plugin install pstack@cursor-plugins
```

Claude Codeは、サードパーティのマーケットプレイスでは自動更新をオフのままにするので、pstackはインストールしたバージョンのままになる。オンにするには、`/plugin`を実行し、`marketplaces`タブを開き、`cursor-plugins`を選び、`enable auto-update`を選ぶ。手動で1回だけ更新するには、`claude plugin update pstack@cursor-plugins`を実行する。

Claude Codeは、プラグインのコマンドとエージェントに接頭辞を付けるので、`/poteto-mode`は`/pstack:poteto-mode`になる。それ以外のCursorの名前は、[Claude Codeのアダプター](./docs/harness/claude-code.md)が対応させる。Claude Codeでは、`/pstack:setup-pstack`が、あなたの選んだモデルを`~/.claude/rules/pstack-models.md`に書く。また、Bugbotやオートメーションのような、Cursorだけの機能が必要な手順は、1行の注記を残して飛ばす。

Claude Codeは、リポジトリのルートにある[`harness/pstack/`](https://github.com/cursor/plugins/tree/main/harness/pstack)から、生成したpstackのコピー(このREADMEとガイドを含む)をインストールする。pstackを変えたら、リポジトリのルートで`node scripts/generate-pstack-harness-trees.mjs`を実行し、結果をコミットする。生成したコピーが古いあいだ、CIは失敗する。

## はじめに

手順は2つだ。

1. [`/setup-pstack`](./skills/setup-pstack/SKILL.md)を実行し、推論の予算を選び、使いたいモデルを選ぶ
2. 厳密さが要る作業をするときは、いつでも[`/poteto-mode`](./skills/poteto-mode/SKILL.md)を使う

初めてなら、[pstackのガイド](./docs/guide/README.md)が、セットアップとプロンプトの書き方から検証と夜通しの実行まで、最初の本物のタスクを順に案内する。行き詰まったときや、どのスキルが合うかわからないときは、[`/poteto-help`](./skills/poteto-help/SKILL.md)に聞けばいい。

それだけだ。ほかのスキルは状況に応じて使うもので、モードのスキルが必要に応じて代わりに使う。初期設定では、コードの委任先(feature、refactoring、bug fix、perf、hillclimb)と、文章と判断を、xhighのOpus 5.5に回し、xhighより上で動く役割はない。レビューのパネルの外でFable 5.2を走らせるのは、あなたが名前を挙げたときか、同じ指示書でOpus 5.5を2回走らせて失敗したあとだけだ。既定のパネルはFable 5.2 / Opus 5.5 / Gemini 4 Neonだ。[`/setup-pstack`](./skills/setup-pstack/SKILL.md)で、どれでも変えられる。

## 使い方

タスクの初めに[`/poteto-mode`](./skills/poteto-mode/SKILL.md)を使う。このスキルは依頼を読み、プレイブックの中から選び、手順が必要とするときにほかのスキルを実行する。

タスクを入力する前に、`/`のメニューから`/poteto-mode`を選ぶ。そうすると、Cursorがスキルをメッセージに添付する。

### とにかく[`/poteto-mode`](./skills/poteto-mode/SKILL.md)を使う

このスキルが最大の近道だ。エージェントに厳密なエンジニアリングの作業をさせたいときは、いつもこれを使う。22個のプレイブックが付いている。

```
/poteto-mode このPRには、アイドル中でも750msごとにスクロールがずれる微妙なバグがある。
まず再現して、それから直して検証して。
```

```
/poteto-mode もう寝る。CIが不安定に落ちても、スタックをマージして。
朝までに全部マージしておいてほしい。
```

<details>
<summary>22個のプレイブック</summary>

| プレイブック | 用途 |
|---|---|
| [investigation](./skills/poteto-mode/playbooks/investigation.md) | 読むだけで答える質問。xはどう動くのか、yをなぜこう作ったのか、本当にそうなのか。 |
| [bug fix](./skills/poteto-mode/playbooks/bug-fix.md) | 欠陥を再現し、根本原因を突き止め、実行時の証拠を添えて直す。 |
| [perf](./skills/poteto-mode/playbooks/perf-issue.md) | 測った遅さをトレースし、ベースラインと比べて改善する。 |
| [hillclimb](./skills/poteto-mode/playbooks/hillclimb.md) | 1つの指標を、目標に向けて継続的かつ科学的に改善する。仮説を繰り返し試して前後で測り、採用した改善ごとに1つコミットする。 |
| [runtime forensics](./skills/poteto-mode/playbooks/runtime-forensics.md) | 動いている最中の症状(リーク、アイドル時のCPUの空回り、表示の乱れ)を、計装から診断する。 |
| [trace forensics](./skills/poteto-mode/playbooks/trace-forensics.md) | 取得したプロファイリングの成果物(cpuprofile、トレース、spindump、ヒープスナップショット)から診断する。 |
| [feature](./skills/poteto-mode/playbooks/feature.md) | 新しい振る舞いか、変えた振る舞い。名前を付けたデータの形から作る。 |
| [refactoring](./skills/poteto-mode/playbooks/refactoring.md) | 振る舞いを保ったまま、構造や形を変える。 |
| [prototype](./skills/poteto-mode/playbooks/prototype.md) | 設計や振る舞いの決定を安く下すため、または経験的な分かれ道を観察して決着させるための、使い捨てのスケッチ。 |
| [visual parity](./skills/poteto-mode/playbooks/visual-parity.md) | 2つの実装のあいだで、UIをピクセル単位で一致させる。 |
| [authoring a skill](./skills/poteto-mode/playbooks/authoring-a-skill.md) | SKILL.mdを書く、または編集する。 |
| [eval](./skills/poteto-mode/playbooks/eval.md) | スキルやプロンプトの変更がエージェントの振る舞いにどう影響するかを、ブラインドでテストする。 |
| [babysit](./skills/poteto-mode/playbooks/babysit.md) | PRやスタックを、マージできる状態まで進める。対象は、コンフリクト、レビューのスレッド、CIだ。 |
| [shipping](./skills/poteto-mode/playbooks/shipping.md) | グリーンのスタックを独立に検証し、検証済みで連続した部分を下から順にマージする。既定ではGitHubを通し、使えるならOriginを通す。 |
| [autonomous run](./skills/poteto-mode/playbooks/autonomous-run.md) | 長いタスクを、止まらずに完了まで進める。 |
| [autopilot-full](./skills/poteto-mode/playbooks/autopilot-full.md) | 独立したPRを、PRごとに1人のオーナーを置いてマージまで進める。コードの準備ができた各headをswarmが検証し、そのあとパッチを変えるたびに新しくチェックする。 |
| [autopilot-stack](./skills/poteto-mode/playbooks/autopilot-stack.md) | マージしないautopilot-full。オペレーターがレビューしてマージするPRを作って検証し、PRは、それが土台にするPRの上にだけ積む。 |
| [session pickup](./skills/poteto-mode/playbooks/session-pickup.md) | 前のエージェントの進行中の作業を、再開するか引き継ぐ。 |
| [pause safely](./skills/poteto-mode/playbooks/pause-safely.md) | あとで再開できるように、進行中の作業をきれいに中断する。 |
| [multi-phase plan](./skills/poteto-mode/playbooks/multi-phase-plan.md) | 複数のフェーズや積み重ねたPRにまたがる作業。 |
| [worktree cleanup](./skills/poteto-mode/playbooks/worktree-cleanup.md) | マージ済みか放置したworktreeと、古いiOSシミュレーターを削除して、ディスクを取り戻す。安全のためのゲートを通す。 |
| [opening a pr](./skills/poteto-mode/playbooks/opening-a-pr.md) | 小さく順序立てたコミットから、Conventional Commitsのタイトルと、ブリーフィング形式の本文を持つ、レビューできる状態のPRを開く。ほかのすべてのプレイブックが最後に呼び出す。 |

</details>



呼び出すと、このスキルは次のことをする。

1. タスクに合う[プレイブック](./skills/poteto-mode/playbooks/)を選び、その手順をそのまま写した項目から始まるtodoリストを開く
2. 手順が進むのに合わせて、ほかのスキルに振り分ける
3. 利用者と保守者に向けて組み立てた、スロップを除いた返信を書く

すべてのルールとプレイブックは、[`skills/poteto-mode/SKILL.md`](./skills/poteto-mode/SKILL.md)にある。

[`/poteto-mode`](./skills/poteto-mode/SKILL.md)を複数のターンにわたって有効にしておくには、`/`のメニューから選び、enterではなくoption+enter(Mac)かalt+enter(Windows)を押す。そうすると[カスタムモード](https://cursor.com/docs/skills#using-a-skill-as-a-custom-mode)になる。カスタムモードは、CursorがAgentsウィンドウとCLIで提供している。モードを抜けるまで、毎ターンコンテキストに残る。ただのenterでは、1つのメッセージにだけ添付する。

[`/poteto-mode`](./skills/poteto-mode/SKILL.md)は、Cursorの`/loop`コマンドとの相性がとても良い。厳密さを犠牲にせずに、Cursorを何時間も働かせられる。

## スキル

これらのスキルのほとんど(`why`、`architect`、`arena`、`swarm`、`interrogate`、`unslop`、`no-comments`、`technical-writing`、`tdd`、原則)は、手順が必要とするときに[`/poteto-mode`](./skills/poteto-mode/SKILL.md)が代わりに実行する。直接使いたいときは、下の表を見る。

```
/how 実行はどうやってキャンセルしている？キャンセルする実行を1件ずつ調べるとき、N+1になっていない？
```

```
/interrogate このPRをレビューして。
```

<details>
<summary>すべてのスキル</summary>

| スキル | 使う場面 |
|---|---|
| [`/poteto-mode`](./skills/poteto-mode/SKILL.md) | 自明でないタスクすべての、既定の入り口。 |
| [`/poteto-help`](./skills/poteto-help/SKILL.md) | pstackが初めてのとき、またはどのスキル、プレイブック、原則が合うかわからないとき。何をしようとしているかを聞き出し、その部分に答え、入力するプロンプトを渡す。`/poteto-help`と入力したときだけ動く。 |
| [`/in-your-own-words`](./skills/in-your-own-words/SKILL.md) | 始める前に、エージェントに目標と問題を言い直させたいとき。`/in-your-own-words`と入力したときだけ動く。 |
| [`/sharpen`](./skills/sharpen/SKILL.md) | 送る前に、プロンプトを大きくではなく深くしたいとき。深くするのは、頼んでいないがトップクラスのプロならやること、そのプロが出発点にする素材、その方法と道具、結果が正しいことを外から確かめるチェックだ。書き直したプロンプトを返す。そのプロンプトは、実験で決着がつく選択はプロトタイプを作るようエージェントに求め、プロダクトと好みの選択はあなたに残す。タスク自体はやらない。`/sharpen`と入力したときだけ動く。 |
| [`/reframe`](./skills/reframe/SKILL.md) | 作っているものに名前を付けられず、エージェントにはっきり頼めないとき。あなたのファイルとあなた自身の言葉から始める。それが2つ以上の問題を表しうるなら、候補を2〜3個挙げ、それぞれを見分ける手がかりを添えて、最もありそうなものを選ぶ。次に、作るものをどれだけ変えるかで順位を付けた専門用語を8〜12個挙げる。各用語は、それが名指す説明の部分と、リンクを確かめた実在のプロジェクトに結び付ける。同じ問題を別の名前で解いた隣の分野2〜3個から用語を借り、それぞれの類推がどこで崩れるかを述べ、新しい言葉で説明を書き直す。`/reframe`と入力したときだけ動く。 |
| [`/how`](./skills/how/SKILL.md) | サブシステムがどう動くかを、順を追って説明してほしいとき。 |
| [`/why`](./skills/why/SKILL.md) | 何かをなぜこう作ったのかを知りたいとき。コードではなく記録から答える。記録とは、それを導入したコミットとPRの議論、その後の各変更と、その記録が薄いときのほかの情報源だ。作者が書いたことを引用し、自分の推測には印を付け、記録が答えていないことを述べる。 |
| [`/recall`](./skills/recall/SKILL.md) | 作業を始めるか再開するときに、あるトピックの最近の文脈を、自分のチャット履歴と共有の記録から組み立て直し、現状の簡潔な要約として返してほしいとき。 |
| [`/ketchup`](./skills/ketchup/SKILL.md) | このチャットで前回のメッセージから何が変わったかを、平易な言葉と小さな図で知りたいとき。あなたを待っている項目をすべて挙げ、返信だけで決められるようにする。そのせいで返信が長くなっても、そうする。 |
| [`/ketchup-video`](./skills/ketchup-video/SKILL.md) | `/ketchup`の状況のまとめを字幕付きのスライドの短い動画として受け取り、あなたを待っている判断をその下にテキストで並べてほしいとき。 |
| [`/blast-radius`](./skills/blast-radius/SKILL.md) | 小さく見える変更があり、それがほかに何を壊しうるかを知りたいとき。変更が安全だと言える根拠の事実を1つ、主張するのではなく、コードを実行して証明する。 |
| [`/architect`](./skills/architect/SKILL.md) | 関数の境界をまたぐコードを書く前に、呼び出し元での使い方、型、モジュールの形を先に決めておきたいとき。 |
| [`/arena`](./skills/arena/SKILL.md) | 同じことをN個並行して試し、それぞれの最も良い部分を取りたいとき。 |
| [`/swarm`](./skills/swarm/SKILL.md) | 別々の担当範囲や競走にN人のワーカーを並行して走らせ、1つにまとめたレポートを受け取りたいとき。 |
| [`/interrogate`](./skills/interrogate/SKILL.md) | diffがあり、別々のモデルにそれを壊そうとさせて、実行で証明できた指摘だけを残したいとき。 |
| [`/automate-me`](./skills/automate-me/SKILL.md) | 自分が実際にどう作業してきたかをもとに、自分用の`-mode`スキルの下書きを作りたいとき。 |
| [`/make-bot-ui`](./skills/make-bot-ui/SKILL.md) | ボタンを押すとwebhook経由でGrok Botを起こす、ページやダッシュボードがほしいとき。送信者キーの受け渡しとTailscaleも扱う。 |
| [`/setup-pstack`](./skills/setup-pstack/SKILL.md) | pstackが役割ごとに使うモデルを選びたいとき。使えるモデルを検出し、設定のルールを書く。 |
| [`/reflect`](./skills/reflect/SKILL.md) | 長いタスクをマージし終えて、そのやり方をスキルの編集として残したいとき。 |
| [`/correct`](./skills/correct/SKILL.md) | 同じ間違いでエージェントを何度も直しているとき。履歴から間違いの種類を掘り出し、それぞれを効く範囲で最も高いレベル(まずアーキテクチャ、次に型、lint、CI、次にテスト、最後にドキュメント)で直し、各ルールと、それを強制するものを組にした表を保つ。 |
| [`/teach`](./skills/teach/SKILL.md) | 変更やサブシステムを、要約してもらうだけでなく、本当に理解したいとき。howとwhyを実行し、図を1枚ずつ積み上げながら、1つの平易な説明に織り上げる。 |
| [`/tdd`](./skills/tdd/SKILL.md) | バグを直していて、ローカルで安くテストできる道があるとき。まず失敗するテストを書き、それから修正を書く。 |
| [`/benchmark-checklist`](./skills/benchmark-checklist/SKILL.md) | ベンチマークを走らせたか、高速化やリグレッションを測ったとき。報告したり、もとに行動したりする前に、その数値(制限しているもの、チューニング、エラー、繰り返しの実行、エンドツーエンドでの意味)を吟味する。 |
| [`/no-comments`](./skills/no-comments/SKILL.md) | レビューの前にコメントを取り除く。Comment Sickoを起動し、受け入れた指摘を直し、コメントが主張する制約をコードに組み込む方法を提案する。 |
| [`/typescript-best-practices`](./skills/typescript-best-practices/SKILL.md) | TypeScriptを読むか編集しているとき。type-system-disciplineの原則を、具体的な構文に落とし込む。 |
| [`/figure-it-out`](./skills/figure-it-out/SKILL.md) | 同梱のプレイブックがどれも合わないとき。そのタスクのために、厳密で監査できるプレイブックを設計する。 |
| [`/show-me-your-work`](./skills/show-me-your-work/SKILL.md) | レビューできる判断の記録がほしいとき。判断を、コミットできるTSVに記録する。 |
| [`/create-verification-skill`](./skills/create-verification-skill/SKILL.md) | プロジェクトに、アプリの振る舞いをスクリプトで証明する方法がないとき。言語やプラットフォームを問わず、機能マップ付きの、プロジェクト専用の検証スキルを生成する。 |
| [`/maintain-verification-skill`](./skills/maintain-verification-skill/SKILL.md) | 検証スキルの機能マップが、アプリとずれてきたとき。ソースを読む回と、実際に動かす1回の通しを行い、証明した修正を最大1つのPRにまとめる。 |
| [`/create-formal-verification-skill`](./skills/create-formal-verification-skill/SKILL.md) | 競合、再試行、状態機械、パーサー、unsafeなコードを壊すケースに、テストが届かないとき。合う道具で性質を1つ検証し、変更のたびにそれを検証し直す、プロジェクト専用のスキルを生成する。 |
| [`/maintain-formal-verification-skill`](./skills/maintain-formal-verification-skill/SKILL.md) | 形式検証の対象のコードが、前回のチェックのあとに変わったとき。モデル、ハーネス、性質をコードに合わせて更新し、再実行し、各失敗が検証側のずれなのか、コードのバグなのかを述べる。 |
| [`/statechart`](./skills/statechart/SKILL.md) | 振る舞いの責任者が、仕様を読むのではなく、振る舞いを目で見る必要があるとき。TLA+のモデルをチェックし、ユーザーに見えるものをMermaidのステートチャートとして描き、ルールを破る状態にそれぞれ印を付け、それぞれへの最短の経路を示す。 |
| [`/unslop`](./skills/unslop/SKILL.md) | 文章を整えているとき。AIらしさの兆候を取り除く。 |
| [`/bro`](./skills/bro/SKILL.md) | 直前のメッセージを、専門用語なしの平易な人間の言葉で言い直してほしいとき。 |
| [`/technical-writing`](./skills/technical-writing/SKILL.md) | ドキュメント、RFC、README、PRの説明、コミットメッセージのための、層になったドキュメントの標準(Diátaxis + Google developer style + STE + Global English)。 |

</details>



### 例

僕はたいてい、タスクの初めに[`/poteto-mode`](./skills/poteto-mode/SKILL.md)と入力し、プレイブックへの振り分けは任せる。ほかのスキルは、手順が必要とするときに動く。いくつかは直接使う。


<details>
<summary>すべての例</summary>

```
bug fix:           /poteto-mode このPRには、アイドル中でも750msごとにスクロールがずれる微妙なバグがある。
                   まず再現して、それから直して検証して。
perf:              /poteto-mode 仮想化しているのに、大きなリストの読み込みに1〜2秒かかる。
                   CPUのトレースを取って、理由を教えて。
feature:           /poteto-mode 小さな機能をフィーチャーフラグの裏に作って。本当に動くか検証して。
prototype:         /poteto-mode 比べられるように、markdownレンダラーのプロトタイプを2つ作って。
                   それぞれにエージェントを1つ起動して。
multi-phase:       /poteto-mode これらのスキルをプラグインとしてオープンソースにして。社内のものは何も漏らさず、
                   一時ディレクトリで作業して、まず依存関係のグラフを見せて。
overnight run:     /poteto-mode もう寝る。CIが不安定に落ちても、スタックをマージして。
                   朝までに全部マージしておいてほしい。
babysit:           /poteto-mode PR 123を確認して。残っていることはある？
visual parity:     /poteto-mode このフラグがオンのとき、行の間隔が大きすぎる。
                   2枚目の画像が正しい。再現して、一致するまで直して。
figure it out:     /poteto-mode ちょっと離れる。すべての呼び出し元を、同期のストアから新しい非同期のストアに移行して。
                   振る舞いはまったく同じに保って。
                   戻ったときに、正しくできたと信頼できるようにしてほしい。
how:               /how 実行はどうやってキャンセルしている？キャンセルする実行を1件ずつ調べるとき、N+1になっていない？
why:               /why このフィーチャーフラグは、なぜまだオンになっていない？
architect:         この計装を、誤検知がなく信号の質が高いものに設計して。
                   まずこれに/architectを使って。
arena:             /arena 僕のプロンプトを、そのままarenaにかけて。
                   ほかの提案を君の提案と比べたい。
swarm:             /swarm packages/の下のすべてのパッケージを、それぞれのcheck.shでチェックして。
                   パッケージごとにワーカーを1つ。レポートは1つ。
interrogate:       /interrogate このPRをレビューして。
tdd:               /tdd 実装して
unslop:            新しい変更をunslopして、引き締められる？
reflect:           /reflect 時間がかかりすぎた。
                   学んだことを残して、次の実行で繰り返さないようにして。
correct:           /correct
show-me-your-work: /show-me-your-work 戻ったときにレビューできるように、判断の記録を残して。
automate-me:       /automate-me
help:              /poteto-help このブランチをレビューするには、どのスキルを使えばいい？
```

</details>

## `poteto-agent`とComment Sickoのサブエージェント

[`/poteto-mode`](./skills/poteto-mode/SKILL.md)は、それを受け取ったチャットで動く。プレイブック、todoリスト、すべてのサブエージェントの起動は、そのチャットが受け持つ。

pstackには、実行中に起動する委任先のラッパーとして、[`subagent_type: "poteto-agent"`](./agents/poteto-agent.md)も含まれる。このエージェントは、作業を始める前に、インラインの原則の索引を含めて`poteto-mode`を最後まで読む。代わりに`generalPurpose`を使うと、その読み込みを飛ばし、やり方がずれていく。プレイブックそのものを実行させるために`poteto-agent`を起動しない。

[`/poteto-mode`](./skills/poteto-mode/SKILL.md)と[`subagent_type: "poteto-agent"`](./agents/poteto-agent.md)は、同じラッパーを通る。

pstackには、[Comment Sicko](./agents/comment-sicko.md)も含まれる。これは読むだけのコメントのレビュアーで、`subagent_type: "comment-sicko"`として使える。ふつうは直接ではなく、[`/no-comments`](./skills/no-comments/SKILL.md)を通して呼び出す。

## 原則

24個の短いスキルで、それぞれに1つの原則がある。`poteto-mode`はそれらをインラインで索引にし、タスクの初めにその索引を読む。独立したファイルがあるのは、ほかのスキルが原則を名前で参照できるようにするためと、索引から各原則の完全なルールを指せるようにするためだ。

<details>
<summary>24個の原則すべて</summary>

| 原則 | まとまり | ルール |
|---|---|---|
| [laziness-protocol](./skills/principle-laziness-protocol/SKILL.md) | 中核 | 削除と、問題を解決する最小の変更に寄せる。 |
| [foundational-thinking](./skills/principle-foundational-thinking/SKILL.md) | 中核 | ロジックを書く前に適用する。中核の型とデータ構造を選ぶとき、足場と機能を作る順番を決めるとき、並行して動く主体が何を共有するかを問うときが当たる。データ構造を正しくし、その先のコードが自明になるようにする。 |
| [redesign-from-first-principles](./skills/principle-redesign-from-first-principles/SKILL.md) | 中核 | 要件を後付けするのではなく、その要件が初日から土台の前提だったかのように設計し直す。 |
| [attack-the-premise](./skills/principle-attack-the-premise/SKILL.md) | 中核 | 1つの前提を共有する2つ以上の修正が、同じゲートで失敗したときに適用する。その前提に立つ修正をもう1つ書く前に、前提を書き出し、直接テストする。 |
| [subtract-before-you-add](./skills/principle-subtract-before-you-add/SKILL.md) | 中核 | まず不要なもの、重複したバリデーター、スタブへの参照を取り除き、それから単純になった土台の上に作る。 |
| [minimize-reader-load](./skills/principle-minimize-reader-load/SKILL.md) | 中核 | 問いから答えまでの層と、読み手の頭の中にある隠れた状態を数える。呼び出し元が1つしかないラッパーを畳み、変更できる範囲を狭める。 |
| [outcome-oriented-execution](./skills/principle-outcome-oriented-execution/SKILL.md) | 中核 | フェーズの境界を明示した、計画的な書き直しや移行のあいだに適用する。目標のアーキテクチャに収束させる。使い捨ての互換のコードで、なめらかな中間の状態を保たない。 |
| [experience-first](./skills/principle-experience-first/SKILL.md) | 中核 | 実装の都合より、ユーザーの喜びを選ぶ。粗い機能を多くリリースするより、磨いた機能を少なくリリースする。 |
| [exhaust-the-design-space](./skills/principle-exhaust-the-design-space/SKILL.md) | 中核 | 決める前に、競合するプロトタイプを2〜3個作り、並べて比べる。 |
| [build-the-lever](./skills/principle-build-the-lever/SKILL.md) | 中核 | 量の多い作業だけでなく、自明でない作業すべて(編集、移行、分析、チェック)に適用する。手作業ではなく、作業を行うか証明する道具(codemod、スクリプト、ジェネレーター、サブエージェントが従うスキル)を作る。その道具が、レビュアーが再実行できる成果物になる。 |
| [model-the-domain](./skills/principle-model-the-domain/SKILL.md) | 設計 | 散らばった条件分岐ではなく、構造でドメインを表す。 |
| [boundary-discipline](./skills/principle-boundary-discipline/SKILL.md) | 設計 | ガードはシステムの境界(CLI、設定、ネットワーク、外部のAPI)に集める。内部の型を信頼し、ビジネスロジックを純粋な関数に保つ。 |
| [type-system-discipline](./skills/principle-type-system-discipline/SKILL.md) | 設計 | 不正な状態を表現できなくし、意味を持つプリミティブにブランドを付け、外部のデータは境界でパースし、バリアントを網羅し、信頼できるスキーマから導く。 |
| [make-operations-idempotent](./skills/principle-make-operations-idempotent/SKILL.md) | 設計 | 途中で終わった以前の実行があっても、同じ最終状態に収束させる。 |
| [migrate-callers-then-delete-legacy-apis](./skills/principle-migrate-callers-then-delete-legacy-apis/SKILL.md) | 設計 | 互換の層を残さずに、同じ回で呼び出し元を移行し、古いAPIを削除する。 |
| [separate-before-serializing-shared-state](./skills/principle-separate-before-serializing-shared-state/SKILL.md) | 設計 | まず共有をなくす。共有する書き手が1つだけであることが本当の不変条件であるときにだけ、構造で直列化する。 |
| [prove-it-works](./skills/principle-prove-it-works/SKILL.md) | 検証 | タスクを終えたあと、完了を宣言する前に適用する。代わりの指標、自己申告、「コンパイルが通る」ではなく、本物の成果物(機能を動かす、実際の値を読む、diffを調べる)で検証する。 |
| [fix-root-causes](./skills/principle-fix-root-causes/SKILL.md) | 検証 | 症状を1つずつ、システムが最初に誤った場所までさかのぼり、そこで直す。ガードが修正になるのは、ガードが扱う状態が正当な場合だけである。 |
| [sequence-verifiable-units](./skills/principle-sequence-verifiable-units/SKILL.md) | 検証 | 複数の手順からなる作業(一括の変更、移行、似た編集の連続)と、コミットやPRの積み方に適用する。作業を、それぞれ検証できる状態で終わる小さな単位に分け、次へ進む前に1つずつ確かめ、並び自体がレビュアーに正しさを示すように届ける順番を決める。 |
| [test-behavior-not-implementation](./skills/principle-test-behavior-not-implementation/SKILL.md) | 検証 | テストを書く、変える、残すときに適用する。コードの利用者が観察できることをアサートし、その振る舞いが壊れたときにテストが失敗し、内部だけが変わったときは通り続けるようにする。 |
| [explain-the-number](./skills/principle-explain-the-number/SKILL.md) | 検証 | 測った数値(高速化、リグレッション、スループット、レイテンシ、evalの結果)を信じる、報告する、もとに行動する前に適用する。その数値を制限しているものを見つけ、考えている作業とは別のものを測った可能性を除く。 |
| [guard-the-context-window](./skills/principle-guard-the-context-window/SKILL.md) | 委任 | 量の多い作業はサブエージェントに回す。メインのスレッドには、生のデータではなく要約を残す。 |
| [never-block-on-the-human](./skills/principle-never-block-on-the-human/SKILL.md) | 委任 | 進めて、結果を示し、軌道修正は事後に人間に任せる。確認は、元に戻せない操作のためにとっておく。 |
| [encode-lessons-in-structure](./skills/principle-encode-lessons-in-structure/SKILL.md) | メタ | 文章を足すのではなく、ルールをlint、メタデータのフラグ、実行時のチェック、スクリプトとして組み込む。 |

</details>

## ここに含まれないもの

`poteto-mode`が参照するが、同梱していないものがいくつかある。

- `/deslop`と`deslop`スキルは、`cursor-team-kit`プラグインに含まれる
- `control-cli`(CLIとTUI向け)と`control-ui`(ブラウザー、Electron、web向け)も、`cursor-team-kit`に含まれる
- `/create-skill`はCursorの組み込みだ。Cursorには、PRを見守る組み込みの`/autopilot`もある。`poteto-mode`の中では、PRの状況についての依頼は、代わりに[babysitプレイブック](./skills/poteto-mode/playbooks/babysit.md)に回す。

全部そろえたいなら、pstackと合わせて`cursor-team-kit`をインストールする。

## なぜ計画のスキルがないのか？

Cursorにはすでに優れたプランモードがあり、pstackとの相性もいい。でも個人的には、僕は計画を信じていない。最高の仕様はコードだ。それでも計画を立てたいなら、[`/poteto-mode`](./skills/poteto-mode/SKILL.md)が対応するが、既定ではない。

## 自分のものにする

`poteto-mode`は僕のスタイルだ。あなたが求めるものと、そっくり同じではないかもしれない。

[`/automate-me`](./skills/automate-me/SKILL.md)と入力する。最近のトランスクリプトを掘り起こし、あなたが実際にどう作業してきたかから`<your-name>-mode`スキルの下書きを作り、その下ではpstackを通して振り分ける。pstackを土台に残したまま、`poteto-mode`と並ぶ自分用の振り分けのスキルが手に入る。

モデルも設定できる。[`/setup-pstack`](./skills/setup-pstack/SKILL.md)と入力する。使えるモデルを検出し、各役割(コード、判断、レビューのパネル)をモデルに対応させる、常に適用する小さなルールを書く。どのスキルもこのルールを読み、ルールがなければ妥当な既定値を使うので、変えたいところだけを上書きすればいい。

既定値が変わっても、変わる前に書いたルールは、`/setup-pstack`をもう1回実行するまで古い既定値に固定したままになる。その実行は、認識できる古い既定値を置き換え、モデルが既定値と違うほかの役割はそのまま残す。認識できない固定を外すには、先にその役割の行かファイルを消す。

## オートメーション

pstackには、休眠中の[bennyのオートメーションのパック](./automations/benny/)も含まれる。bennyはSlackの問題報告をトリアージし、確かめたバグを再現して、本物のUIの証拠を添えて直す。そのファイルは、スラッシュのスキルとして登録していない。

セットアップするには、Cursorに[`FOR_AGENTS.md`](./automations/benny/FOR_AGENTS.md)を示す。セットアップは、パックを対象のリポジトリの`.cursor/automations/benny/`にコピーし、共有のスキルのためにそこでpstackを有効にし、ユーザーの設定はコピーしたパックの外に置く。bennyはCursorのオートメーションで動くので、Cursorだけで使える。

## ライセンス

MIT
