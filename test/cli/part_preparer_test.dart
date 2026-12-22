import 'dart:io';

import 'package:test/test.dart';
import 'package:valtix/src/cli/part_preparer.dart';

void main() {
  group('ValtixPartPreparer', () {
    late Directory tempDir;
    const preparer = ValtixPartPreparer();

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('valtix_prepare_');
    });

    tearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    File write(String name, String content) {
      final file = File('${tempDir.path}/$name');
      file.writeAsStringSync(content);
      return file;
    }

    test('inserts part directive for @Valtix model without part', () {
      final file = write('register_data.dart', """
import 'package:valtix/valtix.dart';

@Valtix()
class RegisterData {
  final String name;
  const RegisterData({required this.name});
}
""");

      final result = preparer.prepareFile(file);
      expect(result, isNotNull);
      expect(result!.changed, isTrue);
      final content = file.readAsStringSync();
      expect(content, contains("part 'register_data.valtix.dart';"));
    });

    test('does not duplicate existing part directive', () {
      final file = write('user.dart', """
import 'package:valtix/valtix.dart';

part 'user.valtix.dart';

@Valtix()
class User {
  final String name;
  const User({required this.name});
}
""");

      final result = preparer.prepareFile(file);
      expect(result, isNotNull);
      expect(result!.changed, isFalse);
      expect(
        "part 'user.valtix.dart';".allMatches(file.readAsStringSync()).length,
        1,
      );
    });

    test('does not modify files without @Valtix', () {
      final file = write('plain.dart', '''
class Plain {
  final String name;
  const Plain(this.name);
}
''');
      final original = file.readAsStringSync();
      final result = preparer.prepareFile(file);
      expect(result, isNull);
      expect(file.readAsStringSync(), original);
    });

    test('reports conflict when different valtix part exists', () {
      final file = write('renamed.dart', """
import 'package:valtix/valtix.dart';

part 'old_name.valtix.dart';

@Valtix()
class Renamed {
  final String name;
  const Renamed({required this.name});
}
""");

      final result = preparer.prepareFile(file);
      expect(result, isNotNull);
      expect(result!.changed, isFalse);
      expect(result.message, contains('conflict'));
    });

    test('dry run does not write file', () {
      final file = write('dry.dart', """
import 'package:valtix/valtix.dart';

@Valtix()
class Dry {
  final String name;
  const Dry({required this.name});
}
""");
      final original = file.readAsStringSync();
      final result = preparer.prepareFile(file, dryRun: true);
      expect(result, isNotNull);
      expect(result!.changed, isTrue);
      expect(file.readAsStringSync(), original);
    });
  });
}
