/// Brings a newer version of the template into this project.
///
///     dart run tool/update_core.dart --from https://github.com/<you>/flutter-template
///     dart run tool/update_core.dart --from ../flutter-template
///
/// It replaces the parts that belong to the template: `lib/core/`, `modules/`,
/// `tool/`, `docs/`, `test/core/` and `test/helpers/`. It adds the texts and
/// packages that the core uses and the project does not have. Your features, `lib/app/`, `lib/shared/` and the
/// settings of Android and iOS stay as they are.
///
/// So never change `lib/core/` in a project. What you need from it is a
/// setting, a provider that can be overridden, or a change of the template.
/// Guide: docs/upgrading.md
library;

import 'dart:io';

import 'src/project.dart';

const _usage = '''
Usage: dart run tool/update_core.dart --from <folder or git address>
  --branch  the branch of the template, default main
  --force   also replace files of the core that were changed here''';

/// These belong to the template.
const _folders = [
  'lib/core',
  'modules',
  'tool',
  'docs',
  'test/core',
  'test/helpers',
  '.agents/skills/app-architecture',
];

/// Remembers how the core looked when it came from the template.
const _stamp = 'lib/core/.template';

Future<void> main(List<String> args) async {
  final arguments = Arguments(
    args,
    usage: _usage,
    options: {'from', 'branch'},
    flags: {'force'},
  );
  final project = Project.current();
  final from = arguments.require('from');
  if (!project.isSaved) {
    stop(
      'There are changes that are not in git. Commit them first, then you '
      'can see and take back what this tool does.',
    );
  }

  final template = await _open(from, arguments['branch'] ?? 'main');
  final changed = _changedHere(project);
  if (changed.isNotEmpty && !arguments.has('force')) {
    changed.forEach(bad);
    stop(
      'These files of the core were changed in this project and would be '
      'lost. Move the changes into the template, or use --force.',
    );
  }

  for (final folder in _folders) {
    if (!template.has(folder)) continue;
    _replace(template, project, folder);
    good(folder);
  }
  writeStamp(project);
  _addTexts(template, project);
  await _addPackages(template, project);
  await project.generate();

  say('\nWhat is left:');
  say('  1. Look at the changes: git diff');
  say(
    '  2. Read docs/upgrading.md for steps that need you, such as a new '
    'version of the database.',
  );
  say('  3. dart run tool/check.dart');
}

Future<Project> _open(String from, String branch) async {
  if (Directory('$from/lib/core').existsSync()) return Project(from);
  final folder = Directory.systemTemp.createTempSync('template');
  final result = await Process.run('git', [
    'clone',
    '--depth=1',
    '--branch=$branch',
    '--',
    from,
    folder.path,
  ]);
  if (result.exitCode != 0) stop('Could not load $from:\n${result.stderr}');
  if (!Directory('${folder.path}/lib/core').existsSync()) {
    stop('$from is not this template.');
  }
  return Project(folder.path);
}

/// Copies a folder. Files of the core that the template does not have anymore
/// disappear. The other folders may hold files of this project.
void _replace(Project template, Project project, String folder) {
  final files = template.files(folder);
  if (folder == 'lib/core') {
    for (final old in project.files(folder)) {
      if (!files.contains(old)) project.file(old).deleteSync();
    }
  }
  for (final path in files) {
    final isTest = path.startsWith('test/') && path.endsWith('.dart');
    if (isTest) {
      project.write(
        path,
        sortImports(
          template
              .read(path)
              .replaceAll(template.packagePrefix, project.packagePrefix),
        ),
      );
    } else {
      final target = project.file(path)..parent.createSync(recursive: true);
      template.file(path).copySync(target.path);
    }
  }
}

/// Adds the texts the new core shows. The texts of features stay away, this
/// project may have deleted them.
void _addTexts(Project template, Project project) {
  final core = _code(template, 'lib/core');
  project.addTexts({
    for (final MapEntry(:key, :value)
        in template.readJson(Project.textsFile).entries)
      if (core.contains(RegExp('\\.${key.replaceFirst('@', '')}\\b')))
        key: value,
  });
}

/// Adds the packages the new core needs. It never lowers a version.
Future<void> _addPackages(Project template, Project project) async {
  final core = _code(template, 'lib/core');
  final tests = _code(template, 'test/core') + _code(template, 'test/helpers');
  final known = _packages(project);
  final added = <String>[];
  final others = <String>[];
  for (final MapEntry(key: name, value: version) in _packages(
    template,
  ).entries) {
    if (known.containsKey(name)) continue;
    if (core.contains('package:$name/')) {
      added.add('$name:$version');
    } else if (tests.contains('package:$name/')) {
      added.add('dev:$name:$version');
    } else {
      others.add(name);
    }
  }
  if (added.isNotEmpty) await project.run('flutter', ['pub', 'add', ...added]);
  if (others.isNotEmpty) {
    say('The template also has ${others.join(', ')}. The core works without.');
  }
}

String _code(Project project, String folder) => [
  for (final path in project.files(folder, ending: '.dart')) project.read(path),
].join('\n');

Map<String, String> _packages(Project project) => {
  for (final match in RegExp(
    r'^  (\w+): (\^\S+)$',
    multiLine: true,
  ).allMatches(project.read('pubspec.yaml')))
    match.group(1)!: match.group(2)!,
};

// Whether somebody changed the core in the project

/// Saves a checksum of every file of the core. `create_project` calls it too.
void writeStamp(Project project) => project.write(
  _stamp,
  [
    for (final path in _coreFiles(project))
      '${_checksum(project.read(path))} $path\n',
  ].join(),
);

List<String> _coreFiles(Project project) => [
  for (final path in project.files('lib/core', ending: '.dart'))
    if (!path.endsWith('.drift.dart')) path,
];

List<String> _changedHere(Project project) {
  if (!project.has(_stamp)) return const [];
  final now = {
    for (final path in _coreFiles(project)) path: _checksum(project.read(path)),
  };
  final before = {
    for (final line in project.read(_stamp).trim().split('\n'))
      if (line.split(' ') case [final sum, final path]) path: sum,
  };
  return [
    for (final MapEntry(key: path, value: sum) in now.entries)
      if (before[path] != sum) path,
  ];
}

/// Good enough to notice a change (FNV-1a), without a package.
String _checksum(String text) {
  var sum = 0x811c9dc5;
  for (final unit in text.replaceAll('\r\n', '\n').codeUnits) {
    sum = ((sum ^ unit) * 0x01000193) & 0xffffffff;
  }
  return sum.toRadixString(16).padLeft(8, '0');
}
