# 原則の名前で作業を導く

pstackには24の原則が、それぞれ個別のスキルとして入っている。`/poteto-mode`は、複数ステップのタスクを始めるたびに原則の索引を読み、そのタスクがトリガーする原則を適用する。そして返答の中で、適用した原則の名前と、それによって変えた判断を示す。

原則を自分で呼び出すことはない。原則の名前を使って導く。各名前は、エージェントがすでに読んでいる完全な規則を指している。そのため、1つの言葉で、長い指示文よりも正確に作業の方向を変えられる。

## 実際の導き方

エージェントが、既存の3つのアダプターに新しいアダプターを付け足そうとしているとする。

```text
use subtract before you add. delete the obsolete adapters first, then design what's left.
```

ビルドが通ったという理由で、成功を主張しているとする。

```text
apply prove it works. run the real import flow and show me the written records.
```

並列の2つの試行が、同じブランチに書き込もうとしているとする。

```text
separate before serializing shared state. give each attempt its own worktree, no locks.
```

それぞれの言葉が効くのは、その背後にある規則が具体的だからである。エージェントは、返答の中で、どの判断をその規則が変えたかを、なお述べなければならない。判断の裏づけがない原則の引用は、エージェントがその規則に名前を付けただけで、適用していないことを意味する。

## 24の原則の概要

中核の原則は、どこまで作るか、いつ設計を見直すかを決める。

- [Laziness Protocol](../../skills/principle-laziness-protocol/SKILL.md)は、削除と、問題を解決する最小の変更を優先する
- [Foundational Thinking](../../skills/principle-foundational-thinking/SKILL.md)は、ロジックを書く前に、中核となるデータ構造を選ぶ
- [Redesign from First Principles](../../skills/principle-redesign-from-first-principles/SKILL.md)は、新しい要件を、初日から存在していたかのように組み込む
- [Attack the Premise](../../skills/principle-attack-the-premise/SKILL.md)は、2つ以上の失敗した修正が共有していた前提を書き出し、次の修正の前に、それを直接テストする
- [Subtract Before You Add](../../skills/principle-subtract-before-you-add/SKILL.md)は、その上に積み上げる前に、役に立たない重みを取り除く
- [Minimize Reader Load](../../skills/principle-minimize-reader-load/SKILL.md)は、読み手が頭の中で保持しなければならない層や隠れた状態を減らす
- [Outcome-Oriented Execution](../../skills/principle-outcome-oriented-execution/SKILL.md)は、書き換えを目標の設計へ収束させ、使い捨ての互換性の状態を残さない
- [Experience First](../../skills/principle-experience-first/SKILL.md)は、実装の都合よりも利用者の結果を選ぶ
- [Exhaust the Design Space](../../skills/principle-exhaust-the-design-space/SKILL.md)は、前例がないときに、競合する2つか3つのプロトタイプを作る
- [Build the Lever](../../skills/principle-build-the-lever/SKILL.md)は、作業を実行する、または証明するスクリプトを作り、レビュアーが再実行できるようにする。エージェントが同じことを手作業で繰り返すときは、そうしたいと思っていたツールやスキルを書かせる。スクリプトが毎回同じ方法でできる手順は、スクリプトに任せ、エージェントは判断が必要な場面のために残しておく。

アーキテクチャの原則は、状態、検証、互換性をどこに置くかを決める。

- [Model the Domain](../../skills/principle-model-the-domain/SKILL.md)は、繰り返される規則を、散らばった条件分岐ではなく1つの構造にまとめる
- [Boundary Discipline](../../skills/principle-boundary-discipline/SKILL.md)は、境界で検証し、内部の型は信頼する
- [Type System Discipline](../../skills/principle-type-system-discipline/SKILL.md)は、不正な状態を表現できないようにする
- [Make Operations Idempotent](../../skills/principle-make-operations-idempotent/SKILL.md)は、再試行を同じ最終状態へ収束させる
- [Migrate Callers Then Delete Legacy APIs](../../skills/principle-migrate-callers-then-delete-legacy-apis/SKILL.md)は、移行と削除を1つの波で行う
- [Separate Before Serializing Shared State](../../skills/principle-separate-before-serializing-shared-state/SKILL.md)は、調整を加える前に、共有そのものを取り除く

検証の原則は、何を証明とみなすかを定める。

- [Prove It Works](../../skills/principle-prove-it-works/SKILL.md)は、代理ではなく、実際の成果物を検証する
- [Fix Root Causes](../../skills/principle-fix-root-causes/SKILL.md)は、コードを変える前に、再現し、原因までたどる
- [Sequence Work into Verifiable Units](../../skills/principle-sequence-verifiable-units/SKILL.md)は、次の単位を始める前に、各小さな単位を確認で終わらせる
- [Test Behavior, Not Implementation](../../skills/principle-test-behavior-not-implementation/SKILL.md)は、コードの利用者が観察できることを検証する。そのため、振る舞いが壊れたときにテストは失敗し、内部の変更には影響されない。
- [Explain the Number](../../skills/principle-explain-the-number/SKILL.md)は、測定値を信頼したり報告したりする前に、何がその数値を制限しているか、そして別のものを測っていたのではないことを明らかにする。[`/benchmark-checklist`](../../skills/benchmark-checklist/SKILL.md)は、これを、実行結果から答える7つの質問にする。

並列作業を健全に保つのが、委任の原則である。

- [Guard the Context Window](../../skills/principle-guard-the-context-window/SKILL.md)は、大量の読み込みをサブエージェントに回し、発見事項をメインのチャットに残す
- [Never Block on the Human](../../skills/principle-never-block-on-the-human/SKILL.md)は、可逆な作業を進め、その結果を提示する

そして、1つのメタの原則がある。

- [Encode Lessons in Structure](../../skills/principle-encode-lessons-in-structure/SKILL.md)は、2回繰り返した助言を、lint、チェック、スクリプトに変える。[`/correct`](../../skills/correct/SKILL.md)は、それをリポジトリ全体に適用する。[自分好みにする](./09-make-it-yours.md#correctで環境を直す)で示すとおりである。

一覧を暗記する必要はない。今はざっと眺めて、名前があれば防げたはずのことをエージェントがしているのに気づいたら、戻ってくればよい。そうすると、語彙が身につく。

次: [自分好みにする](./09-make-it-yours.md)。
