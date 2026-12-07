# Effective Dart Reference Cheatsheet

## 1. Style

- **Identifiers**:
  - `UpperCamelCase`: classes, enums, typedefs, type parameters, extensions.
  - `lowerCamelCase`: variables, constants (`camelCase`, NOT `SCREAMING_CAPS`), functions, methods, named parameters.
  - `lowercase_with_underscores`: package names, directories, `.dart` file names, import prefixes.
  - Capitalize acronyms of 2+ letters like regular words (`HttpConnection`, `Id`, `UiState`), except 2-letter acronyms where both are uppercase if standard (`IO`, `DB` -> prefer `Id`, `Io` or follow Dart's `HttpRequest`, `Db` rule: 2-letter acronyms are capitalized like `IO` only when both letters are uppercase in `dart:io`, otherwise `Id`).
- **Imports**:
  - Group and sort alphabetically in three blocks separated by a blank line:
    1. `dart:` imports
    2. `package:` imports
    3. Relative imports
  - Do not use relative imports across `lib/` boundaries; use `package:` imports for `lib/` files from tests or external packages.
- **Formatting**:
  - Always format with `dart format`.
  - Keep lines under 80 characters.
  - Use curly braces `{}` for all flow-control statements (`if`, `else`, `for`, `while`), except single-line `if` with no `else` when idiomatic (prefer braces consistently).

## 2. Documentation

- Use `///` doc comments (not `/** ... */`) for public classes, methods, functions, and fields.
- Start with a concise single-sentence summary ending with a period.
- Separate the summary sentence from detailed paragraphs with a blank `///` line.
- Use square brackets (`[MyClass]`, `[myMethod]`) to link to in-scope identifiers.
- Prefer third-person verbs for functions/methods (*"Returns..."*, *"Creates..."*) and noun phrases for variables/properties (*"The current user's name."*).

## 3. Usage

- **Variables & Types**:
  - Prefer `final` over `var` for local variables that are never reassigned.
  - Omit redundant type annotations on local variables when the type is obvious from the initializer (`final items = <String>[];` or `final count = 0;`).
  - Annotate types on public APIs (parameters, return types, fields) when not inferred from a clear literal/constructor.
- **Null Safety**:
  - Avoid bang operator (`!`) unless null-invariance is guaranteed and obvious; prefer `?.`, `??`, `??=`, or local variable promotion.
  - Don't initialize nullable variables to `null` explicitly (`String? name;` instead of `String? name = null;`).
- **Strings & Collections**:
  - Use string interpolation (`'Hello, $name'`) instead of `'Hello, ' + name`.
  - Use collection literals (`[]`, `<String>[]`, `{}`, `<String, int>{}`) instead of `List.empty()` or `Map()`.
  - Prefer `.isEmpty` / `.isNotEmpty` over `.length == 0` / `.length > 0`.
  - Prefer `whereType<T>()` over `.where((e) => e is T).cast<T>()`.
  - Use `const` for constant collections and widgets whenever possible.
- **Functions & Methods**:
  - Use `=>` for simple single-expression functions/getters.
  - Use function tear-offs (`items.forEach(print)` or `items.map(parse).toList()`) instead of redundant lambdas (`(e) => parse(e)`).
  - Use initializing formals in constructors (`MyClass(this.name);`) and super parameters (`super.key`).
- **Error Handling & Async**:
  - Catch specific exception types with `on MyException catch (e)` rather than bare `catch (e)` when possible.
  - Use `rethrow` instead of `throw e` to preserve stack traces.
  - Prefer `async` / `await` over raw `.then()` chains.
  - Avoid `async` on functions that simply return a `Future` directly without `await`.

## 4. Design

- **Naming**:
  - Name booleans positively (`isEnabled`, `hasData`, `canEdit`) rather than negatively (`isNotDisabled`).
  - Avoid redundant type names in identifiers (`userName` not `userNameString`, `items` not `itemList`).
- **Classes & Members**:
  - Don't wrap a field in a trivial getter/setter pair; use a `final` field or public field directly.
  - Prefer `final` fields and immutable objects where practical.
  - Use `const` constructors when all fields are `final`.
- **Parameters**:
  - Use named parameters (`{required this.title, this.isActive = false}`) for boolean flags, optional settings, or functions with 3+ parameters.
  - Avoid positional boolean parameters.
