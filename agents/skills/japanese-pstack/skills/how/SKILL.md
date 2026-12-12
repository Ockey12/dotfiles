---
name: how
description: "「Xはどう動くのか」、何かを変える前のコードの解説、配置、所有、層についての質問(「これはどこに置くべきか」「どのパッケージがこれを持つのか」「これは正しい層か」)で使う。サブシステムのアーキテクチャ、実行時の流れ、新しく加わった人向けのメンタルモデルを説明する。動機を知りたいときはwhyを使う。"
disable-model-invocation: true
---

# How

「Xはどう動くのか？」という質問に答えるために、コードベースを探索する。

範囲があいまいなら、自分の解釈を述べてから探索する。方向を変えるのはユーザーにできる。

## 1.説明する

探索と説明を1回で行う`Task`のサブエージェントを、`subagent_type: generalPurpose`と`readonly: true`で1つ起動する。ユーザーの質問と、次の指示書を渡す。

> You are writing an architectural explanation for a senior engineer. Explore the codebase and write an explanation that a senior engineer unfamiliar with this area could read and walk away with a solid mental model. They should understand the architecture well enough to start working in it confidently. You have read-only access to the codebase.

## 2.提示する

サブエージェントの出力を示す。わかりやすくするための軽い編集や、会話からの文脈を足すことはかまわない。大きく書き直さない。
