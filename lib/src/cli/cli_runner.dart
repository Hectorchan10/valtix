import 'dart:io';

import '../version.dart';
import 'locale_generator.dart';
import 'part_preparer.dart';

class ValtixCliResult {
  final int exitCode;
  const ValtixCliResult(this.exitCode);
}

Future<int> runValtixCli(
  List<String> args, {
  String? workingDirectory,
  IOSink? out,
  IOSink? err,
}) async {
  final stdoutSink = out ?? stdout;
  final stderrSink = err ?? stderr;
  final runner = _ValtixCli(
    args: args,
    workingDirectory: workingDirectory ?? Directory.current.path,
    out: stdoutSink,
    err: stderrSink,
  );
  return runner.run();
}

class _ValtixCli {
  final List<String> args;
  final String workingDirectory;
  final IOSink out;
  final IOSink err;
  _ValtixCli({
    required this.args,
    required this.workingDirectory,
    required this.out,
    required this.err,
  });

  Future<int> run() async {
    final command = args.isEmpty ? 'help' : args.first;
    final rest = args.length > 1 ? args.sublist(1) : <String>[];

    if (command == '--version' || command == '-v') {
      out.writeln('valtix $valtixVersion');
      return 0;
    }

    if (_hasHelp(rest) ||
        command == 'help' ||
        command == '--help' ||
        command == '-h') {
      _printHelp(
        command == 'help' ? (rest.isNotEmpty ? rest.first : null) : command,
      );
      return 0;
    }

    switch (command) {
      case 'prepare':
        return _cmdPrepare(rest);
      case 'generate':
      case 'build':
        return _cmdGenerate(rest);
      case 'check':
        return _cmdCheck(rest);
      case 'watch':
        return _cmdWatch(rest);
      default:
        err.writeln('Unknown command: $command');
        err.writeln('Run `dart run valtix help` for usage.');
        return 64;
    }
  }

  bool _hasHelp(List<String> args) =>
      args.contains('--help') || args.contains('-h');

  int _cmdPrepare(List<String> args) {
    final parsed = _parseArgs(args, allowBuildRunnerArgs: false);
    if (parsed.error != null) {
      err.writeln(parsed.error);
      return 64;
    }
    final result = _prepare(
      dirs: parsed.dirs,
      dryRun: parsed.dryRun,
      verbose: true,
    );
    if (result.hadConflict) return 2;
    if (result.hadIoError) return 1;
    return 0;
  }

  Future<int> _cmdGenerate(List<String> args) async {
    final parsed = _parseArgs(args, allowBuildRunnerArgs: true);
    if (parsed.error != null) {
      err.writeln(parsed.error);
      return 64;
    }
    final prep = _prepare(dirs: parsed.dirs, dryRun: false, verbose: true);
    if (prep.hadConflict || prep.hadIoError) return 2;
    final brArgs = <String>['build', ...parsed.passthrough];
    return _runBuildRunner(brArgs);
  }

  Future<int> _cmdCheck(List<String> args) async {
    final parsed = _parseArgs(args, allowBuildRunnerArgs: false);
    if (parsed.error != null) {
      err.writeln(parsed.error);
      return 64;
    }

    final prep = _prepare(dirs: parsed.dirs, dryRun: true, verbose: true);
    var ok = !prep.hadConflict && !prep.hadIoError;

    final missingGenerated = <String>[];
    final staleGenerated = <String>[];
    for (final dir in parsed.dirs) {
      final directory = Directory(_abs(dir));
      if (!directory.existsSync()) continue;
      for (final entity
          in directory.listSync(recursive: true).whereType<File>()) {
        if (!entity.path.endsWith('.dart') || _isGenerated(entity.path)) {
          continue;
        }
        final content = entity.readAsStringSync();
        final match = RegExp("part\\s+'([^']+\\.valtix\\.dart)'\\s*;")
            .firstMatch(content);
        if (match != null) {
          final partName = match.group(1)!;
          final partFile = File(_join(entity.parent.path, partName));
          if (!partFile.existsSync()) {
            missingGenerated.add('${entity.path} -> missing ${partFile.path}');
          } else {
            final srcM = entity.lastModifiedSync();
            final genM = partFile.lastModifiedSync();
            if (srcM.isAfter(genM)) {
              staleGenerated.add(
                '${entity.path} is newer than ${partFile.path}',
              );
            }
          }
        }
      }
    }

    if (missingGenerated.isNotEmpty) {
      ok = false;
      err.writeln('Missing generated files:');
      for (final m in missingGenerated) {
        err.writeln('  - $m');
      }
      err.writeln('Run `dart run valtix generate` to generate them.');
    }
    if (staleGenerated.isNotEmpty) {
      ok = false;
      err.writeln('Possibly stale generated files:');
      for (final m in staleGenerated) {
        err.writeln('  - $m');
      }
      err.writeln('Run `dart run valtix generate` to regenerate them.');
    }

    if (prep.changedCount > 0) {
      ok = false;
      err.writeln(
        'Some models are missing part directives. Run `dart run valtix prepare`.',
      );
    }

    if (ok) {
      out.writeln('Check passed.');
      return 0;
    }
    return 1;
  }

