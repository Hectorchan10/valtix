# Valtix

**Typed, annotation-driven validation for Dart and Flutter — powered by code generation.**

[![pub package](https://img.shields.io/pub/v/valtix.svg)](https://pub.dev/packages/valtix)
[![Dart SDK](https://img.shields.io/badge/dart-%5E3.13.0-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![License: BSD-3-Clause](https://img.shields.io/badge/license-BSD--3--Clause-blue.svg)](LICENSE)

Valtix lets you declare validation rules with annotations and generates type-safe `validate()` / `validateSync()` extensions for your models.

---

## Table of contents

- [Features](#features)
- [Installation](#installation)
- [Quick start](#quick-start)
- [Validation result](#validation-result)
- [Per-call options](#per-call-options)
- [Global configuration](#global-configuration)
- [Custom rules](#custom-rules)
- [Built-in rules](#built-in-rules)
- [CLI](#cli)
- [Notes](#notes)
- [License](#license)

## Features

- **Declarative rules** — define validation with `@Valtix()` + `@Validate([...])`
- **Generated API** — type-safe `validate()` and `validateSync()` extensions
- **Sync & async** — run synchronous rules only, or mix in async rules
- **Cross-field validation** — compare fields with `Same`, `Different`, and `Confirmed`
- **Localization** — built-in `en` and `es` messages, plus custom/global/per-field overrides
- **Flexible execution** — per-call options like `stopOnFirstError`, `only`, and `except`
- **Extensible** — create custom rules and register them in the rule registry

## Installation

```yaml
dependencies:
  valtix: ^0.1.1

dev_dependencies:
  build_runner: ^2.4.0
```

Then fetch dependencies:

```bash
dart pub get
```

## Quick start

**1. Annotate your model**

```dart
import 'package:valtix/valtix.dart';

part 'user.valtix.dart';

@Valtix()
class User {
  @Validate([Min(3), Max(50)])
  final String name;

  @Validate([Email()])
  final String email;

  const User({required this.name, required this.email});
}
```

**2. Generate the code**

```bash
dart run valtix generate
# or: dart run build_runner build --delete-conflicting-outputs
```

**3. Validate**

```dart
Future<void> main() async {
  final result = await const User(
    name: 'Daniel',
    email: 'daniel@example.com',
  ).validate();

  print(result.isValid); // true
  print(result.errors);  // {}
}
```

## Validation result

`validate()` returns a `ValidationResult` with everything you need to inspect failures:

```dart
final result = await user.validate();

result.isValid;                    // bool
result.hasErrors;                  // bool
result.errors;                     // Map<String, List<String>>
result.errorsFor('email');         // List<String>
result.firstErrorFor('email');     // String?
result.errorDetailsFor('email');   // List<ValidationError>
```

### Sync validation

Use `validateSync()` when all your rules are synchronous. It throws if an async rule is encountered.

```dart
final result = user.validateSync();
```

## Per-call options

Control how a single validation run behaves without changing global configuration:

```dart
await user.validate(
  options: const ValidationOptions(
    stopOnFirstError: true,
    only: ['email'],
    except: ['name'],
  ),
);
```

| Option | Type | Default | Behavior |
|---|---|---:|---|
| `stopOnFirstError` | `bool` | `false` | Stops at the first failing rule (no further rules/fields are evaluated). |
| `only` | `List<String>?` | `null` | Validates only the listed fields. |
| `except` | `List<String>?` | `null` | Skips the listed fields. |

> **Note:** If both `only` and `except` are set, both apply — `only` narrows the set and `except` excludes from it.

## Global configuration

Set defaults once at app startup:

```dart
Valtix.configure(
  locale: 'pt',
  messagesJson: jsonString, // works on all platforms (including web)
  // messagesPath: 'config/pt_messages.json', // Dart/Flutter IO only (not web)
  options: const ValidationOptions(stopOnFirstError: false),
);
```

- **`messagesJson`** — the recommended option for custom locales; works everywhere, including web/assets.
- **`messagesPath`** — optional, IO-only alternative (not supported on web).
- **`globalMessages`** — available for targeted per-key overrides.
- For custom locales, the JSON must include **all** built-in message keys (extra keys for custom rules are allowed).
- Per-call options take precedence over global defaults.
- Locale is configured globally via `Valtix.configure(locale: ...)`.

### Reset helpers

```dart
Valtix.resetMessages();  // messages/options
Valtix.resetAdapters();  // registered adapters
Valtix.resetRegistry();  // custom rule registry
Valtix.reset();          // all of the above
```

## Custom rules

Create a rule by extending `Rule` and implement `validate()`:

```dart
class StrongPassword extends Rule {
  const StrongPassword({super.message});

  @override
  String get name => 'strong_password';

  @override
  String get message => 'The :attribute field is too weak.';

  @override
  bool validate(Object? value, {RuleContext? context}) {
    if (value is! String) return false;
    return RegExp(r'[A-Z]').hasMatch(value) &&
        RegExp(r'[a-z]').hasMatch(value) &&
        RegExp(r'[0-9]').hasMatch(value);
  }
}
```

Use it directly in annotations:

```dart
@Validate([Min(8), StrongPassword()])
final String password;
```

> For async rules, return `Future<bool>` from `validate()` and call `validate()` (not `validateSync()`).

### Localizing a custom rule

Add the rule `name` as a key in your locale JSON (which must still include every built-in key):

```json
{
  "required": "O campo :attribute é obrigatório.",
  "email": "O campo :attribute deve ser um e-mail válido.",
  "strong_password": "O campo :attribute deve conter maiúscula, minúscula e número."
}
```

```dart
Valtix.configure(
  locale: 'pt',
  messagesPath: 'config/pt_messages.json',
);
```

For built-in locales (`en` / `es`), you can override a specific message with:

```dart
Valtix.configure(
  globalMessages: {'strong_password': '...'},
);
```

## Built-in rules

### Presence

| Rule | Description |
|---|---|
| `Required()` | Value must be present and non-empty (rejects `null`). |
| `Present()` | Field must be present in the input data. |
| `Filled()` | If present, the value must not be empty. |
| `Accepted()` | Value must be accepted (e.g. `true`, `1`, `"yes"`). |

### Strings

| Rule | Description |
|---|---|
| `Email()` | Must be a valid email address. |
| `Url()` | Must be a valid URL. |
| `Alpha()` | Letters only. |
| `AlphaNum()` | Letters and numbers only. |
| `AlphaDash()` | Letters, numbers, dashes, and underscores. |
| `Lowercase()` | Must be lowercase. |
| `Uppercase()` | Must be uppercase. |
| `StartsWith(prefix)` | Must start with the given prefix. |
| `EndsWith(suffix)` | Must end with the given suffix. |
| `Contains(needle)` | Must contain the given substring. |
| `Regex(pattern)` | Must match the given regular expression. |

### Numbers & size

| Rule | Description |
|---|---|
| `Min(n)` | Minimum numeric value / length / size. |
| `Max(n)` | Maximum numeric value / length / size. |
| `Between(min, max)` | Must be between `min` and `max`. |
| `Integer()` | Must be an integer. |
| `Numeric()` | Must be numeric. |
| `MultipleOf(factor)` | Must be a multiple of `factor`. |

### Comparisons

| Rule | Description |
|---|---|
| `Same(otherField)` | Must match another field's value. |
| `Different(otherField)` | Must differ from another field's value. |
| `Confirmed()` | Must match a confirmation field. |
| `InList(values)` | Must be one of the allowed values. |
| `NotIn(values)` | Must not be one of the disallowed values. |

### Formats

| Rule | Description |
|---|---|
| `Date()` | Must be a valid date. |
| `DateFormat(format)` | Must match the given date format. |
| `Uuid()` | Must be a valid UUID. |
| `Json()` | Must be a valid JSON string. |
| `Ip()` | Must be a valid IP address. |

### Files and images

File/image rules use `ValtixFile` (platform-agnostic). The core does not import `dart:io`.

| Rule | Description |
|---|---|
| `File()` | Value must resolve to a valid file. |
| `Image()` | Validates image by content signature (does not trust extension/MIME alone). |
| `Mimes([...])` | Allowed file extensions (e.g. `jpg`, `png`, `pdf`). |
| `Extensions([...])` | Allowed file extensions (explicit alias/style). |
| `Mimetypes([...])` | Allowed declared MIME types (supports wildcards like `image/*`). |
| `MaxFileSize(5)` | Max size in MB by default (`bytes`/`kilobytes`/`megabytes` constructors available). |
| `MinFileSize(1)` | Min size in MB by default (`bytes`/`kilobytes`/`megabytes` constructors available). |
| `ImageDimensions(...)` | Validates image dimensions (`minWidth`, `maxWidth`, `minHeight`, `maxHeight`, `width`, `height`). |
| `MaxWidth(n)` / `MinWidth(n)` | Max/min image width in pixels. |
| `MaxHeight(n)` / `MinHeight(n)` | Max/min image height in pixels. |
| `AspectRatio(ratio, tolerance: 0.01)` | Validates width/height ratio (e.g. `16/9`). |

Example:

```dart
@Valtix()
class CreateProduct {
  @Validate([Required(), Min(3), Max(100)])
  final String name;

  @Validate([
    Required(),
    Image(),
    Mimes(['jpg', 'jpeg', 'png', 'webp']),
    MaxFileSize(5),
  ])
  final ValtixFile image;

  @Validate([File(), Mimes(['pdf']), MaxFileSize.megabytes(10)])
  final ValtixFile? document;

  const CreateProduct({required this.name, required this.image, this.document});
}
```

Adapters:
- `MemoryValtixFile` works on all platforms (bytes in memory).
- `IoValtixFile.fromPath(...)` / `registerIoValtixFileAdapters()` for Dart/Flutter IO (conditional export; no `dart:io` in core).
- `ValtixFileResolver.register(...)` for custom/framework upload types.

Notes:
- `Image()` / dimension/aspect rules are async rules (use `validate()`).
- Declared MIME/extension can be spoofed; image validation inspects bytes.
- Supported image signature detection: JPEG, PNG, GIF, WebP, BMP, TIFF, ICO, AVIF, HEIC/HEIF, SVG (content-checked). Dimension parsing is implemented for common formats (PNG/JPEG/GIF/BMP/WEBP); unsupported dimension formats fail validation.
- Validation is not a malware/security scanner.

### Migration from 0.1.1

- Remove `Nullable()` usages. Use `T?` for optional fields and add `Required()` only when mandatory.
- Content rules skip `null` by default; presence rules run on `null`.
- Mark custom async rules with `isAsync => true` so `validateSync()` can detect them before execution.

> Built-in locales shipped with Valtix: `en`, `es`.

## CLI

Valtix includes a CLI to streamline code generation:

```bash
dart run valtix prepare   # add missing part directives
dart run valtix check     # verify parts/generated files
dart run valtix generate  # prepare + build_runner build
dart run valtix watch     # prepare + build_runner watch
```

| Command | What it does |
|---|---|
| `prepare` | Adds missing `part` directives required by the generator. |
| `check` | Verifies that parts and generated files are in place. |
| `generate` | Runs `prepare`, then `build_runner build`. |
| `watch` | Runs `prepare`, then `build_runner watch`. |

## Notes

- Do **not** manually edit `*.valtix.dart` files — they are generated.
- Non-nullable required constructor parameters are treated as required automatically.
- Content rules skip `null` values by default; use `Required()` when a field must be present/non-empty. Presence rules (`Required`, `Present`, `Filled`, `Accepted`) run when applicable.
- The generated extension is the primary API. A `registerXValtixAdapter()` helper is also generated for `Valtix.validate<X>(...)` usage.
- `Nullable()` was removed. Use Dart's nullable types (`String?`) for optional fields and `Required()` when the field is mandatory.

## License

[BSD 3-Clause](LICENSE) © 2026 Valtix contributors.
