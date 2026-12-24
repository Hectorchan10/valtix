import 'dart:io';

import 'package:test/test.dart';
import 'package:valtix/src/version.dart';

void main() {
  test('valtixVersion matches pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final match = RegExp(
      r'^version:\s*(.+)$',
      multiLine: true,
    ).firstMatch(pubspec);
    expect(match, isNotNull);
    expect(valtixVersion, match!.group(1)!.trim());
  });
}
