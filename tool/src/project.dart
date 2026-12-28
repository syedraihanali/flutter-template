/// What the tools of this template share. It uses only `dart:io`, so the tools
/// also work when the project itself does not compile.
library;

import 'dart:convert';
import 'dart:io';

/// The name of the template, also in projects that were made from it. The files
/// in `modules/` keep it, so they can be compared with a newer template.
const templatePackage = 'template_flutter';

/// The files of one project.
final class Project {
  Project(this.root);

  /// The project this tool belongs to, whatever folder it is started from.
  factory Project.current() {
    final root = File.fromUri(Platform.script).parent.parent;
    if (!File('${root.path}/lib/app/features.dart').existsSync()) {
      stop('Start it like this: dart run tool/<name>.dart');
    }
    return Project(root.path);
  }

  final String root;

  File file(String path) => File('$root/$path');
  Directory folder(String path) => Directory('$root/$path');

  bool has(String path) =>
      FileSystemEntity.typeSync('$root/$path') != FileSystemEntityType.notFound;

  String read(String path) => file(path).readAsStringSync();

  void write(String path, String text) => file(path)
    ..createSync(recursive: true)
    ..writeAsStringSync(text);

  /// Changes a file. Nothing is written when nothing changed.
  void edit(String path, String Function(String text) change) {
    final before = read(path);
    final after = change(before);
    if (after != before) write(path, after);
  }

  /// The name in `pubspec.yaml`, used in `package:` imports.
  String get package =>
      RegExp(
        r'^name:\s*(\S+)',
        multiLine: true,
      ).firstMatch(read('pubspec.yaml'))?.group(1) ??
      stop('pubspec.yaml has no name');

  String get packagePrefix => 'package:$package/';

  /// The files in [path] with this [ending], with paths relative to the
  /// project.
  List<String> files(String path, {String ending = ''}) {
    if (!folder(path).existsSync()) return const [];
    return [
      for (final item in folder(path).listSync(recursive: true))
        if (item is File && item.path.endsWith(ending))
          item.path
              .substring(root.length + 1)
              .replaceAll(Platform.pathSeparator, '/'),
    ]..sort();
  }

  // Dart files that list the parts of the app

  /// Adds `import '../[import]';` and an entry to a list of `lib/app/`.
  void addToList(
    String path, {
    required String import,
    required String entry,
    required RegExp listEnd,
    String? before,
  }) => edit(path, (text) {
    if (text.contains("'../$import'")) return text;
    final withImport = _addImport(text, "import '../$import';");
    final end = listEnd.firstMatch(withImport)?.start;
    if (end == null) stop('$path looks different than expected');
    // The settings stay last.
    final at = before == null ? -1 : withImport.lastIndexOf(before, end);
    final place = at < 0 ? end : at;
    return withImport.replaceRange(place, place, '$entry,\n');
  });

  void removeFromList(
    String path, {
    required String import,
    required String entry,
  }) => edit(
    path,
    (text) => text
        .replaceAll("import '../$import';\n", '')
        .replaceAll(
          RegExp('^\\s*${RegExp.escape(entry)},\\n', multiLine: true),
          '',
        ),
  );

  void addFeature(String import, String className) => addToList(
    featuresFile,
    import: import,
    entry: '$className()',
    listEnd: RegExp(r'\];'),
    before: 'SettingsFeature()',
  );

  void removeFeature(String import, String className) =>
      removeFromList(featuresFile, import: import, entry: '$className()');

  void addTable(String import, String className) => addToList(
    databaseFile,
    import: import,
    entry: className,
    listEnd: RegExp(r'\n  \],\n\)'),
  );

  void removeTable(String import, String className) =>
      removeFromList(databaseFile, import: import, entry: className);

  /// Adds a line such as `static const String shop = '/shop';`.
  void addRoute(String line) => edit(routesFile, (text) {
    final name = RegExp(r'String (\w+)').firstMatch(line)?.group(1);
    if (name == null) stop('Not a route: $line');
    if (RegExp('String $name\\b').hasMatch(text)) return text;
    final end = text.lastIndexOf('}');
    return '${text.substring(0, end)}  $line\n}\n';
  });

  static const String featuresFile = 'lib/app/features.dart';
  static const String databaseFile = 'lib/app/database.dart';
  static const String routesFile = 'lib/app/routes.dart';
  static const String textsFile = 'lib/l10n/app_en.arb';

  static String _addImport(String text, String import) {
    final lines = text.split('\n');
    final imports = [
      for (final (index, line) in lines.indexed)
        if (line.startsWith("import '../")) index,
    ];
    if (imports.isEmpty) stop('No import to put the new one next to');
    final next = imports.where((i) => lines[i].compareTo(import) > 0);
    lines.insert(next.isEmpty ? imports.last + 1 : next.first, import);
    return lines.join('\n');
  }

  // Texts

  Json readJson(String path) => jsonDecode(read(path)) as Json;

  /// One line for each text, so a change is easy to see in git.
  void writeTexts(String path, Json texts) => write(
    path,
    '{\n${[for (final MapEntry(:key, :value) in texts.entries) '  ${jsonEncode(key)}: ${_inOneLine(value)}'].join(',\n')}\n}\n',
  );

  static String _inOneLine(Object? value) => switch (value) {
    Map() when value.isEmpty => '{}',
    Map() =>
      '{ ${[for (final MapEntry(:key, :value) in value.entries) '${jsonEncode(key)}: ${_inOneLine(value)}'].join(', ')} }',
    _ => jsonEncode(value),
  };

