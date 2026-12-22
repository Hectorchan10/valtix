import 'dart:io';

import 'package:valtix/src/cli/cli_runner.dart';

Future<void> main(List<String> args) async {
  exitCode = await runValtixCli(args);
}
