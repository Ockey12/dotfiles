# 自分好みにする

poteto-modeは、ある1人のスタイルである。その下にあるプレイブック、ルーティング、モデルの役割は、あなたのスタイルでも同じように機能する。このページでは、個人用のモードを生成すること、セッションから教訓を取り込むこと、エージェントが同じ間違いを繰り返さないようにリポジトリを直すこと、目的を絞ったスキルを書くこと、スキルの変更を信頼する前にテストすることを扱う。

最初は小さく始めればよい。初日から多くのスキルは要らないし、このプラグイン全体も要らない。普通に指示を出し、エージェントがどこで失敗するかを見て、同じ失敗が2回出たときにスキルやチェックを1つ足す。

## /automate-meで自分用のモードを生成する

最初に次を実行する。

```text
/automate-me
```

スタイルを説明する必要はない。[`/automate-me`](../../skills/automate-me/SKILL.md)が、履歴からそれを読み取るからである。作業中のワークスペースにある最近のトランスクリプトから、繰り返し現れる好みを掘り起こす。返信の好み、委任、検証、コード、文章、プロセスに関するものである。そのうえで、どのパターンが本当にあなたのものかを尋ねる。Cursorの組み込みの`create-skill`フローを通じて`.cursor/skills/<your-name>-mode/SKILL.md`の草案を作り、その草案を[`/unslop`](../../skills/unslop/SKILL.md)に通す。そしてworktreeからPRを開くので、ほかの変更と同じようにレビューできる。

習慣が変わったら、そのたびに再実行する。

```text
/automate-me update my mode skill with everything since its last edit
```

モードの更新では、スキルが最後に変わって以降の履歴だけを掘る。まだ矛盾していない規則は残し、新しい証拠がある規則は改訂し、新しいパターンのためだけに節を足す。

## /reflectでセッションの教訓を記録する

教訓が得られたタスクの直後に、次を実行する。

```text
/reflect that took way too long. capture what we learned so the next run doesn't repeat it.
```

[`/reflect`](../../skills/reflect/SKILL.md)は、トランスクリプトを読み、将来のエージェントの作業を変える教訓だけを残す。そして提案を`Accepted`、`Rejected`、`Backlog`に分類する。スキルを変更する前に、承認を待つ。将来の判断を変える提案だけを承認する。1回の変わったセッションは逸話であって、規則ではない。

## /correctで環境を直す

同じ間違いを何度もエージェントに直すなら、その修正は次のプロンプトではなく、リポジトリに入れるべきものである。修正方法は、定着する強さで順位を付ける。

1. アーキテクチャやより良いデータ構造で、その間違いを不可能にする
2. 型で防ぐか、エラーが修正方法を名指すlintやCIチェックで防ぐ
3. テストで捕まえる
4. ドキュメントやエージェントのルールとして書き残す。エージェントがルールを飛ばしても何も失敗しないので、これは最後に置く。

人によるレビューは、この一覧には入らない。すべてのPRで同じ間違いを捕まえなければならないレビュアーこそ、この修正が解決する問題である。[`/correct`](../../skills/correct/SKILL.md)が作業を行う。

```text
/correct agents keep calling the database client directly instead of going through the repository layer
```

`/correct`は、最近のコミット、リバート、レビューのコメント、回避策を説明するコメントを読み、間違いを種類ごとにまとめる。種類は、同じものが2回起きた時点で1つと数える。最も頻度の高い種類から、それぞれ1コミットずつ、機能する最も高い段階で直す。新しいチェックが過去の実際の間違いで失敗することを、それぞれ証明する。また、エージェントへの指示ファイルに、各ルールとそれを強制する仕組みを対にした表も保つ。そのため、何も強制していないルールは、繰り返しとして現れる。返答には、種類ごとの証拠、選んだ段階、より高い段階が機能しなかった理由が並ぶ。

