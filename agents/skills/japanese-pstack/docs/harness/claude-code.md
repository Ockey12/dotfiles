# Claude Codeでのpstack

pstackのスキルは、Cursorの名前を使う。Claude Codeでは、このファイルをセッションごとに1回読み、スキルの中のCursorの名前を、下の表でそれぞれ対応させる。`<pstack>`は、`skills/`と`docs/`を含むフォルダーを指す。Cursorのフィールドに対応する行がなければ、そのフィールドを外し、外したことを伝える。ツールのスキーマが拒むフィールドや値は、決して渡さない。

## ツール

| Cursor | Claude Code |
| --- | --- |
| `Task` | `Agent` |
| `AskQuestion` | `AskUserQuestion`。`-p`モードではこのツールがないので、普通のテキストで質問する。 |
| todoリストを開く、または手順をtodoリストのツールに写す | セッションに`TodoWrite`があれば使う。なければ、リストを返信の中に持ち、フェーズごとに更新する。 |
| pstackのほかのスキルを実行する(`/name`、または「`name`スキル」) | `Read`で`<pstack>/skills/<name>/SKILL.md`を読み、それに従う。`Skill`ツールは、pstackのスキルのほとんどを拒む。ユーザーに入力するよう伝えるときは、`/pstack:<name>`と書く。 |
| `Grep`, `Glob` | セッションに`Grep`や`Glob`がなければ、`Bash`で`rg`を使う。 |

## サブエージェントのフィールド

| Cursor | Claude Code |
| --- | --- |
| `subagent_type: generalPurpose` | `subagent_type: "general-purpose"` |
| `poteto-agent`, `comment-sicko` | `pstack:poteto-agent`, `pstack:comment-sicko` |
| `poteto-agent`のファイルの`model:`の行 | Cursorのslugが入っている。`pstack:poteto-agent`を起動する`Agent`の呼び出しでは毎回、「モデル」の表で対応させた`model`と`effort`を渡し、そのslugがAPIに届かないようにする。 |
| `readonly: true` | `subagent_type: "Explore"`。`Bash`は使えるままなので、指示書にも「ファイルを編集しない」と書き、終わったあとに`git status`を確かめる。 |
| `readonly: false` | `general-purpose`。セッションのMCPサーバーをそのまま使える。 |
| `environment: "cloud"` | `isolation: "worktree"`。ワーカーがチェックアウトするブランチかコミットを指定する。 |
| `environment: "local"` | 省く。 |
| `cloud_base_branch: <b>` | 最初に`<b>`をチェックアウトするよう、ワーカーに伝える。 |
| `run_in_background: true` | 省く。サブエージェントは既定でバックグラウンドで動き、終わると通知する。 |
| `resume` | 新しいエージェントを起動し、前の結果をその指示書に貼る。 |
| `file_attachments` | 指示書にパスを並べる。 |

## モデル

| Cursor | Claude Code |
| --- | --- |
| `claude-opus-5-5-xhigh`のような`claude-<family>-<version>-<effort>[-fast]` | `model: "opus"`と`effort: "xhigh"`。`model`が受け付けるのは`opus`、`sonnet`、`haiku`、`fable`だけである。`-fast`は外す。 |
| `gemini-*`や、そのほかのClaude以外のslug | `model`を省いてエージェントをセッションのモデルで走らせ、そうしたことを伝える。 |
| `auto`か`inherit-parent` | `model`を省く。 |
| `pstack-models.mdc`のルール、`~/.cursor/rules/pstack-models.mdc` | `~/.claude/rules/pstack-models.md`。Claude Codeは新しいセッションのたびにこのファイルを読み込むので、役割ごとの行はすでにコンテキストにある。なければ、ファイルを読む。ファイルか、その役割の行がなければ、スキルの既定のslugを使う。 |
| `opus high`のような、`<model> <effort>`の形の役割の値 | `model: "opus"`と`effort: "high"`。 |

## setup-pstack

Claude Codeは、新しいセッションのたびに`~/.claude/rules/`のすべての`.md`ファイルを読み込むので、`setup-pstack`はそこにルールを書く。`setup-pstack`の手順に、次の変更を加えて従う。

