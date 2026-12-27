---
name: valtix-usage
description: >-
  Use when building or modifying Dart/Flutter models validated with Valtix.
  Covers @Valtix/@Validate annotations, generated .valtix.dart extensions,
  ValidationOptions, all built-in rules, custom rules, localization, and the Valtix CLI.
---

# Valtix Usage

Use this skill when working with Valtix models, rules, generated files, or CLI.

## Model

```dart
import 'package:valtix/valtix.dart';

part 'user.valtix.dart';

@Valtix()
class User {
  @Validate([Min(3), Max(50)])
  final String name;

  @Validate([Email()])
  final String email;

  @Validate([Min(8, message: 'The password must have at least :min characters.')])
  final String password;

  const User({required this.name, required this.email, required this.password});
}
```

Notes:
- Do not manually edit `*.valtix.dart`.
- Add `part '<file>.valtix.dart';` or run `dart run valtix prepare`.
- Non-nullable required constructor params are auto-treated as required (do not write `Required()` for them).
- Optional/nullable Dart fields are not auto-required; use `Required()` only when you explicitly need the rule.
- Content rules skip `null` values by default; presence rules (`Required`, `Present`, `Filled`, `Accepted`) run on `null` when applicable.

## Generate / CLI

```bash
dart run valtix prepare   # add missing part directives
dart run valtix generate  # prepare + build_runner build
dart run valtix check     # verify parts/generated files
dart run valtix watch     # prepare + watch
```

Flags: `--dry-run` (prepare), `--dir <path>`.
`generate`/`watch` require `build_runner` in dev_dependencies.

## Validate

```dart
final result = await user.validate();
result.isValid;
result.errors; // Map<String, List<String>>
result.errorsFor('email');
result.firstErrorFor('email');
result.errorDetailsFor('email'); // ValidationError(attribute, rule, message, value, parameters)
```

Sync (only when all rules are sync): `user.validateSync()`.

Per-call options:

```dart
await user.validate(
  options: const ValidationOptions(
    stopOnFirstError: true,
    only: ['email'],
    except: ['name'],
  ),
);
```

- `stopOnFirstError`: stops at the first failing rule (no further rules/fields are evaluated).
- If both `only` and `except` are set: both apply (`only` narrows, `except` excludes).

## Built-in rules

All rules accept optional `message:`.

### Presence
- `Required()` — value must not be null/empty (strings/lists/maps: not empty).
- `Present()` — field must be present in input (uses `FieldValidation.isPresent`).
- `Filled()` — if present, value must not be empty.
- `Accepted()` — accepted truthy value (`true`, `1`, `'1'`, `'true'`, `'yes'`, `'on'`).

```dart
@Validate([Required()])
final String name;

@Validate([Min(18)]) // optional/nullable: null is allowed, non-null is validated
final int? age;
```

### Size / numeric
- `Min(num min)` — String: rune length >= min; num: value >= min; List/Map: length >= min.
- `Max(num max)` — same types, <= max.
- `Between(num min, num max)` — inclusive range (same type rules as Min/Max).
- `Integer()` — integer value.
- `Numeric()` — numeric value.
- `MultipleOf(num factor)` — numeric multiple.

```dart
@Validate([Min(3), Max(50)])
final String name;

@Validate([Integer(), Between(18, 99)])
final int age;
```

### Strings
- `Email()` — valid email format.
- `Url()` — valid URL.
- `Alpha()` — letters only.
- `AlphaNum()` — letters/numbers only.
- `AlphaDash()` — letters/numbers/dash/underscore.
- `Lowercase()` — lowercase string.
- `Uppercase()` — uppercase string.
- `StartsWith(String prefix)`.
- `EndsWith(String suffix)`.
- `Contains(String needle)`.
- `Regex(String pattern, {bool caseSensitive = true, bool multiLine = false, bool dotAll = false, bool unicode = false})`.

```dart
@Validate([Email()])
final String email;

@Validate([StartsWith('usr_')])
final String userId;
```

### Comparison / cross-field
- `Same(String field)` — must equal another field.
- `Different(String field)` — must differ from another field.
- `Confirmed()` — expects `<field>_confirmation` to match (e.g. `password` + `password_confirmation`).
- `In(List<Object?> allowed)` — value must be in allowed list.
- `NotIn(List<Object?> disallowed)` — value must not be in list.

```dart
@Validate([Same('email')])
final String emailConfirmation;

@Validate([Confirmed()])
final String password;

@Validate([In(['admin', 'user'])])
final String role;
```

### Format
- `Date()` — parseable date.
- `DateFormat(String format)` — matches date format.
- `Uuid()` — UUID.
- `Json()` — valid JSON string.
- `Ip()` / `Ip.v4()` / `Ip.v6()` — IP address.

```dart
@Validate([Uuid()])
final String id;

@Validate([Ip.v4()])
final String ip;
```

### Files / images
Use `ValtixFile` values (`MemoryValtixFile`, `IoValtixFile.fromPath()`, or custom adapters).
- `File()` — resolvable/valid file.
- `Image()` — validates image by content signature (async).
- `Mimes([...])` / `Extensions([...])` — allowed extensions.
- `Mimetypes([...])` — allowed declared MIME types.
- `MaxFileSize(5)` / `MinFileSize(1)` — default unit MB (`.bytes()/.kilobytes()/.megabytes()` available).
- `ImageDimensions(minWidth:..., maxWidth:..., minHeight:..., maxHeight:..., width:..., height:...)` (async).

```dart
@Validate([Required(), Image(), Mimes(['jpg', 'png']), MaxFileSize(5)])
final ValtixFile avatar;
```

## Custom rules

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

Use directly in annotations: `@Validate([Min(8), StrongPassword()])`.
For async rules, return `Future<bool>` (use `validate()` not `validateSync()`).

Localize the message in the locale JSON using the rule `name` as key (the JSON must still include all built-in keys):

```json
{
  "required": "O campo :attribute é obrigatório.",
  "strong_password": "O campo :attribute deve conter maiúscula, minúscula e número."
}
```

For built-in locales, override with `globalMessages: {'strong_password': '...'}`.

## Messages / localization

Priority: inline rule message > global message > locale translation > rule default.

```dart
Valtix.configure(
  locale: 'pt',
  messagesJson: jsonString, // web + IO
  // messagesPath: 'config/pt_messages.json', // solo IO (no web)
);
```

`messagesJson`/`messagesPath` (opcionales) cargan un JSON de idioma custom. El JSON debe incluir **todos** los mensajes built-in (puede incluir claves extra para reglas custom). `messagesPath` no está soportado en web. `globalMessages` sigue disponible para overrides puntuales.

La configuración de locale es global (por `Valtix.configure(locale: ...)`).

Placeholders: `:attribute`, `:min`, `:max`, `:other`, `:value`, and rule parameters.

Reset helpers: `Valtix.resetMessages()`, `Valtix.resetAdapters()`, `Valtix.resetRegistry()`, `Valtix.reset()`.

## Generated adapter registration

The generated extension is the primary API. Generated code also includes
`registerXValtixAdapter()` for the generic `Valtix.validate<X>(...)` path:

```dart
registerUserValtixAdapter();
final result = await Valtix.validate(user);
```
