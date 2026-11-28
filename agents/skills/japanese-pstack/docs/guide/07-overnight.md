# 寝ている間に作業を走らせる

これは、これまでのすべての積み重ねの見返りである。自分で作業を検証できるエージェントであれば、難しい作業を任せて離れてもよい。それを安全にするのは、願いではない。確認できる完了条件、隔離されたworktreeまたはクラウドのエージェント、朝に監査する判断ログである。

![彼女がドアから手を振っておやすみを言うあいだ、ロボットたちが工場を動かし続けている。1体が、BUILD LOOP ACTIVEの看板の下にあるDECISION LOGの壁掲示板を更新している](./images/overnight.jpg)

## ループの前に信頼を得る

信頼していないループは、未確認の作業を速く生み出すだけである。しかも、その混乱は反復のたびに積み重なる。ループを走らせたままにする前に、そのループが信頼に値するかを確かめる。

- 一度は手作業で、あるいはエージェントが行うのを見て、よい結果が何かを知っている
- エージェントは、自分が使うのと同じ道具と信号を持っている。たとえば、検証スキル、プロファイラー、ログなどである。
- 各段階は作業を証明し、作業が基準に届かないときは、その段階で止められる
- 何度かトランスクリプトを読み、繰り返し起きた失敗をツール、スキル、チェックに変えている

4つすべてが成り立ってから、自律的なループにする。それまでは、見ながら走らせる。

## 夜間の取り決め

よい引き継ぎには、目的、完了条件、権限、そして逃げ道がある。長い必要はない。

```text
/poteto-mode im going to bed. migrate every caller to the new parser in a fresh worktree off <base>.
done means zero old callers, all parser fixtures pass, old api deleted.
keep a decision log. don't ask me before committing.
/loop until done. if you're truly stuck after a few hours, stop and write up why.
```

各行が何を与えるかを見る。

- 「im going to bed」は、セッションの上書きである。エージェントは質問をやめ、作業を続ける。
- 「done means...」は、目的を、すべての反復で確認できるチェックに変える
- 「fresh worktree off `<base>`」は、ほかに開いているものとの衝突を避ける
- 「don't ask me before committing」は、そうでなければエージェントが止まってしまう許可を、先に与えておく
- `/loop`はpstackのスキルではなく、Cursorの組み込みの再開の仕組みである。[Autonomous run playbook](../../skills/poteto-mode/playbooks/autonomous-run.md)は、イベントやハートビートで完了条件を再確認するために、これを使う。
- 逃げ道により、本当の行き止まりでは止まって理由をまとめられる。8時間にわたって目標を創造的に解釈し直すより、そのほうがよい。

夜通しの作業を見直すことになるので、`/poteto-mode`はそれを[`/figure-it-out`](../../skills/figure-it-out/SKILL.md)に回す。`/figure-it-out`は、コードを書く前に実行のフェーズを設計し、判断ログを組み込む。

実行を意図的に止めるには、エージェントに一時停止するよう伝えるか、オフラインになる、またはCursorを再起動すると伝える。[Pause safely playbook](../../skills/poteto-mode/playbooks/pause-safely.md)は、現在のステップを完了するか退避させ、作業途中のチェックポイントをWIPとしてコミットし、再開メモを書く。新しいチャットは、Session pickup playbookを通じてそのメモから作業を再開する。「keep going」と言っても、一時停止が起きることはない。

## ループが一晩中やること

```mermaid
flowchart TD
    A[Check the finish condition] --> B[Make the smallest justified change]
    B --> C[Verify against the real artifact]
    C --> D{Progress?}
    D -->|Yes| E[Commit]
    D -->|No| F[Discard]
    E --> G[Log one decision row]
    F --> G
    G --> A
```

1回の反復ごとに、変更は1つ、チェックは1つ、ログの行は1つである。効果がなかった変更は、残さず破棄する。停滞したら止めるのではなく、方向を変える。完了条件を、勝利を宣言するためにこっそり緩めることは決してしない。

## 朝の監査

[`/show-me-your-work`](../../skills/show-me-your-work/SKILL.md)が、実行を見直せる状態にする。各行には、時刻、フェーズ、判断、理由、証拠へのポインタ、結果が記録される。それは`decisions.tsv`というTSVに書かれる。複数の実行が同じディレクトリを共有する場合は、`.audit/<task-slug>.tsv`に書かれる。既定ではローカルにとどまる。作業が十分に野心的で、レビュアーがその結果を信頼するには経緯が必要な場合は、コミットする。

戻ってきたら、実行を見直し形式で求める。

```text
/show-me-your-work catch me up on what you did last night
```

スキルが要約を返す前に、別のモデル系統のレビュアーを立て、経緯とトランスクリプトを読ませる。返答は、あなたが注意すべき点を挙げたAttentionの節で終わる。まずその節を読み、そこが指す判断ログの行を読む。夜の全体を読み直すのではなく、判断を監査するのである。

作業の状況を素早く見るなら、作業を実行したチャットで[`/ketchup`](../../skills/ketchup/SKILL.md)を実行する。これは読み取りだけを行い、前回のメッセージ以降に何が変わったかを平易な言葉で伝える。作業が生成したスクリーンショットや小さな図も付ける。次に、あなたの判断を待っている各呼び出し(マージ、承認、オプションの選択など)を、そのエージェントの選択、証拠、リスクとともに一覧にする。そのため、返答だけで判断できる。

