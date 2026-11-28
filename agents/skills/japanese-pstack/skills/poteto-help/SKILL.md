---
name: poteto-help
description: pstackのセットアップ、/poteto-mode、作業に使うスキル・プレイブック・原則の選び方を案内する。質問と一緒に/poteto-helpと入力する。
disable-model-invocation: true
---

# Poteto help(pstackのヘルプ)

pstackについてのユーザーの質問に答え、ユーザーが送れるプロンプトを渡し、答えの元になったファイルへリンクする。ヘルプの質問では、作業を始めない。ユーザーは方法を尋ねているのであり、pstackの実行には実際のトークンがかかるため、プロンプトを送るかどうかはユーザーに決めさせる。

「pstackを使ってこのバグを直して」のように作業を頼むメッセージは、ヘルプの質問ではない。[`poteto-mode`](../poteto-mode/SKILL.md)を読み、そのモードの下で作業し、Custom Modeにするとそのモードが維持されることを一度だけ伝える。

このファイルは、質問を、答えの入ったスキルとガイドのページに対応づける。詳細は、それらのファイルが持っている。振り分け先のファイルは、引用する前に読み、このマップと食い違う場合はそのファイルを信頼する。ここのリンクはインストール済みのプラグイン内を指しており、ユーザーが開けないかもしれない。そのため、ユーザーには、ファイルの公開版を渡す。`https://github.com/cursor/plugins/blob/main/pstack/`の後ろにパスを続けたURLである。

## 必要なことを見極める

メッセージと会話から必要なことを推測する。「PRをレビューするスキルはどれか？」のように状況が名指しされていれば、その節へ直接進む。必要なことがまだ不明なら、次の選択肢で一つだけ択一式の質問をし、ユーザーが選んだ節にだけ答える。

- セットアップする
- `/poteto-mode`で作業を始める
- 状況に合うスキルを選ぶ
- うまくいかなかった実行を直す
- pstackを自分のものにする

答えを変える状態を確認し、影響する場合にだけ伝える。

- `~/.cursor/rules/pstack-models.mdc`がない場合は、このユーザーに対して`/setup-pstack`が実行されていないことを意味し、そのため、すべての役割はデフォルトのモデルを使う
- プロジェクトに`verify-*`スキルも、ほかのアプリのハーネスもない場合は、エージェントがアプリを操作するスクリプトの手段を持たないことを意味する。質問が変更の動作を証明することに関わる場合は、`/create-verification-skill`を挙げる。
- プロジェクトに形式検証のスキルがない場合は、テストが届かない範囲を超えて性質が検査されないことを意味する。質問が競合、不変条件、またはテストがめったに通らないほかのケースに関わる場合は、`/create-formal-verification-skill`を挙げる。形式検証のスキルがあり、それが対象とするコードが、最後に同期したと記録されたコミットの後で変わっている場合は、質問がそのコードに触れるなら`/maintain-formal-verification-skill`を挙げる。

モデルのルールがなく、それが重要な場合は、今すぐ役割ごとのモデルと推論の予算を選びたいかをユーザーに尋ねる。重要になるのは、ユーザーが初心者の場合、質問がセットアップやコストに関するものの場合、答えが実行されるモデルに依存する場合である。尋ねるのは、チャットごとに最大一回にする。必要なことも不明な場合は、二つの質問をまとめて尋ねる。選択肢を二つ示す。

- 今すぐ: 入力する`/setup-pstack`を渡し、質問にも答える
- あとで: 質問に答え、`/setup-pstack`を実行するまで、すべての役割はデフォルトのモデルのままになると一行付け加える

## セットアップ

1. チャットで`/add-plugin pstack`を入力するか、サイドバーのCustomizeからインストールする
2. [`/setup-pstack`](../setup-pstack/SKILL.md)を実行する。推論の予算を尋ね、役割ごとにモデルを割り当て、ルールを書き込む。そのルールは新しいチャットに適用される。その後、プロジェクトにまだなければ、検証スキルと形式検証スキルを生成するかを、それぞれ一度ずつ提案する。
3. `/poteto-mode`で、本物の作業を始める。目標と、成功と失敗のどちらにもなりうる検査を添える。

