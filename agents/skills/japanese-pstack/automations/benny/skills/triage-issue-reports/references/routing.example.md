# 振り分けのマップの例

このファイルを`.cursor/automations/benny/`の外(たとえば`.cursor/benny/routing.md`)にコピーし、プレースホルダーをすべて置き換える。`routing.map_path`がそのコピーを指すようにする。パックを更新しても、コピーを上書きしてはならない。

トリアージのスキルは、このファイルをデータとして扱う。振り分け先を選ぶには、報告か原因の追跡から得た証拠が要る。キーワードが一致するだけでは足りない。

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

- 一致しない報告をすべて受け入れるチームがない限り、`fallback.destination`は空にしておく
- 変わりにくいプロダクトの領域、コードの経路、エラーのシグネチャを使う
- 公開するコピーに、非公開のデータを含めない
- 公開する例に、ユーザーやチャンネルのIDをそのまま貼らない
- 対象のチームが同意するまで、機能のオーナーへのメンションはオフにしておく
- 振り直しでは、報告者に行き先を伝える。オートメーションは、ほかのチャンネルに投稿しない。
