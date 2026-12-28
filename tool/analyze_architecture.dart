/// Checks the rules of docs/architecture.md that the analyzer does not know.
///
///     dart run tool/analyze_architecture.dart
///
/// A line that has a good reason gets a comment with the reason:
/// `// architecture: ok, <reason>` in the line above.
library;

import 'dart:io';

import 'src/project.dart';

void main(List<String> args) {
  Arguments(args, usage: 'Usage: dart run tool/analyze_architecture.dart');
  final problems = checkArchitecture(Project.current());
  for (final problem in problems) {
    bad('${problem.path}:${problem.line}  ${problem.text}');
  }
  if (problems.isEmpty) return good('The architecture is fine');
  say('\n${problems.length} problems. The rules: docs/architecture.md');
  exit(1);
}

typedef Problem = ({String path, int line, String text});

/// Where a file is, and with that what it may use.
enum _Part {
  app,
  core,
  shared,
  feature;

  static _Part? of(String path) => switch (path.split('/')) {
    ['lib', 'app', ...] => app,
    ['lib', 'core', ...] => core,
    ['lib', 'shared', ...] => shared,
    ['lib', 'features', ...] => feature,
    _ => null,
  };
}

List<Problem> checkArchitecture(Project project) {
  final problems = <Problem>[];
  for (final path in project.files('lib', ending: '.dart')) {
    if (path.startsWith('lib/gen/') || path.endsWith('.drift.dart')) continue;
    final part = _Part.of(path);
    final lines = project.read(path).split('\n');
    void add(int index, String text) {
      final above = index == 0 ? '' : lines[index - 1];
      if (above.contains('// architecture: ok, ')) return;
      problems.add((path: path, line: index + 1, text: text));
    }

    for (final (index, line) in lines.indexed) {
      final code = line.trimLeft();
      if (code.startsWith('//')) continue;
      if (part != null) {
        _checkImport(path, part, code, (text) => add(index, text));
      }
      for (final (pattern, text, isAllowed) in _patterns) {
        if (pattern.hasMatch(code) && !isAllowed(path)) add(index, text);
      }
    }
    if (part == _Part.feature) {
      final name = path.split('/')[2];
      if (!project.has('lib/features/$name/${name}_feature.dart')) {
        add(0, 'lib/features/$name/ needs ${name}_feature.dart');
      }
    }
  }
  _checkLists(project, problems);
  return problems;
}

void _checkImport(
  String path,
  _Part part,
  String code,
  void Function(String text) add,
) {
  final match = RegExp("^(?:import|export) '([^']+)'(.*)").firstMatch(code);
  if (match == null) return;
  final address = match.group(1)!;
  // `show X` names what is needed, so the reader sees that it is small.
  final isWhole = !match.group(2)!.contains('show ');

  if (address.startsWith('package:') || address.startsWith('dart:')) {
    final package = address.split('/').first;
    if (path.contains('/presentation/') &&
        isWhole &&
        const {'package:drift', 'package:dio'}.contains(package)) {
      add('A page does not talk to $package. Ask a controller.');
    }
    return;
  }
  final target = Uri.parse(path).resolve(address).path;
  final targetPart = _Part.of(target);
  if (targetPart == null) return;

  switch ((part, targetPart)) {
    case (_Part.core, _Part.app || _Part.feature || _Part.shared):
      add(
        'core/ knows nothing about the app, so it can be replaced by a newer '
        'one. Pass it in with AppSetup or a provider.',
      );
    case (_Part.shared, _Part.feature):
      add('shared/ must work without any feature.');
    case (_Part.feature, _Part.feature)
        when target.split('/')[2] != path.split('/')[2]:
      add(
        'Features do not know each other. Use Routes, an event of '
        'eventsProvider, or move the common part to lib/shared/.',
      );
    case (_Part.feature || _Part.shared, _Part.app)
        when target != Project.routesFile:
      add(
        'Only ${Project.routesFile} is there for everybody. What a feature '
        'needs comes from appSetupProvider.',
      );
    default:
  }

  if (path.contains('/data/') && isWhole && target == 'lib/core/ui.dart') {
    add('data/ must work without a page. Import core/data.dart.');
  }
  if (path.contains('/presentation/') &&
      isWhole &&
      target == 'lib/core/data.dart') {
    add('A page does not know the database. Ask a controller.');
  }
  if (path.contains('/model/') && target.contains('/presentation/')) {
    add('A model does not know a page.');
  }
}

bool _never(String path) => false;

/// Things that are easy to write and hard to find later.
final List<(RegExp, String, bool Function(String path))> _patterns = [
  (
    RegExp(r'\bAppColors\.'),
    'AppColors does not change in dark mode. Use context.colors.',
    (path) => path == 'lib/app/brand.dart',
  ),
  (
    RegExp(r'\bColor\(0x'),
    'A fixed color does not change in dark mode. Use context.colors.',
    (path) =>
        path.startsWith('lib/core/theme/') || path == 'lib/app/brand.dart',
  ),
  (
    RegExp(r'\bDateTime\.now\(\)'),
    'Use clock.now(), so a test can set the time.',
    _never,
  ),
  (
    RegExp(r'\bprint\('),
    'Use Log, it hides secrets and is silent in a release.',
    _never,
  ),
  (
    RegExp(r'''\bText\(\s*'[A-Z][a-z]+ '''),
    'Put the text into lib/l10n/app_en.arb, so it can be translated.',
    (path) => path.startsWith('lib/features/showcase/'),
  ),
  (
    RegExp(
      r'''(password|secret|api_?key)\s*[:=]\s*'[^'/\s]{6,}''',
      caseSensitive: false,
    ),
    'This looks like a secret. Anyone can read it in the finished app.',
    _never,
  ),
];

/// A forgotten entry in `lib/app/` compiles, but the feature is missing.
void _checkLists(Project project, List<Problem> problems) {
  void expect(String listFile, String source, RegExp declaration) {
    final list = project.read(listFile);
    for (final match in declaration.allMatches(project.read(source))) {
      final name = match.group(1)!;
      if (!RegExp('\\b$name\\b').hasMatch(list)) {
        problems.add((
          path: source,
          line: 1,
          text: '$name is missing in $listFile',
        ));
      }
    }
  }

  for (final path in project.files('lib/features', ending: '.dart')) {
    if (path.endsWith('_table.dart')) {
      expect(
        Project.databaseFile,
        path,
        RegExp(r'^class (\w+) extends Table', multiLine: true),
      );
    }
    if (path.endsWith('_repository.dart')) continue;
    if (path.endsWith('_sync.dart')) {
      final feature = path.split('/')[2];
      final main = 'lib/features/$feature/${feature}_feature.dart';
      if (project.has(main)) {
        expect(main, path, RegExp(r'class (\w+) extends (?:Rest)?SyncHandler'));
      }
    }
  }
}
