import 'package:analyzer/dart/constant/value.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/nullability_suffix.dart';
import 'package:build/build.dart';
import 'package:source_gen/source_gen.dart';

class ValtixGenerator extends Generator {
  static const _valtixChecker = TypeChecker.fromUrl(
    'package:valtix/src/annotations/valtix.dart#Valtix',
  );
  static const _validateChecker = TypeChecker.fromUrl(
    'package:valtix/src/annotations/validate.dart#Validate',
  );

  @override
  String generate(LibraryReader library, BuildStep buildStep) {
    final buffers = <String>[];

    for (final classElement in library.classes) {
      if (!_valtixChecker.hasAnnotationOf(classElement)) continue;
      buffers.add(_generateForClass(classElement));
    }

    return buffers.join('\n\n');
  }

  String _generateForClass(ClassElement classElement) {
    final className = classElement.displayName;
    final adapterName = '_\$${className}ValtixAdapter';

    final constructor =
        classElement.unnamedConstructor ??
        classElement.constructors.where((c) => !c.isFactory).firstOrNull;
    final requiredParams = <String>{};
    if (constructor != null) {
      for (final param in constructor.formalParameters) {
        if (param.isRequiredNamed || param.isRequiredPositional) {
          requiredParams.add(param.displayName);
        }
      }
    }

    final fields = classElement.fields
        .where((f) => f.isOriginDeclaration)
        .toList();
    final fieldEntries = <String>[];

    for (final field in fields) {
      if (field.isStatic) continue;
      final name = field.displayName;
      final validateAnn = _getValidateAnnotation(field);
      final isRequired =
          requiredParams.contains(name) &&
          field.type.nullabilitySuffix == NullabilitySuffix.none;
      if (validateAnn == null && !isRequired) continue;

      final rulesSource = validateAnn == null
          ? 'const <Rule>[]'
          : _rulesSource(validateAnn);
      final labelSource = validateAnn == null
          ? null
          : _labelSource(validateAnn);
      final labelExpr = labelSource == null ? '' : 'label: $labelSource,';

      final labelLine = labelExpr.isEmpty ? '' : '\n        $labelExpr';
      fieldEntries.add('''
      FieldValidation(
        name: '$name',
        value: model.$name,
        rules: $rulesSource,$labelLine
        isRequired: $isRequired,
      )''');
    }

    final fieldsList = fieldEntries.join(',\n');

    return '''
class $adapterName extends ValtixAdapter<$className> {
  const $adapterName();

  @override
  List<FieldValidation> fieldsOf($className model) {
    return <FieldValidation>[
$fieldsList
    ];
  }
}

const ${_lc(className)}ValtixAdapter = $adapterName();

/// Registers the generated [ValtixAdapter] for [$className].
///
/// This is optional. The generated extension methods do not require
/// registration, but `Valtix.validate<$className>(...)` does.
void register${className}ValtixAdapter() {
  Valtix.registerAdapter<$className>(${_lc(className)}ValtixAdapter);
}

extension ${className}ValtixValidation on $className {
  /// The validation schema for this instance (generated).
  List<FieldValidation> get \$valtixFields =>
      ${_lc(className)}ValtixAdapter.fieldsOf(this);

  /// Validates this instance using generated Valtix rules.
  Future<ValidationResult> validate({ValidationOptions? options}) {
    return Valtix.validateFields(\$valtixFields, options: options);
  }

  /// Synchronously validates this instance using generated Valtix rules.
  ///
  /// Throws [StateError] if any rule is async.
  ValidationResult validateSync({ValidationOptions? options}) {
    return Valtix.validateFieldsSync(\$valtixFields, options: options);
  }
}
''';
  }

  String _lc(String name) {
    if (name.isEmpty) return name;
    return name[0].toLowerCase() + name.substring(1);
  }

  ConstantReader? _getValidateAnnotation(FieldElement field) {
    final annotation = _validateChecker.firstAnnotationOf(field);
    if (annotation == null) return null;
    return ConstantReader(annotation);
  }

  String _rulesSource(ConstantReader validateAnn) {
    final rules = validateAnn.read('rules').listValue;
    if (rules.isEmpty) return 'const <Rule>[]';
    final items = rules.map(_dartObjectToSource).join(', ');
    return 'const <Rule>[$items]';
  }

  String? _labelSource(ConstantReader validateAnn) {
    final label = validateAnn.peek('label');
    if (label == null || label.isNull) return null;
    final value = label.stringValue;
    return _stringLiteral(value);
  }

  String _dartObjectToSource(DartObject dartObject) {
    final type = dartObject.type;
    if (type == null) {
      throw InvalidGenerationSourceError('Cannot resolve rule type.');
    }
    final typeName = type.getDisplayString();
    final revived = ConstantReader(dartObject).revive();
    final args = <String>[];
    for (final arg in revived.positionalArguments) {
      args.add(_literal(arg));
    }
    for (final entry in revived.namedArguments.entries) {
      args.add('${entry.key}: ${_literal(entry.value)}');
    }
    final accessor = revived.accessor.isNotEmpty ? '.${revived.accessor}' : '';
    return '$typeName$accessor(${args.join(', ')})';
  }

  String _literal(DartObject obj) {
    final reader = ConstantReader(obj);
    if (reader.isNull) return 'null';
    if (reader.isBool) return reader.boolValue.toString();
    if (reader.isInt) return reader.intValue.toString();
    if (reader.isDouble) return reader.doubleValue.toString();
    if (reader.isString) return _stringLiteral(reader.stringValue);
    if (reader.isList) {
      final items = reader.listValue.map(_literal).join(', ');
      return 'const <Object?>[$items]';
    }
    if (reader.isMap) {
      final entries = reader.mapValue.entries
          .map((e) {
            return '${_literal(e.key!)}: ${_literal(e.value!)}';
          })
          .join(', ');
      return 'const <Object?, Object?>{$entries}';
    }
    try {
      return _dartObjectToSource(obj);
    } catch (_) {
      final v = obj.toStringValue();
      if (v != null) return _stringLiteral(v);
      throw InvalidGenerationSourceError(
        'Unsupported const value in validation annotation: $obj',
      );
    }
  }

  String _stringLiteral(String value) {
    final escaped = value
        .replaceAll('\\', r'\\')
        .replaceAll("'", r"\'")
        .replaceAll('\n', r'\n')
        .replaceAll('\r', r'\r')
        .replaceAll('\t', r'\t')
        .replaceAll(r'$', r'\$');
    return "'$escaped'";
  }
}
