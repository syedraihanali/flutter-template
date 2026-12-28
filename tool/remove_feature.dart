/// Deletes a feature: its folder, its tests, its table, its routes and texts.
///
///     dart run tool/remove_feature.dart showcase gamification
///
/// Afterwards it shows every place that still uses the feature. Nothing is lost
/// as long as the project is in git.
library;

import 'dart:io';

import 'src/project.dart';

const _usage = '''
Usage: dart run tool/remove_feature.dart <name ...>
  --yes          do not ask
  --no-generate  only delete, do not create code''';

/// The app cannot start without these.
const _needed = {'home': 'It is the start page. Change it instead.'};

Future<void> main(List<String> args) async {
  final arguments = Arguments(
    args,
    usage: _usage,
    flags: {'yes', 'no-generate'},
  );
  final project = Project.current();
  if (arguments.rest.isEmpty) {
    say('Features: ${_features(project).join(', ')}\n\n$_usage');
    return;
  }
  for (final name in arguments.rest) {
    if (_needed[name] case final reason?) stop('$name: $reason');
    if (!_features(project).contains(name)) stop('There is no "$name".');
  }
  if (!project.isSaved) {
    warn(
      'There are changes that are not in git. After this they cannot be '
      'told apart from what the tool did.',
    );
  }
  if (!arguments.has('yes')) {
    stdout.write('Delete ${arguments.rest.join(', ')}? (y/n) ');
    if (stdin.readLineSync()?.trim().toLowerCase() != 'y') return;
  }

  final deleted = {
    for (final name in arguments.rest) name: _remove(project, name),
  };
  _removeUnused(project, deleted);
  if (arguments.has('no-generate')) return;
  await project.generate();
  final code = await project.run('flutter', ['analyze'], mayFail: true);
  code == 0
      ? good('Nothing uses it anymore')
      : warn('These places still use it. Change them, then you are done.');
}

List<String> _features(Project project) => [
  for (final item in project.folder('lib/features').listSync())
    if (item is Directory) nameOf(item),
]..sort();

/// Returns the code of the feature class, it tells which routes belong to it.
String _remove(Project project, String name) {
  final folder = 'lib/features/$name';

  // What the feature brought into lib/app
  final feature = project.read('$folder/${name}_feature.dart');
  final type = RegExp(r'class (\w+) extends AppFeature').firstMatch(feature);
  if (type == null) stop('$folder/${name}_feature.dart has no feature');
  project.removeFeature('features/$name/${name}_feature.dart', type.group(1)!);
  var hadTable = false;
  for (final path in project.files(folder, ending: '_table.dart')) {
    for (final table in RegExp(
      r'^class (\w+) extends Table',
      multiLine: true,
    ).allMatches(project.read(path))) {
      project.removeTable(path.substring('lib/'.length), table.group(1)!);
      hadTable = true;
    }
  }

  project.folder(folder).deleteSync(recursive: true);
  for (final path in [
    'test/features/${name}_test.dart',
    'test/features/$name',
  ]) {
    if (project.has(path)) {
      FileSystemEntity.isDirectorySync('${project.root}/$path')
          ? project.folder(path).deleteSync(recursive: true)
          : project.file(path).deleteSync();
    }
  }

  good('Deleted $name');
  if (hadTable) {
    warn(
      'It had a table. If the app is already in the stores, add 1 to '
      'schemaVersion and delete the table in the migration, see '
      'docs/database.md.',
    );
  }
  return feature;
}

/// Routes and texts that only the deleted features used.
void _removeUnused(Project project, Map<String, String> features) {
  final code = [
    for (final root in ['lib', 'test'])
      for (final path in project.files(root, ending: '.dart'))
        if (path != Project.routesFile &&
            !path.startsWith('lib/gen/') &&
            !path.endsWith('.drift.dart'))
          project.read(path),
  ].join('\n');
  final own = features.values.join('\n');
  project.edit(Project.routesFile, (text) {
    var result = text;
    for (final route in RegExp(
      r'^  static (?:const )?String (\w+).*?;\n',
      multiLine: true,
      dotAll: true,
    ).allMatches(text)) {
      final name = RegExp('Routes\\.${route.group(1)}\\b');
      if (own.contains(name) && !code.contains(name)) {
        result = result.replaceFirst(route.group(0)!, '');
      }
    }
    return result.replaceAll(RegExp('\\n{3,}'), '\n\n');
  });
  final prefixes = features.keys.map((name) => Name(name).variable).join('|');
  for (final path in project.files('lib/l10n', ending: '.arb')) {
    final texts = project.readJson(path);
    texts.removeWhere((key, _) {
      final id = key.startsWith('@') ? key.substring(1) : key;
      return RegExp('^($prefixes)(?=[A-Z])').hasMatch(id) &&
          !code.contains(RegExp('\\.$id\\b'));
    });
    project.writeTexts(path, texts);
  }
}
