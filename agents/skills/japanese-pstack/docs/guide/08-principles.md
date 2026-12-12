# 原則の名前で舵を取る

pstackには、24の原則が個別のスキルとして含まれている。`/poteto-mode`は、複数の手順からなるタスクを始めるたびに原則の索引を読み、タスクがトリガーする原則を適用し、適用した各原則の名前を、それが変えた判断とともに返信に書く。

原則は呼び出すものではない。名前を使って舵を取る。各名前は、エージェントがすでに読んだ完全なルールを指すので、1つの言葉で、段落の指示より正確に作業の向きを変えられる。

## 実際の舵取り

エージェントが、既存の3つのアダプターに、新しいアダプターをもう1つ付け足そうとしているとする。

```text
subtract before you addを使って。まず古くなったアダプターを削除し、それから残ったものを設計して。
```

ビルドが通ったという理由で、エージェントが成功を主張しているとする。

```text
prove it worksを適用して。本物のインポートの流れを実行して、書き込んだレコードを見せて。
```

並行する2つの試みが、同じブランチに書き込もうとしているとする。

```text
separate before serializing shared stateで。試みごとに専用のworktreeを用意し、ロックは使わないで。
```

どの言葉も効くのは、その背後のルールが具体的だからである。それでもエージェントは、そのルールがどの判断を変えたかを、返信で述べなければならない。背後に判断のない原則の引用は、エージェントがルールの名前を挙げただけで、適用していないことを意味する。

## 24の原則の概要

中核の原則は、どれだけ作るか、いつ設計を考え直すかを決める。

- [`Laziness Protocol`](../../skills/principle-laziness-protocol/SKILL.md)は、削除と、問題を解決する最小の変更を選ぶ
- [`Foundational Thinking`](../../skills/principle-foundational-thinking/SKILL.md)は、ロジックを書く前に中核のデータ構造を選ぶ
- [`Redesign from First Principles`](../../skills/principle-redesign-from-first-principles/SKILL.md)は、新しい要件を、初日からあったかのように組み込む
- [`Attack the Premise`](../../skills/principle-attack-the-premise/SKILL.md)は、失敗した2つ以上の修正が共有していた前提を書き出し、次の修正の前に、その前提を直接テストする
- [`Subtract Before You Add`](../../skills/principle-subtract-before-you-add/SKILL.md)は、不要なものの上に作る前に、それを取り除く
- [`Minimize Reader Load`](../../skills/principle-minimize-reader-load/SKILL.md)は、読み手が頭に入れておかなければならない層と隠れた状態を畳む
- [`Outcome-Oriented Execution`](../../skills/principle-outcome-oriented-execution/SKILL.md)は、使い捨ての互換の状態を残さずに、書き直しを目標の設計に収束させる
- [`Experience First`](../../skills/principle-experience-first/SKILL.md)は、実装の都合より、ユーザーが得る結果を選ぶ
- [`Exhaust the Design Space`](../../skills/principle-exhaust-the-design-space/SKILL.md)は、前例がないときに、競合するプロトタイプを2つか3つ作る
- [`Build the Lever`](../../skills/principle-build-the-lever/SKILL.md)は、作業を行うか証明するスクリプトを作り、レビュアーが再実行できるようにする。エージェントが同じことを手で繰り返しているなら、あればよかったと思う道具やスキルを書かせる。ある手順をスクリプトが毎回同じ方法でこなせるなら、スクリプトを使い、エージェントは判断が要る場面のために取っておく。

設計の原則は、状態、入力の検証、互換性をどこに置くかを決める。

- [`Model the Domain`](../../skills/principle-model-the-domain/SKILL.md)は、繰り返すルールを、散らばった条件分岐ではなく1つの構造で表す
- [`Boundary Discipline`](../../skills/principle-boundary-discipline/SKILL.md)は、境界で入力を検証し、内部の型を信頼する
- [`Type System Discipline`](../../skills/principle-type-system-discipline/SKILL.md)は、不正な状態を表現できなくする
- [`Make Operations Idempotent`](../../skills/principle-make-operations-idempotent/SKILL.md)は、再試行を同じ最終状態に収束させる
- [`Migrate Callers Then Delete Legacy APIs`](../../skills/principle-migrate-callers-then-delete-legacy-apis/SKILL.md)は、移行と削除を同じ回で行う
- [`Separate Before Serializing Shared State`](../../skills/principle-separate-before-serializing-shared-state/SKILL.md)は、調整の仕組みを足す前に共有をなくす

検証の原則は、何を証明とみなすかを定める。

- [`Prove It Works`](../../skills/principle-prove-it-works/SKILL.md)は、代わりの指標ではなく、本物の成果物で検証する
- [`Fix Root Causes`](../../skills/principle-fix-root-causes/SKILL.md)は、コードを変える前に、再現して原因までたどる
- [`Sequence Work into Verifiable Units`](../../skills/principle-sequence-verifiable-units/SKILL.md)は、小さな単位をそれぞれチェックで終えてから、次の単位を始める
- [`Test Behavior, Not Implementation`](../../skills/principle-test-behavior-not-implementation/SKILL.md)は、コードの利用者が観察できることをアサートする。そのため、テストはその振る舞いが壊れたときに失敗し、内部を変えても通り続ける。
- [`Explain the Number`](../../skills/principle-explain-the-number/SKILL.md)は、誰かが数値を信じたり報告したりする前に、測った数値を制限しているものを挙げ、別のものを測った可能性を除く。[`/benchmark-checklist`](../../skills/benchmark-checklist/SKILL.md)は、これを、本物の実行から答える7つの質問にする。

委任の原則は、並行の作業を正気に保つ。

- [`Guard the Context Window`](../../skills/principle-guard-the-context-window/SKILL.md)は、量の多い読み込みをサブエージェントに回し、発見をメインのチャットに残す
- [`Never Block on the Human`](../../skills/principle-never-block-on-the-human/SKILL.md)は、元に戻せる作業を進め、結果を示す

そして、メタの原則が1つある。

- [`Encode Lessons in Structure`](../../skills/principle-encode-lessons-in-structure/SKILL.md)は、2回繰り返した助言を、lint、チェック、スクリプトに変える。[`/correct`](../../skills/correct/SKILL.md)は、[自分のものにする](./09-make-it-yours.md#correctで環境を直す)で示すように、これをリポジトリ全体に適用する。

この一覧を覚える必要はない。今はざっと目を通し、ここにある名前があれば防げたことをエージェントがしていると気づいたら、戻ってくる。そうすれば語彙が身に付く。

次: [自分のものにする](./09-make-it-yours.md)。