  /// Adds the texts that are not there yet, in English. The other languages
  /// show the English text until somebody translates it.
  void addTexts(Json added) {
    final texts = readJson(textsFile);
    var hasNew = false;
    for (final MapEntry(:key, :value) in added.entries) {
      if (texts.containsKey(key)) continue;
      texts[key] = value;
      hasNew = true;
    }
    if (hasNew) writeTexts(textsFile, texts);
  }

  // Programs

  /// Runs a program and shows what it says. Stops the tool when it fails,
  /// unless [mayFail].
  Future<int> run(
    String program,
    List<String> arguments, {
    bool mayFail = false,
  }) async {
    note('> $program ${arguments.join(' ')}');
    final process = await Process.start(
      program,
      arguments,
      workingDirectory: root,
      mode: ProcessStartMode.inheritStdio,
      runInShell: Platform.isWindows,
    );
    final code = await process.exitCode;
    if (code != 0 && !mayFail) {
      stop('$program ${arguments.join(' ')} failed');
    }
    return code;
  }

  /// Whether there is nothing that git would lose. True without git.
  bool get isSaved {
    final result = Process.runSync('git', [
      'status',
      '--porcelain',
    ], workingDirectory: root);
    return result.exitCode != 0 || '${result.stdout}'.trim().isEmpty;
  }

  /// Creates the texts, the database code and the asset names, and formats.
  Future<void> generate() async {
    await run('flutter', ['pub', 'get']);
    await run('flutter', ['gen-l10n']);
    await run('dart', ['run', 'build_runner', 'build']);
    await format();
  }

  Future<void> format() => run('dart', ['format', 'lib', 'test', 'tool']);
}

typedef Json = Map<String, dynamic>;

/// The last part of a path.
String nameOf(FileSystemEntity item) =>
    item.uri.pathSegments.lastWhere((part) => part.isNotEmpty);

/// The words after the name of the tool: `--name value`, `--flag` and the rest.
final class Arguments {
  Arguments(
    List<String> all, {
    required this.usage,
    Set<String> options = const {},
    Set<String> flags = const {},
  }) {
    if (all.contains('--help') || all.contains('-h')) {
      stdout.writeln(usage);
      exit(0);
    }
    for (var i = 0; i < all.length; i++) {
      final word = all[i];
      if (!word.startsWith('--')) {
        rest.add(word);
        continue;
      }
      final name = word.substring(2);
      if (flags.contains(name)) {
        _flags.add(name);
      } else if (options.contains(name) && i + 1 < all.length) {
        _options[name] = all[++i];
      } else {
        // The word itself is not repeated, it could be a password.
        stop('Unknown or incomplete option.\n\n$usage');
      }
    }
  }

  final String usage;
  final List<String> rest = [];
  final Map<String, String> _options = {};
  final Set<String> _flags = {};

  String? operator [](String option) => _options[option];
  bool has(String flag) => _flags.contains(flag);

  String require(String option) =>
      _options[option] ?? stop('--$option is missing.\n\n$usage');

  /// The only word, such as the name of a feature.
  String get single =>
      rest.length == 1 ? rest.single : stop('Give one name.\n\n$usage');
}

/// `order_history`, `OrderHistory` and `orderHistory` from any of them.
final class Name {
  Name(String text)
    : words = [
        for (final part in text.split(RegExp(r'[^A-Za-z0-9]+')))
          for (final word in part.split(RegExp('(?<=[a-z0-9])(?=[A-Z])')))
            if (word.isNotEmpty) word.toLowerCase(),
      ] {
    if (words.isEmpty || !RegExp('^[a-z]').hasMatch(words.first)) {
      stop('"$text" is not a name. Use letters, such as order_history.');
    }
  }

  final List<String> words;

  String get file => words.join('_');
  String get type => words.map(_big).join();
  String get variable => '${words.first}${words.skip(1).map(_big).join()}';
  String get title => '${_big(words.first)} ${words.skip(1).join(' ')}'.trim();

  static String _big(String word) => word[0].toUpperCase() + word.substring(1);
}

/// Brings the imports into the order that the analyzer wants. A new name of the
/// package changes it.
String sortImports(String text) {
  final lines = text.split('\n');
  var start = 0;
  while (start < lines.length) {
    var end = start;
    while (end < lines.length &&
        lines[end].startsWith("import '") &&
        lines[end].endsWith(';')) {
      end++;
    }
    if (end > start + 1) {
      lines.setRange(start, end, lines.sublist(start, end)..sort());
    }
    start = end + 1;
  }
  return lines.join('\n');
}

/// Replaces the one place that fits to [pattern], or stops. So a tool never
/// changes only half of a project.
String replaceOnce(
  String text,
  Pattern pattern,
  String Function(Match match) replacement, {
  required String where,
}) {
  final match = pattern.allMatches(text).firstOrNull;
  if (match == null) stop('$where: "$pattern" was not found');
  return text.replaceRange(match.start, match.end, replacement(match));
}

void say([String text = '']) => stdout.writeln(text);
void note(String text) => stdout.writeln(_color(text, 90));
void good(String text) => stdout.writeln(_color('✓ $text', 32));
void warn(String text) => stdout.writeln(_color('! $text', 33));
void bad(String text) => stdout.writeln(_color('✗ $text', 31));

Never stop(String message) {
  stderr.writeln(_color(message, 31));
  exit(1);
}

String _color(String text, int color) =>
    stdout.supportsAnsiEscapes ? '\x1B[${color}m$text\x1B[0m' : text;
