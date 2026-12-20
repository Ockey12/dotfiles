### Opening a PR

ほかのすべてのプレイブックの最後に呼び出す。

trunkから作ったgitのworktreeで作業し、関係のない作業を入れない。マージできる小さなコミットにリベースする。コミットの前に、`cursor-team-kit`の`/deslop`をdiffに対して実行する。

題: `type(scope): subject`の形にし、変更の中心になる実在のシンボルがあれば、その名前を入れる。本文: 1分で読める40行未満の説明にし、次の`##`の見出しをこの順に使い、中身のない見出しは省く: `## Why`、`## What changed`、`## Scope`、`## Tradeoffs`(採らなかった選択肢のうち、書かなければレビュアーが聞いてくるものだけ)、`## Blast Radius`、`## Verification`。

追加の作業は、baseのブランチで積み重ねる。PRは、この実行で使えるPRツールで`draft: false`を指定し、レビューできる状態で開く。そのツールがなければ、`--draft`を付けずに`gh pr create`を使うか、OriginのCLIがリポジトリを解決できる場合は`origin pr create --status open`を使う。PRを開いても、見守りは始めない。
