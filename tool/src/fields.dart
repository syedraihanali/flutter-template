/// The values of a record, for the tools that write Dart code.
library;

import 'dart:convert';

import 'project.dart';

enum FieldType { text, int, double, bool, date, object }

/// One value, such as `price:int` or `note:text?`.
final class Field {
  Field(
    String name, {
    required this.type,
    this.isNullable = false,
    this.isList = false,
    this.model,
    this._key,
  }) : _name = Name(name);

  /// Reads `title:text,price:int,dueAt:date?,tags:text[]`.
  static List<Field> parse(String text) => [
    for (final part in text.split(','))
      if (part.trim().isNotEmpty) _parseOne(part.trim()),
  ];

  static Field _parseOne(String text) {
    final [name, ...rest] = text.split(':');
    var type = rest.isEmpty ? 'text' : rest.first.trim();
    final isNullable = type.endsWith('?');
    if (isNullable) type = type.substring(0, type.length - 1);
    final isList = type.endsWith('[]');
    if (isList) type = type.substring(0, type.length - 2);
    final known = FieldType.values.asNameMap()[_otherNames[type] ?? type];
    if (known == null || known == FieldType.object) {
      stop('"$type" is not a type. Use text, int, double, bool or date.');
    }
    return Field(name, type: known, isNullable: isNullable, isList: isList);
  }

  static const Map<String, String> _otherNames = {
    'string': 'text',
    'String': 'text',
    'number': 'double',
    'num': 'double',
    'boolean': 'bool',
    'DateTime': 'date',
    'datetime': 'date',
  };

  final Name _name;
  final String? _key;
  final FieldType type;
  final bool isNullable;
  final bool isList;

  /// The class of an object.
  final ModelClass? model;

  String get name {
    final name = _name.variable;
    return _reserved.contains(name) ? '${name}Value' : name;
  }

  String get title => _name.title;

  /// The name in JSON.
  String get key => _key ?? _name.file;

  static const Set<String> _reserved = {
    'class', 'default', 'in', 'is', 'new', 'switch', 'case', 'continue', //
    'final',
    'const',
    'enum',
    'extends',
    'with',
    'var',
    'void',
    'null',
    'return',
  };

  String get _single => switch (type) {
    FieldType.text => 'String',
    FieldType.int => 'int',
    FieldType.double => 'double',
    FieldType.bool => 'bool',
    FieldType.date => 'DateTime',
    FieldType.object => model!.name.type,
  };

  /// A list is empty instead of null.
  bool get mayBeNull => isNullable && !isList;

  String get dartType =>
      isList ? 'List<$_single>' : '$_single${isNullable ? '?' : ''}';

  /// The parameter of the constructor.
  String get parameter => mayBeNull
      ? 'this.$name,'
      : isList
      ? 'this.$name = const [],'
      : 'required this.$name,';

  /// Reads the value from `json`.
  String get fromJson {
    if (isList) {
      return switch (type) {
        FieldType.text => "json.getStrings('$key')",
        FieldType.object => "json.getList('$key', $_single.fromJson)",
        FieldType.date =>
          "[for (final text in json.getStrings('$key')) DateTime.parse(text)]",
        _ => "[...?(json.at('$key') as List?)?.whereType<$_single>()]",
      };
    }
    final orNull = isNullable ? 'OrNull' : '';
    return switch (type) {
      FieldType.text => "json.getString$orNull('$key')",
      FieldType.int => "json.getInt$orNull('$key')",
      FieldType.double => "json.getDouble$orNull('$key')",
      FieldType.bool => "json.getBool$orNull('$key')",
      FieldType.date => "json.getDate$orNull('$key')",
      FieldType.object when isNullable =>
        "json.getObjectOrNull('$key', $_single.fromJson)",
      FieldType.object => "$_single.fromJson(json.getMap('$key'))",
    };
  }

  /// Writes the value of [owner], such as `note.dueAt`.
  String toJson([String owner = '']) {
    final value = owner.isEmpty ? name : '$owner.$name';
    final dot = mayBeNull ? '?.' : '.';
    if (isList) {
      return switch (type) {
        FieldType.date =>
          '[for (final date in $value) date.toUtc().toIso8601String()]',
        FieldType.object => '[for (final item in $value) item.toJson()]',
        _ => value,
      };
    }
    return switch (type) {
      FieldType.date => '$value${dot}toUtc().toIso8601String()',
      FieldType.object => '$value${dot}toJson()',
      _ => value,
    };
  }

  /// The value of an empty record.
  String get empty => switch (type) {
    _ when mayBeNull => 'null',
    _ when isList => 'const []',
    FieldType.text => "''",
    FieldType.int || FieldType.double => '0',
    FieldType.bool => 'false',
    FieldType.date => 'now',
    FieldType.object => stop('An object has no empty value'),
  };

  /// These would hide what a table needs to describe its columns.
  static const Set<String> _tableWords = {
    'text', 'integer', 'real', 'boolean', 'dateTime', 'blob', 'customType', //
    'id', 'createdAt', 'updatedAt', 'tableName', 'primaryKey',
  };

