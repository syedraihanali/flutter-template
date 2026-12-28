/// Writes a new feature that works at once.
///
///     dart run tool/make_feature.dart notes --fields "title:text,note:text?"
///     dart run tool/make_feature.dart articles --kind online
///     dart run tool/make_feature.dart about --kind empty
///
/// The kinds:
///
/// - `stored`: records the user can change. They live in the database, work
///   without internet and sync with the server when there is one.
/// - `online`: a list and a page of the server. The last answer is shown
///   without internet.
/// - `empty`: one page.
///
/// The code is yours from then on. Guide: docs/architecture.md
library;

import 'src/feature_templates.dart';
import 'src/fields.dart';
import 'src/project.dart';

const _usage = '''
Usage: dart run tool/make_feature.dart <names>
  --kind         stored (default), online or empty
  --fields       name:type,... with the types text, int, double, bool, date and
                 a ? for "may be missing". Default: title:text
  --item         the word for one of them, when it is not just without the s
  --no-generate  only write files, do not create code''';

Future<void> main(List<String> args) async {
  final arguments = Arguments(
    args,
    usage: _usage,
    options: {'kind', 'fields', 'item'},
    flags: {'no-generate'},
  );
  final project = Project.current();
  final items = Name(arguments.single);
  final kind = arguments['kind'] ?? 'stored';
  final item = Name(
    arguments['item'] ??
        [
          ...items.words.take(items.words.length - 1),
          singular(items.words.last),
        ].join('_'),
  );
  if (kind != 'empty' && item.file == items.file) {
    stop('What is one of "${items.file}" called? Add --item <word>.');
  }
  final fields = Field.parse(arguments['fields'] ?? 'title:text');
  final template = switch (kind) {
    'stored' => StoredFeature(items, item, fields),
    'online' => OnlineFeature(items, item, fields),
    'empty' => EmptyFeature(items, item, fields),
    _ => stop('"$kind" is not a kind.\n\n$_usage'),
  };
  if (project.has(template.folder)) {
    stop('${template.folder} is already there.');
  }

  final files = template.files;
  for (final MapEntry(key: path, value: text) in files.entries) {
    project.write(
      path,
      sortImports(
        text.replaceAll('package:$templatePackage/', project.packagePrefix),
      ),
    );
  }
  template.routes.forEach(project.addRoute);
  project.addTexts(template.texts);
  final feature = 'features/${items.file}';
  if (template is StoredFeature) {
    project.addTable('$feature/data/${items.file}_table.dart', items.type);
  }
  project.addFeature(
    '$feature/${items.file}_feature.dart',
    '${items.type}Feature',
  );
  if (arguments.has('no-generate')) {
    await project.format();
  } else {
    await project.generate();
  }

  say();
  files.keys.forEach(good);
  say(
    '\nNext: choose an icon in ${items.file}_feature.dart and change the '
    'texts in ${Project.textsFile}.',
  );
  if (template is StoredFeature) {
    warn(
      'There is a new table. If the app is already in the stores, add 1 to '
      'schemaVersion and write a migration, see docs/database.md.',
    );
  }
}
