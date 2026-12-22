# Contributing to Valtix

Thanks for your interest in contributing.

## Setup

```bash
git clone <repository-url>
cd valtix
dart pub get
```

## Development workflow

1. Create a branch for your change.
2. Make your changes.
3. If you change annotated models or generator behavior, regenerate code:

```bash
dart run valtix generate
```

4. Run checks before opening a pull request:

```bash
dart format .
dart analyze
dart test
```

## Project structure

- `lib/src/annotations/` — public annotations (`@Valtix`, `@Validate`)
- `lib/src/rules/` — built-in validation rules
- `lib/src/engine/` — validation engine and options
- `lib/src/results/` — validation result/error types
- `lib/src/localization/` — message resolution and built-in locales
- `lib/src/generator/` — code generator (`build_runner` / `source_gen`)
- `lib/src/cli/` — CLI implementation
- `test/` — tests

## Guidelines

- Keep the API simple and typed.
- Do not use runtime reflection.
- Add or update tests for behavior changes.
- Do not manually edit generated `*.valtix.dart` files.
- Keep documentation aligned with the actual API.

## Reporting issues

When reporting a bug, include:

- Dart/Flutter version
- A minimal reproducible example
- Expected behavior
- Actual behavior
- Error output (if any)