  Future<int> _cmdWatch(List<String> args) async {
    final parsed = _parseArgs(args, allowBuildRunnerArgs: true);
    if (parsed.error != null) {
      err.writeln(parsed.error);
      return 64;
    }
    final prep = _prepare(dirs: parsed.dirs, dryRun: false, verbose: true);
    if (prep.hadConflict || prep.hadIoError) return 2;
    _watchLocales();
    _watchSourceParts(parsed.dirs);
    final brArgs = <String>['watch', ...parsed.passthrough];
    return _runBuildRunner(brArgs);
  }

  _ParsedArgs _parseArgs(
    List<String> args, {
    required bool allowBuildRunnerArgs,
  }) {
    final dirs = <String>[];
    var dryRun = false;
    final passthrough = <String>[];

    for (var i = 0; i < args.length; i++) {
      final arg = args[i];
      if (arg == '--dry-run') {
        dryRun = true;
        continue;
      }
      if (arg == '--dir') {
        if (i + 1 >= args.length) {
          return const _ParsedArgs(
            dirs: [],
            dryRun: false,
            passthrough: [],
            error: 'Missing value for --dir.',
          );
        }
        dirs.add(args[++i]);
        continue;
      }
      if (arg.startsWith('--dir=')) {
        final value = arg.substring('--dir='.length);
        if (value.isEmpty) {
          return const _ParsedArgs(
            dirs: [],
            dryRun: false,
            passthrough: [],
            error: 'Missing value for --dir.',
          );
        }
        dirs.add(value);
        continue;
      }
      if (arg == '--help' || arg == '-h') continue;
      if (allowBuildRunnerArgs) {
        passthrough.add(arg);
        continue;
      }
      return _ParsedArgs(
        dirs: const [],
        dryRun: false,
        passthrough: const [],
        error: 'Unknown argument: $arg',
      );
    }

    final resolvedDirs = dirs.isEmpty ? _defaultDirs() : dirs;
    for (final dir in resolvedDirs) {
      if (!Directory(_abs(dir)).existsSync()) {
        return _ParsedArgs(
          dirs: resolvedDirs,
          dryRun: dryRun,
          passthrough: passthrough,
          error: 'Directory not found: $dir',
        );
      }
    }

    return _ParsedArgs(
      dirs: resolvedDirs,
      dryRun: dryRun,
      passthrough: passthrough,
    );
  }

  _PrepareSummary _prepare({
    required List<String> dirs,
    required bool dryRun,
    required bool verbose,
  }) {
    const preparer = ValtixPartPreparer();
    var changedCount = 0;
    var hadConflict = false;
    var hadIoError = false;

    _generateLocales(dryRun: dryRun);

    for (final dir in dirs) {
      final directory = Directory(_abs(dir));
      if (!directory.existsSync()) {
        err.writeln('Directory not found: $dir');
        hadIoError = true;
        continue;
      }
      List<ValtixPrepareResult> results;
      try {
        results = preparer.prepareDirectory(directory, dryRun: dryRun);
      } catch (e) {
        err.writeln('[ERROR] Failed to scan $dir: $e');
        hadIoError = true;
        continue;
      }

      for (final result in results) {
        final status = result.changed
            ? (dryRun ? 'WOULD ADD' : 'ADDED')
            : (result.message?.startsWith('conflict') == true
                  ? 'CONFLICT'
                  : (result.message?.startsWith('skipped: syntax errors') ==
                            true
                        ? 'ERROR'
                        : 'OK'));
        if (verbose ||
            result.changed ||
            status == 'CONFLICT' ||
            status == 'ERROR') {
          out.writeln(
            '[$status] ${result.file} -> ${result.partDirective ?? '-'}'
            '${result.message != null ? ' (${result.message})' : ''}',
          );
        }
        if (result.changed) changedCount++;
        if (status == 'CONFLICT') hadConflict = true;
        if (status == 'ERROR') hadIoError = true;
      }
    }

    if (verbose && changedCount == 0 && !hadConflict && !hadIoError) {
      out.writeln('No part changes needed.');
    }

    return _PrepareSummary(
      changedCount: changedCount,
      hadConflict: hadConflict,
      hadIoError: hadIoError,
    );
  }

  List<String> _defaultDirs() {
    final dirs = <String>[];
    for (final candidate in ['lib', 'test', 'example', 'bin']) {
      if (Directory(_abs(candidate)).existsSync()) dirs.add(candidate);
    }
    return dirs;
  }

  bool _isGenerated(String path) {
    return path.endsWith('.g.dart') ||
        path.endsWith('.valtix.dart') ||
        path.endsWith('.freezed.dart') ||
        path.endsWith('.mocks.dart');
  }

  String _join(String dir, String name) {
    if (dir.endsWith(Platform.pathSeparator)) return '$dir$name';
    return '$dir${Platform.pathSeparator}$name';
  }

