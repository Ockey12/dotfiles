# ノートを検索する

検索により、利用者はタイトルや本文のテキストでノートを見つけ、一致したノートを確認し、一致なしと検索不可能な状態を区別できる。

## Sub-features

- `search-open`は、サポートされるブラウザの入口それぞれから検索を開く
- `search-match`は、ノートのデータを変えずに、タイトルと本文の一致を返す
- `search-open-result`は、結果をノートのエディターで開く
- `search-empty`は、一致しないクエリに対して完全な空の状態を示す
- `search-clear`は、クエリを消し、最近のノートの表示に戻す
- `search-cli`は、同じ一致するノートをターミナルから返す

## How to get to it (user POV)

- ブラウザのツールバーにある`Search`ボタンを選ぶ
- フォーカスが編集可能な欄の外にあるとき、ブラウザで`/`を押す
- ターミナルで`notes search <query>`を実行する

## Driving it with control-notes

Preconditions:

- Notesが`http://127.0.0.1:4173`で正常に動いている
- 使い捨てのデータディレクトリに、本文が`Draft budget`の`Quarterly plan`が含まれている
- `control-notes doctor`が、想定したURLとデータディレクトリを報告する

- ツールバーから開く: `Search`ボタンを選ぶ。`control-notes browser click --role button --name "Search"`を実行する。`Search notes`という名前のダイアログが表示され、フォーカスがその検索ボックスにある。
- キーボードから開く: ダイアログを閉じ、ページにフォーカスして、`/`を押す。`control-notes browser press --key "/"`を実行する。同じダイアログが表示され、ページにスラッシュは入力されない。
- タイトルの一致: `quarterly`と入力する。`control-notes browser fill --role searchbox --name "Search notes" --value "quarterly"`を実行する。`Search results`の一覧に`Quarterly plan`が含まれ、`Grocery list`は含まれない。
- 本文の一致: クエリを`budget`に置き換える。`control-notes browser fill --role searchbox --name "Search notes" --value "budget"`を実行する。結果の`Quarterly plan`が、本文の一致の抜粋とともに表示されたままである。
- 結果を開く: `Quarterly plan`を選ぶ。`control-notes browser click --role link --name "Quarterly plan"`を実行する。ダイアログが閉じ、エディターの見出しが`Quarterly plan`になる。
- 空の状態: 検索を開き直し、`volcano`と入力する。`control-notes browser fill --role searchbox --name "Search notes" --value "volcano"`を実行する。検索の完了後に、`No matching notes`というステータスが表示される。
- クエリを消す: `Clear search`を選ぶ。`control-notes browser click --role button --name "Clear search"`を実行する。検索ボックスが空になり、`Recent notes`の領域が結果の一覧に替わる。
- CLIの一致: ターミナルから検索する。`control-notes cli -- notes search "quarterly" --format json`を実行する。終了コードが`0`で、標準出力に、タイトルが`Quarterly plan`の1つのオブジェクトが含まれる。
- CLIの不一致: 存在しない値を検索する。`control-notes cli -- notes search "volcano" --format json`を実行する。終了コードが`0`で、標準出力が`[]`である。
- 証明: 結果が表示された状態を取る。`control-notes browser snapshot --aria --path artifacts/search/results.aria.txt`と`control-notes browser screenshot --path artifacts/search/results.png`を実行する。どちらの成果物も、Notes、クエリ、`Quarterly plan`を示す。

## Gotchas

- エディターか検索ボックスにフォーカスがあるとき`/`を押すと、検索を開く代わりに文字が入力される
- 結果は短いデバウンスの後に更新される。固定の待ち時間ではなく、結果の一覧か空の状態のステータスを待つ。
- アーカイブされたノートは、利用者が`Include archived`を有効にしない限り除外される
- CLIは既定で人が読める出力になる。安定した検証のためには`--format json`を使う。
- 結果を開くとブラウザの状態が変わる。別のクエリを証明する前に、検索を開き直す。
