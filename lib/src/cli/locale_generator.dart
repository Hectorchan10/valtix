import 'dart:convert';
import 'dart:io';

class ValtixLocaleGenerator {
  const ValtixLocaleGenerator();

  /// Generates `built_in_messages.dart` from JSON files in [localesDir].
  bool generate({required Directory localesDir, required File outputFile}) {
    if (!localesDir.existsSync()) return false;
    final files =
        localesDir
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.json'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));

    final locales = <String, Map<String, String>>{};
    for (final file in files) {
      final name = file.uri.pathSegments.last;
      final locale = name.substring(0, name.length - '.json'.length);
      final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final map = <String, String>{};
      for (final entry in json.entries) {
        if (entry.value is String) map[entry.key] = entry.value as String;
      }
      locales[locale] = map;
    }

    final buffer = StringBuffer();
    buffer.writeln("import 'messages.dart';");
    buffer.writeln();
    buffer.writeln("/// Built-in locale message bundles shipped with Valtix.");
    buffer.writeln('///');
    buffer.writeln(
      '/// Source of truth: JSON files in `assets/locales/` (fallback: `lib/src/localization/locales/`).',
    );
    buffer.writeln('/// Regenerate with: `dart run valtix prepare`.');
    buffer.writeln('class ValtixBuiltInMessages {');
    buffer.writeln('  const ValtixBuiltInMessages._();');
    buffer.writeln();

    for (final entry in locales.entries) {
      buffer.writeln('  static const ${entry.key} = ValtixMessages({');
      for (final msg in entry.value.entries) {
        buffer.writeln("    '${_escape(msg.key)}': '${_escape(msg.value)}',");
      }
      buffer.writeln("  }, locale: '${entry.key}');");
      buffer.writeln();
    }

    buffer.writeln('  static final Map<String, ValtixMessages> locales = {');
    for (final locale in locales.keys) {
      buffer.writeln("    '$locale': $locale,");
    }
    buffer.writeln('  };');
    buffer.writeln();
    buffer.writeln(
      '  /// Returns built-in messages for [locale], or `null` if not bundled.',
    );
    buffer.writeln(
      '  static ValtixMessages? forLocale(String locale) => locales[locale];',
    );
    buffer.writeln('}');

    final next = buffer.toString();
    if (outputFile.existsSync() && outputFile.readAsStringSync() == next) {
      return false;
    }
    outputFile.writeAsStringSync(next);
    // Best-effort formatting.
    try {
      Process.runSync('dart', ['format', outputFile.path]);
    } catch (_) {}
    return true;
  }

  String _escape(String value) {
    return value
        .replaceAll('\\', r'\\')
        .replaceAll("'", r"\'")
        .replaceAll('\n', r'\n')
        .replaceAll('\r', r'\r')
        .replaceAll('\t', r'\t')
        .replaceAll(r'$', r'\$');
  }
}
