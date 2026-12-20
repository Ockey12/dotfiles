---
name: setup-pstack
description: pstackが役割ごとに使うモデルと、推論の予算を設定する。使えるモデルを検出し、スキルの既定値より優先する、常に適用するルールを書く。/setup-pstack、「pstackのモデルを設定して」、「pstackの予算」、pstackのモデルの選択を変えたいときに使う。
---

# Setup pstack

`~/.cursor/rules/pstack-models.mdc`を書く。これは、pstackのモデルを役割ごとに決める、常に適用するルールである。

## 手順

### 1.使えるモデルを検出する

このセッションで`Task`のサブエージェントに渡せるモデルのslugを列挙する。これが信頼できる情報源である。ユーザーが使う権利を持つモデルを一覧にするモデルのAPIかCLIをCursorも公開していれば、漏れをなくすためにそちらを優先する。1つも検出できなければ、使えるslugを貼り付けるようユーザーに頼む。使えると確かめていない実際のslugは、決して書かない。別名の`inherit-parent`と`auto`は、検出したslugではないが、常に有効である。

### 2.現在の状態を読み込む

役割とモデルの既定の対応は、下の手順5に示すルールの形である。`~/.cursor/rules/pstack-models.mdc`がすでにあれば、それを読み、その`# budget`の行と役割の値を現在の選択として扱う。なければ、その既定値から始める。手順5にない役割の行(`hardest tasks`、`architect runners`、`reflect tooling`、`why investigators`など)は、廃止した役割のものである。その行は削除する。

以前の既定値は、パネルの席に別のGeminiのモデルを置き、その次に`gemini-4-neon-high`を置いた。そのため、どのルールでも、パネルの役割(`arena runners`、`arena cross-judge pool`、`interrogate reviewers`)にある`gemini-4-neon-high`の項目と、`gemini-4-neon-*`以外の`gemini-4-*`の項目は、古い既定値である。それぞれを`gemini-4-neon-xhigh`にする。ほかのレベルのGemini 4 Neonの項目は、ユーザーの選択なので残す。どの項目を置き換えたかをユーザーに伝える。

`# defaults: 3`の行がないルールは、古いセットアップが書いたものである。そのセットアップはすべての役割の行を書いたので、値の一部は選択ではなく古い既定値である。手順3の前に、次の値を置き換える。

- `claude-fable-*`、`claude-opus-*`、`gemini-*`の項目をちょうど1つずつ(順番は問わない)持つ`arena cross-judge pool`のリストは、手順5にあるその役割のリストにする。FableとOpusは同じベンダーなので、Fableの項目が判定できるのは、Opusの項目も判定できる場合だけである。
- `xhigh`より上で動く役割はないので、`# budget: unlimited`の行は`large`にする
- ルールに`# defaults: 2`の行もなければ、`grok-*`に一致するslugが古いslugである。`feature, refactoring`、`bug-fix`、`perf-issue`、`hillclimb`、`swarm workers`にある古いslugは、手順5にあるその役割の既定値にする。パネルの役割(`arena runners`、`arena cross-judge pool`、`interrogate reviewers`)では、`claude-opus-*`の項目と古いslugをちょうど1つずつ(順番は問わない)持つリストを、手順5にあるその役割のリストにする。そのほかのリストでは、古いslugをそれぞれ`claude-opus-5-5-high-fast`にする。

ほかの値は、どれもユーザーの選択なので残す。ほかの役割にある古いslugと、`inherit-parent`か`auto`の値も、すべて残す。どの値を置き換えたかをユーザーに伝える。

### 3.予算を決め、対応付け、確認する

(a)予算を聞く。自由記述より`AskQuestion`を選ぶ。次の3つの選択肢を、このとおりのラベルで示し、ルールに予算が記録されていれば現在の予算を伝える。ルールがなければ、`large`がスキルの既定値と同じだと伝える。

- `large — xhigh reasoning`
- `medium — high reasoning`
- `small — medium reasoning`

