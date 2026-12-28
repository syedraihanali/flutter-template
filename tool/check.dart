/// Everything that has to be right before you commit.
///
///     dart run tool/check.dart         texts, format, analyzer, architecture, tests
///     dart run tool/check.dart --fix   also repairs what can be repaired
///
/// It is the same on your computer and in .github/workflows/check.yml.
library;

import 'dart:io';

import 'analyze_architecture.dart';
import 'src/project.dart';

Future<void> main(List<String> args) async {
  final arguments = Arguments(
    args,
    usage: 'Usage: dart run tool/check.dart [--fix] [--no-tests]',
    flags: {'fix', 'no-tests'},
  );
  final project = Project.current();
  final failed = <String>[];

  Future<void> step(String name, String program, List<String> words) async {
    final code = await project.run(program, words, mayFail: true);
    code == 0 ? good(name) : bad(name);
    if (code != 0) failed.add(name);
    say();
  }

  if (arguments.has('fix')) {
    await project.run('dart', ['fix', '--apply', 'lib'], mayFail: true);
    await project.format();
  }
  await step('Format', 'dart', [
    'format',
    '--output=none',
    '--set-exit-if-changed',
    'lib',
    'test',
    'tool',
  ]);
  await step('Analyzer', 'flutter', ['analyze']);

  final problems = checkArchitecture(project);
  for (final problem in problems) {
    bad('${problem.path}:${problem.line}  ${problem.text}');
  }
  problems.isEmpty ? good('Architecture') : failed.add('Architecture');
  _checkTexts(project, failed);
  say();

  if (!arguments.has('no-tests')) await step('Tests', 'flutter', ['test']);
  if (failed.isEmpty) return good('Everything is fine');
  bad('Not fine yet: ${failed.join(', ')}');
  exit(1);
}

/// Shows texts that are missing in a language or not used anymore.
void _checkTexts(Project project, List<String> failed) {
  bool isText(String key) => !key.startsWith('@');
  final english = project.readJson(Project.textsFile);
  for (final path in project.files('lib/l10n', ending: '.arb')) {
    if (path == Project.textsFile) continue;
    final texts = project.readJson(path);
    final missing = english.keys
        .where(isText)
        .where((key) => !texts.containsKey(key));
    if (missing.isNotEmpty) {
      warn(
        '$path does not have ${missing.length} texts, they are shown in '
        'English: ${missing.take(5).join(', ')}',
      );
    }
  }
  final code = [
    for (final path in project.files('lib', ending: '.dart'))
      if (!path.startsWith('lib/gen/')) project.read(path),
  ].join('\n');
  final unused = [
    for (final key in english.keys.where(isText))
      // Single words such as "edit" are there for everybody.
      if (key.contains(RegExp('[A-Z]')) && !code.contains(RegExp('\\.$key\\b')))
        key,
  ];
  if (unused.isNotEmpty) warn('Texts nobody uses: ${unused.join(', ')}');
  good('Texts');
}
