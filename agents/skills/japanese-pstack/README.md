# pstack

私は[poteto](https://x.com/poteto)だ。社長でもCEOでもないが、Meta、Netflix、Cursorで数百万行のコードを扱ってきた。React coreチームにも所属し、React Compilerの開発と保守に携わっている。

AIが書くコードはスロップ(AI特有の冗長さや薄い質のくせ)が多すぎるという感覚が広がっている。私もそう思う。20人のスロップ職人のようなチームで出荷したくはない。品質の伴わないスループットは、目指すべき目標ではない。速く進みたいなら、まず深く掘り下げる。

pstackは私の答えだ。 Cursorで高品質なコードを出荷するために毎日使っているのと同じスキルだ。これによりCursorが本物のエンジニアリングチームになる。目的はLOC(コード行数)を増やすことではなく、むしろその逆だ。pstackは、より少ないコードをより高い品質で書く手助けをする。

pstackは恐れのない並列化を提供する。 1つのエージェントを深く掘り下げ、良く検証可能なコードを書かせられると信頼できれば、自信を持って本当に並列化できる。`poteto-mode`で複数のエージェントを起動すれば、それらが厳密なエンジニアリングの原則を作業に適用すると信頼できる。

Cursorは、すべての良いところを提供する。フロンティアモデルにはそれぞれ長所と短所がある。pstackでは、どのモデルも使える。実際、私のスキルの多くは複数モデルのワークフローを使い、各モデルの固有の長所を生かしている。

フォークして、改善して、自分のものにしてほしい。PRは歓迎する。

## インストール

```bash
/add-plugin pstack
```

Claude Codeでは次を実行する:

```bash
/plugin marketplace add cursor/plugins
/plugin install pstack@cursor-plugins
```

Claude Codeは、サードパーティのマーケットプレイスでは自動アップデートをオフのままにする。そのため、pstackはインストールしたバージョンのまま動く。有効にするには、`/plugin`を実行して、「marketplaces」タブを開き、「cursor-plugins」を選んで「enable auto-update」を選ぶ。手動で一度だけ更新するには、`claude plugin update pstack@cursor-plugins`を実行する。

Claude Codeは、プラグインのコマンドとエージェントに接頭辞を付ける。そのため`/poteto-mode`は`/pstack:poteto-mode`になる。ほかのCursorの名前は、[Claude Codeアダプター](./docs/harness/claude-code.md)が対応づける。Claude Codeでは、`/pstack:setup-pstack`がモデルの選択を`~/.claude/rules/pstack-models.md`に書き込む。bugbotやautomationsなど、Cursor専用の機能を必要とするステップは、1行の注記を残して飛ばされる。

Claude Codeには、このREADMEとガイドを含むpstackの生成済みコピーがインストールされる。このコピーは、リポジトリのルートにある[`harness/pstack/`](https://github.com/cursor/plugins/tree/main/harness/pstack)から生成される。pstackを変更したら、リポジトリのルートで`node scripts/generate-pstack-harness-trees.mjs`を実行し、結果をコミットする。生成済みのコピーが古いままだと、CIは失敗する。

## はじめに

手順は2つ。

1. [`/setup-pstack`](./skills/setup-pstack/SKILL.md)を実行し、推論の予算を選び、使いたいモデルを選ぶ
2. 厳密さが必要な作業をするときはいつでも、[`/poteto-mode`](./skills/poteto-mode/SKILL.md)を使う

初めての場合は、[pstackガイド](./docs/guide/README.md)を読む。セットアップとプロンプトの書き方から、検証と夜間の実行まで、最初の実際のタスクを順に説明している。行き詰まったり、どのスキルが合うか分からなかったりしたら、[`/poteto-help`](./skills/poteto-help/SKILL.md)に質問する。

説明は以上だ。ほかのスキルは状況に応じて使うもので、モードのスキルが必要に応じてそれらを使う。初期状態では、コードの委任(feature、refactoring、bug fix、perf、hillclimb)、文章、判断はxhighのopus 5.5に任される。どのロールもxhighより高くは動かない。レビューパネル以外では、fable 5.2は、名指しされたときか、同じ指示書によるopus 5.5の実行が2回失敗した後にだけ動く。デフォルトのパネルはfable 5.2 / opus 5.5 / gemini 4 neonだ。[`/setup-pstack`](./skills/setup-pstack/SKILL.md)で、これらはすべて変更できる。

## 使い方

タスクの最初に[`/poteto-mode`](./skills/poteto-mode/SKILL.md)を使う。依頼を読み、プレイブックの中から選び、ステップが必要とするときに、ほかのスキルを実行する。

タスクを入力する前に、`/`メニューから`/poteto-mode`を選ぶ。そうすると、Cursorがそのスキルをメッセージに添付する。

### まずは[`/poteto-mode`](./skills/poteto-mode/SKILL.md)を使う

このスキルが主要な近道だ。エージェントに厳密なエンジニアリング作業をさせたいときは、いつもこれを使う。22個のプレイブックを含んでいる。

```
/poteto-mode this pr has a subtle bug where the scroll drifts every 750ms even when idle. repro
first, then fix and verify.
```

```
/poteto-mode i'm going to bed. land the stack even if ci flakes. i want everything merged by
morning.
```

<details>
<summary>22個のプレイブック</summary>

| プレイブック | 用途 |
|---|---|
| [investigation](./skills/poteto-mode/playbooks/investigation.md) | 読み取り専用の質問。xはどう動くか、yはなぜこう作られたか、確かかどうか。 |
| [bug fix](./skills/poteto-mode/playbooks/bug-fix.md) | 欠陥を再現し、根本原因を特定して、実行時の証拠をもとに直す。 |
| [perf](./skills/poteto-mode/playbooks/perf-issue.md) | 計測された遅さを追跡し、ベースラインと比べて改善する。 |
| [hillclimb](./skills/poteto-mode/playbooks/hillclimb.md) | 1つの指標を目標に対して継続的かつ科学的に改善する。仮説を繰り返し、改善前後を計測し、採用した改善ごとに1つのコミットを作る。 |
| [runtime forensics](./skills/poteto-mode/playbooks/runtime-forensics.md) | 計測情報から、稼働中の症状(リーク、アイドル時のCPUスピン、グリッチ)を診断する。 |
| [trace forensics](./skills/poteto-mode/playbooks/trace-forensics.md) | 採取済みのプロファイリング成果物(cpuprofile、trace、spindump、heap snapshot)を診断する。 |
| [feature](./skills/poteto-mode/playbooks/feature.md) | 新しい、または変更された振る舞いを、名前の付いたデータの形から作る。 |
| [refactoring](./skills/poteto-mode/playbooks/refactoring.md) | 構造や形を変えるが、振る舞いは保つ変更。 |
| [prototype](./skills/poteto-mode/playbooks/prototype.md) | 設計や振る舞いの判断を低コストで下すための使い捨てのスケッチ。または、観察によって経験的な分岐を決着させるためのもの。 |
| [visual parity](./skills/poteto-mode/playbooks/visual-parity.md) | 2つの実装のUIがピクセル単位で一致すること。 |
| [authoring a skill](./skills/poteto-mode/playbooks/authoring-a-skill.md) | SKILL.mdを書く、または編集する。 |
| [eval](./skills/poteto-mode/playbooks/eval.md) | スキルやプロンプトの変更がエージェントの振る舞いにどう影響するかを、ブラインドでテストする。 |
| [babysit](./skills/poteto-mode/playbooks/babysit.md) | PRまたはスタックをマージ可能な状態まで進める。コンフリクト、レビュースレッド、CIを扱う。 |
| [shipping](./skills/poteto-mode/playbooks/shipping.md) | グリーンなスタックを独立に検証し、そのあと検証済みで連続する一群を、下から順に、既定ではGitHub経由で、利用可能ならoriginを経由してマージする。 |
| [autonomous run](./skills/poteto-mode/playbooks/autonomous-run.md) | 長いタスクを止まらずに完了まで進める。 |
| [autopilot-full](./skills/poteto-mode/playbooks/autopilot-full.md) | 独立したPRを、PRごとに1人の担当を置いてマージまで進める。swarmがコードの準備ができたheadごとに検証し、パッチへのその後の変更はすべて新たに検査される。 |
| [autopilot-stack](./skills/poteto-mode/playbooks/autopilot-stack.md) | マージを除いたautopilot-full。オペレーターがレビューして取り込めるよう、PRを作成して検証する。PRは、そのPRが基づいているPRの上にだけスタックする。 |
| [session pickup](./skills/poteto-mode/playbooks/session-pickup.md) | 以前のエージェントの作業途中のものを再開または引き継ぐ。 |
| [pause safely](./skills/poteto-mode/playbooks/pause-safely.md) | 作業途中のものを、後で再開できるように安全に中断する。 |
| [multi-phase plan](./skills/poteto-mode/playbooks/multi-phase-plan.md) | 複数のフェーズやスタックしたPRにまたがる作業。 |
| [worktree cleanup](./skills/poteto-mode/playbooks/worktree-cleanup.md) | マージ済みまたは放棄されたworktreeと、古いiOSシミュレーターを整理して、ディスクを取り戻す。安全性のゲートを通す。 |
| [opening a pr](./skills/poteto-mode/playbooks/opening-a-pr.md) | 小さく順序づけられたコミットから、Conventional Commitsのタイトルとブリーフィング形式の本文を付けて、準備完了のPRを開く。ほかのすべてのプレイブックの最後で呼び出される。 |

</details>



呼び出されると、次のことをする。

1. タスクを[プレイブック](./skills/poteto-mode/playbooks/)に対応づけ、最初の項目がそのステップをそのまま写したTODOリストを開く
2. ステップが発動したら、ほかのスキルに振り分ける
3. 利用者と保守者の両方に向けて、スロップを取り除いた返答を書く

ルールとプレイブックの全体は[`skills/poteto-mode/SKILL.md`](./skills/poteto-mode/SKILL.md)にある。

[`/poteto-mode`](./skills/poteto-mode/SKILL.md)をターンをまたいで有効にしておくには、`/`メニューから選ぶときにEnterではなくoption+enter(Mac)またはalt+enter(Windows)を押す。こうすると、[カスタムモード](https://cursor.com/docs/skills#using-a-skill-as-a-custom-mode)になる。カスタムモードは、Cursorのagentsウィンドウ、CLIで提供される。モードを終えるまで、毎ターンコンテキストに残る。単なるEnterでは、そのメッセージ1回にだけ添付される。

[`/poteto-mode`](./skills/poteto-mode/SKILL.md)は、Cursorの`/loop`コマンドと非常によく合う。厳密さを犠牲にせず、Cursorに何時間も作業させられる。

## スキル

[`/poteto-mode`](./skills/poteto-mode/SKILL.md)は、ステップが必要とするときに、これらの多くを代わりに実行する(`why`、`architect`、`arena`、`swarm`、`interrogate`、`unslop`、`no-comments`、`technical-writing`、`tdd`と原則)。下の表は、1つを直接使いたいときのためのもの。

```
/how do we cancel runs? do we have an n+1 when we look up every run to cancel?
```

```
/interrogate review this pr.
```

<details>
<summary>すべてのスキル</summary>

| スキル | 使いどころ |
|---|---|
| [`/poteto-mode`](./skills/poteto-mode/SKILL.md) | 自明でないタスクすべての既定の入口。 |
| [`/poteto-help`](./skills/poteto-help/SKILL.md) | pstackを初めて使う場合、またはどのスキル、プレイブック、原則が合うか分からない場合。やりたいことを聞き出し、その部分に答え、入力するためのプロンプトを渡す。`/poteto-help`と入力したときにだけ実行される。 |
| [`/in-your-own-words`](./skills/in-your-own-words/SKILL.md) | 作業を始める前に、エージェントに目標と問題を言い直させたい場合。`/in-your-own-words`と入力したときにだけ実行される。 |
| [`/sharpen`](./skills/sharpen/SKILL.md) | プロンプトを送る前に、大きくするのではなく深くしたい場合。頼まれていないが一流の専門家がやること、その出発点となる素材、その手法と道具、結果が正しいかを確かめる外部のチェックを盛り込む。書き直したプロンプトを返す。実験で決められる選択肢は、エージェントにプロトタイプで確かめさせ、製品や好みに関する選択はあなたに任せる。タスク自体は実行しない。`/sharpen`と入力したときにだけ実行される。 |
| [`/reframe`](./skills/reframe/SKILL.md) | 作っているものを名前で言えないため、エージェントに明確に頼めない場合。ファイルと自分の言葉から始める。複数の問題を指しうる場合は、それぞれを見分けるしるしとともに候補を2か3挙げ、もっともらしいものを選ぶ。そのうえで、作るものをどれだけ変えるかで順位づけした8から12個の専門用語を挙げる。各用語は、説明文のどの部分を指すか、リンクを確認した実在のプロジェクトに結びつける。同じ問題を別の名前で解いている隣接する2、3分野から用語を借り、それぞれの類推がどこで破綻するかを示し、新しい言葉で説明文を書き直す。`/reframe`と入力したときにだけ実行される。 |
| [`/how`](./skills/how/SKILL.md) | サブシステムがどう動くかの解説が欲しい場合。 |
| [`/why`](./skills/why/SKILL.md) | あるものがなぜこの形で作られたかを知りたい場合。コードではなく記録から答える。それを導入したコミットとPRの議論、その後のすべての変更を見る。その経路が乏しい場合は、ほかの情報源も使う。著者が書いたことを引用し、自分の推論には印を付け、記録が答えていないことを述べる。 |
| [`/recall`](./skills/recall/SKILL.md) | 作業を始めるか再開するときに、自分のチャット履歴と共有の記録から、あるトピックに関する直近の文脈を再構成してほしい場合。現状を簡潔にまとめたブリーフとして返される。 |
| [`/ketchup`](./skills/ketchup/SKILL.md) | 前回のメッセージ以降にこのチャットで何が変わったかを、平易な言葉と小さな図で知りたい場合。あなたの判断を待っている項目はすべて挙げ、返信だけで判断できるようにする。そのため、返信が長くなっても構わない。 |
| [`/ketchup-video`](./skills/ketchup-video/SKILL.md) | `/ketchup`の要約を、字幕付きのスライドによる短い動画で見たい場合。あなたの判断待ちの事項は、その下に文字として表示される。 |
| [`/blast-radius`](./skills/blast-radius/SKILL.md) | 小さく見える変更が、ほかに何を壊しうるかを知りたい場合。安全である理由は、主張ではなく、実行されたコードで証明された1つの事実として示す。 |
| [`/architect`](./skills/architect/SKILL.md) | 関数の境界をまたぐコードを書こうとしていて、先に呼び出し側の使い方、型、モジュールの形を決めたい場合。 |
| [`/arena`](./skills/arena/SKILL.md) | 同じことについてN個の並列の試みを行い、そのあと各試みの良い部分を取り出したい場合。 |
| [`/swarm`](./skills/swarm/SKILL.md) | 異なるスライスやレースをN人の並列ワーカーに分担させ、最後に1つの集約レポートを得たい場合。 |
| [`/interrogate`](./skills/interrogate/SKILL.md) | diffがあり、複数のモデルにそれを壊させたい場合。実行で証明された指摘だけを残す。 |
| [`/automate-me`](./skills/automate-me/SKILL.md) | 実際の作業の仕方から起草された、自分専用の`-mode`スキルがほしい場合。 |
| [`/make-bot-ui`](./skills/make-bot-ui/SKILL.md) | ボタンを押すとWebhook経由でGrok Botを起こすページやダッシュボードがほしい場合。送信者キーの引き渡しとTailscaleを含む。 |
| [`/setup-pstack`](./skills/setup-pstack/SKILL.md) | pstackがロールごとにどのモデルを使うかを選びたい場合。使えるモデルを検出し、設定ルールを書き出す。 |
| [`/reflect`](./skills/reflect/SKILL.md) | 長いタスクが終わり、その手順をスキルの編集として残したい場合。 |
| [`/correct`](./skills/correct/SKILL.md) | 同じ間違いを何度もエージェントに指摘している場合。履歴から間違いの種類を掘り起こし、機能する最も上位の層で各間違いを直す(アーキテクチャ、次に型、lint、CI、次にテスト、ドキュメントは最後)。そして、各ルールと、それを強制する仕組みを対応させた表を保つ。 |
| [`/teach`](./skills/teach/SKILL.md) | 変更やサブシステムを、要約ではなく本当に理解したい場合。howとwhyを実行し、図を1枚ずつ積み上げながら、平易な1つの説明にまとめる。 |
| [`/tdd`](./skills/tdd/SKILL.md) | バグを直していて、安価なローカルのテスト経路がある場合。まず失敗するテストを書き、そのあと修正する。 |
| [`/benchmark-checklist`](./skills/benchmark-checklist/SKILL.md) | ベンチマークを実行した、または速度向上や退行を計測した場合。報告したり、それに基づいて行動したりする前に、数値を検証する(律速要因、チューニング、エラー、反復実行、エンドツーエンドでの関連性)。 |
| [`/no-comments`](./skills/no-comments/SKILL.md) | レビュー前にコメントを取り除く。Comment Sickoを起動し、受け入れた指摘を直し、主張された制約をコード化する方法を提示する。 |
| [`/typescript-best-practices`](./skills/typescript-best-practices/SKILL.md) | TypeScriptを読んだり編集したりしている場合。type-system-discipline原則を構文に結びつける。 |
| [`/figure-it-out`](./skills/figure-it-out/SKILL.md) | 同梱のプレイブックのどれも合わない場合。そのタスクのために、厳密で監査可能なプレイブックを設計する。 |
| [`/show-me-your-work`](./skills/show-me-your-work/SKILL.md) | レビュー可能な判断の記録がほしい場合。判断をコミットできるTSVに記録する。 |
| [`/create-verification-skill`](./skills/create-verification-skill/SKILL.md) | プロジェクトにアプリの振る舞いを証明する手順が、スクリプトとして存在しない場合。機能マップ付きの、プロジェクトローカルな検証スキルを、どの言語やプラットフォームでも生成する。 |
| [`/maintain-verification-skill`](./skills/maintain-verification-skill/SKILL.md) | 検証スキルの機能マップが、アプリからずれてしまった場合。ソースの一巡と実稼働での1回の確認を行い、証明された修正だけを最大1つのPRにまとめる。 |
| [`/create-formal-verification-skill`](./skills/create-formal-verification-skill/SKILL.md) | 競合、リトライ、ステートマシン、パーサー、安全でないコードを壊すケースに、テストが届かない場合。1つの性質を適したツールで形式検証し、変更のたびに再確認するプロジェクトローカルのスキルを生成する。 |
| [`/maintain-formal-verification-skill`](./skills/maintain-formal-verification-skill/SKILL.md) | 形式検証の対象になっているコードが、前回の確認以降に変わった場合。モデル、ハーネス、性質をコードに合わせて更新し、再実行する。そして、各失敗が検証側のずれか、コードのバグかを示す。 |
| [`/statechart`](./skills/statechart/SKILL.md) | 振る舞いの責任者が、仕様書を読むのではなく、その振る舞いを見る必要がある場合。TLA+モデルを検査し、利用者に見えるものをMermaidのstatechartとして描き、ルールを破る各状態に印を付け、それぞれへの最短経路を示す。 |
| [`/unslop`](./skills/unslop/SKILL.md) | 文章を整えている場合。AI特有の癖を取り除く。 |
| [`/bro`](./skills/bro/SKILL.md) | 直前のメッセージを、専門用語を使わず平易な言葉で言い直してほしい場合。 |
| [`/technical-writing`](./skills/technical-writing/SKILL.md) | ドキュメント、RFC、README、PRの説明、コミットメッセージのための、層状のドキュメント標準(Diátaxis + Google developer style + STE + Global English)。 |

</details>



### 例

ほとんどの場合、私はタスクの最初に[`/poteto-mode`](./skills/poteto-mode/SKILL.md)と入力し、プレイブックへの振り分けを任せる。ほかのスキルは、ステップが必要とするときに発動する。いくつかは直接使う。


<details>
<summary>すべての例</summary>

```
bug fix:           /poteto-mode this pr has a subtle bug where the scroll drifts every 750ms even
                   when idle. repro first, then fix and verify.
perf:              /poteto-mode a big list takes a second or two to load even though we virtualize.
                   run a cpu trace and tell me why.
feature:           /poteto-mode build a small feature behind a feature flag. verify it really works.
prototype:         /poteto-mode build two prototypes of the markdown renderer so we can compare.
                   spawn an agent for each.
multi-phase:       /poteto-mode open source these skills as a plugin. nothing internal leaks, work
                   in a temp dir, show me the dependency graph first.
overnight run:     /poteto-mode i'm going to bed. land the stack even if ci flakes. i want
                   everything merged by morning.
babysit:           /poteto-mode check on pr 123. anything outstanding?
visual parity:     /poteto-mode the row spacing is too tall when this flag is on. the second image
                   is correct. repro and fix until it matches.
figure it out:     /poteto-mode i'm stepping away. migrate every caller from the synchronous store
                   to the new async one, keeping behavior identical. i want to trust it was done
                   right when i'm back.
how:               /how do we cancel runs? do we have an n+1 when we look up every run to cancel?
why:               /why is this feature flag not on yet?
architect:         design this instrumentation to be high signal with no false positives. /architect
                   this first.
arena:             /arena take my prompt to the arena verbatim. i want to compare their proposals
                   with yours.
swarm:             /swarm check every package under packages/ against its check.sh. one worker per
                   package. one report.
interrogate:       /interrogate review this pr.
tdd:               /tdd implement
unslop:            can we unslop and tighten the new changes?
reflect:           /reflect that took too long. capture what we learned so the next run doesn't
                   repeat it.
correct:           /correct
show-me-your-work: /show-me-your-work keep a decision trail i can review when i'm back.
automate-me:       /automate-me
help:              /poteto-help which skill should i use to review this branch?
```

</details>

## `poteto-agent`とComment Sickoのサブエージェント

[`/poteto-mode`](./skills/poteto-mode/SKILL.md)は、受け取ったチャットの中で動く。そのチャットが、プレイブック、TODOリスト、すべてのサブエージェントの起動を管理する。

pstackは、実行中に起動される委任先のラッパーとして、[`subagent_type: "poteto-agent"`](./agents/poteto-agent.md)も同梱している。作業を始める前に、インラインの原則索引を含め、`poteto-mode`を全文読む。`generalPurpose`で代用すると、その読み込みを飛ばして逸れる。`poteto-agent`をプレイブックそのものを実行するために起動してはならない。

[`/poteto-mode`](./skills/poteto-mode/SKILL.md)と[`subagent_type: "poteto-agent"`](./agents/poteto-agent.md)は、同じラッパーを経由する。

pstackは、読み取り専用のコメントレビュアーである[Comment Sicko](./agents/comment-sicko.md)も同梱しており、`subagent_type: "comment-sicko"`として使える。通常は直接ではなく、[`/no-comments`](./skills/no-comments/SKILL.md)を通して呼び出す。

## 原則

24個の短いスキルで、それぞれが1つの原則を持つ。`poteto-mode`はそれらをインラインで索引化し、タスクの開始時にその索引を読む。独立したファイルがあるのは、ほかのスキルが原則を名前で参照できるようにするためであり、また索引が各原則の完全なルールを指せるようにするためでもある。

<details>
<summary>24個の原則すべて</summary>

| 原則 | グループ | ルール |
|---|---|---|
| [laziness-protocol](./skills/principle-laziness-protocol/SKILL.md) | core | 削除と、問題を解決する最小の変更を優先する。 |
| [foundational-thinking](./skills/principle-foundational-thinking/SKILL.md) | core | ロジックを書く前に適用する。中核となる型とデータ構造を選ぶ、足場作りと機能開発の順序を決める、並行して動く主体が何を共有しているかを問う。データ構造を正しく作れば、後続のコードが自明になる。 |
| [redesign-from-first-principles](./skills/principle-redesign-from-first-principles/SKILL.md) | core | 要件を後付けするのではなく、最初から基礎的な前提であったかのように設計し直す。 |
| [attack-the-premise](./skills/principle-attack-the-premise/SKILL.md) | core | 1つの前提を共有する2つ以上の修正が、同じゲートで失敗したときに適用する。その前提を書き出し、それを仮定する別の修正を書く前に、直接検証する。 |
| [subtract-before-you-add](./skills/principle-subtract-before-you-add/SKILL.md) | core | 先に、不要な部分、重複したバリデーター、スタブへの参照を取り除き、そのうえでより単純な基盤の上に作る。 |
| [minimize-reader-load](./skills/principle-minimize-reader-load/SKILL.md) | core | 質問と答えの間の層、読み手の頭の中にある隠れた状態を数える。呼び出し元が1つしかないラッパーを畳み、可変なスコープを縮める。 |
| [outcome-oriented-execution](./skills/principle-outcome-oriented-execution/SKILL.md) | core | 明示的なフェーズの境界を持つ計画的な書き換えや移行の最中に適用する。目標のアーキテクチャに収束させ、使い捨ての互換コードで滑らかな中間状態を保たない。 |
| [experience-first](./skills/principle-experience-first/SKILL.md) | core | 実装の都合より利用者の喜びを選ぶ。粗い機能を多く出すより、磨かれた機能を少なく出荷する。 |
| [exhaust-the-design-space](./skills/principle-exhaust-the-design-space/SKILL.md) | core | コミットする前に、競合する2、3個のプロトタイプを作り、並べて比較する。 |
| [build-the-lever](./skills/principle-build-the-lever/SKILL.md) | core | 大量の作業だけでなく、自明でない作業すべてに適用する。編集、移行、分析、検査を対象とする。手作業ではなく、それを行うか証明するツール(codemod、スクリプト、ジェネレーター、またはサブエージェントが従うスキル)を作る。そのツールは、レビュー担当者が再実行できる成果物になる。 |
| [model-the-domain](./skills/principle-model-the-domain/SKILL.md) | architecture | 散らばった条件分岐ではなく、構造でドメインを表現する。 |
| [boundary-discipline](./skills/principle-boundary-discipline/SKILL.md) | architecture | ガードはシステムの境界(CLI、設定、ネットワーク、外部API)に集中させる。内部の型は信頼し、ビジネスロジックは純粋関数に保つ。 |
| [type-system-discipline](./skills/principle-type-system-discipline/SKILL.md) | architecture | 不正な状態を表現できないようにし、意味を持つプリミティブに刻印を付け、外部データは境界でパースし、バリアントを網羅し、信頼できるスキーマから導出する。 |
| [make-operations-idempotent](./skills/principle-make-operations-idempotent/SKILL.md) | architecture | 過去の部分的な実行に関係なく、同じ最終状態に収束させる。 |
| [migrate-callers-then-delete-legacy-apis](./skills/principle-migrate-callers-then-delete-legacy-apis/SKILL.md) | architecture | 互換レイヤーを残すのではなく、呼び出し元を移行し、古いAPIを同じ一巡で削除する。 |
| [separate-before-serializing-shared-state](./skills/principle-separate-before-serializing-shared-state/SKILL.md) | architecture | まず共有をなくす。共有の書き込み主体が1つであることが本当に不変条件である場合にだけ、構造的に直列化する。 |
| [prove-it-works](./skills/principle-prove-it-works/SKILL.md) | verification | タスクを完了した後、完了を宣言する前に適用する。代理や自己申告、「コンパイルが通った」ではなく、実物の成果物で検証する(機能を実行する、実際の値を読む、diffを調べる)。 |
| [fix-root-causes](./skills/principle-fix-root-causes/SKILL.md) | verification | 各症状を、システムが最初に誤った箇所までたどり、そこで直す。ガードが修正になるのは、それが扱う状態が正当な場合だけである。 |
| [sequence-verifiable-units](./skills/principle-sequence-verifiable-units/SKILL.md) | verification | 複数ステップの作業(一括処理、移行、似た編集の繰り返し)と、コミットやPRをどうスタックするかに適用する。作業を、それぞれ検証可能な状態で終わる小さな単位に分け、次に進む前に各単位を確認する。そして、その順序自体がレビュー担当者に対して証明になるように配送を並べる。 |
| [test-behavior-not-implementation](./skills/principle-test-behavior-not-implementation/SKILL.md) | verification | テストを書く、変更する、残すときに適用する。コードの利用者が観察できることを検証する。そうすれば、その振る舞いが壊れたときにテストは失敗し、内部だけが変わったときには成功し続ける。 |
| [explain-the-number](./skills/principle-explain-the-number/SKILL.md) | verification | 計測した数値(速度向上、退行、スループット、レイテンシ、評価結果)を信頼する、報告する、それに基づいて行動する前に適用する。何がその数値を制限しているかを見つけ、それが自分の想定した作業以外を計測していないことを否定する。 |
| [guard-the-context-window](./skills/principle-guard-the-context-window/SKILL.md) | delegation | 大量の作業はサブエージェントに振り分ける。要約はメインのスレッドに残し、生のペイロードは残さない。 |
| [never-block-on-the-human](./skills/principle-never-block-on-the-human/SKILL.md) | delegation | 進め、結果を提示し、人が後から軌道修正できるようにする。確認は取り消せない行動のためにだけ取っておく。 |
| [encode-lessons-in-structure](./skills/principle-encode-lessons-in-structure/SKILL.md) | meta | ルールを、文章を増やすのではなく、lint、メタデータフラグ、実行時チェック、スクリプトとして符号化する。 |

</details>

## ここには同梱していないもの

`poteto-mode`が参照しているが、同梱していないものがいくつかある。

- `/deslop`と`deslop`スキルは、`cursor-team-kit`プラグインに含まれる
- `control-cli`(CLIとTUI向け)と`control-ui`(ブラウザ、Electron、Web向け)も、`cursor-team-kit`に含まれる
- `/create-skill`はCursorの組み込みである。Cursorには、PRを監視する組み込みの`/autopilot`もある。`poteto-mode`の中では、PRの状態に関する依頼は代わりに[babysitプレイブック](./skills/poteto-mode/playbooks/babysit.md)に回される。

すべてをそろえたい場合は、pstackと一緒に`cursor-team-kit`をインストールする。

## なぜ計画用のスキルがないのか？

Cursorには、pstackとよく合う優れたプランモードがすでにある。ただ私個人は、計画を立てることを信じていない。最良の仕様はコードだ。それでも計画を立てたいなら、[`/poteto-mode`](./skills/poteto-mode/SKILL.md)がそれを扱うが、既定ではない。

## 自分のものにする

`poteto-mode`は私のスタイルだ。そのままでは合わないかもしれない。

[`/automate-me`](./skills/automate-me/SKILL.md)と入力する。最近のトランスクリプトを掘り起こし、実際の作業の仕方から`<your-name>-mode`スキルを起草する。その下では、pstackを経由して振り分けを行う。pstackを基盤のまま残し、`poteto-mode`と並んで、自分専用の振り分けスキルを持つことになる。

モデルも設定できる。[`/setup-pstack`](./skills/setup-pstack/SKILL.md)と入力する。利用できるモデルを検出し、各ロール(コード、判断、レビューパネル)をモデルに対応づける、常に適用される小さなルールを書き出す。すべてのスキルはそれを読み、ルールがなければ妥当な既定値に戻る。そのため、欲しいものだけを上書きすればよい。

既定値が変わったとき、変更前に書かれたルールは、`/setup-pstack`を再度実行するまで古い既定値を固定したままになる。その実行は、認識できる古い既定値を置き換え、既定値と異なるモデルを持つほかのロールはそのまま残す。認識できない固定を外すには、先にそのロールの行またはファイルを削除する。

## automations

pstackは、休眠状態の[bennyオートメーションパック](./automations/benny/)も同梱している。bennyはSlackの問題報告を振り分け、確認されたバグを、実際のUIの証拠とともに再現して修正する。そのファイルはスラッシュスキルとして登録されていない。

セットアップするには、Cursorに[`FOR_AGENTS.md`](./automations/benny/FOR_AGENTS.md)を指示する。セットアップでは、パックを対象のリポジトリの`.cursor/automations/benny/`にコピーし、共有スキルのためにそこでpstackを有効にし、利用者の設定はコピーされたパックの外に残す。bennyはCursorのautomationsの上で動くため、Cursor専用である。

## ライセンス

MIT
