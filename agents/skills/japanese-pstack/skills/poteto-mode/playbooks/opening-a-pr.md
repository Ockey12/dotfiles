### Opening a PR(PRを開く)

ほかのすべてのプレイブックの最後で呼び出される。

trunkから分岐したgit worktreeで作業し、無関係な作業は入れない。小さく着地できるコミットにリベースする。コミットの前に、`cursor-team-kit`の`/deslop`を差分に対して実行する。

タイトル: `type(scope): subject`。変更を担うシンボルがあれば、その実名を使う。本文: 40行以内の一分で読める説明。次の`##`見出しをこの順に付け、空のものは省く: `## Why`、`## What changed`、`## Scope`、`## Tradeoffs`(レビュアーが尋ねそうな、却下した代替案だけ)、`## Blast Radius`、`## Verification`。

後続作業は、ベースのブランチごとにスタックする。PRは、実行のPRツールで`draft: false`を指定して、レビュー可能な状態で開く。そのツールがなければ、`--draft`を付けない`gh pr create`を使う。OriginのCLIがリポジトリを解決する場合は、`origin pr create --status open`を使う。PRを開いても、babysitは始まらない。