  /// A column of the database.
  String get column {
    if (isList || type == FieldType.object) {
      stop(
        '"$name": a table cannot hold a list. Use a second table, or a text '
        'column with JsonColumn, see docs/database.md.',
      );
    }
    if (_tableWords.contains(name)) {
      stop(
        'A table cannot have a field "$name". Use another word, such as '
        'note.',
      );
    }
    final (columnType, builder) = switch (type) {
      FieldType.text => ('TextColumn', 'text()'),
      FieldType.int => ('IntColumn', 'integer()'),
      FieldType.double => ('RealColumn', 'real()'),
      FieldType.bool => ('BoolColumn', 'boolean()'),
      _ => ('DateTimeColumn', 'dateTime()'),
    };
    final isSwitch = type == FieldType.bool && !isNullable;
    return '  $columnType get $name => $builder'
        '${isNullable ? '.nullable()' : ''}'
        '${isSwitch ? '.withDefault(const Constant(false))' : ''}();';
  }
}

/// A class for data from the server.
final class ModelClass {
  ModelClass(this.name, this.fields);

  /// Guesses the fields from an example. Objects inside of it become classes of
  /// their own.
  factory ModelClass.fromExample(Name name, Json example) => ModelClass(name, [
    for (final MapEntry(:key, :value) in example.entries)
      _guess(name, key, value),
  ]);

  final Name name;
  final List<Field> fields;

  static final RegExp _date = RegExp(r'^\d{4}-\d\d-\d\d([T ]\d\d:\d\d.*)?$');

  static Field _guess(Name owner, String key, Object? value) {
    final isList = value is List;
    final sample = isList ? value.firstOrNull : value;
    final type = switch (sample) {
      Map() => FieldType.object,
      bool() => FieldType.bool,
      int() => FieldType.int,
      double() => FieldType.double,
      final String text when _date.hasMatch(text) => FieldType.date,
      _ => FieldType.text,
    };
    return Field(
      key,
      key: key,
      type: type,
      isList: isList,
      // The example does not tell what it is, only that it may be missing.
      isNullable: !isList && value == null,
      model: sample is Map
          ? ModelClass.fromExample(
              Name(isList ? singular(key) : key),
              Json.from(sample),
            )
          : null,
    );
  }

  /// This class and the classes of its fields.
  List<ModelClass> get all => [
    this,
    for (final field in fields) ...?field.model?.all,
  ];

  String get code {
    final type = name.type;
    final fields = this.fields;
    bool isOptional(Field field) => field.mayBeNull || field.isList;
    final parameters = [
      ...fields.where((field) => !isOptional(field)),
      ...fields.where(isOptional),
    ];
    String lines(String Function(Field field) line) =>
        fields.map((field) => '    ${line(field)}\n').join();
    return '''
@immutable
final class $type {
  const $type({
${parameters.map((f) => '    ${f.parameter}\n').join()}  });

  factory $type.fromJson(Json json) => $type(
${lines((f) => '${f.name}: ${f.name == 'id' ? "json.requireString('${f.key}')" : f.fromJson},')}  );

${fields.map((f) => '  final ${f.dartType} ${f.name};\n').join()}
  Json toJson() => {
${lines((f) => "'${f.key}': ${f.toJson()},")}  };

${fields.any((f) => f.mayBeNull) ? '  /// A value that may be null is passed as a function: `() => null` removes it.\n' : ''}  $type copyWith({
${lines((f) => f.mayBeNull ? '${f.dartType} Function()? ${f.name},' : '${f.dartType}? ${f.name},')}  }) => $type(
${lines((f) => f.mayBeNull ? '${f.name}: ${f.name} == null ? this.${f.name} : ${f.name}(),' : '${f.name}: ${f.name} ?? this.${f.name},')}  );
}
''';
  }
}

/// `orders` to `order`, `categories` to `category`, `addresses` to `address`.
String singular(String word) {
  if (word.endsWith('ies') && word.length > 4) {
    return '${word.substring(0, word.length - 3)}y';
  }
  if (RegExp(r'(ss|x|ch|sh)es$').hasMatch(word)) {
    return word.substring(0, word.length - 2);
  }
  return word.endsWith('s') && !word.endsWith('ss')
      ? word.substring(0, word.length - 1)
      : word;
}

/// Reads an example answer. A list or `{"data": ...}` around it is taken away.
Json readExample(String text) {
  final Object? json;
  try {
    json = jsonDecode(text);
  } on FormatException catch (error) {
    stop('This is not JSON: ${error.message}');
  }
  var value = json;
  while (true) {
    switch (value) {
      case {'data': final Object inner} when inner is Map || inner is List:
        value = inner;
      case [final Object first, ...]:
        value = first;
      case final Map<Object?, Object?> map:
        return Json.from(map);
      default:
        stop('The example has to be an object, such as {"id": "1"}.');
    }
  }
}