(b)予算を適用する。スキルの既定値から作業用の表を作り、再実行のときは、ファミリー、リスト、別名(`inherit-parent`、`auto`)を変えた役割をそのまま残す。ファミリーは`arena`スキルのPhase Aが定義するものなので、Fableは独立したファミリーである。各役割には目標の推論レベルがある。これは、既定値の推論レベルを予算の分だけ動かしたものである。`xhigh` > `high` > `medium` > `low`の段階の上で、`large`はそのまま保ち、`medium`は1段階下げ、`small`は2段階下げる。`xhigh`より上で動く役割はなく、最も低い段階にある目標はそこにとどまる。ほとんどの既定値は`xhigh`にあり、各予算のラベルは、それらがどこに落ち着くかを示す。役割にあるすべての実際のslug(パネルの項目も含む)の推論レベルのトークンを、その役割の目標にする。推論レベルのトークンは、最後のトークンか、末尾に`fast`があればその1つ前のトークンである。結果が検出したslugでなければ、同じファミリーの検出したslugのうち、目標以下で推論レベルが最も高いものを使い、それもなければ、その役割に選択が必要だと印を付ける。`inherit-parent`と`auto`は変えない。そのため、`medium`は`claude-opus-5-5-xhigh-fast`を`claude-opus-5-5-high-fast`に、`claude-opus-5-5-high-fast`を`claude-opus-5-5-medium-fast`にし、`small`はそれぞれを`claude-opus-5-5-medium-fast`と`claude-opus-5-5-low-fast`にする。Opus 5.5は常に`-fast`のslugで走らせるので、Opus 5.5の値はすべて`-fast`で終わる。Fable 5.2とGeminiにはfastのslugがないので、決して書かない。Gemini 4 Neonのslugは`low`から`xhigh`まであり、`max`や`fast`のslugはないので、その席は最上位のslugである`gemini-4-neon-xhigh`で走らせる。パネルの役割にあるGemini 4 Neonの項目は、独自の目標(`xhigh`を予算の分だけ動かしたもの)を持つ。そのため、`large`は`gemini-4-neon-xhigh`のまま保ち、`medium`は`gemini-4-neon-high`を、`small`は`gemini-4-neon-medium`を書く。

(c)役割を示して確認する。すべての役割をそのモデルとともに示し、検出した集合にない実際のslugには、選択が必要だと印を付ける。手順2で削除した行も、1つずつ挙げる。そのまま受け入れるか、特定の役割を変えるかを聞き、選択肢として、`xhigh`以下の検出したモデルに加えて`inherit-parent`と`auto`を示す(どちらも、この役割を親のチャットのモデルで実行するという意味である。Autoを使うユーザーは、これでAutoのままでいられる)。自由記述より`AskQuestion`を選ぶ。パネルの役割(`arena runners`、`interrogate reviewers`)の値はリストで、別名の項目も含めて項目ごとに1つのサブエージェントが走るので、リストの長さが数を決める。`arena cross-judge pool`もリストだが、Arenaが走らせる判定役は1つである。Arenaは、親とは別のベンダーの値だけを、リストの順に試すので、好みの順に並べる。FableとほかのClaudeのモデルは、同じベンダーである。`inherit-parent`か`auto`の値は、判定役にならない。競走や比較がアームごとに別のモデルを割り当てない限り、`swarm workers`がすべてのワーカーの既定のモデルである。

### 4.値を確かめる

書く実際のslugは、どれも検出した集合にあり、`xhigh`以下でなければならない。`inherit-parent`と`auto`は常に通る。選んだ実際のslugが使えなければ、止まって聞き直す。

### 5.ルールを書く

`~/.cursor/rules/pstack-models.mdc`を書く。中身は、`alwaysApply: true`、`# defaults: 3`の行、選んだラベルとそのラベルが示す推論レベルを書いた`# budget`の行、役割ごとに1行で、役割の行には`poteto-mode`が使うのと同じラベルを使う。再実行しても冪等であるように、ファイル全体を上書きする。形は次のとおり。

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

### 6.書いたことを伝える

ルールを書いたことと、ルールが新しいセッションに適用されることを、ユーザーに伝える。このスキルを再実行すると、ルールを更新する。

### 7.検証スキルを提案する(任意)

証明のために本物のアプリを操作する手段(`verify-*`スキルや既存のハーネス)がプロジェクトにあるかを確かめる。なければ、1回だけ提案する。「エージェントがユーザーと同じようにアプリを操作し、変更が動くことを証明できるように、プロジェクト専用の検証スキルを作りますか？/create-verification-skillで生成できます。」はいと答えたら、`/create-verification-skill`を呼び出す(ワークスペース、ユーザー、プラグインのどこにpstackをインストールしていても解決できる)。いいえと答えたら、押し付けずに先へ進む。

### 8.形式検証スキルを提案する(任意)

プロジェクトに形式検証スキル(モデル検査器、証明、またはほかの検証器をコードに対して実行する、プロジェクトのスキル)がすでにあるかを確かめる。なければ、1回だけ提案する。「テストが届くケースだけでなく、対象範囲のすべてのケースでコードの重要な性質が成り立つことを、エージェントが証明できるように、形式検証スキルを作りますか？/create-formal-verification-skillで生成できます。」はいと答えたら、`/create-formal-verification-skill`を呼び出す(ワークスペース、ユーザー、プラグインのどこにpstackをインストールしていても解決できる)。いいえと答えたら、押し付けずに先へ進む。
