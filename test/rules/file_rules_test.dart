import 'package:test/test.dart';
import 'package:valtix/valtix.dart';

void main() {
  group('File rule', () {
    const rule = File();

    test('passes for valid ValtixFile', () {
      final file = MemoryValtixFile(name: 'doc.pdf', bytes: [1, 2, 3]);
      expect(rule.validate(file), isTrue);
    });

    test('fails for non-file value', () {
      expect(rule.validate('not-a-file'), isFalse);
      expect(rule.validate(123), isFalse);
    });

    test('fails for empty file name', () {
      final file = MemoryValtixFile(name: '', bytes: [1]);
      expect(rule.validate(file), isFalse);
    });

    test('skips null', () {
      expect(rule.validate(null), isTrue);
    });
  });

  group('Mimes / Extensions / Mimetypes', () {
    test('Mimes allows listed extension', () {
      final file = MemoryValtixFile(name: 'photo.JPG', bytes: [1, 2, 3]);
      expect(const Mimes(['jpg', 'png']).validate(file), isTrue);
    });

    test('Mimes rejects missing extension', () {
      final file = MemoryValtixFile(name: 'photo', bytes: [1, 2, 3]);
      expect(const Mimes(['jpg', 'png']).validate(file), isFalse);
    });

    test('Mimes rejects disallowed extension', () {
      final file = MemoryValtixFile(name: 'photo.gif', bytes: [1, 2, 3]);
      expect(const Mimes(['jpg', 'png']).validate(file), isFalse);
    });

    test('Extensions allows listed extension', () {
      final file = MemoryValtixFile(name: 'doc.PDF', bytes: [1]);
      expect(const Extensions(['pdf']).validate(file), isTrue);
    });

    test('Extensions rejects disallowed extension', () {
      final file = MemoryValtixFile(name: 'doc.exe', bytes: [1]);
      expect(const Extensions(['pdf']).validate(file), isFalse);
    });

    test('Mimetypes allows declared mime type', () {
      final file = MemoryValtixFile(
        name: 'doc.bin',
        bytes: [1],
        mimeType: 'application/pdf',
      );
      expect(const Mimetypes(['application/pdf']).validate(file), isTrue);
    });

    test('Mimetypes supports wildcards', () {
      final file = MemoryValtixFile(
        name: 'photo.bin',
        bytes: [1],
        mimeType: 'image/png',
      );
      expect(const Mimetypes(['image/*']).validate(file), isTrue);
    });

    test('Mimetypes rejects missing/other mime', () {
      final file = MemoryValtixFile(name: 'doc.bin', bytes: [1]);
      expect(const Mimetypes(['application/pdf']).validate(file), isFalse);
      final file2 = MemoryValtixFile(
        name: 'doc.bin',
        bytes: [1],
        mimeType: 'text/plain',
      );
      expect(const Mimetypes(['application/pdf']).validate(file2), isFalse);
    });
  });

  group('File size rules', () {
    test('MaxFileSize default uses MB', () {
      final ok = MemoryValtixFile(
        name: 'a.bin',
        bytes: List.filled(1024 * 1024, 0),
      );
      final big = MemoryValtixFile(
        name: 'a.bin',
        bytes: List.filled(1024 * 1024 + 1, 0),
      );
      expect(const MaxFileSize(1).validate(ok), isTrue);
      expect(const MaxFileSize(1).validate(big), isFalse);
    });

    test('MaxFileSize bytes/kilobytes constructors', () {
      final file = MemoryValtixFile(name: 'a.bin', bytes: List.filled(2048, 0));
      expect(const MaxFileSize.bytes(2048).validate(file), isTrue);
      expect(const MaxFileSize.bytes(2047).validate(file), isFalse);
      expect(const MaxFileSize.kilobytes(2).validate(file), isTrue);
      expect(const MaxFileSize.kilobytes(1).validate(file), isFalse);
    });

    test('MinFileSize validates minimum', () {
      final file = MemoryValtixFile(name: 'a.bin', bytes: List.filled(100, 0));
      expect(const MinFileSize.bytes(100).validate(file), isTrue);
      expect(const MinFileSize.bytes(101).validate(file), isFalse);
    });

    test('file rules skip null', () {
      expect(const MaxFileSize(1).validate(null), isTrue);
      expect(const MinFileSize.bytes(1).validate(null), isTrue);
    });
  });

  group('Image rule', () {
    test('accepts valid png by content', () async {
      final png = MemoryValtixFile(
        name: 'photo.png',
        bytes: const [137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13],
        mimeType: 'image/png',
      );
      expect(await const Image().validate(png), isTrue);
    });

    test('accepts valid jpeg by content', () async {
      final jpg = MemoryValtixFile(
        name: 'photo.jpg',
        bytes: const [0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10],
        mimeType: 'image/jpeg',
      );
      expect(await const Image().validate(jpg), isTrue);
    });

    test('rejects non-image content', () async {
      final fake = MemoryValtixFile(
        name: 'photo.png',
        bytes: const [0x25, 0x50, 0x44, 0x46, 0x2D], // %PDF-
        mimeType: 'image/png',
      );
      expect(await const Image().validate(fake), isFalse);
    });

    test('rejects spoofed extension/mime mismatch', () async {
      final fake = MemoryValtixFile(
        name: 'photo.png',
        bytes: const [0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10], // jpeg bytes
        mimeType: 'image/png',
      );
      expect(await const Image().validate(fake), isFalse);
    });

    test('rejects empty file', () async {
      final empty = MemoryValtixFile(name: 'photo.png', bytes: const []);
      expect(await const Image().validate(empty), isFalse);
    });

    test('allowedTypes restricts detected type', () async {
      final png = MemoryValtixFile(
        name: 'photo.png',
        bytes: const [137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13],
      );
      expect(await const Image(allowedTypes: ['png']).validate(png), isTrue);
      expect(await const Image(allowedTypes: ['jpeg']).validate(png), isFalse);
    });

    test('accepts svg when content looks like svg', () async {
      final svg = MemoryValtixFile(
        name: 'icon.svg',
        bytes: '<svg xmlns="http://www.w3.org/2000/svg"></svg>'.codeUnits,
        mimeType: 'image/svg+xml',
      );
      expect(await const Image().validate(svg), isTrue);
    });
  });

  group('ImageDimensions rule', () {
    test('validates png dimensions', () async {
      // Minimal PNG header + IHDR width=100 height=50
      final bytes = <int>[
        137, 80, 78, 71, 13, 10, 26, 10, // signature
        0, 0, 0, 13, // IHDR length
        73, 72, 68, 82, // IHDR
        0, 0, 0, 100, // width
        0, 0, 0, 50, // height
        8, 2, 0, 0, 0, // bit depth, color type, etc.
      ];
      final png = MemoryValtixFile(name: 'a.png', bytes: bytes);
      expect(
        await const ImageDimensions(minWidth: 100, minHeight: 50).validate(png),
        isTrue,
      );
      expect(
        await const ImageDimensions(width: 100, height: 50).validate(png),
        isTrue,
      );
      expect(await const ImageDimensions(maxWidth: 99).validate(png), isFalse);
      expect(await const ImageDimensions(minHeight: 51).validate(png), isFalse);
    });

    test('fails for non-image/unknown dimensions', () async {
      final file = MemoryValtixFile(name: 'a.bin', bytes: const [1, 2, 3, 4]);
      expect(await const ImageDimensions(minWidth: 1).validate(file), isFalse);
    });
  });

  group('Engine integration', () {
    test('required rejects null file field', () async {
      final result = await Valtix.validateFields([
        const FieldValidation(
          name: 'image',
          value: null,
          rules: [Required(), Image()],
        ),
      ]);
      expect(result.isValid, isFalse);
      expect(result.firstErrorFor('image'), contains('required'));
    });

    test('optional file field skips content rules on null', () async {
      final result = await Valtix.validateFields([
        const FieldValidation(
          name: 'document',
          value: null,
          rules: [
            File(),
            Mimes(['pdf']),
            MaxFileSize(10),
          ],
        ),
      ]);
      expect(result.isValid, isTrue);
    });

    test('sync validate throws for async image rule', () {
      final png = MemoryValtixFile(
        name: 'photo.png',
        bytes: const [137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13],
      );
      expect(
        () => Valtix.validateFieldsSync([
          FieldValidation(name: 'image', value: png, rules: const [Image()]),
        ]),
        throwsA(isA<StateError>()),
      );
    });
  });
}