## 夜に来るのがタスクではなくキューのとき

上の取り決めは、1つのタスクを1つの完了条件まで進める。夜によっては、独立した変更のキューや、プログラム全体が来ることもある。2つのプレイブックと1つのスキルが、同じ信頼をより大きな規模に広げる。

[Autopilot-full](../../skills/poteto-mode/playbooks/autopilot-full.md)は、独立したPRのキューを、マージ済みになるまで実行する。PRごとに1人のオーナーエージェントが、ビルドからマージまでを担当する。どのオーナーも、自分の判定だけでマージすることはない。新しい検証者の群れが、オーナーのコードの準備ができたheadを検証する。後のリベースや軽微な修正には、新しい検証者を1人付ける。新しい振る舞いや大きな新しい差分のときだけ、再び群れを呼ぶ。マージされるパッチに対する明確な判定だけが、マージを許可する。

```text
/poteto-mode full autopilot on this queue. each item is independent. i want them merged by morning.
```

[Autopilot-stack](../../skills/poteto-mode/playbooks/autopilot-stack.md)は、マージをしないAutopilot-fullである。朝には、判定付きの検証済みPRが届く。あなたがそれを確認して、自分で取り込む。PRは、それが土台にしているPRの上にだけ積み重なる。マージの前に自分の目で作業を確かめたいときは、Autopilot-fullではなくAutopilot-stackを選ぶ。

```text
/poteto-mode autopilot these five changes, but don't merge. i'll land them in the morning.
```

マイグレーションのように多くのパッケージにまたがるプログラム全体には、専用のプレイブックがない。大きい、または横断的な作業は、`/poteto-mode`が[`/figure-it-out`](../../skills/figure-it-out/SKILL.md)に回し、1つの厳密な実行を設計させる。

```text
/poteto-mode migrate every package to the new store. own it until each one is converted and merged. i'll check in twice a day.
```

## 複数のプロジェクトを並列に動かす

[Cursor Project](https://cursor.com/blog/projects)は、1人の調整エージェントに永続的なスレッドを与える。調整役はコードを書かず、サブエージェントに指示を出す。サブエージェントは既定でクラウドで動くので、ノートPCを閉じていても作業は続く。調整役へのプロンプトは`/poteto-mode`で始める。すると、調整役が起動するサブエージェントはプレイブックに従う。起動された各エージェントは、まず[`worker.md`](../../skills/poteto-mode/worker.md)を読む。そのためワーカーは、開始指示の基準を守り、可逆な判断はあなたに聞かずに行い、レビューの準備ができた状態でPRを開く。

いくつかの習慣が役に立つ。

- 作業のまとまりごとに、機能、マイグレーション、パフォーマンス改善、技術的負債の整理などの独自のProjectを作る。複数を並べて動かせる。
- 関連するチャットをProjectにドラッグする。完了したものも含める。それらは、そのProjectのすべてのエージェントの文脈になる。
- マージの前に、各PRに検証の群れを付け、キューはAutopilot-stackかAutopilot-fullに運ばせる
- データに基づく計画を調整役に求め、あなたに聞く前に、未解決の質問をプロトタイプで答えさせる

1つのプロンプトで、調査から実行まで、Project全体を運ぶこともできる。

```text
/poteto-mode refactor this repo so its architecture is more agent friendly. use /correct and /architect on past commits and review comments to find the mistakes agents make most here. use /recall for context from past chats. answer open questions with prototypes instead of asking me. come back with a plan backed by real data. once i approve it, run it with autopilot-stack or autopilot-full, and ask me which.
```

## ループを自分で起動させる

上のループはすべて、開始するためにあなたを待つ。スケジュールされた、またはイベント駆動の自動化があれば、その手順は不要になる。ソフトウェアの保守は、この方式に向いた段階に分けられる。報告のトリアージ、再現、修正、修正の検証である。そうした流れを信頼できるものにするため、次の2つの規則を守る。

- すべての段階は、流れを止められる。トリアージは、その報告が想定どおりの動作だと判断できる。再現は、バグを再現できないことがある。修正担当は、変更が危険すぎると判断できる。これらの結果はどれも役に立つ。悪い作業が次の段階に届くのを防ぐからである。次の段階では、取り消しのコストがさらに大きくなる。
- すべての段階は、証拠を引き渡す。再現は、壊れた状態のスクリーンショットと動画を添付する。修正は、修正の前後の証明を添付する。そうすれば、人間はコードを1行も読む前に、エージェントが正しいものを直したかを確認できる。

pstackは、Slackの不具合報告向けの休眠状態の[automation pack](../../automations/benny/README.md)として、これを提供している。1つの自動化は、各報告をトリアージする。もう1つは、確定したバグを再現し、小さな修正案を用意することがある。セットアップするには、[`FOR_AGENTS.md`](../../automations/benny/FOR_AGENTS.md)をエージェントに指し示し、対象のリポジトリを名指しする。

落とし穴: 所要時間は完了条件ではない。「この作業を4時間続けて」では、エージェントは確認できるものを何も得られない。その結果、4時間分の動きだけが残り、結果は残らない。`/loop`には、合格か不合格かを判定できる述語を与える。

次: [原則の名前で作業を導く](./08-principles.md)。