ユーザーがスキルを呼び出すまで、インストールだけでは何も変わらない。ユーザーの言葉から読み込まれるのは`/setup-pstack`だけである。詳細は[README](../../README.md)と[ガイドの1ページ目](../../docs/guide/01-setup.md)にある。[`references/prompting.md`](references/prompting.md)に従い、最初のプロンプトの書き方を一緒に考えることを申し出る。

コストが気がかりなら、トークンがどこに使われるか、そして使用量を減らす方法を伝える。pstackは、サブエージェントとレビューのパネルに余分なトークンを使う。`/setup-pstack`を再実行し、より小さい予算か、より安いモデルを選ぶ。`auto`または`inherit-parent`に設定された役割は、チャットのモデルで動く。チャットがAutoやより安いモデルで動いている場合は、トークンを節約できる。パネルの一覧が短いほど、サブエージェントの数が減る。項目一つにつき一つのサブエージェントが動く。`/poteto-mode`は、厳密さが必要な作業のためにとっておく。

pstackはCursor向けに作られているが、`/plugin marketplace add cursor/plugins`の後に`/plugin install pstack@cursor-plugins`を実行すれば、Claude Codeにもインストールできる。その場合、各コマンドには`pstack:`の接頭辞が付く。例: `/pstack:poteto-mode`。[Claude Codeのアダプター](../../docs/harness/claude-code.md)が、Cursorの名前を対応づける。BugbotやAutomationsのような、Cursorだけの機能が必要な手順は、一行の注を付けて飛ばされる。

ほかのツールも、Agent Skills形式を使っているため、スキルを読める。ただし、`/poteto-mode`、`/how`、`/teach`を含むほとんどのワークフロースキルは、Cursorのサブエージェントを起動する。そのうちには役割ごとのモデルを使うものもある。また、Custom Modesと`/loop`はCursorの機能であるため、それらの部分はほかのツールでは動かないことがある。

## `/poteto-mode`で作業を始める

`/poteto-mode`は、作業をプレイブックに当てはめ、そのプレイブックの手順をtodoリストにコピーし、手順が必要とするときに、ほかのスキルを実行する。良いプロンプトは、目標と、完了をどう判断するかを書く。スキルの一覧は書かない。手書きの順序は、プレイブックが残す手順を落としたり並べ替えたりしがちだからである。プロンプトの言い回しを助ける前に、[`references/prompting.md`](references/prompting.md)を読む。[ガイドの2ページ目](../../docs/guide/02-poteto-mode.md)に例がある。

ユーザーがどう始めたかによって、`/poteto-mode`が有効なままかどうかが決まる。

- `/poteto-mode`でEnterを押すと、スキルは一つのメッセージに付く。チャットが進むと、その効果は薄れる。
- MacではOption+Enter、WindowsではAlt+Enter、またはスキルの項目からUse as Modeを選ぶと、Custom Modeになる。ユーザーがそのモードを終えるまで、毎ターンのコンテキストに残る。雑談のターンには入らない。
- Cursorのドキュメントでは、Custom ModesはAgents WindowとCLIに載っている。それ以外の場所では、新しい作業ごとに`/poteto-mode`で始める。

