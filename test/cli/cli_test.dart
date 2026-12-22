import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:valtix/src/cli/cli_runner.dart';

class _StringSink implements IOSink {
  final StringBuffer buffer = StringBuffer();
  @override
  Encoding encoding = utf8;
  @override
  void add(List<int> data) => buffer.write(utf8.decode(data));
  @override
  void addError(Object error, [StackTrace? stackTrace]) {}
  @override
  Future addStream(Stream<List<int>> stream) async {
    await for (final chunk in stream) {
      add(chunk);
    }
  }

  @override
  Future close() async {}
  @override
  Future get done async {}
  @override
  Future flush() async {}
  @override
  void write(Object? object) => buffer.write(object);
  @override
  void writeAll(Iterable objects, [String separator = '']) =>
      buffer.writeAll(objects, separator);
  @override
  void writeCharCode(int charCode) => buffer.writeCharCode(charCode);
  @override
  void writeln([Object? object = '']) => buffer.writeln(object);
}

void main() {
  Future<({int code, String out, String err})> runCli(
    List<String> args, {
    String? workingDir,
  }) async {
    final out = _StringSink();
    final err = _StringSink();
    final code = await runValtixCli(
      args,
      workingDirectory: workingDir ?? Directory.current.path,
      out: out,
      err: err,
    );
    return (code: code, out: out.buffer.toString(), err: err.buffer.toString());
  }

  group('Valtix CLI', () {
    test('help command prints usage and exits 0', () async {
      final result = await runCli(['help']);
      expect(result.code, 0);
      expect(result.out, contains('Valtix CLI'));
      expect(result.out, contains('prepare'));
      expect(result.out, contains('generate'));
      expect(result.out, contains('check'));
      expect(result.out, contains('watch'));
    });

    test('--help works', () async {
      final result = await runCli(['--help']);
      expect(result.code, 0);
      expect(result.out, contains('Usage:'));
    });

    test('unknown command returns exit code 64', () async {
      final result = await runCli(['nope']);
      expect(result.code, 64);
      expect(result.err, contains('Unknown command'));
    });

    test('unknown argument returns exit code 64', () async {
      final result = await runCli(['prepare', '--wat']);
      expect(result.code, 64);
      expect(result.err, contains('Unknown argument'));
    });

    test('missing directory returns error', () async {
      final result = await runCli(['prepare', '--dir', 'no_such_dir']);
      expect(result.code, 64);
      expect(result.err, contains('Directory not found'));
    });

    test('prepare --dry-run does not modify files', () async {
      final temp = Directory.systemTemp.createTempSync('valtix_cli_');
      addTearDown(() => temp.deleteSync(recursive: true));
      final file = File('${temp.path}/user.dart');
      file.writeAsStringSync("""
import 'package:valtix/valtix.dart';

@Valtix()
class User {
  @Validate([Email()])
  final String email;
  const User({required this.email});
}
""");
      final before = file.readAsStringSync();
      final result = await runCli([
        'prepare',
        '--dry-run',
        '--dir',
        temp.path,
      ], workingDir: temp.path);
      expect(result.code, 0);
      expect(result.out, contains('WOULD ADD'));
      expect(file.readAsStringSync(), before);
    });

    test('prepare inserts missing part and is idempotent', () async {
      final temp = Directory.systemTemp.createTempSync('valtix_cli_');
      addTearDown(() => temp.deleteSync(recursive: true));
      final file = File('${temp.path}/user.dart');
      file.writeAsStringSync("""
import 'package:valtix/valtix.dart';

@Valtix()
class User {
  @Validate([Email()])
  final String email;
  const User({required this.email});
}
""");

      final first = await runCli([
        'prepare',
        '--dir',
        temp.path,
      ], workingDir: temp.path);
      expect(first.code, 0);
      final contentAfterFirst = file.readAsStringSync();
      expect(contentAfterFirst, contains("part 'user.valtix.dart';"));
      expect(
        "part 'user.valtix.dart';".allMatches(contentAfterFirst).length,
        1,
      );

      final second = await runCli([
        'prepare',
        '--dir',
        temp.path,
      ], workingDir: temp.path);
      expect(second.code, 0);
      expect(file.readAsStringSync(), contentAfterFirst);
      expect(second.out, contains('No part changes needed.'));
    });

    test(
      'check fails when generated file is missing and passes after creation',
      () async {
        final temp = Directory.systemTemp.createTempSync('valtix_cli_');
        addTearDown(() => temp.deleteSync(recursive: true));
        File('${temp.path}/user.dart').writeAsStringSync("""
import 'package:valtix/valtix.dart';

part 'user.valtix.dart';

@Valtix()
class User {
  @Validate([Email()])
  final String email;
  const User({required this.email});
}
""");

        final failing = await runCli([
          'check',
          '--dir',
          temp.path,
        ], workingDir: temp.path);
        expect(failing.code, 1);
        expect(
          (failing.out + failing.err),
          contains('Missing generated files'),
        );

        File('${temp.path}/user.valtix.dart')
            .writeAsStringSync('// GENERATED CODE - DO NOT MODIFY BY HAND\n');
        final passing = await runCli([
          'check',
          '--dir',
          temp.path,
        ], workingDir: temp.path);
        expect(passing.code, 0);
        expect(passing.out, contains('Check passed'));
      },
    );

    test('prepare reports conflict for wrong valtix part name', () async {
      final temp = Directory.systemTemp.createTempSync('valtix_cli_');
      addTearDown(() => temp.deleteSync(recursive: true));
      File('${temp.path}/renamed.dart').writeAsStringSync("""
import 'package:valtix/valtix.dart';

part 'old.valtix.dart';

@Valtix()
class Renamed {
  final String name;
  const Renamed({required this.name});
}
""");
      final result = await runCli([
        'prepare',
        '--dir',
        temp.path,
      ], workingDir: temp.path);
      expect(result.code, 2);
      expect(result.out, contains('CONFLICT'));
    });
  });
}
