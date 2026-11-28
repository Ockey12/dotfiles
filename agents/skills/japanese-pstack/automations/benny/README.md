# benny

bennyは、Slackのissue報告に対する2つのCursorの自動化を提供する。1つは各報告をトリアージする。もう1つは、確定したバグを再現し、小さなドラフトの修正を用意することがある。

このディレクトリのファイルは、休眠状態のセットアップと自動化のソースである。スラッシュスキルとしては表示されない。

## セットアップする

1. [`FOR_AGENTS.md`](./FOR_AGENTS.md)をCursorに指定し、対象リポジトリを伝える
2. セットアップに、このディレクトリ全体を対象の`.cursor/automations/benny/`へマージさせる。移動先にしかないファイルは残し、ローカルの編集を上書きせず、衝突を確認する。
3. 共有の依存のために、セットアップに対象リポジトリの`.cursor/settings.json`でpstackを有効にさせる

```json
{
	"plugins": {
		"pstack": { "enabled": true }
	}
}
```

4. 利用者所有の設定は、コピーしたパックの外に置く。たとえば`.cursor/benny/`に置く。[`configuration.example.yaml`](./templates/configuration.example.yaml)と[`feature-map.example.md`](./skills/reproduce-and-fix-issues/references/feature-map.example.md)を、自分の環境に合わせて書き換える。
5. どちらの自動化を有効にする前にも、`.cursor/settings.json`、`.cursor/automations/benny/`、秘密情報を含まない設定をコミットする
6. 新しい自動化のドラフトを確認するか、既存の自動化をそれぞれのエディターで更新する。その後、無害なテスト報告を送り、元のチャンネルへの投稿がすべて元のスレッドに残ることを確認する。
