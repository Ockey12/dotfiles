# 振り分けマップの例

このファイルは`.cursor/automations/benny/`の外にコピーする。たとえば`.cursor/benny/routing.md`にコピーし、すべてのプレースホルダーを置き換える。`routing.map_path`をそのコピーに向ける。パックの更新で上書きされてはならない。

トリアージのスキルは、これをデータとして扱う。経路には、報告または原因のたどりからの証拠が必要である。キーワードの一致だけでは不十分である。

```yaml
routes:
  - name: "billing-example"
    match:
      product_areas:
        - "billing-area-placeholder"
      code_paths:
        - "billing-code-path-placeholder"
      error_signatures:
        - "billing-error-placeholder"
    destination:
      slack_channel: "billing-channel-placeholder"
      tracker_team: "billing-team-placeholder"
    owners:
      - "billing-owner-placeholder"
    allow_feature_owner_ping: false

  - name: "desktop-example"
    match:
      product_areas:
        - "desktop-area-placeholder"
      code_paths:
        - "desktop-code-path-placeholder"
      error_signatures:
        - "desktop-error-placeholder"
    destination:
      slack_channel: "desktop-channel-placeholder"
      tracker_team: "desktop-team-placeholder"
    owners:
      - "desktop-owner-placeholder"
    allow_feature_owner_ping: false

fallback:
  destination: ""
  owners: []
  allow_feature_owner_ping: false

ping_policy:
  default: "off"
  allow:
    - "configured-feature-owner"
    - "confirmed-regression-author"
  deny:
    - "broad-on-call-group"
    - "unverified-owner"
```

## ルール

- 1つのチームが一致しないすべての報告を受け入れる場合を除き、`fallback.destination`は空のままにする
- 安定した製品の領域、コードの経路、エラーのシグネチャを使う
- 公開されるコピーに非公開のデータを含めない
- 公開される例に、利用者やチャンネルのIDをそのまま貼らない
- 対象のチームが同意するまで、機能の担当者へのメンションは無効にしておく
- 振り分け直しは、報告者に行き先を伝える。自動化は決して二重投稿しない。
