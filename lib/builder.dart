/// Builder factory for `build_runner`.
library;

import 'package:build/build.dart';
import 'package:source_gen/source_gen.dart';

import 'src/generator/valtix_generator.dart';

/// Creates the Valtix code generator builder.
Builder valtixBuilder(BuilderOptions options) {
  return PartBuilder([ValtixGenerator()], '.valtix.dart');
}
