## 0.1.1

- Refactor and polish core validation API and engine internals.
- Improve localization/message resolution and loader behavior.
- Improve generated extensions and `build_runner`/CLI tooling flow.
- Add `valtix --version` and package version constant (`valtixVersion`).
- Improve CLI error handling when running `build_runner`.
- Refresh README and package documentation.
- Add/update agent skill (`skills/valtix-usage`).
- Add CI workflow (analyze, test, format, publish dry-run).
- Add/fix tests for CLI version and validation behavior.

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
