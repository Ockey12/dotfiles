### Worktree and simulator cleanup

1. 現状を記録し、監査する。`df -h /`を記録してから、`scripts/worktree-audit.sh [-b <pr-base-ref>] [repo-path]`を実行する(`principle-build-the-lever`)。`-b`がなければ、スクリプトは`MERGED`を`origin/HEAD`と比べて判定するので、PRが別のブランチを対象にしているときは`-b origin/<branch>`を渡す。スクリプトは、パスを手で打たずに`git worktree list`から読む。手で打った`myrepo-worktrees/x`では、`.cursor/worktrees/myrepo/x`にあるworktreeを見落とすからである(`principle-encode-lessons-in-structure`)。スクリプトは、各worktreeを、サイズ、経過時間、マージの状態、コミットしていない作業、PRの状態、最後にそのworktreeに触れたチャットで分類し、振り分け先のバケットを提案する。トランスクリプトの走査は遅いので、バックグラウンドで実行する。
2. バケットは助言であり、許可ではない。本物の成果物は、ピン留めしたチャットと進行中のチャットである(`principle-prove-it-works`)。その一覧をユーザーかサイドバーから得て、候補をすべて突き合わせる。このてこ(`worktree-audit.sh`)は、ユーザーがピン留めしていたworktreeを`safe`と判定したことがある。そのため、ピン留めの一覧を優先する。
3. 消す前に、使われているかを検証する。`verify-recent-chat`の行と、疑わしいものすべてについて、サブエージェントをファンアウトしてトランスクリプトを読ませ、そのチャットがピン留めされているか進行中か、どのworktreeに触れているかを報告させる(`principle-guard-the-context-window`。トランスクリプトは量が多い)。ピン留めしたチャットは、バックグラウンドのサブエージェントを通して、arenaのツリーや再現のツリーを隣のworktreeに作る。それらは、名前がサイドバーに出てこなくても使用中である。「サブエージェント」の節に従って、各サブエージェントの推論レベルを仕事に合わせて選ぶ。
4. 元に戻せない損失の前では止まる。`wip:N`は、追跡しているファイルに、コミットしていない編集がN件あるという意味である。先にdiffを見せて、判断をもらう。変更のないworktreeを消しても、ブランチから戻せるが、コミットしていない作業は消えてしまうからである。`scratch:N`は、追跡していない使い捨てのファイルで、消してよいが、ファイル名を挙げる。「自律」の節に従い、変更がなく、マージ済みで、使われていないものは進める。`wip`のものと使用中のものは止まる。
5. 確認した一覧を削除する。パスごとに`git worktree remove --force <path>`を実行する。gitが無視するビルドの成果物のせいでディレクトリが残ったら、`rm -rf`で消してから`git worktree prune`を実行する。ブランチのrefは残るので、コミットは失われない。`df -h /`で確かめ、一覧を出し直す。
6. シミュレーターと、ほかに容量を取り戻せるもの。シミュレーターは、たいてい次に大きく容量を取り戻せる。`xcrun simctl --set testing delete all`(XCTestDevicesの複製)、`xcrun simctl delete unavailable`を使い、古いランタイムには`xcrun simctl runtime list`の後に`runtime delete <id>`を使う。必要なら、さらに次のものもある。Xcodeの`DerivedData`と`iOS DeviceSupport`、`~/Library/Application Support/Cursor`(`state.vscdb.backup`と、`snapshots/roots/<root>`。ワークスペースとして開いたフォルダーの名前が付いた`<root>`が膨らむ)、パッケージのキャッシュ(pnpm、uv、brew、yarn)。ユーザーが残すと言っていないキャッシュだけを消す。

これは、ミスを捕まえるコードレビューなしにユーザーの状態を消す、唯一のプレイブックである。そのため、上のゲートがレビューの役目を果たす。

返信: 前後の`df -h /`と取り戻した容量、削除したworktree、残したものそれぞれについての1行の理由(どのチャットが使用中か、またはコミットしていない作業)。
