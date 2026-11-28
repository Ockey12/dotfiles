# benny

bennyは、Slackの不具合報告のための、2つのCursorのオートメーションを提供する。1つは、報告を1件ずつトリアージする。もう1つは、確認したバグを再現し、小さなドラフトの修正を用意することもある。

このディレクトリのファイルは、休眠中の、セットアップとオートメーションの元になるファイルである。スラッシュスキルとしては現れない。

## セットアップする

1. Cursorに[`FOR_AGENTS.md`](./FOR_AGENTS.md)を示し、対象のリポジトリの名前を伝える
2. セットアップに、このディレクトリ全体を、対象のリポジトリの`.cursor/automations/benny/`へマージさせる。セットアップは、移し先にだけあるファイルを残し、ローカルの編集を上書きせずに競合をレビューしなければならない。
3. セットアップに、共有の依存のために、対象のリポジトリの`.cursor/settings.json`でpstackを有効にさせる

```json
{
	"plugins": {
		"pstack": { "enabled": true }
	}
}
```

4. ユーザーが持つ設定は、写したパックの外(たとえば`.cursor/benny/`)に置く。[`configuration.example.yaml`](./templates/configuration.example.yaml)と[`feature-map.example.md`](./skills/reproduce-and-fix-issues/references/feature-map.example.md)を手直しして使う。
5. どちらかのオートメーションを有効にする前に、`.cursor/settings.json`、`.cursor/automations/benny/`、シークレットを含まない設定をコミットする
6. 新しいオートメーションの下書きをそれぞれレビューするか、既存のオートメーションをそれぞれのエディターで更新する。それから害のないテストの報告を送り、報告元のチャンネルへの投稿がすべて元のスレッドの中にとどまることを確かめる。
