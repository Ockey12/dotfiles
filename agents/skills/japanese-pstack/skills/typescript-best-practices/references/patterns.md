# TypeScriptのパターン

`SKILL.md`の各規則のコード例を示す。根底にある原則は、言語に依存しない。`type-system-discipline`と`boundary-discipline`の原則のスキルを参照する。

## ブランド型

取り違えられないように、プリミティブにブランドを付ける。検証は境界で1回だけ行う。その先のコードは型を信頼する。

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

`readonly __brand: 'X'`の形に合わせる。新しい規約を作らない。

## 判別可能なユニオン

リテラルの判別子でバリアントを表す。すべてのバリアントが同じフィールド名を持ち、値はバリアントごとに一意なので、ありえない組み合わせを表現できない。

```ts
// Don't. Boolean + optionals lets contradictory states exist.
type DiffState = { loading: boolean; diff?: GitDiff; error?: string };

// Do. Only valid states exist.
type DiffState =
  | { kind: "loading" }
  | { kind: "ready"; diff: GitDiff }
  | { kind: "error"; error: string };
```

判別子の名前(`kind`、`type`、`tag`)は1つに決め、それを使い続ける。

## 構成によるモデリング

緩い型を実行時のチェックで制限するのではなく、すべてが正当な部品から型を組み立てる。

空でないことは、可変長のタプルで表す。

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

ただの`T[]`が来る場所では、ガードで1回だけ絞り込む。その後は、その事実が型に乗って伝わる。

```ts
const isNonEmpty = <T>(arr: T[]): arr is NonEmpty<T> => arr.length > 0;
```

偶数の長さは、ペアで表す。

```ts
type Pairs<T> = [T, T][];
```

時間の範囲は、開始と長さで表す。

```ts
// Don't: a comment holds the invariant
type TimeRange = { start: Date; end: Date }; // start <= end

// Do: a negative range can't be written; derive end when needed
type TimeRange = { start: Date; durationMs: number };
```

`durationMs`は、ただの数値のままにする。ブランドを付ける(「ブランド型」の節に従う)のは、長さを期待する場所に生の数値を渡しうる場合だけにし、反射的に付けない。不正な状態を構成できない表現を選び、その上に必要な読み方(`pairs.flat()`、`rangeEnd()`のヘルパー)を公開する。

## 最も単純な全域の型

すべてを強めない。`T[]`に対するすべての操作が全域なら、`T[]`のままにする。

```ts
const sum = (xs: number[]) => xs.reduce((a, b) => a + b, 0); // [] is 0, fine
```

緩い型のせいで、使う場所で嘘をつくことになるなら、強める。その兆候は、`!`、`arr[0] as T`、「決して起きないはず」のthrowである。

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

外部のデータは常に`unknown`である。使う前に絞り込む。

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

外部のソースには、RPCのペイロード、`JSON.parse`、`postMessage`、IPC、ファイルの内容、環境変数、データベースの結果がある。

## 手書きのガードより先にスキーマ

外部のデータのために、プロパティを1つずつ調べる型ガードを書く前に、リポジトリの実行時のスキーマのライブラリと、既存のスキーマを探す。検証は1つのスキーマに任せ、TypeScriptの型はそのスキーマから導く。互いにずれていきうるスキーマ、重複したインターフェース、ガードを、並べて保守しない。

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

失敗が想定内の分岐なら、`safeParse`を使う。リポジトリが別のスキーマのライブラリを使っているなら、それに相当する推論のヘルパーを使う。1つのガードのために、新しいスキーマのライブラリへの依存を足さない。この規則は、コードベースがすでに信頼しているスキーマの仕組みを優先する。

## `as`のキャストを使わない

`as`はどれも、実行時のクラッシュになりうる。キャストは、型システムが主張を検証した後でだけ行う。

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

型が先にある場合は、バリデーターに、それが証明する型を注釈として付ける。そうすると、型より少ないことしか証明しないバリデーターを、コンパイラーが拒む。下のオブジェクトから`name`を取り除くと、代入がコンパイルに失敗する。

```ts
type User = { id: string; name: string };

const userSchema: z.ZodType<User> = z.object({ id: z.string(), name: z.string() });
```

既存のコードから`as`を取り除くリファクタリングでは、TypeScriptが推論できない理由を特定する。

- 判別子がない: 判別子を足し、判別可能なユニオンに切り替える
- 元の型が広すぎる(たとえば`Record<string, unknown>`): 絞り込む
- 型のない境界: その形を決めているスキーマでパースする。スキーマがない場所でだけ、スキーマを足す。
- 本当に表現できない: ブランド型か`satisfies`を使う

## 絞り込みの優先順位

最もよいものから、最後の手段までの順に並べる。

1. 判別可能なユニオンのswitchかif。コンパイラーが自動で絞り込む。
2. `in`演算子。`"key" in obj`は、そのキーを含むバリアントに絞り込む。
3. `typeof`/`instanceof`。プリミティブとクラスのインスタンスに使う。
4. ユーザー定義の型ガード。上のものでは足りないときに使う。
5. `as`のキャスト。検証の後でだけ使う。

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

できるなら、判別子による絞り込みを選ぶ。

## 網羅性

defaultの分岐では、判別子を`never`型のローカル変数に代入する。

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

値を返すswitchではreturnの形を、文としてのswitchではvoidの形を使う。

## `as`より`satisfies`

`satisfies`は、リテラルの型を広げずに検証する。

```ts
// Don't. Widens, loses literal types.
const config = { theme: "dark", cols: 3 } as Config;

// Do. Validates AND preserves literal types.
const config = { theme: "dark", cols: 3 } satisfies Config;
// config.theme is "dark" (literal), not string
```

## 境界での検証

データが入ってくる場所で1回だけ検証する。内側では型を信頼する。`boundary-discipline`の原則のスキルを参照する。

- 通信の形式(proto、JSON-RPC): `ignoreUnknownFields`を付けてパースし、前方互換の変更で古いクライアントを壊さないようにする
- 永続化したJSON: バージョンを付けたblobにし、パースをtry/catchで囲む
- 呼び出しの連なりの奥深くで、検証をやり直さない

## スキーマから導く型

`.proto`、OpenAPIの仕様、GraphQLのスキーマ、データベースのマイグレーションがすでに形を定義しているなら、型を重複させず、生成された型から導く。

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

ホットパスでは使わない。フレームごとの描画、トークナイザー、パーサーなど、割り当てのコストが問題になる密なループの中のものすべてが当たる。
