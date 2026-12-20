---
name: interrogate
description: "「問い詰めて」「敵対的なレビュー」「複数のモデルでのレビュー」「これに反論して」「このコードをストレステストして」「死角を見つけて」「これを徹底的に叩いて」で使う。敵役が変更や設計を壊そうとし、実行で証明した発見だけが残る。"
disable-model-invocation: true
---

# Interrogate

敵役が、変更や設計を壊そうとする。発見は、実行で証明できたときだけ残る。発見を報告する。修正は適用しない。

## 枠組みを決める

範囲は、ユーザーが挙げたものである。挙げていなければ、baseブランチとのマージベースから作業ツリーまでの、ブランチのdiffである。ユーザーのメッセージ、コミット、PRの説明をもとに、`in-your-own-words`スキルで意図を述べる。意図がはっきりしなければ、ユーザーに聞く。

## ファンアウトする

`arena`スキルのPhase Aの手順3と4、そしてPhase Bを、4つの変更を加えて実行する。`arena runners`の代わりに`interrogate reviewers`の行を読む。範囲のコミットしていない変更を、各worktreeに写す。各敵役を`generalPurpose`として起動する。arenaのタスクと根拠の代わりに、各敵役に範囲、意図、次の指示書を渡す。

> Break this change. Prove each finding with a run against the real code, such as a failing test, a repro script, or command output that shows the wrong behavior. For a design or plan, run a prototype or probe the current tree. Keep repros in your own worktree. Report each finding with a title, the exact command, the output it printed, and the output the intent requires. Leave out anything you did not run. That covers style, naming, structure, and risks that need a future change to matter. No findings is a valid result.

## 検証する

arenaのPhase Fに従って、各発見のコマンドを再実行して検証する。出力が失敗を示し、その失敗が意図を壊すなら、その発見を残す。残りは捨てる。根本原因が同じ発見はまとめる。

arenaのPhase C、D、Eは省く。敵役はそれぞれ違う失敗を見つけるので、結論には、1人の敵役の一覧ではなく、検証したすべての発見を残す。

## 出力

- `Intent`: 言い直した意図
- `Findings`: 検証した発見ごとに、コマンド、その出力、意図をどう壊すか、見つけた敵役を書く。残った発見がなければ`no verified findings`と書く。
- `Dropped`: 敵役ごとに、捨てた発見の数とその理由
