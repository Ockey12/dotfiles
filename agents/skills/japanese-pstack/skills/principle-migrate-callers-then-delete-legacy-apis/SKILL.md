---
name: principle-migrate-callers-then-delete-legacy-apis
description: "古い呼び出し元がまだ残っているうちに、新しい内部APIを導入するときに適用する。互換性のレイヤーを残すのではなく、同じ波の中で呼び出し元を移行し、古いAPIを削除する。"
disable-model-invocation: true
---

# Migrate Callers Then Delete Legacy APIs(呼び出し元を移行してから古いAPIを削除する)

- テストを更新して新しい契約を検証させ、リファクタリング前の実装の詳細だけを守るテストは削除する

適用できる場合:
- 古い互換性を必要とする外部利用者がいない
- プロジェクトが、調整された破壊的変更を吸収できる
- 新しいAPIが、簡素化またはリファクタリングの取り組みの一部である
