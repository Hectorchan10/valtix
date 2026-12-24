## 0.1.1

## 0.1.0

- Initial release.
- Annotation-based validation API with `@Valtix()` and `@Validate()`.
- Generated model extensions (`validate()` / `validateSync()`) via `build_runner`/`source_gen`.
- Typed validation engine with sync and async rule support.
- Built-in validation rules (presence, size, string, number, comparison, and format rules).
- Custom rules with inline messages (`Rule` + `message:`).
- Cross-field validation through `RuleContext`.
- Configurable validation options (`ValidationOptions`: `locale`, `stopOnFirstError`, `only`, `except`).
- Localization support with built-in locales, global messages, and per-call locale selection.
- CLI commands: `prepare`, `generate`, `check`, `watch`.
