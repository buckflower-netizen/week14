---
name: effective-dart
description: >-
  Use this skill whenever writing, editing, refactoring, or vibe-coding Dart or
  Flutter code. Enforces official Effective Dart guidelines (Style,
  Documentation, Usage, Design) and displays a clear visual activation banner
  and verification checklist so the user can see the skill in action.
---

# Effective Dart Vibe-Coding Skill

Apply official **Effective Dart** guidelines whenever creating, modifying, or
refactoring Dart and Flutter code.

## 1. Visual Activation Indicator (Mandatory)

Whenever this skill is triggered, make its activation **immediately visible** to
the user:

1. **Top Banner**: Start your response with a clear visual callout banner:
   ```markdown
   > 🎯 **[Effective Dart Skill Active]** — Dart 공식 스타일·설계 가이드라인을 적용해 코드를 작성합니다.
   ```
2. **Live Focus (when multi-step)**: If calling `update_focus`, prefix the
   status with `[Effective Dart]`, e.g.:
   `[Effective Dart] Writing widget with Effective Dart rules`
3. **Completion Summary**: At the end of your response, include a compact
   verification badge/checklist showing what was checked:
   ```markdown
   ---
   ✅ **Effective Dart 적용 완료**: Style · Usage · Design · Docs · `analyze` 확인
   ```
   (Mark any unchecked item—such as `analyze` if skipped/blocked—clearly.)

## 2. Vibe-Coding Workflow

1. **Consult Reference Rules**: Before writing or refactoring non-trivial Dart
   code, review [effective-dart-rules.md](./references/effective-dart-rules.md)
   to ensure adherence to all four Effective Dart pillars.
2. **Write Idiomatic Dart**:
   - **Style**: `UpperCamelCase` for types/extensions, `lowerCamelCase` for
     members/variables/named parameters, `lowercase_with_underscores` for
     files/packages/libraries. Order imports (`dart:`, `package:`, relative).
   - **Usage**: Prefer `final` for locals that aren't reassigned, use `const`
     constructors/literals wherever possible, prefer collection literals
     (`[]`, `{}`), use interpolation (`'$a'`) instead of `+`, use tear-offs and
     `=>` for single-expression functions, and handle `null` safely without
     unnecessary `!`.
   - **Design**: Keep classes/widgets small and focused, prefer named parameters
     for optional or boolean flags, and avoid unnecessary getters/setters when
     a `final` field suffices.
   - **Documentation**: Add concise `///` doc comments on public APIs and
     non-obvious classes/functions, referencing identifiers with `[name]`.
3. **Verify with Tooling**:
   - Run `dart format .` (or on modified files) and `flutter analyze` /
     `dart analyze` after edits.
   - Fix all lints, warnings, and formatting issues before finishing.