- 検出: 検出したモデルは、`Agent`ツールのスキーマが挙げる`model`の値に、それぞれ`effort`の値から推論レベルを1つ組み合わせたものである。実在のモデルは、`opus xhigh`のように`<model> <effort>`と書く。推論レベルが最後のトークンなので、予算の手順は書いてあるとおりに動く。
- 既定値: 既定の各slugを、上の行で対応させる。`claude-opus-5-5-xhigh-fast`は`opus xhigh`、`claude-opus-5-5-high-fast`は`opus high`、`claude-fable-5-2-high`は`fable high`、`gemini-4-neon-xhigh`は`inherit-parent`になる。
- 書き込み: `~/.claude/rules/pstack-models.md`を、フロントマターを付けずに、コメントの行、`# budget`の行、手順5の役割ごとの行(1つの役割に1行)の順で書く。ファイル全体を上書きする。役割の行を`CLAUDE.md`や`AGENTS.md`に決して書かない。

## パス

| Cursor | Claude Code |
| --- | --- |
| `.cursor/skills/`, `~/.cursor/skills/` | `.claude/skills/`, `~/.claude/skills/` |
| `~/.cursor/plugins/`, `.cursor-plugin/plugin.json` | `~/.claude/plugins/`, `.claude-plugin/plugin.json` |
| `.cursor/rules/*.mdc`、常に適用するルール | `CLAUDE.md`。`CLAUDE.md`がなければ`AGENTS.md`。Claude Codeは`.mdc`ファイルを読まない。モデルのルールは例外である。「モデル」の節を参照する。 |
| `https://github.com/cursor/plugins/blob/main/pstack/<path>` | そのファイルがあれば`<pstack>/<path>`。プラグインには、スキル、`docs/guide/`、`README.md`が含まれる。ローカルのコピーを読み、URLを決して取得しない。ユーザーがリンクを必要とするときは、URLを伝える。 |
| `~/.cursor/projects/<slug>/agent-transcripts/`にあるトランスクリプト | `~/.claude/projects/<slug>/<session>.jsonl`。slugは、ワークスペースのパスの`/`と`.`をそれぞれ`-`に変えたものなので、`/Users/you/proj`は`-Users-you-proj`になる。そのフォルダーの直下にある最新の`.jsonl`が、現在のセッションである。その`<session>/subagents/`フォルダーに、サブエージェントのトランスクリプトがある。このワークスペースのフォルダーだけを読む。 |

## Cursorだけの機能

Claude Codeには、Cursorのオートメーション、Bugbot、Cursorのクラウドエージェント、組み込みのPRツールがない。手順がそのどれかを必要とするときは、返信に`Skipped in Claude Code: <step>. <reason>.`という1行を書き、次の手順に進む。止まったり、質問したり、再試行したりしない。飛ばした手順が作るはずだったもの(URLやキーなど)をあとの手順が必要とするときは、プレースホルダーを置き、その行でプレースホルダーの名前を挙げる。

| Cursor | Claude Code |
| --- | --- |
| Cursorのオートメーション: ルーチン、`update_state`によるルーチンの呼び出し、`api2.cursor.sh/automations`のwebhook、ルーチンの起動、`SendToUser`によるシークレットの要求 | その1行を書いて飛ばす。 |
| Bugbot | GitHubのPRへのBugbotのコメントは普通のレビューのスレッドなので、手順が示すフォージのコマンドでトリアージする。PRにBugbotのチェックもコメントもなければ、Bugbotを起動する手順、待つ手順、設定する手順は飛ばす。 |
| Cursorのクラウドエージェント | 「サブエージェントのフィールド」の節のとおり、`environment: "cloud"`はworktreeに対応させる。クラウドエージェントそのもの(ダッシュボードの状態や、専用のマシン)が必要な手順は飛ばす。 |
| 組み込みのPRツール | `gh pr create`のような、手順が示すフォージのコマンドを使う。これは飛ばしたことにならないので、1行は書かない。 |
