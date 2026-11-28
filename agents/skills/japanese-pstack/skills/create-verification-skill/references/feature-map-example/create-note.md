# ノートを作成する

ノートの作成により、利用者はブラウザかCLIから、タイトル付きのノートを保存し、未完成の下書きをキャンセルし、保存したノートを2つ目の利用者向けの表示から確認できる。

## Sub-features

- `create-open`は、ブラウザの各入口から空のエディターを開く
- `create-save`は、タイトルと本文を保存する
- `create-cancel`は、ブラウザ上の未完成の下書きを破棄する
- `create-cli`は、同じ形のノートをターミナルから作成する

## How to get to it (user POV)

- ブラウザのツールバーにある`New note`ボタンを選ぶ
- フォーカスが編集可能な欄の外にあるとき、ブラウザで`n`を押す
- ターミナルで`notes create --title <title> --body <body>`を実行する

## Driving it with control-notes

Preconditions:

- Notesが`http://127.0.0.1:4173`で正常に動いている
- `Release checklist`という名前のノートがない
- `control-notes doctor`が、想定したURLと使い捨てのデータディレクトリを報告する

- 編集画面を開く: `New note`を選ぶ。`control-notes browser click --role button --name "New note"`を実行する。`Note editor`という名前のフォームが表示され、フォーカスが`Title`のテキストボックスにある。
- 内容を入力する: タイトルと本文を入力する。`control-notes browser fill --role textbox --name "Title" --value "Release checklist"`と`control-notes browser fill --role textbox --name "Body" --value "Tag and publish"`を実行する。`Save note`ボタンが有効になる。
- ノートを保存する: `Save note`を選ぶ。`control-notes browser click --role button --name "Save note"`を実行する。`Note saved`という名前のステータスが表示され、見出しが`Release checklist`になる。
- 保存されたことを確認する: ノート一覧に戻り、ノートを開き直す。`control-notes browser click --role link --name "All notes"`と`control-notes browser click --role link --name "Release checklist"`を実行する。エディターに保存された2つの値が表示される。
- 下書きを取り消す: 新しいノートを開き、`Discard me`を入力して、`Cancel`を選ぶ。`control-notes browser click --role button --name "New note"`、`control-notes browser fill --role textbox --name "Title" --value "Discard me"`、`control-notes browser click --role button --name "Cancel"`を実行する。ノート一覧に戻り、`Discard me`へのリンクがない。
- CLIの入口: 2つ目のノートを作成する。`control-notes cli -- notes create --title "CLI note" --body "Created from terminal" --format json`を実行する。終了コードが`0`で、標準出力に新しいノートのIDとタイトルが含まれる。
- 証明: `All notes`から保存された2つのノートを開き直す。`control-notes browser snapshot --aria --path artifacts/create-note/list.aria.txt`と`control-notes browser screenshot --path artifacts/create-note/list.png`を実行する。成果物に`Release checklist`と`CLI note`が表示される。

## Gotchas

- テキストボックスにフォーカスがあるときに`n`を押すと、新しいエディターを開く代わりに文字が入力される
- タイトルは保存時にトリムされる。描画されたタイトルを検証し、下書きの入力値は検証しない。
- 保存のステータスだけでは証明として不十分である。一覧からノートを開き直す。
- フィクスチャーの後片付けで`Release checklist`と`CLI note`を削除するが、それらの証明の成果物は残す