  String _abs(String path) {
    if (path.startsWith('/') || RegExp(r'^[A-Za-z]:[\\/]').hasMatch(path)) {
      return path;
    }
    return '$workingDirectory${Platform.pathSeparator}$path';
  }

  Future<int> _runBuildRunner(List<String> args) async {
    out.writeln('\nRunning: dart run build_runner ${args.join(' ')}');
    try {
      final process = await Process.start(
        'dart',
        ['run', 'build_runner', ...args],
        mode: ProcessStartMode.inheritStdio,
        workingDirectory: workingDirectory,
      );
      return await process.exitCode;
    } on ProcessException catch (e) {
      err.writeln('Failed to run build_runner: ${e.message}');
      err.writeln('Make sure build_runner is installed in dev_dependencies.');
      return 1;
    }
  }

  Directory _localesDir() {
    final assets = Directory(_abs('assets/locales'));
    if (assets.existsSync()) return assets;
    return Directory(_abs('lib/src/localization/locales'));
  }

  void _watchLocales() {
    final localesDir = _localesDir();
    final output = File(_abs('lib/src/localization/built_in_messages.dart'));
    if (!localesDir.existsSync()) return;
    localesDir.watch(recursive: false).listen((event) {
      if (!event.path.endsWith('.json')) return;
      try {
        const generator = ValtixLocaleGenerator();
        final changed = generator.generate(
          localesDir: localesDir,
          outputFile: output,
        );
        if (changed) {
          out.writeln('[GENERATED] ${output.path} (from locale JSON change)');
        }
      } catch (e) {
        err.writeln('[ERROR] Failed to generate locales: $e');
      }
    });
  }

  void _generateLocales({required bool dryRun}) {
    final localesDir = _localesDir();
    final output = File(_abs('lib/src/localization/built_in_messages.dart'));
    if (!localesDir.existsSync()) return;
    if (dryRun) {
      out.writeln(
        '[DRY-RUN] would generate ${output.path} from ${localesDir.path}',
      );
      return;
    }
    const generator = ValtixLocaleGenerator();
    final changed = generator.generate(
      localesDir: localesDir,
      outputFile: output,
    );
    out.writeln('[${changed ? 'GENERATED' : 'OK'}] ${output.path}');
  }

  void _watchSourceParts(List<String> dirs) {
    const preparer = ValtixPartPreparer();
    for (final dir in dirs) {
      final directory = Directory(_abs(dir));
      if (!directory.existsSync()) continue;
      directory.watch(recursive: true).listen((event) {
        final path = event.path;
        if (!path.endsWith('.dart') || _isGenerated(path)) return;
        final file = File(path);
        if (!file.existsSync()) return;
        try {
          final result = preparer.prepareFile(file, dryRun: false);
          if (result != null && result.changed) {
            out.writeln('[ADDED] ${result.file} -> ${result.partDirective}');
          }
        } catch (_) {}
      });
    }
  }

  void _printHelp([String? command]) {
    final text = switch (command) {
      'prepare' =>
        '''Usage: dart run valtix prepare [--dry-run] [--dir <path>]...

Scans for @Valtix models and inserts missing `part '*.valtix.dart';` directives.
Does not modify generated files or duplicate existing parts.''',
      'generate' =>
        '''Usage: dart run valtix generate [--dir <path>]... [build_runner args...]

Prepares missing part directives, then runs `dart run build_runner build`.''',
      'build' =>
        '''Usage: dart run valtix build [--dir <path>]... [build_runner args...]

Alias of `generate`.''',
      'check' =>
        '''Usage: dart run valtix check [--dir <path>]...

Checks for missing part directives and missing generated .valtix.dart files.
Exits with code 1 when issues are found.''',
      'watch' =>
        '''Usage: dart run valtix watch [--dir <path>]... [build_runner args...]

Prepares missing part directives, watches source files to add parts for new @Valtix models, and runs build_runner watch.''',
      _ =>
        '''Valtix CLI

Usage:
  dart run valtix prepare  [--dry-run] [--dir <path>]
  dart run valtix generate [--dir <path>] [build_runner args...]
  dart run valtix check    [--dir <path>]
  dart run valtix watch    [--dir <path>] [build_runner args...]

Commands:
  prepare   Add missing part directives for @Valtix models.
  generate  Prepare parts, then run build_runner build.
  check     Verify parts/generated files are present.
  watch     Prepare parts, watch for new models, run build_runner watch.

Notes:
  - `build` is accepted as an alias of `generate`.
  - Does not modify files outside selected directories.
  - Does not duplicate or overwrite existing part directives.
  - build_runner is required for code generation.
''',
    };
    out.writeln(text);
  }
}

class _ParsedArgs {
  final List<String> dirs;
  final bool dryRun;
  final List<String> passthrough;
  final String? error;
  const _ParsedArgs({
    required this.dirs,
    required this.dryRun,
    required this.passthrough,
    this.error,
  });
}

class _PrepareSummary {
  final int changedCount;
  final bool hadConflict;
  final bool hadIoError;
  const _PrepareSummary({
    required this.changedCount,
    required this.hadConflict,
    required this.hadIoError,
  });
}
