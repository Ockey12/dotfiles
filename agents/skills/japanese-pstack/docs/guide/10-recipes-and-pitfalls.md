# レシピと落とし穴

コピーして使えるプロンプトと、誰もが一度は犯す間違い。パスと完了条件は、自分のものに置き換えてほしい。レシピはあえて砕けた書き方にしている。実際に打たれるのはそういう書き方であり、スキルは意図をよく読み取るからである。

![彼女が完成した料理を味見するあいだ、ロボットがレシピの箱を見ながら調理している。調理台の上には、/how、/tdd、/loopと書かれたカードが留めてある](./images/recipes.jpg)

## 不慣れなサブシステムを理解する

```text
use /how first to understand how this initialization works. then use /why to figure out why it broke recently.
```

まず仕組みを知り、次に歴史を知る。各スキルの報告には、何を検索したかが書かれている。そのため、答えが何に基づくものかが分かる。

## コードに触る前にノイズの多い報告を言い直させる

```text
/poteto-mode read this thread. restate the underlying issue in your own words, in plain english. don't change any code yet.
```

誤読は言い直しの中に現れるので、そこで1メッセージの訂正で済む。エージェントが自分の言葉で述べるまで、自分の理論は胸にしまっておく。`/in-your-own-words`は、プレイブックを使わずに、言い直しだけを求める。

## 送る前にプロンプトを研ぎ澄ます

```text
/sharpen write the onboarding doc for the new billing service.
```

エージェントは、専門家ならあなたが頼まなかったのに行うことを挙げる。また、専門家が出発点にする素材、その方法とツール、結果が正しいかどうかを外から確かめる手段も名指す。そして、それを求めるようにあなたのプロンプトを書き直して返す。タスク自体は行わない。書き直しが妥当に読めたら、それを送る。

## 選ぶ前にプロトタイプを作る

```text
/poteto-mode prototype a few options for the settings layout. put them behind a switcher and send me screenshots of each.
```

説明ではなく、動くものの中から選ぶ。エージェントは、途中のレイアウトやタイミングの質問を、自分で答えていく。

## 固まった設計を計画にする

```text
/poteto-mode turn this design into a plan. small verifiable PRs, each with its own proof.
```

設計が固まってから頼む。計画が成果物であり、それを実行するプレイブックの名前も計画に書かれる。

## 設計にセカンドオピニオンをもらう

```text
ask /arena for a second opinion on this thread and our approach
```

今の設計は、候補の1つになる。統合の結果から、パネルが何か良いものを見つけたか、あなたの案を裏づけたかが分かる。元に戻すのが高くつく設計に比べれば、コストは小さい。

## 独立したスライスを並列にチェックする

```text
/swarm check every package under packages/ against its check.sh. one worker per package. one report.
```

各ワーカーは1つのパッケージを担当する。親はすべてのスライスを待ち、生のワーカーの出力を返す代わりに、`PASS`、`ISSUES`、`BLOCKED`のいずれかを含む1つの報告を返す。

## ブランチを懐疑的にレビューする

```text
/interrogate the whole branch, but skeptically. don't change anything yet. no nitpicks unless it's an actual bug or regression in behavior.
```

修飾語が実際に効いている。「don't change anything yet」は読み取り専用を保つ。「no nitpicks」の規則は、ノイズを事前に取り除く。そのため、検証された指摘だけがあなたの時間を使う価値を持つ。

## 失敗するテストでバグを直す

```text
/poteto-mode repro the duplicate write first. if there's a cheap test path, /tdd it. then fix and rerun.
```

「if there's a cheap test path」が重要である。脆いモックを通してテストを強制すると、実際のコマンドを実行するより証明できることが少ない。プレイブックはそれを明言してよいことになっている。

## 報告を証拠付きで再現して直す

```text
/poteto-mode repro this with /verify-<app>. if it repros on main, fix it and show me a video as proof.
```

「if it repros on main」によって、バグがすでに消えていれば、実行を早く止められる。動画があれば、差分を読む前に修正を確かめられる。

## テストでは届きにくい性質を証明する

```text
/create-formal-verification-skill the retry queue. a message must never be delivered twice.
```

決められた範囲内で、すべてのケースについて1つの性質が検査される。コードがすでにその性質を破っていれば、コードの言葉で書かれた反例が得られる。さらに、次のエージェントが、そのコードへの変更のたびに実行するプロジェクトのスキルも得られる。

## 数値を投稿する前に検証する

```text
/benchmark-checklist vet this 40% speedup before it goes in the pr description
```

速くなった、遅くなった、差はない、判定保留のいずれかが、実行回数、範囲、数値を制限しているものとともに返る。

## 同じ間違いを何度も直すのをやめる

```text
/correct agents keep adding new config flags without registering them in the schema
```

修正は、アーキテクチャ、型、lint、テストとしてリポジトリに入る。そのため、次のエージェントは同じ間違いを犯せない。

## 作業を始めずにやり方を尋ねる

