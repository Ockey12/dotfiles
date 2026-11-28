# ノートを作る

ノートの作成では、ユーザーは、ブラウザーかCLIから題の付いたノートを保存し、書きかけの下書きを取り消し、保存したノートをユーザー向けの別の画面から確かめられる。

## Sub-features

- `create-open`は、ブラウザーの各入口から空のエディターを開く
- `create-save`は、題と本文を保存する
- `create-cancel`は、ブラウザーの書きかけの下書きを破棄する
- `create-cli`は、ターミナルから同じ形のノートを作る

## How to get to it (user POV)

- ブラウザーのツールバーで`New note`ボタンを選ぶ
- フォーカスが編集できる欄の外にあるときに、ブラウザーで`n`を押す
- ターミナルで`notes create --title <title> --body <body>`を実行する

## Driving it with control-notes

Preconditions:

- Notesが`http://127.0.0.1:4173`で正常に動いている
- 題が`Release checklist`のノートがない
- `control-notes doctor`が、期待するURLと使い捨てのデータのディレクトリを報告する

- エディターを開く: `New note`を選ぶ。`control-notes browser click --role button --name "New note"`を実行する。`Note editor`という名前のフォームが現れ、`Title`のテキストボックスにフォーカスがある。
- 内容を入力する: 題と本文を入力する。`control-notes browser fill --role textbox --name "Title" --value "Release checklist"`と`control-notes browser fill --role textbox --name "Body" --value "Tag and publish"`を実行する。`Save note`ボタンが有効になる。
- ノートを保存する: `Save note`を選ぶ。`control-notes browser click --role button --name "Save note"`を実行する。`Note saved`という名前のステータスが現れ、見出しが`Release checklist`になる。
- 永続化を確かめる: ノートの一覧に戻り、ノートを開き直す。`control-notes browser click --role link --name "All notes"`と`control-notes browser click --role link --name "Release checklist"`を実行する。エディターに、保存した2つの値が表示されている。
- 下書きを取り消す: 新しいノートを開き、`Discard me`と入力し、`Cancel`を選ぶ。`control-notes browser click --role button --name "New note"`、`control-notes browser fill --role textbox --name "Title" --value "Discard me"`、`control-notes browser click --role button --name "Cancel"`を実行する。ノートの一覧に戻り、一覧に`Discard me`のリンクがない。
- CLIの入口: 2つ目のノートを作る。`control-notes cli -- notes create --title "CLI note" --body "Created from terminal" --format json`を実行する。終了コードが`0`で、stdoutに新しいノートのIDと題が含まれる。
- 証明: 保存した2つのノートを`All notes`から開き直す。`control-notes browser snapshot --aria --path artifacts/create-note/list.aria.txt`と`control-notes browser screenshot --path artifacts/create-note/list.png`を実行する。成果物に`Release checklist`と`CLI note`が写っている。

## Gotchas

- テキストボックスにフォーカスがあるときに`n`を押すと、新しいエディターを開かず、文字を入力してしまう
- アプリは保存時に題の前後の空白を取り除く。下書きの入力値ではなく、表示された題をアサートする。
- 保存のステータスだけでは、証明として足りない。一覧からノートを開き直す。
- フィクスチャーのクリーンアップで`Release checklist`と`CLI note`を消すが、その証拠のファイルは残す
