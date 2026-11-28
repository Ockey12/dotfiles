# TypeScriptのパターン

各規則のコード例を示す。`SKILL.md`の規則に対応する。背後にある原則は言語に依存しない。`type-system-discipline`と`boundary-discipline`の原則スキルを参照する。

## ブランド型

プリミティブにブランドを付け、取り違えられないようにする。境界で一度だけ検証する。後続のコードは型を信頼する。

```ts
type AgentId = string & { readonly __brand: "AgentId" };

function isAgentId(input: string): input is AgentId {
  return isUUID(input);
}

function parseAgentId(input: string): AgentId {
  if (!isAgentId(input)) throw new Error(`Invalid agent id: ${input}`);
  return input;
}

function focusAgent(id: AgentId): void {
  /* input is trusted */
}
```

`readonly __brand: 'X'`の形式に合わせる。新しい規約を作らない。

## 判別共用体

リテラルの判別子でバリアントを表す。すべてのバリアントが同じフィールド名を持ち、各バリアントの値は一意である。そのため、不可能な組み合わせは表現できない。

```ts
// Don't. Boolean + optionals lets contradictory states exist.
type DiffState = { loading: boolean; diff?: GitDiff; error?: string };

// Do. Only valid states exist.
type DiffState =
  | { kind: "loading" }
  | { kind: "ready"; diff: GitDiff }
  | { kind: "error"; error: string };
```

判別子の名前は1つ(`kind`、`type`、`tag`のいずれか)に決めて、それを守る。

## 構成的なモデリング

緩い型を実行時チェックで制限するのではなく、すべてが正しい部品から型を組み立てる。

可変長タプルで空でないことを表す:

```ts
type NonEmpty<T> = [T, ...T[]];

// Don't: T[] plus a length check every caller must repeat
function pickWinner(entries: string[]): string {
  if (entries.length === 0) throw new Error("no entries");
  return entries[Math.floor(Math.random() * entries.length)];
}

// Do: an empty value of the type can't exist
function pickWinner(entries: NonEmpty<string>): string {
  return entries[Math.floor(Math.random() * entries.length)];
}
```

素の`T[]`が渡される場合は、ガードで一度絞り込む。その事実は型に乗って運ばれる:

```ts
const isNonEmpty = <T>(arr: T[]): arr is NonEmpty<T> => arr.length > 0;
```

偶数長は、ペアとして表す:

```ts
type Pairs<T> = [T, T][];
```

時間範囲は、開始と期間で表す:

```ts
// Don't: a comment holds the invariant
type TimeRange = { start: Date; end: Date }; // start <= end

// Do: a negative range can't be written; derive end when needed
type TimeRange = { start: Date; durationMs: number };
```

`durationMs`は素の数値のままにする。期間が期待される場所に生の数値を渡せてしまう場合に限り、(「ブランド型」の節に従って)ブランドを付ける。反射的に付けない。不正な状態を構築できない表現を選び、そのうえで必要な読み取り方を公開する(`pairs.flat()`、`rangeEnd()`ヘルパーなど)。

## 最も単純な全域型

すべてを強めない。すべての操作が全域であるときは`T[]`のままにする:

```ts
const sum = (xs: number[]) => xs.reduce((a, b) => a + b, 0); // [] is 0, fine
```

緩い型が使用箇所で嘘を強いるときは、強める。そのサインは、`!`、`arr[0] as T`、そして「起きるはずがない」という例外である:

```ts
// Don't: partiality smuggled past the compiler
function newestSession(sessions: Session[]): Session {
  return sessions.at(0)!;
}

// Do: strengthen the input; the assertion disappears
function newestSession(sessions: NonEmpty<Session>): Session {
  return sessions[0];
}
```

結果を`Session | undefined`に弱めるのが、もう1つの全域のシグネチャである。

## `any`より`unknown`

外部データは常に`unknown`とする。使う前に絞り込む。

```ts
// Don't
function handle(input: any) {
  return input.foo.bar;
}

// Do
function handle(input: unknown) {
  if (typeof input === "object" && input !== null && "foo" in input) {
    // narrowed; compiler verifies access
  }
}
```

外部のソースには、RPCのペイロード、`JSON.parse`、`postMessage`、IPC、ファイルの内容、環境変数、データベースの結果が含まれる。

## 手書きガードより先にスキーマ

外部データについてプロパティごとの型ガードを書く前に、リポジトリの実行時スキーマライブラリと既存のスキーマを探す。1つのスキーマに検証を担わせ、そこからTypeScriptの型を導出する。スキーマ、重複したインターフェース、そしてずれうるガードを、併せて保守しない。

```ts
import { z } from "zod";

const UserSchema = z.object({
  id: z.string().uuid(),
  role: z.enum(["admin", "member"]),
});

type User = z.infer<typeof UserSchema>;

function parseUser(input: unknown): User {
  return UserSchema.parse(input);
}
```

失敗が想定された分岐である場合は`safeParse`を使う。リポジトリが別のスキーマライブラリを使う場合は、同等の推論ヘルパーを使う。1つのガードのために新しいスキーマの依存関係を追加しない。この規則は、コードベースがすでに信頼しているスキーマの仕組みを優先する。

