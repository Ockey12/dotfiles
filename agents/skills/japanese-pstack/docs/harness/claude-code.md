# pstack in Claude Code(Claude Codeでのpstack)

pstackのスキルはCursorの名前を使う。Claude Codeでは、このファイルをセッションごとに1回読み、そのうえで、下の表によってスキル内の各Cursorの名前を対応づける。`<pstack>`は、`skills/`と`docs/`を含むフォルダを指す。Cursorのフィールドに対応する行がなければ、それを捨てて、その旨を伝える。ツールのスキーマが拒否するフィールドや値は、決して渡さない。

## ツール

| Cursor | Claude Code |
| --- | --- |
| `Task` | `Agent` |
| `AskQuestion` | `AskUserQuestion`。`-p`モードでは存在しないため、プレーンテキストで尋ねる。 |
| TODOリストを開く、またはTODOリストのツールにステップをコピーする | セッションが提供していれば`TodoWrite`を使う。提供されていなければ、リストを返信に残し、各フェーズで更新する。 |
| 別のpstackスキルを実行する(`/name`または「`name`スキル」) | `Read` `<pstack>/skills/<name>/SKILL.md`を読み、それに従う。`Skill`ツールは、ほとんどのpstackスキルを拒否する。利用者に入力を促すときは、`/pstack:<name>`と書く。 |
| `Grep`、`Glob` | セッションに`Grep`または`Glob`がない場合は、`rg`を使う`Bash`。 |

## サブエージェントのフィールド

| Cursor | Claude Code |
| --- | --- |
| `subagent_type: generalPurpose` | `subagent_type: "general-purpose"` |
| `poteto-agent`、`comment-sicko` | `pstack:poteto-agent`、`pstack:comment-sicko` |
| `poteto-agent`のファイルの`model:`行 | Cursorのslugを保持している。`pstack:poteto-agent`を起動するすべての`Agent`呼び出しで、Modelsの表により対応づけた`model`と`effort`を渡す。そうすれば、そのslugがAPIに届くことはない。 |
| `readonly: true` | `subagent_type: "Explore"`。`Bash`は残るため、指示書にも「ファイルを編集しないこと」と書き、あとで`git status`を確認する。 |
| `readonly: false` | `general-purpose`。セッションのMCPサーバーを引き継ぐ。 |
| `environment: "cloud"` | `isolation: "worktree"`。ワーカーがチェックアウトするブランチまたはコミットを明示する。 |
| `environment: "local"` | 省く。 |
| `cloud_base_branch: <b>` | ワーカーに、まず`<b>`をチェックアウトするよう伝える。 |
| `run_in_background: true` | 省く。サブエージェントは既定でバックグラウンドで動き、終わったら通知する。 |
| `resume` | 新しいエージェントを起動し、以前の結果を指示書に貼り付ける。 |
| `file_attachments` | 指示書にパスを列挙する。 |

## モデル

| Cursor | Claude Code |
| --- | --- |
| `claude-<family>-<version>-<effort>[-fast]`。例は`claude-opus-5-5-xhigh` | `model: "opus"`と`effort: "xhigh"`。`model`が受け取るのは`opus`、`sonnet`、`haiku`、`fable`のみ。`-fast`は外す。 |
| `gemini-*`などのClaude以外のslug | `model`を省き、エージェントがセッションのモデルで動くようにし、その旨を伝える。 |
| `auto`または`inherit-parent` | `model`を省く。 |
| `pstack-models.mdc`のルール、`~/.cursor/rules/pstack-models.mdc` | `~/.claude/rules/pstack-models.md`。Claude Codeは、これをすべての新しいセッションに読み込むため、そのロールの行はすでに文脈にある。そうでなければファイルを読む。ファイルまたはロールの行がなければ、スキルの既定のslugを使う。 |
| ロールの値`<model> <effort>`。例は`opus high` | `model: "opus"`と`effort: "high"`。 |

## setup-pstack

