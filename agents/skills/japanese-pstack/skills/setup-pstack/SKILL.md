---
name: setup-pstack
description: "役割ごとに、pstackが使うモデルと推論の予算を設定する。利用できるモデルを検出し、スキルの既定値を上書きする常時適用のルールを書き出す。/setup-pstack、「configure pstack models」、「pstack budget」、pstackのモデル選択の変更に使う。"
---

# Setup pstack(モデルを設定する)

`~/.cursor/rules/pstack-models.mdc`を書き出す。これは、役割ごとにpstackのモデルを設定する、常時適用のルールである。

## 手順

### 1.利用できるモデルを検出する

このセッションで`Task`サブエージェントに渡せるモデルのslugを列挙する。これが確実な情報源である。Cursorが、利用者が使えるモデルを一覧できるモデルAPIまたはCLIを公開している場合は、網羅性のためにそちらを優先する。何も検出できない場合は、利用できるslugを貼り付けるよう利用者に求める。確認していない実在のslugは決して書かない。エイリアスの`inherit-parent`と`auto`は、検出されるslugではないが、常に有効である。

### 2.現在の状態を読み込む

既定の役割とモデルの対応は、後述の手順5に示すルールの形である。`~/.cursor/rules/pstack-models.mdc`がすでにあれば、それを読み、その`# budget`行と役割の値を現在の選択として扱う。なければ既定値から始める。手順5にない役割の行、たとえば`hardest tasks`、`architect runners`、`reflect tooling`、`why investigators`は、廃止された役割の行である。その行は捨てる。

古い既定値では、パネルの枠に別のGeminiモデル、次に`gemini-4-neon-high`が入っていた。そのため、どのルールでも、パネルの役割(`arena runners`、`arena cross-judge pool`、`interrogate reviewers`)にある`gemini-4-neon-high`の項目、または`gemini-4-neon-*`以外の`gemini-4-*`の項目は、古い既定値である。それぞれ`gemini-4-neon-xhigh`にする。ほかの水準のGemini 4 Neonの項目は、利用者の選択であるため残す。どの項目を置き換えたかは利用者に伝える。

`# defaults: 3`行のないルールは、古いセットアップで作られたものである。そのセットアップは役割ごとに行を書いていたため、値の中には選択ではなく古い既定値のものがある。手順3の前に、次の値を置き換える。

- `arena cross-judge pool`の一覧が、`claude-fable-*`の項目1つ、`claude-opus-*`の項目1つ、`gemini-*`の項目1つだけで(順序は問わない)、その役割の手順5の一覧に置き換える。FableとOpusは同じベンダーなので、Fableの項目が審査できるのは、Opusの項目も審査できる場合に限られる。
- `# budget: unlimited`の行は`large`にする(どの役割も`xhigh`を超えて動かないため)
- ルールに`# defaults: 2`行もない場合、古いslugは`grok-*`に一致するものである。`feature, refactoring`、`bug-fix`、`perf-issue`、`hillclimb`、`swarm workers`の古いslugは、その役割の手順5の既定値になる。パネルの役割(`arena runners`、`arena cross-judge pool`、`interrogate reviewers`)では、`claude-opus-*`の項目1つと古いslug1つだけの一覧(順序は問わない)を、その役割の手順5の一覧に置き換える。それ以外の一覧では、古いslugをそれぞれ`claude-opus-5-5-high-fast`にする。

上記以外の値は利用者の選択であるため残す。これには、ほかの役割にある古いslugと、すべての`inherit-parent`および`auto`の値を含む。どの値を置き換えたかは利用者に伝える。

### 3.予算を決め、対応を示して確認する

(a)予算を尋ねる。自由記述よりAskQuestionを優先する。次の3つの選択肢を、以下の正確なラベルで提示する。ルールに予算が記録されていれば、現在の予算を明示する。ルールがなければ、`large`がスキルの既定値に一致することを伝える。

- `large — xhigh reasoning`
- `medium — high reasoning`
- `small — medium reasoning`

(b)作業表を既定値から作る。再実行時は、家族、一覧、エイリアス(`inherit-parent`、`auto`)で変えた役割をそのまま残す。家族は`arena`スキルのフェーズAが定める家族であり、Fableは独自の家族である。各役割には目標のeffortがあり、それは既定値のeffortを予算で動かしたものである。`large`は変えず、`medium`は1段下げ、`small`は2段下げる。段階は`xhigh` > `high` > `medium` > `low`である。どの役割も`xhigh`を超えて動かず、段階の最下段にある目標はそこにとどまる。既定値の多くは`xhigh`にあり、各予算ラベルはそれらがどこに落ちるかを示す。役割内のすべての実在のslugのeffortトークンを、パネルの項目も含めて、その役割の目標に設定する。effortトークンは最後のトークン、または末尾の`fast`の前のトークンである。結果が検出されたslugでなければ、同じ家族で検出されたslugのうち、目標以下で最も高いeffortのものを使う。それもなければ、その役割に選択が必要だとマークする。`inherit-parent`と`auto`は変えない。したがって、`medium`では`claude-opus-5-5-xhigh-fast`が`claude-opus-5-5-high-fast`になり、`claude-opus-5-5-high-fast`が`claude-opus-5-5-medium-fast`になる。`small`では、それらが`claude-opus-5-5-medium-fast`と`claude-opus-5-5-low-fast`になる。Opus 5.5は常に`-fast`のslugで動くため、Opus 5.5の値はすべて`-fast`で終わる。Fable 5.2とGeminiには`-fast`のslugがないため、決して書かない。Gemini 4 Neonのslugは`low`から`xhigh`まで動き、`max`や`fast`のslugはない。そのため、その枠は最上位のslugである`gemini-4-neon-xhigh`で動く。パネルの役割にあるGemini 4 Neonの項目は、独自の目標を取る。目標は予算で動かした`xhigh`であり、`large`では`gemini-4-neon-xhigh`を残し、`medium`では`gemini-4-neon-high`を書き、`small`では`gemini-4-neon-medium`を書く。