## `as`キャストを使わない

すべての`as`は、実行時クラッシュの可能性がある。型システムが主張を検証した後にだけキャストする。

```ts
import { z } from "zod";

// Don't
const user = data as User;

// Don't
function isUser(data: unknown): data is User {
  return typeof data === "object" && data !== null && "id" in data;
}

// Do
const userSchema = z.object({ id: z.string(), name: z.string() });
type User = z.infer<typeof userSchema>;

function parseUser(data: unknown): User {
  return userSchema.parse(data);
}
```

型が先にある場合は、検証器にそれが証明する型を注釈として付ける。するとコンパイラは、型より少ないことしか証明しない検証器を拒否する。下のオブジェクトから`name`を削除すると、代入はコンパイルに失敗する。

```ts
type User = { id: string; name: string };

const userSchema: z.ZodType<User> = z.object({ id: z.string(), name: z.string() });
```

既存のコードから`as`を取り除くリファクタリングでは、TypeScriptが推論できない理由を特定する:

- 判別子がない: 1つ追加するか、判別共用体に切り替える
- 元の型が広すぎる(例: `Record<string, unknown>`): 絞り込む
- 型のない境界: その形を担うスキーマでパースする。スキーマが存在しない場所にだけ追加する。
- 本当に表現できない: ブランド型または`satisfies`を使う

## 絞り込みの優先順位

最善のものから最後の手段の順:

1. 判別共用体のswitchまたはif。コンパイラが自動的に絞り込む。
2. `in`演算子。`"key" in obj`は、そのキーを含むバリアントに絞り込む。
3. `typeof`/`instanceof`。プリミティブとクラスのインスタンスに使う。
4. ユーザー定義の型ガード。上記で足りない場合に使う。
5. `as`キャスト。検証の後にだけ使う。

```ts
function area(s: Shape): number {
  if ("radius" in s) return Math.PI * s.radius ** 2; // narrowed to circle
  return s.width * s.height; // narrowed to rect
}
```

## 型ガード

ガードは、主張を実際に検証しなければならない。嘘をつくガードは`as`より悪い。

```ts
function isCircle(s: Shape): s is Shape & { kind: "circle" } {
  return s.kind === "circle";
}
```

可能な場合は、判別子による絞り込みを優先する。

## 網羅性

default節では、判別子を`never`型のローカル変数に代入する。

```ts
// Value-returning switch
function area(s: Shape): number {
  switch (s.kind) {
    case "circle":
      return Math.PI * s.radius ** 2;
    case "rect":
      return s.width * s.height;
    default: {
      const _exhaustive: never = s;
      return _exhaustive;
    }
  }
}

// Void switch
function handle(s: Shape): void {
  switch (s.kind) {
    case "circle":
      drawCircle(s);
      break;
    case "rect":
      drawRect(s);
      break;
    default: {
      const _exhaustive: never = s;
      void _exhaustive;
    }
  }
}
```

値を返すswitchでは返す形、文のswitchでは`void`の形にする。

## `as`より`satisfies`

`satisfies`は、リテラル型を広げずに検証する。

```ts
// Don't. Widens, loses literal types.
const config = { theme: "dark", cols: 3 } as Config;

// Do. Validates AND preserves literal types.
const config = { theme: "dark", cols: 3 } satisfies Config;
// config.theme is "dark" (literal), not string
```

## 境界での検証

データが入ってくる場所で一度検証する。内側では型を信頼する。`boundary-discipline`原則スキルを参照する。

- ワイヤ形式(proto、JSON-RPC): `ignoreUnknownFields`でパースし、前方互換の変更で古いクライアントが壊れないようにする
- 永続化されたJSON: バージョン付きのブロブを、パースの周りのtry/catchで扱う
- 呼び出しチェーンの深いところで再検証しない

## スキーマ由来の型

`.proto`、OpenAPI仕様、GraphQLスキーマ、またはデータベースのマイグレーションがすでに形を定義している場合は、重複して書く代わりに、生成された型から導出する。

```ts
// Don't. Duplicate shape, drifts when the schema changes.
type CheckSummary = {
  totalCount: number;
  checks: { name: string; status: string }[];
};
function renderChecks(s: CheckSummary) {
  /* ... */
}

// Do. Derive from the generated schema type.
import type { ChecksMessage } from "<generated module>";
function renderChecks(s: Pick<ChecksMessage, "totalCount" | "checks">) {
  /* ... */
}
```

新しいインターフェースを書く前に、`Pick`、`Omit`、`Parameters`、`ReturnType`、`Awaited`、`typeof`を使う。

## オブジェクトの引数

```ts
// Don't. Swap two args, still compiles.
openFile(uri, {
  startLineNumber: 10,
  startColumn: 1,
  endLineNumber: 10,
  endColumn: 1,
});

// Do. Order-independent, self-documenting.
openFile({
  uri,
  selection: {
    startLineNumber: 10,
    startColumn: 1,
    endLineNumber: 10,
    endColumn: 1,
  },
});
```

ホットパスでは省く: フレームごとの描画、トークナイザ、パーサー、割り当てコストが問題になるタイトなループ内のすべて。
