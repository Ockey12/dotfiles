### Worktree and simulator cleanup(worktreeとシミュレーターの掃除)

1. スナップショットと監査をする。`df -h /`を記録し、`scripts/worktree-audit.sh [-b <pr-base-ref>] [repo-path]`を実行する(`principle-build-the-lever`)。`-b`がなければ、`MERGED`を`origin/HEAD`に対して確認するので、PRが別のブランチを対象にしている場合は`-b origin/<branch>`を渡す。パスは`git worktree list`から読み、手で打ち込まない。手で打ち込んだ`myrepo-worktrees/x`は、`.cursor/worktrees/myrepo/x`にあるものを見落とすからである(`principle-encode-lessons-in-structure`)。スクリプトは、各worktreeを、サイズ、経過時間、マージの状態、コミットされていない作業、PRの状態、それに触れた最新のチャットで分類し、バケットを提案する。トランスクリプトの走査は遅いので、バックグラウンドで実行する。
2. バケットは助言であり、許可ではない。ピン留めされたチャットと、アクティブなチャットこそが、本当の成果物である(`principle-prove-it-works`)。その集合をユーザーかサイドバーから得て、候補をすべて照合する。このスクリプトは、ユーザーがピン留めしたworktreeを`safe`と印を付けることがあるので、ピン留めされた集合が優先する。
3. 削除の前に使用状況を検証する。`verify-recent-chat`の行、または疑わしいものすべてについて、サブエージェントに広げてトランスクリプトを読ませ、そのチャットがピン留めされているか進行中か、どのworktreeに触れているかを報告させる(`principle-guard-the-context-window`。トランスクリプトは大量だからである)。ピン留めされたチャットは、バックグラウンドのサブエージェントを介して、arenaとreproのツリーを兄弟のworktreeに生成する。それらは、名前がサイドバーに出なくても使用中である。各サブエージェントの推論レベルは仕事に合わせて選ぶ(サブエージェントの節に従う)。
4. 取り返しのつかない喪失の前で一時停止する。`wip:N`は、追跡されているコミットされていない編集がN件あることを示す。差分を見せて、まず判断を得る。きれいなworktreeを削除することは、そのブランチから復元できるが、コミットされていない作業は失われるからである。`scratch:N`は、追跡されていない使い捨てで、捨てても安全だが、ファイル名を挙げる。自律性に従い、きれいでマージ済みで使用中でないものは進める。`wip`と使用中のものは一時停止する。
5. 確認された集合を削除する。パスごとに`git worktree remove --force <path>`を実行する。無視されたビルド成果物のためにディレクトリが残るなら、`rm -rf`してから`git worktree prune`を実行する。ブランチの参照は残るので、コミットは失われない。`df -h /`で確認し、一覧を再取得する。
6. シミュレーターとその他の回収対象。シミュレーターは通常、次に大きな効果がある。`xcrun simctl --set testing delete all`(XCTestDevicesのクローン)、`xcrun simctl delete unavailable`、古いランタイムには`xcrun simctl runtime list`の後に`runtime delete <id>`。必要に応じて、さらに次のものも対象になる。XcodeのDerivedDataとiOS DeviceSupport、`~/Library/Application Support/Cursor`(`state.vscdb.backup`と、ワークスペースとして開いたフォルダー名の`<root>`が膨らんだ`snapshots/roots/<root>`)、パッケージのキャッシュ(pnpm、uv、brew、yarn)。ユーザーが残すよう言っていないキャッシュだけを消す。

これは、ミスを捕まえるコードレビューがないまま、ユーザーの状態を削除する唯一のプレイブックである。そのため、上記のゲートがレビューの代わりになる。

返信: 空き容量を回収した前後の`df -h /`、削除したworktree、保留にしたものそれぞれの一行の理由(どのチャットで使用中か、またはコミットされていない作業)。
