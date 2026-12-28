/// Creates everything in the project that a program writes: texts, database
/// code and the names of images, colors and fonts.
///
///     dart run tool/generate.dart           once
///     dart run tool/generate.dart --watch   again after every change
///
/// Run it after a change of a table, a text in `lib/l10n/`, or an image.
library;

import 'src/project.dart';

Future<void> main(List<String> args) async {
  final arguments = Arguments(
    args,
    usage: 'Usage: dart run tool/generate.dart [--watch]',
    flags: {'watch'},
  );
  final project = Project.current();
  if (arguments.has('watch')) {
    await project.run('flutter', ['gen-l10n']);
    await project.run('dart', ['run', 'build_runner', 'watch']);
    return;
  }
  await project.generate();
  good('Generated');
}
