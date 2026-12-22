import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';

class ValtixPrepareResult {
  final String file;
  final bool changed;
  final String? partDirective;
  final String? message;

  const ValtixPrepareResult({
    required this.file,
    required this.changed,
    this.partDirective,
    this.message,
  });
}

class ValtixPartPreparer {
  const ValtixPartPreparer();

  /// Scans [root] for Dart files containing @Valtix models and ensures each
  /// file has the corresponding `part '*.valtix.dart';` directive.
  List<ValtixPrepareResult> prepareDirectory(
    Directory root, {
    bool recursive = true,
    bool dryRun = false,
  }) {
    final results = <ValtixPrepareResult>[];
    if (!root.existsSync()) return results;

    final entities =
        root
            .listSync(recursive: recursive)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'))
            .where((f) => !_isGeneratedFile(f.path))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));

    for (final file in entities) {
      final result = prepareFile(file, dryRun: dryRun);
      if (result != null) results.add(result);
    }
    return results;
  }

  ValtixPrepareResult? prepareFile(File file, {bool dryRun = false}) {
    final content = file.readAsStringSync();
    final parsed = parseString(
      content: content,
      path: file.path,
      throwIfDiagnostics: false,
    );
    if (parsed.errors.isNotEmpty) {
      return ValtixPrepareResult(
        file: file.path,
        changed: false,
        message: 'skipped: syntax errors',
      );
    }
    final unit = parsed.unit;

    // Never modify part files.
    final isPartFile = unit.directives.any((d) => d is PartOfDirective);
    if (isPartFile) return null;

    final valtixClasses = unit.declarations
        .whereType<ClassDeclaration>()
        .where(_hasValtixAnnotation)
        .toList();
    if (valtixClasses.isEmpty) return null;

    final fileName = file.uri.pathSegments.last;
    final baseName = fileName.substring(0, fileName.length - '.dart'.length);
    final partFile = '$baseName.valtix.dart';
    final partDirective = "part '$partFile';";

    if (_hasPartDirective(unit, partFile)) {
      return ValtixPrepareResult(
        file: file.path,
        changed: false,
        partDirective: partDirective,
        message: 'already present',
      );
    }

    // Safety: do not insert if another valtix part with different name exists.
    final existingValtixParts = unit.directives
        .whereType<PartDirective>()
        .map((d) => d.uri.stringValue)
        .whereType<String>()
        .where((u) => u.endsWith('.valtix.dart'))
        .toList();
    if (existingValtixParts.isNotEmpty) {
      return ValtixPrepareResult(
        file: file.path,
        changed: false,
        partDirective: partDirective,
        message:
            'conflict: file already has valtix part directive(s): ${existingValtixParts.join(', ')}',
      );
    }

    final updated = insertPartDirective(content, unit, partDirective);
    if (updated == content) {
      return ValtixPrepareResult(
        file: file.path,
        changed: false,
        partDirective: partDirective,
        message: 'no safe insertion point found',
      );
    }

    if (!dryRun) {
      file.writeAsStringSync(updated);
    }

    return ValtixPrepareResult(
      file: file.path,
      changed: true,
      partDirective: partDirective,
      message: dryRun ? 'would insert' : 'inserted',
    );
  }

  bool _isGeneratedFile(String path) {
    return path.endsWith('.g.dart') ||
        path.endsWith('.valtix.dart') ||
        path.endsWith('.freezed.dart') ||
        path.endsWith('.mocks.dart');
  }

  bool _hasValtixAnnotation(ClassDeclaration declaration) {
    for (final annotation in declaration.metadata) {
      final name = annotation.name.name;
      if (name == 'Valtix' || name.endsWith('.Valtix')) return true;
    }
    return false;
  }

  bool _hasPartDirective(CompilationUnit unit, String partFile) {
    for (final directive in unit.directives.whereType<PartDirective>()) {
      if (directive.uri.stringValue == partFile) return true;
    }
    return false;
  }

  /// Inserts [partDirective] in the correct position.
  String insertPartDirective(
    String content,
    CompilationUnit unit,
    String partDirective,
  ) {
    final directives = unit.directives;

    // 1. after last part
    PartDirective? lastPart;
    for (final d in directives.whereType<PartDirective>()) {
      lastPart = d;
    }
    if (lastPart != null) {
      return _insertAfterOffset(content, lastPart.end, '\n$partDirective');
    }

    // 2. after last import/export
    Directive? lastImportOrExport;
    for (final d in directives) {
      if (d is ImportDirective || d is ExportDirective) {
        lastImportOrExport = d;
      }
    }
    if (lastImportOrExport != null) {
      return _insertAfterOffset(
        content,
        lastImportOrExport.end,
        '\n\n$partDirective',
      );
    }

    // 3. after library
    LibraryDirective? library;
    for (final d in directives.whereType<LibraryDirective>()) {
      library = d;
    }
    if (library != null) {
      return _insertAfterOffset(content, library.end, '\n\n$partDirective');
    }

    // 4. before first declaration or at start
    if (unit.declarations.isNotEmpty) {
      final offset = unit.declarations.first.offset;
      final prefix = content.substring(0, offset);
      final suffix = content.substring(offset);
      final sep = prefix.endsWith('\n') ? '\n' : '\n\n';
      return '$prefix$sep$partDirective\n\n$suffix';
    }

    if (content.endsWith('\n')) return '$content\n$partDirective\n';
    return '$content\n\n$partDirective\n';
  }

  String _insertAfterOffset(String content, int offset, String insertion) {
    return content.substring(0, offset) + insertion + content.substring(offset);
  }
}
