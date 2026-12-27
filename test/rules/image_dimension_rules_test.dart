import 'dart:async';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:valtix/valtix.dart';

class _ThrowingFile implements ValtixFile {
  @override
  String get name => 'broken.png';
  @override
  String? get mimeType => 'image/png';
  @override
  int get size => 10;
  @override
  Future<List<int>> readAsBytes() async => throw StateError('read failed');
  @override
  Future<List<int>> readHeader([int maxBytes = 64]) async =>
      throw StateError('read failed');
}

MemoryValtixFile _png({
  required int width,
  required int height,
  String name = 'a.png',
}) {
  final bytes = <int>[
    137, 80, 78, 71, 13, 10, 26, 10, // signature
    0, 0, 0, 13, // IHDR length
    73, 72, 68, 82, // IHDR
    (width >> 24) & 0xFF,
    (width >> 16) & 0xFF,
    (width >> 8) & 0xFF,
    width & 0xFF,
    (height >> 24) & 0xFF,
    (height >> 16) & 0xFF,
    (height >> 8) & 0xFF,
    height & 0xFF,
    8, 2, 0, 0, 0,
  ];
  return MemoryValtixFile(name: name, bytes: bytes, mimeType: 'image/png');
}

void main() {
  group('Image dimension rules', () {
    test('MaxWidth/MinWidth', () async {
      final img = _png(width: 100, height: 50);
      expect(await const MaxWidth(100).validate(img), isTrue);
      expect(await const MaxWidth(99).validate(img), isFalse);
      expect(await const MinWidth(100).validate(img), isTrue);
      expect(await const MinWidth(101).validate(img), isFalse);
    });

    test('MaxHeight/MinHeight', () async {
      final img = _png(width: 100, height: 50);
      expect(await const MaxHeight(50).validate(img), isTrue);
      expect(await const MaxHeight(49).validate(img), isFalse);
      expect(await const MinHeight(50).validate(img), isTrue);
      expect(await const MinHeight(51).validate(img), isFalse);
    });

    test('AspectRatio with tolerance', () async {
      final img = _png(width: 160, height: 90); // 16:9
      expect(await const AspectRatio(16 / 9).validate(img), isTrue);
      expect(await const AspectRatio(1.0).validate(img), isFalse);
      expect(
        await const AspectRatio(1.77, tolerance: 0.02).validate(img),
        isTrue,
      );
    });

    test('fails on corrupt/unknown dimensions', () async {
      final bad = MemoryValtixFile(
        name: 'x.png',
        bytes: const [137, 80, 78, 71, 0, 0],
        mimeType: 'image/png',
      );
      expect(await const MaxWidth(10).validate(bad), isFalse);
    });

    test('fails on read error', () async {
      expect(await const MaxHeight(10).validate(_ThrowingFile()), isFalse);
    });

    test('null is skipped', () async {
      expect(await const MinWidth(1).validate(null), isTrue);
      expect(await const AspectRatio(1).validate(null), isTrue);
    });
  });

  group('Image/file safety cases', () {
    test('PDF bytes pretending to be image are rejected', () async {
      final fake = MemoryValtixFile(
        name: 'photo.jpg',
        bytes: '%PDF-1.4 fake'.codeUnits,
        mimeType: 'image/jpeg',
      );
      expect(await const Image().validate(fake), isFalse);
    });

    test('corrupt image signature is rejected', () async {
      final corrupt = MemoryValtixFile(
        name: 'a.png',
        bytes: Uint8List.fromList([0, 1, 2, 3, 4, 5, 6, 7, 8]),
      );
      expect(await const Image().validate(corrupt), isFalse);
    });

    test(
      'oversized file fails MaxFileSize before image content checks are needed',
      () {
        final big = MemoryValtixFile(
          name: 'a.png',
          bytes: List.filled(6 * 1024 * 1024, 0),
        );
        expect(const MaxFileSize(5).validate(big), isFalse);
      },
    );
  });
}
