import 'package:build/build.dart';
import 'package:source_gen/source_gen.dart';

import 'src/generator/valtix_generator.dart';

/// Builder factory for Valtix code generation.
Builder valtixBuilder(BuilderOptions options) {
  return PartBuilder([ValtixGenerator()], '.valtix.dart');
}
