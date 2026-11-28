---
name: principle-migrate-callers-then-delete-legacy-apis
description: "古い呼び出し元が残っている状態で、新しい内部APIを導入するときに適用する。互換のための層を残さず、呼び出し元の移行と古いAPIの削除を同じ回で行う。"
disable-model-invocation: true
---

# Migrate Callers Then Delete Legacy APIs

- テストを、新しい契約をアサートするように更新し、リファクタリング前の実装の詳細を守るだけのテストは削除する

適用する場面:
- 後方互換性に依存する外部のユーザーがいない
- プロジェクトが、足並みをそろえた破壊的な変更を吸収できる
- 新しいAPIが、単純化やリファクタリングの取り組みの一部である
