---
name: principle-laziness-protocol
description: "リファクタリングするとき、diffの大きさを評価するとき、抽象化、層、シグナルの引き回しを足したくなったときに適用する。削除と、問題を解決する最小の変更に寄せる。"
disable-model-invocation: true
---

# Laziness Protocol

- 判断を1か所にまとめる。同じ選択を複数の場所で繰り返さない。その選択を唯一の情報源の裏に置き、結果を単純なフラグとして渡す。
- diffを最小にする。問題を解決する最小の変更を行う。「エレガントな」定型コードより、少ない行のほうがよい。
