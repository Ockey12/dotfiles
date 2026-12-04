# ノートを検索する

検索では、ユーザーは、題か本文の文字列でノートを探し、一致したノートを確かめ、一致がないことと検索が使えないことを見分けられる。

## Sub-features

- `search-open`は、対応するブラウザーの各入口から検索を開く
- `search-match`は、ノートのデータを変えずに、題と本文の一致を返す
- `search-open-result`は、結果をノートのエディターで開く
- `search-empty`は、一致のない検索語に対して、欠けのない空の状態を表示する
- `search-clear`は、検索語を消し、最近のノートの表示に戻す
- `search-cli`は、同じ一致したノートをターミナルから返す

## How to get to it (user POV)

- ブラウザーのツールバーで`Search`ボタンを選ぶ
- フォーカスが編集できる欄の外にあるときに、ブラウザーで`/`を押す
- ターミナルで`notes search <query>`を実行する

## Driving it with control-notes

Preconditions:

- Notesが`http://127.0.0.1:4173`で正常に動いている
- 使い捨てのデータのディレクトリに、本文が`Draft budget`の`Quarterly plan`がある
- `control-notes doctor`が、期待するURLとデータのディレクトリを報告する

- ツールバーの入口: `Search`ボタンを選ぶ。`control-notes browser click --role button --name "Search"`を実行する。`Search notes`という名前のダイアログが現れ、その検索欄にフォーカスがある。
- キーボードの入口: ダイアログを閉じ、ページにフォーカスを移し、`/`を押す。`control-notes browser press --key "/"`を実行する。同じダイアログが現れ、ページにスラッシュが入力されない。
- 題の一致: `quarterly`と入力する。`control-notes browser fill --role searchbox --name "Search notes" --value "quarterly"`を実行する。`Search results`の一覧に`Quarterly plan`があり、`Grocery list`はない。
- 本文の一致: 検索語を`budget`に置き換える。`control-notes browser fill --role searchbox --name "Search notes" --value "budget"`を実行する。結果の`Quarterly plan`が、本文の一致の抜粋とともに表示されたままである。
- 結果を開く: `Quarterly plan`を選ぶ。`control-notes browser click --role link --name "Quarterly plan"`を実行する。ダイアログが閉じ、エディターの見出しが`Quarterly plan`になる。
- 空の状態: 検索を開き直し、`volcano`と入力する。`control-notes browser fill --role searchbox --name "Search notes" --value "volcano"`を実行する。検索が終わった後に、`No matching notes`という名前のステータスが現れる。
- 検索語をクリアする: `Clear search`を選ぶ。`control-notes browser click --role button --name "Clear search"`を実行する。検索欄が空になり、結果の一覧の代わりに`Recent notes`の領域が表示される。
- CLIの一致: ターミナルから検索する。`control-notes cli -- notes search "quarterly" --format json`を実行する。終了コードが`0`で、stdoutに、題が`Quarterly plan`のオブジェクトが1つ含まれる。
- CLIの不一致: 存在しない値を検索する。`control-notes cli -- notes search "volcano" --format json`を実行する。終了コードが`0`で、stdoutが`[]`である。
- 証明: 結果が並んだ状態を残す。`control-notes browser snapshot --aria --path artifacts/search/results.aria.txt`と`control-notes browser screenshot --path artifacts/search/results.png`を実行する。どちらの成果物からも、Notes、検索語、`Quarterly plan`が分かる。

## Gotchas

- エディターか検索欄にフォーカスがあるときに`/`を押すと、検索を開かず、文字を入力してしまう
- アプリは、短いデバウンスの後に結果を更新する。決まった時間のsleepではなく、結果の一覧か空のステータスを待つ。
- ユーザーが`Include archived`を有効にしない限り、検索はアーカイブしたノートを結果から除く
- CLIの既定の出力は、人が読む形式である。安定したアサートには`--format json`を使う。
- 結果を開くと、ブラウザーの状態が変わる。別の検索語を証明する前に、検索を開き直す。