引数なしで実行すると、履歴から種類を自分で見つける。`/reflect`と`/correct`は仕事を分担する。`/reflect`は、1つのセッションからスキルを改善する。`/correct`は、ある間違いの種類が二度と戻らないように、リポジトリを変える。新しい境界を作る修正なら、`/architect`と組み合わせる。[複数のプロジェクトを並列に動かす](./07-overnight.md#複数のプロジェクトを並列に動かす)には、リポジトリ全体でその両方を行うプロンプトがある。

## 目的を絞ったスキルを書く

取り込みたいワークフローが決まっているなら、次を実行する。

```text
/poteto-mode write a skill for verifying database migrations in this repo
```

スキルを書く作業は、[Authoring or modifying a skill playbook](../../skills/poteto-mode/playbooks/authoring-a-skill.md)に沿って進む。このプレイブックは、Cursorの組み込みの`create-skill`を経由し、フロントマターとリンクを検証し、結果をOpening a PR playbookを通じて出荷する。エージェント向けの文章は、人間向けの文章より高い基準が必要である。役に立たない文は、将来のエージェントが従う指示になってしまうからである。`SKILL.md`を自由に書くのではなく、その基準はプレイブックに守らせる。

生成の専用手段がある場合が2つある。アプリを操作して振る舞いを証明するスキルは検証スキルなので、[`/create-verification-skill`](../../skills/create-verification-skill/SKILL.md)と[`/maintain-verification-skill`](../../skills/maintain-verification-skill/SKILL.md)を使う。モデル検査器、証明、またはそのほかの検証器でコードの性質を確かめるスキルは形式検証スキルなので、[`/create-formal-verification-skill`](../../skills/create-formal-verification-skill/SKILL.md)と[`/maintain-formal-verification-skill`](../../skills/maintain-formal-verification-skill/SKILL.md)を使う。[検証と出荷](./06-verify-and-ship.md#形式検証スキルで性質を証明する)の節で、両方を扱っている。

## /technical-writingで文書を基準に沿って書く

出荷する文章はスキルだけではない。ドキュメント、RFC、readme、PRの説明、コミットメッセージのような文章も対象である。

```text
/technical-writing review the readme changes
```

[`/technical-writing`](../../skills/technical-writing/SKILL.md)は、階層化された基準を適用する。目的は、疲れたエンジニアが一度読んで理解できる文章である。まず文書のモード(チュートリアル、ハウツー、リファレンス、解説のどれか)を選ぶ。そのうえで1文ずつ、誰が何をするか、1文に1つの考えか、2通りに読めるものはないか、を確かめる。自分たちやエージェントが書いたばかりの文章をレビューするときに使う。または、文書を頼むときに、最初に名前を挙げる。

## スキルの変更を盲目的にテストする

スキルの編集は、今後のすべてのセッションに影響する。だから、それが実験であるかのようにテストする。他人のスキルを取り入れる場合も同じである。手元の作業で、エージェントがそのスキルによって改善されることを確かめてから、残す。

```text
/poteto-mode run the eval playbook on this skill change. same task for both variants, candidates stay blind.
```

スキルがうまく動かず、何をすべきか分かっているときは、変更とテストを1つのタスクで行う。

```text
/poteto-mode update the review skill so it flags missing migrations, and eval the change.
```

評価を最初から頼むと、編集が正直になる。1回の悪いセッションから作った修正は、そのセッションに過剰適合しがちである。何度も編集するうちに、スキルは逸れていく。評価は、出荷前にそのずれを捕まえる。

[Eval playbook](../../skills/poteto-mode/playbooks/eval.md)は、1つの失敗モード、つまり観測者効果を中心に作られている。評価されていると知っているエージェントは、振る舞いが変わる。そのため、候補のエージェントには、整理されたディレクトリで、自然に見える作業を与える。「eval」や「candidate」という言葉や、互いの存在は決して見せない。1人の審判がすべての出力に中立的なラベルを付けて採点する。連鎖をたどったかどうかは、各候補が実際に読んだファイルから採点する。候補が主張することからは採点しない。

判定を受け入れる前に、すべての出力を自分で読む。審判に同意できない場合は、自分の判断を疑う前に、採点基準を疑う。

## /make-bot-uiでボットのUIを作る

状況に応じて使うスキルの1つは、Grok Botの利用者向けである。[`/make-bot-ui`](../../skills/make-bot-ui/SKILL.md)は、ボタンを押すと、webhookのルーティンを通じてボットを起こす小さなページを作る。たとえば、レビューのキューをスワイプし、スワイプのたびに、その項目について動くようボットに頼むことができる。自分のマシン上のサーバーがwebhookの送信者キーを保持するので、キーがブラウザやチャットに届くことはない。このスキルは、そのページをTailscaleで公開する方法も扱う。

落とし穴: スキルが誤動作しているからといって、タスクの途中でそのスキルを編集してはならない。修正は、それ専用のPRで行い、タスクは進め続ける。スキルの編集が機能の作業と絡まって出荷されると、レビューで見えなくなり、評価もできなくなる。

次: [レシピと落とし穴](./10-recipes-and-pitfalls.md)。
