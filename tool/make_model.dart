/// Writes a class for data from the server.
///
///     dart run tool/make_model.dart Product --feature shop \
///         --fields "id:text,name:text,price:int,soldAt:date?,tags:text[]"
///
/// Or from an example of the server, objects inside become classes too:
///
///     dart run tool/make_model.dart Product --feature shop --example answer.json
///
/// A value that is always there gets a plain type and an empty default when the
/// server forgets it. Mark values that may be missing with `?`.
library;

import 'dart:io';

import 'src/fields.dart';
import 'src/project.dart';

const _usage = '''
Usage: dart run tool/make_model.dart <Name> (--fields LIST | --example FILE)
  --fields    name:type,... with the types text, int, double, bool, date,
              a ? for "may be missing" and [] for a list
  --example   a file with an answer of the server (JSON)
  --feature   the feature it belongs to, otherwise lib/shared/model/''';

Future<void> main(List<String> args) async {
  final arguments = Arguments(
    args,
    usage: _usage,
    options: {'fields', 'example', 'feature'},
  );
  final project = Project.current();
  final name = Name(arguments.single);
  final model = switch ((arguments['fields'], arguments['example'])) {
    (final fields?, null) => ModelClass(name, Field.parse(fields)),
    (null, final path?) => ModelClass.fromExample(
      name,
      readExample(File(path).readAsStringSync()),
    ),
    _ => stop('Give either --fields or --example.\n\n$_usage'),
  };

  final feature = arguments['feature'];
  if (feature != null && !project.has('lib/features/$feature')) {
    stop('There is no feature "$feature" in lib/features/.');
  }
  final folder = feature == null
      ? 'lib/shared/model'
      : 'lib/features/$feature/model';
  final path = '$folder/${name.file}.dart';
  if (project.has(path)) stop('$path is already there.');
  final up = feature == null ? '../..' : '../../..';
  project.write(path, '''
import '$up/core/core.dart';

${model.all.map((part) => part.code).join('\n')}''');
  await project.run('dart', ['format', path]);
  good('Wrote $path');
}