```text
/poteto-help how do i get poteto-mode to stay on every turn?
```

答え、送るべきプロンプト、ソースへのリンクが得られる。そのプロンプトを送るまで、何も実行されない。

## 離れている間も実行の正直さを保つ

```text
im going to bed, keep going autonomously until every fixture passes. do not stop. keep a decision log i can audit in the morning.
```

完全な取り決めは、[夜間の実行のページ](./07-overnight.md)にある。短い形は、タスクと完了条件がすでに会話にあれば機能する。

## 逸れた実行を軌道修正する

軌道修正のプロンプトは1行で足りる。

```text
i said the goal is to repro. i did not ask for a fix yet.
```

```text
apply prove it works. show me the real output, not the build log.
```

```text
/unslop that, no emdashes
```

言葉をたくさん足す必要はほとんどない。必要なのは正しい名前である。[原則のページ](./08-principles.md)が語彙になる。

## 返答を平易な言葉で受け取る

```text
/bro
```

これだけでプロンプトになる。[`/bro`](../../skills/bro/SKILL.md)は、最後のメッセージを、人同士が話すように、専門用語を使わず、より短く言い直す。返答が技術的に十分でも、何を言っているのか分からないときに使う。

## 放置したチャットに追いつく

```text
/ketchup
```

[`/ketchup`](../../skills/ketchup/SKILL.md)は、前回のメッセージ以降に何が変わったかを平易な言葉で伝える。その後、あなたの判断を待つ各呼び出しを、その選択、証拠、リスクとともに挙げる。報告している間は、何も変更しない。

代わりに追いつく様子を見たいなら、[`/ketchup-video`](../../skills/ketchup-video/SKILL.md)を実行する。これは、何が起きたかを、字幕付きのスライドの短い動画で見せる。その下に、あなたの判断を待つ呼び出しをテキストで並べる。

## 落とし穴

- プロンプトでスキルを列挙すること。「use /architect then /arena then /interrogate」は、プレイブックがすでに順序付けている手順を並べ替えてしまう。目標と制約を述べる。スキルの名前は、既定の動作を上書きするときだけ挙げる。
- 曖昧な完了条件。「make it better」では、`/loop`が確認できるものがない。合否を判定できるコマンドや成果物を示す。
- 原因の自分の仮説から始めること。エージェントは、あなたが指した場所を探す。まず問題を言い直させてから、あなたの予感を伝える。
- 最初の設計をそのまま採ること。1回の試行が、モデルが最初に思いついた形に固定されてしまう。プロトタイプか`/architect`を求め、証拠から選ぶ。
- 抽象的な計画を磨き続けること。コードの裏づけがない計画を敵対的にレビューすると、決して起きないリスクを作り出してしまう。未解決の質問はプロトタイプで決着させ、そのうえで作られたものをレビューする。
- 1つのworktreeで並列にエージェントを動かすこと。互いに上書きし合い、どのエージェントが何を変えたのか誰にも分からなくなる。クラウドのエージェントとして動かすか、「own worktree per attempt」と伝える。
- ループを信頼する前に回すこと。自分の作業を検証できないループは、未確認の作業を速くするだけである。先に検証スキルを動くようにする。
- 検証していない数値を信じること。温まったキャッシュや飛ばされたコードパスは、速度向上を偽装しうる。数値をどこかに出す前に、`/benchmark-checklist`を実行する。
- 同じ間違いを手作業で直し続けること。チャットでの修正は1回の実行しか助けない。`/correct`は、後の実行が繰り返さないようにリポジトリを直す。
- 網羅のために`/arena`を使うこと。`/arena`は1つの設計やコードの指示書を繰り返し、基準を選んで最もよい部分を接ぎ木する。`/swarm`は、スライスや宣言された競争用の分岐を分割し、1つの報告に集約する。
- レビューコメントをすべて受け入れること。ボットも人間も、本物の指摘とノイズを同じ一覧に入れる。`/interrogate`は、再実行で証明された指摘だけを残し、落とした内容とその理由を一覧にする。どちらの向きにも上書きできる。
- `auto`をモードのslugとして扱うこと。`auto`と`inherit-parent`は、「モデルのフィールドを省略して、サブエージェントに親チャットのモデルを継承させる」という意味である。役割については[セットアップ](./01-setup.md)で扱っている。
- 緑のビルドを根拠に成功を報告すること。ビルドが証明するのは、コンパイルできたことだけである。実際のコマンド、フロー、保存された値、またはプロファイルを求め、返答に証拠が含まれることを期待する。
- `SKILL.md`を自由に書くこと。検証とレビューが行われるように、[Authoring or modifying a skill playbook](../../skills/poteto-mode/playbooks/authoring-a-skill.md)を経由させる。

ここまでが、ガイドのすべてである。飛ばしてきた場合は、[セットアップ](./01-setup.md)に戻り、実際のタスクを1つ実行する。習慣は、読むことからではなく、使うことから身につく。

[ガイドの索引](./README.md)に戻る。