Claude Codeは、`~/.claude/rules/`にあるすべての`.md`ファイルを新しいセッションごとに読み込む。そのため`setup-pstack`は、そこにルールを書く。手順は次の変更を加えて従う。

- 検出: 検出されたモデルは、`Agent`ツールのスキーマが挙げる`model`の値であり、それぞれに`effort`の値から1つの推論量が付く。実際のモデルは`<model> <effort>`と書く。例は`opus xhigh`。推論量は末尾のトークンなので、予算のステップは書かれたとおりに機能する。
- 既定値: 各既定のslugを上の表で対応づける。`claude-opus-5-5-xhigh-fast`は`opus xhigh`、`claude-opus-5-5-high-fast`は`opus high`、`claude-fable-5-2-high`は`fable high`、`gemini-4-neon-xhigh`は`inherit-parent`である。
- 書き込み: `~/.claude/rules/pstack-models.md`を、フロントマターなしで書く。そのあとにコメント行、`# budget`行、手順5のロールごとの1行を続ける。ファイル全体を上書きする。ロールの行を`CLAUDE.md`や`AGENTS.md`に決して書かない。

## パス

| Cursor | Claude Code |
| --- | --- |
| `.cursor/skills/`、`~/.cursor/skills/` | `.claude/skills/`、`~/.claude/skills/` |
| `~/.cursor/plugins/`、`.cursor-plugin/plugin.json` | `~/.claude/plugins/`、`.claude-plugin/plugin.json` |
| `.cursor/rules/*.mdc`、常に適用されるルール | `CLAUDE.md`、または`CLAUDE.md`がない場合は`AGENTS.md`。Claude Codeは`.mdc`ファイルを決して読まない。モデルのルールは例外である。Modelsを参照。 |
| `https://github.com/cursor/plugins/blob/main/pstack/<path>` | そのファイルが存在する場合は`<pstack>/<path>`。プラグインには、スキル、`docs/guide/`、`README.md`が同梱されている。ローカルのコピーを読み、決して取得しない。リンクが必要な場合は、利用者にURLを渡す。 |
| `~/.cursor/projects/<slug>/agent-transcripts/`のトランスクリプト | `~/.claude/projects/<slug>/<session>.jsonl`。slugは、ワークスペースのパスの各`/`と`.`を`-`に変えたものである。たとえば`/Users/you/proj`は`-Users-you-proj`になる。そのフォルダ直下の最も新しい`.jsonl`が現在のセッションである。その`<session>/subagents/`フォルダには、サブエージェントのトランスクリプトがある。このワークスペースのフォルダだけを読む。 |

## Cursor専用の機能

Claude Codeには、Cursor Automations、Bugbot、Cursorのクラウドエージェント、組み込みのPRツールがない。あるステップがそのどれかを必要とする場合は、返信に1行、`Skipped in Claude Code: <step>. <reason>.`と書き、次のステップに進む。停止、確認、再試行はしない。後のステップが、スキップされたステップが作るはずだったもの(URLやキーなど)を必要とする場合は、プレースホルダーを残し、その行でそれを名指しする。

| Cursor | Claude Code |
| --- | --- |
| Cursor Automations: routines、`update_state`のroutineの呼び出し、`api2.cursor.sh/automations`のWebhook、routineの起動、`SendToUser`のシークレット要求 | 1行を添えて省く。 |
| Bugbot | GitHub PR上のBugbotのコメントは通常のレビュースレッドなので、そのステップが指定するforgeのコマンドで振り分ける。PRにBugbotのチェックもコメントもない場合、Bugbotを開始、待機、設定するステップは省く。 |
| Cursorのクラウドエージェント | `environment: "cloud"`は、サブエージェントのフィールドにあるとおり、worktreeに対応づける。ダッシュボードの状態や専用のマシンなど、クラウドエージェント自体を必要とするステップは省く。 |
| 組み込みのPRツール | ステップが指定するforgeのコマンドを使う。たとえば`gh pr create`である。これは省略ではないため、行は書かない。 |