(c)役割とモデルを示して確認する。すべての役割を、そのモデルとともに示す。検出されたセットにない実在のslugには、選択が必要だとマークを付ける。また、手順2で捨てた行をそれぞれ列挙する。そのまま受け入れるか、特定の役割を変えるかを尋ねる。選択肢として、`xhigh`以下の検出されたモデルに加えて`inherit-parent`と`auto`を示す。両者は、その役割が親のチャットのモデルで動くことを意味する。Autoを使う利用者がAutoのままでいられる仕組みである。自由記述よりAskQuestionを優先する。パネルの役割(arena runners、interrogate reviewers)では、値は一覧であり、項目ごとに1つのサブエージェントが動く。エイリアスの項目も数える。そのため、一覧の長さが実行数を決める。`arena cross-judge pool`も一覧だが、Arenaが動かす審査員は1人である。親と別のベンダーの値だけを、一覧の順に試すため、好みの順に並べる。FableとほかのClaudeモデルは同じベンダーである。`inherit-parent`または`auto`の値は審査しない。`swarm workers`は、競争や比較で枠ごとに別のモデルを割り当てない限り、すべてのワーカーの既定モデルである。

### 4.検証する

書き出す実在のslugは、すべて検出されたセットに含まれ、`xhigh`以下でなければならない。`inherit-parent`と`auto`は常に合格とする。選んだ実在のslugが利用できない場合は、作業を止めて改めて尋ねる。

### 5.ルールを書き出す

`alwaysApply: true`を付けて`~/.cursor/rules/pstack-models.mdc`を書き出す。内容は、`# defaults: 3`行、選んだラベルとそのラベルが示すeffortを含む`# budget`行、役割ごとの1行である。役割のラベルは、poteto-modeが使うものと同じにする。ファイル全体を上書きし、再実行しても結果が変わらないようにする。形は次のとおり。

```
---
description: pstack per-role model choices (overrides skill defaults)
alwaysApply: true
---
# pstack model configuration. One line per role. Delete a line to fall back to the skill default.
# `inherit-parent` or `auto` as a value: the role runs on the parent chat model (omit Task `model` and spawn `generalPurpose`). Alias entries in a panel list still count toward its fan-out.
# defaults: 3
# budget: large (xhigh)
feature, refactoring: claude-opus-5-5-xhigh-fast
bug-fix: claude-opus-5-5-xhigh-fast
perf-issue: claude-opus-5-5-xhigh-fast
hillclimb: claude-opus-5-5-xhigh-fast
judgment and prose: claude-opus-5-5-xhigh-fast
arena runners: claude-fable-5-2-high, claude-opus-5-5-high-fast, gemini-4-neon-xhigh
arena cross-judge pool: claude-opus-5-5-high-fast, gemini-4-neon-xhigh
swarm workers: claude-opus-5-5-high-fast
interrogate reviewers: claude-fable-5-2-high, claude-opus-5-5-high-fast, gemini-4-neon-xhigh
```

### 6.確認する

ルールを書き出したことと、新しいセッションから適用されることを利用者に伝える。このスキルを再実行すると、ルールが更新される。

### 7.検証スキルを提案する(任意)

プロジェクトに、実際のアプリを動かして証明する手段があるかを確認する(`verify-*`スキル、または既存のハーネス)。なければ一度だけ提案する。提案文は次のとおり: `want a project-local verification skill, so agents can drive the app the way a user does and prove changes work? I can generate one with /create-verification-skill.`利用者が「はい」と答えたら、`/create-verification-skill`を実行する(pstackがインストールされた場所、ワークスペース、ユーザー、プラグインのどこにあっても解決される)。「いいえ」なら、押し付けずに先へ進む。

### 8.形式検証スキルを提案する(任意)

プロジェクトに、形式検証スキルがすでにあるかを確認する(コードに対してモデル検査器、証明、またはほかの検証器を実行するプロジェクトのスキル)。なければ一度だけ提案する。提案文は次のとおり: `want a formal verification skill, so agents can prove a key property of your code holds in every case in scope, not only the cases tests reach? I can generate one with /create-formal-verification-skill.`利用者が「はい」と答えたら、`/create-formal-verification-skill`を実行する(pstackがインストールされた場所、ワークスペース、ユーザー、プラグインのどこにあっても解決される)。「いいえ」なら、押し付けずに先へ進む。
