/// Adds a module: push messages, maps, calls, a shop and more.
///
///     dart run tool/add_module.dart            shows all modules
///     dart run tool/add_module.dart location   adds one, or several
///
/// It copies the files of `modules/<name>/` into the project, adds the packages
/// and changes the settings of Android and iOS. From then on the code is yours:
/// change it as you like. Guide: docs/modules.md
library;

import 'dart:convert';
import 'dart:io';

import 'src/native.dart';
import 'src/project.dart';

const _usage = '''
Usage: dart run tool/add_module.dart [name ...]
  --no-generate   only copy and change files, do not create code''';

Future<void> main(List<String> args) async {
  final arguments = Arguments(args, usage: _usage, flags: {'no-generate'});
  final project = Project.current();
  if (arguments.rest.isEmpty) return _showAll(project);

  final modules = _withRequired(project, arguments.rest);
  final missing = [
    for (final module in modules)
      if (!module.isInstalled) module,
  ];
  for (final module in modules) {
    if (module.isInstalled) good('${module.name} is already there');
  }
  if (missing.isEmpty) return;
  if (!project.isSaved) {
    warn(
      'There are changes that are not in git. Commit them next time, so you '
      'can see what a module changed.',
    );
  }

  for (final module in missing) {
    module.install();
    good('Copied ${module.name}');
  }
  final packages = {for (final module in missing) ...module.packages};
  if (packages.isNotEmpty) {
    await project.run('flutter', ['pub', 'add', ...packages]);
  }
  if (!arguments.has('no-generate')) await project.generate();

  for (final module in missing) {
    say('\n${module.title}: what is left to do');
    for (final (index, step) in module.steps.indexed) {
      say('  ${index + 1}. $step');
    }
  }
  if (missing.any((module) => module.hasTables)) {
    say();
    warn(
      'There is a new table. If the app is already in the stores, add 1 to '
      'schemaVersion and write a migration, see docs/database.md.',
    );
  }
  say('\nTry it: dart run tool/check.dart');
}

void _showAll(Project project) {
  final modules = _all(project);
  final width = modules
      .map((m) => m.name.length)
      .reduce((a, b) => a > b ? a : b);
  say('Modules (✓ is in this project):\n');
  for (final module in modules) {
    say(
      '${module.isInstalled ? '✓' : ' '} ${module.name.padRight(width)}  '
      '${module.description}',
    );
  }
  say('\n$_usage');
}

List<Module> _all(Project project) => [
  for (final item
      in project.folder('modules').listSync()
        ..sort((a, b) => a.path.compareTo(b.path)))
    if (item is Directory) Module(project, nameOf(item)),
];

/// The modules and what they need, the needed ones first.
List<Module> _withRequired(Project project, List<String> names) {
  final result = <String, Module>{};
  void add(String name) {
    if (result.containsKey(name)) return;
    final module = Module(project, name);
    module.requires.forEach(add);
    result[name] = module;
  }

  names.forEach(add);
  return result.values.toList();
}

/// A folder in `modules/`. `module.json` describes it, everything else is
/// copied to the same place in the project.
final class Module {
  Module(this._project, this.name) {
    if (!_project.has('$_folder/module.json')) {
      stop('There is no module "$name". See: dart run tool/add_module.dart');
    }
  }

  final Project _project;
  final String name;

  String get _folder => 'modules/$name';

  late final Json _json =
      jsonDecode(_project.read('$_folder/module.json')) as Json;

  String get title => _json['title'] as String;
  String get description => _json['description'] as String;
  List<String> get requires => _strings(_json, 'requires');
  List<String> get packages => _strings(_json, 'packages');
  List<String> get steps => _strings(_json, 'steps');
  bool get hasTables => _json.containsKey('tables');

  List<String> get _files => [
    for (final path in _project.files(_folder))
      if (path != '$_folder/module.json') path.substring(_folder.length + 1),
  ];

  bool get isInstalled =>
      _files.where((path) => path.startsWith('lib/')).any(_project.has);

  void install() {
    for (final path in _files) {
      if (path.endsWith('.dart')) {
        // The tests of a module are written for the template.
        _project.write(
          path,
          sortImports(
            _project
                .read('$_folder/$path')
                .replaceAll(
                  'package:$templatePackage/',
                  _project.packagePrefix,
                ),
          ),
        );
        continue;
      }
      final target = _project.file(path)..parent.createSync(recursive: true);
      _project.file('$_folder/$path').copySync(target.path);
    }
    if (_json['feature'] case {
      'import': final String import,
      'class': final String type,
    }) {
      _project.addFeature(import, type);
    }
    for (final table in (_json['tables'] as List? ?? const []).cast<Json>()) {
      _project.addTable(table['import'] as String, table['class'] as String);
    }
    _strings(_json, 'routes').forEach(_project.addRoute);
    _project.addTexts(_json['texts'] as Json? ?? {});
    changeAndroid(_project, _json['android'] as Json? ?? {});
    changeIos(_project, _json['ios'] as Json? ?? {});
  }

  static List<String> _strings(Json json, String key) =>
      (json[key] as List? ?? const []).cast();
}
