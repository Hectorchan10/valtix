# Valtix

Typed, annotation-driven validation for Dart and Flutter with code generation.

```dart
import 'package:valtix/valtix.dart';

part 'user.valtix.dart';

@Valtix()
class User {
  @Validate([Required(), Min(3), Max(50)])
  final String name;

  @Validate([Required(), Email()])
  final String email;

  const User({required this.name, required this.email});
}

Future<void> main() async {
  final result = await const User(
    name: 'Daniel',
    email: 'daniel@example.com',
  ).validate();

  print(result.isValid); // true
  print(result.errors);  // {}
}
```
