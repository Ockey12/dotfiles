---
name: unslop
description: どんな文章からも、AIらしい癖を取り除く。
disable-model-invocation: true
---

# Unslop(スロップを取り除く)

文章を編集して、AIらしいパターンを取り除く。以下のパターンを探してから書き直す。意味を保ち、意図した文体に合わせる。

規則の番号は、ほかのスキルが引用する安定したIDである。削除した規則は欠番として残す。

3. 事実を加えない末尾の"-ing"句を使わない("highlighting..."、"ensuring..."など)
5. 曖昧な出典("experts believe"など)を使わない。出典を明記するか、削除する。
7. AIらしい語彙を使わない: additionally、crucial、delve、enhance、foster、landscape、pivotal、showcase、testament、underscore、vibrant
8. "serves as"、"stands as"、"boasts"、"features"ではなく、"is"または"has"と書く
9. "not just X, but Y"を使わない。要点を述べる。
10. 考えを無理に3つにまとめない
11. 1つのものには1つの名前を付ける。その名前を繰り返す。
12. X、Yが実際の尺度上にない限り、"from X to Y"を使わない
13. エムダッシュ、エンダッシュ、ダッシュとして使うハイフンを使わない。それらの代わりに丸括弧も使わない。ピリオドかカンマを使う。
14. コロンは、リストまたは例の前に置く。文の途中で接続詞として使わない。
15. 固有名詞や頭字語をすべて太字にしない
16. 行の内容を繰り返す太字のラベルとコロンを使わない(`**Performance:** Performance improved...`のような形)。ピリオドで終わり、新しい詳細を加える太字の導入文は問題ない。
17. 見出しは文のケース(sentence case)にする
18. 装飾のための絵文字を使わない
19. まっすぐな引用符を使う
20. チャットボットらしい定型句を使わない(`I hope this helps!`、`Let me know if...`など)
22. 称賛や同意で書き出さない。直接答える。
23. 埋め草を削る。"In order to"は"to"にする。"it is important to note that"は削除する。
24. 留保は多くても1つまでにし、"may"を使う
25. 一般的な結論を書かない。具体的な計画または事実を述べる。
26. 抽象的な比喩名詞を使わない: substrate、wedge、vector、nexus、primitive、harness、surface、scaffolding、paradigm、ratchet、north star、flywheel。具体的な語を使う。
27. 感じ方ではなく、何をするかを書く。仕組みまたは数値を挙げる。ほかのプロジェクトのドキュメントにそのまま載せられる文は削る。
28. 1文に1つの考えを書く。読み手が読み直す必要がある文は分ける。
29. 能動態を使う。行為者が不明または重要でない場合を除き、行為者を明示する。
30. 副詞を削るか、より強い動詞を使う。数値を示す。
31. 平易な語を使う: "utilize"や"leverage"ではなく"use"
32. 文字どおりの言い方がある場合は、比喩、格言、擬人化されたコード、比喩的な動詞を使わない
33. 冠詞と動詞を含む完全な文で書く。矢印と略語は、綴りを省かずに書く。