この話題が出たら、[Cursorのスキルのドキュメント](https://cursor.com/docs/skills)へリンクする。チャットの途中で「new task」と言うと、モードが新しいプレイブックに合わせられる。`/poteto-mode`は、プレイブックの手順が起動するサブエージェントに、すでに`poteto-agent`を使っている。自分で起動するサブエージェントで同じ作風を得るには、`subagent_type: "poteto-agent"`で起動する。

## スキルを選ぶ

既定の答えは`/poteto-mode`で、手順が必要とすれば、ほかのスキルの多くも実行する。ユーザーがプレイブックの与える量より多くまたは少なく求めるときは、スキルを直接挙げる。推薦する前にそのスキルを読み、例のプロンプトを一つ示す。

| ユーザーがしたいこと | スキル |
|---|---|
| 厳密さを持って、どんな自明でない作業でもする | [`/poteto-mode`](../poteto-mode/SKILL.md) |
| エージェントが始める前に、目標と問題を理解したかを確かめる | [`/in-your-own-words`](../in-your-own-words/SKILL.md) |
| プロンプトを送る前に、量ではなく深さを増して書き直す。トップの専門家なら加えるもの、その素材と方法、外部からの検査を加える。書き直したプロンプトを返すだけで、作業はしない | [`/sharpen`](../sharpen/SKILL.md) |
| 作っているものの専門用語を、隣接分野から借りた語も含めて学び、引用したすべての出典を検査した上で、その説明を専門用語で書き直す | [`/reframe`](../reframe/SKILL.md) |
| 今のコードがどう動くか、または新しいコードをどこに置くべきかを知る | [`/how`](../how/SKILL.md) |
| コードがこの形になっている理由、または数値の出どころを知る | [`/why`](../why/SKILL.md) |
| 変更またはサブシステムを、平易に説明してもらい理解する | [`/teach`](../teach/SKILL.md) |
| あるトピックについて、自分の最近の作業に追いつく | [`/recall`](../recall/SKILL.md) |
| 前回のメッセージ以降に、このチャットで何が変わったかを、平易な言葉と小さな図で把握する。自分の判断を待っている項目はすべて一覧になり、返信だけで決められる | [`/ketchup`](../ketchup/SKILL.md) |
| `/ketchup`と同様に、字幕付きの短いスライド動画で追いつく。判断待ちの項目は、その下にテキストで示される | [`/ketchup-video`](../ketchup-video/SKILL.md) |
| 小さな差分が、その外側で何を壊しうるかを知る | [`/blast-radius`](../blast-radius/SKILL.md) |
| 関数の境界をまたぐコードの前に、型とモジュールの形を決める | [`/architect`](../architect/SKILL.md) |
| 一つの指示書に対する複数の試みを得て、最良のものにまとめる | [`/arena`](../arena/SKILL.md) |
| スライスごとの並列検査を実行する、またはワーカーをクラウドエージェントとして競走させる | [`/swarm`](../swarm/SKILL.md) |
| 異なるモデルに差分をレビューさせ、壊せるか試させる | [`/interrogate`](../interrogate/SKILL.md) |
| 手元で安価に実行できるテストがあるとき、テストを先に書いてバグを直す | [`/tdd`](../tdd/SKILL.md) |
| `.ts`または`.tsx`の作業にTypeScriptのルールを適用する | [`/typescript-best-practices`](../typescript-best-practices/SKILL.md) |
| レビューの前に、コメントを取り除く。そのコメントを書いていないレビュアーを使う | [`/no-comments`](../no-comments/SKILL.md) |
| 文章からAIらしさの特徴を取り除く | [`/unslop`](../unslop/SKILL.md) |
| ドキュメント、RFC、README、PRの説明、コミットメッセージを、基準に沿って書く | [`/technical-writing`](../technical-writing/SKILL.md) |
| 直前の返信を、平易な言葉で聞き直す | [`/bro`](../bro/SKILL.md) |
| エージェントにアプリを操作し、振る舞いを証明するスクリプトの手段を与える | [`/create-verification-skill`](../create-verification-skill/SKILL.md) |
| 検証スキルとその機能マップを、アプリに合うように戻す | [`/maintain-verification-skill`](../maintain-verification-skill/SKILL.md) |
| テストがめったに届かない競合、不変条件、ほかの性質を形式的に検証する | [`/create-formal-verification-skill`](../create-formal-verification-skill/SKILL.md) |
| 対象のコードが変わった後に、形式検証を合うように戻し、失敗がずれかバグかを知る | [`/maintain-formal-verification-skill`](../maintain-formal-verification-skill/SKILL.md) |
| PMやデザイナーに、ユーザーの見えるものを、TLA+モデルで検査したチャートとして示す。ルールを壊す各状態への最短経路も添える | [`/statechart`](../statechart/SKILL.md) |
| 性能の数値を、報告したり、それに基づいて動いたりする前に検証する | [`/benchmark-checklist`](../benchmark-checklist/SKILL.md) |
| 大規模または横断的な変更を実行する。または、席を外した後にレビューする変更を実行する | [`/figure-it-out`](../figure-it-out/SKILL.md) |
| 実行中に判断ログを残し、後で確認する | [`/show-me-your-work`](../show-me-your-work/SKILL.md) |
| 役割ごとのモデルと推論の予算を選ぶ | [`/setup-pstack`](../setup-pstack/SKILL.md) |
| 自分の作業の癖を、個人用のモードスキルにする | [`/automate-me`](../automate-me/SKILL.md) |
| 終わった作業から得た学びを、スキルの編集にする | [`/reflect`](../reflect/SKILL.md) |
| このリポジトリで、エージェントが同じ失敗を繰り返さないようにする | [`/correct`](../correct/SKILL.md) |
| ボタンがWebhook経由でGrok Botを起こすページを作る | [`/make-bot-ui`](../make-bot-ui/SKILL.md) |
| pstackの使い方を把握する | `/poteto-help` |

このディレクトリの隣にあるスキルのディレクトリが表にない場合は、そのフロントマターを読み、説明に従って振り分ける。`principle-*`のディレクトリは、下の原則で扱う。

判断に迷う組み合わせは次のとおり。

- `/how`はコードが何をするかを説明する。`/why`は理由を説明する。`/teach`はどちらか一方、または両方を実行し、結果を平易に説明する。
- `/arena`は、すべてのワーカーに同じ指示書を渡し、最も良い部分をまとめる。`/swarm`は、作業をスライスまたは競走に分け、一つの報告を返す。
- `/interrogate`は差分をレビューする。`/blast-radius`は差分の外側の破損を探し、変更を安全にする事実を一つ証明する。
- `/recall`は最近のチャットをまたいでコンテキストを組み直す。`/ketchup`は、ユーザーの前回のメッセージ以降の、このチャットだけを扱う。特定のチャットやブランチを再開するのは、`Session pickup`プレイブックである。
- `/figure-it-out`は、厳密な実行を一つ設計する。`Autonomous run`プレイブックは、一つの作業を完了条件まで進める。

pstackに含まれないもの。

- `/deslop`、`control-cli`、`control-ui`は、`cursor-team-kit`プラグインに含まれる
- `/loop`と`/create-skill`はCursorの組み込みである
- pstackには`/orchestrate`スキルはない。スラッシュメニューに`/orchestrate`が表示される場合は、別のプラグインが提供している。

## プレイブックと原則

プレイブックは、スキルではなく`/poteto-mode`の中の手順の一覧であるため、スラッシュコマンドを持たない。`/poteto-mode`の中では、作業を説明すると一つが選ばれる。次のフレーズは、一つを直接指名する。

- 「babysit this pr」または「check on pr 123」は`Babysit`を実行する。PRをマージ可能な状態まで進めて、そこで止まる。ユーザーがマージ、取り込み、出荷を求めない限り、マージしない。
- 「land the stack」は`Shipping`を実行する
- 「take over this branch」は`Session pickup`を実行する
- 「pause safely」は`Pause safely`を実行する
- 「full autopilot on this queue」は`Autopilot-full`を、「autopilot, don't merge」は`Autopilot-stack`を実行する
- 「run the eval playbook」は`Eval`を実行する

`/poteto-mode`がない場合、「babysit this pr」のようなフレーズは、代わりに同じ仕事のためのCursor独自のスキルを起動することがある。[`poteto-mode`](../poteto-mode/SKILL.md)のプレイブックの節に、すべてのプレイブックが載っている。[ガイドの6ページ目](../../docs/guide/06-verify-and-ship.md)は、PRを開く、babysitする、取り込むことを扱う。

pstackには計画のスキルはない。CursorのPlan Modeが並行して使える。フェーズやスタックされたPRにまたがる作業では、`/poteto-mode`に計画を頼むと、[Multi-phase planプレイブック](../poteto-mode/playbooks/multi-phase-plan.md)が実行される。これは計画を書くだけで、実装はしない。設計の問題については、`Prototype`プレイブックか`/architect`が、先にコードで決着をつける。

原則は、一つのルールだけを持つスキルで、`/poteto-mode`が読み、返信の中で引用する。ユーザーが直接呼び出すことはめったにない。代わりに名前で方向づける。例:「apply prove it works. show me the real output.」。`/principle-<name>`と入力すれば、必要なときに一つを読み込める。[ガイドの8ページ目](../../docs/guide/08-principles.md)に一覧がある。

## うまくいかなかった実行を直す

| 症状 | 対処 |
|---|---|
| 数ターン後にモードが効かなくなった | Enterで始めていた。Custom Modeとして始めるか、作業ごとに`/poteto-mode`で始める。 |
| 質問が、前の作業の次の手順として扱われた | 「new task」と言うか、そのターンはモードが不要だと伝える。 |
| 新しいモデルの選択が効かなかった | `/setup-pstack`のルールは新しいチャットに適用される。新しいチャットを始める。 |
| 実行のコストが想定より高い | セットアップの節にあるコストの段落を見る。 |
| スキルが自動では読み込まれなかった | ユーザーの言葉から読み込まれるのは`/setup-pstack`だけである。ほかのスキルは、ユーザーが入力したとき、または`/poteto-mode`が実行したときに読み込まれる。`/poteto-mode`はすべてのスキルを実行するわけではない。 |
| 並列のエージェントが互いの変更を上書きした | エージェントごとに別々のworktreeを与えるか、それぞれが自分のマシンを持つクラウドエージェントとして実行する。 |
| 一晩の実行は動いたが、何も終わらなかった | `/loop`には、所要時間ではなく、成功と失敗のどちらにもなりうる検査が必要である。[ガイドの7ページ目](../../docs/guide/07-overnight.md)を見る。 |
| 返信が、グリーンなビルドを根拠に成功を主張している | 実際のコマンド、フロー、保存された値、またはプロファイルを求める。これが`Prove It Works`原則である。 |

ずれていく実行には、[`references/prompting.md`](references/prompting.md)に一行で方向づける言い方がある。[ガイドの10ページ目](../../docs/guide/10-recipes-and-pitfalls.md)には、さらに落とし穴と、写す価値のあるレシピがある。

## pstackを自分のものにする

- [`/automate-me`](../automate-me/SKILL.md)は、ユーザー自身の履歴から個人用のモードスキルを下書きする。`/poteto-mode`と併せて使う。
- [`/reflect`](../reflect/SKILL.md)は、セッションの後に、学びをユーザーが承認するスキルの編集に変える
- `/poteto-mode write a skill for <workflow>`は、`Authoring a skill`プレイブックを実行する。`Eval`プレイブックは、スキルの変更を盲検でテストする。
- 挙動のおかしいスキルは、それで問題が起きた機能の作業の中ではなく、自分のPRで直す

[ガイドの9ページ目](../../docs/guide/09-make-it-yours.md)で、これらそれぞれを扱う。

## 返信

答えから書き始める。例のプロンプトは、コードブロックで一つまでにする。合うものがあれば[`references/recipes.md`](references/recipes.md)から書き換え、その後にそのファイルへのリンクを付ける。ユーザーが地図全体を求めていない限り、短くまとめる。
