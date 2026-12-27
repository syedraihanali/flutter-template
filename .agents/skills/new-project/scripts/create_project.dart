/// Turns this template into a new, renamed project. Uses only dart:io.
///
///   dart run .agents/skills/new-project/scripts/create_project.dart \
///     --name foodie_app --display "Foodie" --org com.acme --out ../foodie_app
///
/// `--out DIR`    copy the template there and rename the copy (template untouched)
/// `--in-place`   rename the current folder instead (for a cloned template)
library;

import 'dart:io';

const _usage = '''
Usage: dart run .agents/skills/new-project/scripts/create_project.dart
  --name <snake_case>     Dart package name, e.g. foodie_app
  --display <text>        name shown under the app icon, e.g. "Foodie"
  --org <reverse.domain>  e.g. com.acme (app id becomes com.acme.foodie_app)
  --out <dir> | --in-place
  [--description <text>]''';

/// Never copied: caches, machine-specific files, secrets, this skill.
const _skipNames = {
  '.git', '.dart_tool', '.idea', '.DS_Store', '.gradle', '.kotlin', //
  'Pods', 'ephemeral', '.symlinks', '.flutter-plugins-dependencies',
  'local.properties', 'key.properties', 'Generated.xcconfig',
  'flutter_export_environment.sh', 'new-project',
};
const _skipExtensions = ['.iml', '.jks', '.keystore'];
const _skipRootDirs = {'build', 'coverage'};

const _dartReserved = {
  'assert', 'break', 'case', 'catch', 'class', 'const', 'continue', 'default',
  'do', 'else', 'enum', 'extends', 'false', 'final', 'finally', 'for', 'if',
  'in', 'is', 'new', 'null', 'rethrow', 'return', 'super', 'switch', 'this',
  'throw', 'true', 'try', 'var', 'void', 'while', 'with', 'async', 'await',
  'yield', 'test', 'flutter', 'dart', //
};
const _javaReserved = {
  'abstract', 'boolean', 'byte', 'char', 'double', 'float', 'goto',
  'implements', 'import', 'instanceof', 'int', 'interface', 'long', 'native',
  'package', 'private', 'protected', 'public', 'short', 'static',
  'synchronized', 'throws', 'transient', 'volatile', 'fun', 'val', 'when',
  'object', 'typealias', //
};

void main(List<String> args) {
  final opts = _parse(args);
  final name = opts['name'], display = opts['display'], org = opts['org'];
  final out = opts['out'], inPlace = opts.containsKey('in-place');
  if (name == null || display == null || org == null) _die(_usage);
  if ((out == null) == !inPlace) _die('Give either --out <dir> or --in-place.');

  final source = Directory.current.absolute;
  if (!File('${source.path}/pubspec.yaml').existsSync() ||
      !File('${source.path}/lib/networks/api_acess.dart').existsSync()) {
    _die('Run this from the template root (the folder with pubspec.yaml).');
  }
  _validate(name, display, org, File('${source.path}/pubspec.yaml'));

  var root = source;
  if (out != null) {
    root = Directory(out).absolute;
    final from = source.resolveSymbolicLinksSync();
    if (root.existsSync() && root.listSync().isNotEmpty) {
      _die('${root.path} already exists and is not empty.');
    }
    root.createSync(recursive: true);
    if ('${root.resolveSymbolicLinksSync()}/'.startsWith('$from/')) {
      root.deleteSync();
      _die('--out must be outside the template folder.');
    }
    _copy(source, root, isRoot: true);
    if (!Platform.isWindows) {
      Process.runSync('chmod', ['+x', '${root.path}/android/gradlew']);
    }
    stdout.writeln('Copied template to ${root.path}');
  }

  _rename(root.path, name, display, org, opts['description']);
}

void _rename(
    String root, String name, String display, String org, String? description) {
  final androidId = '$org.$name';
  final iosId = '$org.$name'.split('.').map(_camel).join('.');

  final pubspec = File('$root/pubspec.yaml');
  final oldName = _find(pubspec, RegExp(r'^name:\s*(\S+)', multiLine: true));
  final gradle = File('$root/android/app/build.gradle.kts');
  final oldAndroidId = _find(gradle, RegExp(r'namespace\s*=\s*"([^"]+)"'));
  final pbx = File('$root/ios/Runner.xcodeproj/project.pbxproj');
  final oldIosId = _find(
      pbx, RegExp(r'PRODUCT_BUNDLE_IDENTIFIER = "?([\w.\-]+?)(?:\.RunnerTests)?"?;'));

  _edit(pubspec, {
    RegExp(r'^name:.*$', multiLine: true): 'name: $name',
    RegExp(r'^description:.*$', multiLine: true):
        'description: "${(description ?? display).replaceAll('"', r'\"')}"',
  });

  _edit(File('$root/lib/constants/app_constants.dart'), {
    RegExp(r'^const String kAppName = .*;$', multiLine: true):
        "const String kAppName = '${_dartString(display)}';",
  });

  // package: imports, plus the examples in the skills and docs.
  for (final file in _textFiles(Directory(root))) {
    if (!file.path.endsWith('.dart') && !file.path.endsWith('.md')) continue;
    final text = file.readAsStringSync();
    final next = text.replaceAll('package:$oldName/', 'package:$name/');
    if (next != text) file.writeAsStringSync(next);
  }

  _edit(gradle, {
    RegExp(r'namespace\s*=\s*"[^"]+"'): 'namespace = "$androidId"',
    RegExp(r'applicationId\s*=\s*"[^"]+"'): 'applicationId = "$androidId"',
  });
  _edit(File('$root/android/app/src/main/AndroidManifest.xml'), {
    RegExp(r'android:label="[^"]*"'): 'android:label="${_xml(display)}"',
  });
  _moveMainActivity(root, oldAndroidId, androidId);

  _edit(pbx, {
    RegExp('PRODUCT_BUNDLE_IDENTIFIER = "?${RegExp.escape(oldIosId)}(\\.RunnerTests)?"?;'):
        (Match m) => 'PRODUCT_BUNDLE_IDENTIFIER = $iosId${m[1] ?? ''};',
  });
  _edit(File('$root/ios/Runner/Info.plist'), {
    RegExp(r'(<key>CFBundleDisplayName</key>\s*<string>)[^<]*'): (Match m) =>
        '${m[1]}${_xml(display)}',
    RegExp(r'(<key>CFBundleName</key>\s*<string>)[^<]*'): (Match m) =>
        '${m[1]}$name',
  });

  stdout.writeln('''
Renamed:
  Dart package  $oldName -> $name
  Android id    $oldAndroidId -> $androidId
  iOS bundle id $oldIosId -> $iosId
  App name      $display''');

  final leftovers = _leftovers(root, {
    if (oldName != name) oldName,
    if (oldAndroidId != androidId) oldAndroidId,
    if (oldIosId != iosId) oldIosId,
  });
  if (leftovers.isNotEmpty) {
    stderr.writeln('\nOld names are still present, fix these by hand:');
    leftovers.forEach(stderr.writeln);
    exit(1);
  }
  stdout.writeln('No old names left.');
  for (final secret in ['android/key.properties', 'android/app/upload-keystore.jks']) {
    if (File('$root/$secret').existsSync()) {
      stdout.writeln('WARNING: $secret belongs to the old project. Create a new one.');
    }
  }
}

void _moveMainActivity(String root, String oldId, String newId) {
  final base = '$root/android/app/src/main/kotlin';
  final from = File('$base/${oldId.replaceAll('.', '/')}/MainActivity.kt');
  if (!from.existsSync()) _die('MainActivity.kt not found at ${from.path}');
  final text = from.readAsStringSync().replaceFirst(
      RegExp(r'^package .*$', multiLine: true), 'package $newId');
  if (oldId == newId) return;
  from.deleteSync();
  File('$base/${newId.replaceAll('.', '/')}/MainActivity.kt')
    ..createSync(recursive: true)
    ..writeAsStringSync(text);
  // Remove the old package folders that are now empty.
  var dir = from.parent;
  while (dir.path.length > base.length && dir.listSync().isEmpty) {
    dir.deleteSync();
    dir = dir.parent;
  }
}

void _validate(String name, String display, String org, File pubspec) {
  if (!RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(name) ||
      _dartReserved.contains(name) ||
      _javaReserved.contains(name)) {
    _die('--name "$name" must be snake_case (a-z, 0-9, _), start with a letter '
        'and not be a reserved word.');
  }
  if (RegExp('^  $name:', multiLine: true).hasMatch(pubspec.readAsStringSync())) {
    _die('--name "$name" is also a dependency of this project. Pick another.');
  }
  final parts = org.split('.');
  final validPart = RegExp(r'^[a-zA-Z][a-zA-Z0-9_]*$');
  if (parts.length < 2 ||
      parts.any((p) => !validPart.hasMatch(p) ||
          _javaReserved.contains(p) || _dartReserved.contains(p))) {
    _die('--org "$org" must look like com.acme (letters, digits, no hyphens, '
        'no reserved words).');
  }
  if (display.trim().isEmpty || display.contains('\n')) {
    _die('--display must be one line of text.');
  }
}

void _copy(Directory from, Directory to, {bool isRoot = false}) {
  for (final item in from.listSync(followLinks: false)) {
    final base = item.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
    if (_skipNames.contains(base) ||
        (isRoot && _skipRootDirs.contains(base)) ||
        _skipExtensions.any(base.endsWith)) {
      continue;
    }
    final target = '${to.path}/$base';
    if (item is Link) {
      Link(target).createSync(item.targetSync());
    } else if (item is Directory) {
      _copy(item, Directory(target)..createSync());
    } else if (item is File) {
      item.copySync(target);
    }
  }
}

const _textExtensions = {
  'dart', 'md', 'yaml', 'yml', 'kt', 'kts', 'java', 'gradle', 'xml', 'plist',
  'pbxproj', 'swift', 'h', 'm', 'xcscheme', 'xcconfig', 'json', 'html', 'py',
  'properties', 'txt', 'cmake', 'cc', 'cpp', 'rc', 'entitlements', //
};

Iterable<File> _textFiles(Directory dir) sync* {
  for (final item in dir.listSync(followLinks: false)) {
    final base = item.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
    if (_skipNames.contains(base) || base == 'build' || base == 'assets') continue;
    if (item is Directory) yield* _textFiles(item);
    if (item is File && _textExtensions.contains(base.split('.').last)) yield item;
  }
}

List<String> _leftovers(String root, Set<String> oldNames) {
  final found = <String>[];
  for (final file in _textFiles(Directory(root))) {
    final lines = file.readAsLinesSync();
    for (var i = 0; i < lines.length; i++) {
      for (final old in oldNames) {
        if (RegExp('(?<!\\w)${RegExp.escape(old)}(?!\\w)').hasMatch(lines[i])) {
          found.add('  ${file.path}:${i + 1}: ${lines[i].trim()}');
        }
      }
    }
  }
  return found;
}

String _find(File file, RegExp pattern) {
  final match = file.existsSync() ? pattern.firstMatch(file.readAsStringSync()) : null;
  return match?[1] ?? _die('Could not read the current name from ${file.path}');
}

/// Applies each replacement and stops if a pattern is missing, so a changed
/// template can never be half renamed without anyone noticing.
void _edit(File file, Map<RegExp, Object> changes) {
  var text = file.readAsStringSync();
  changes.forEach((pattern, value) {
    if (!pattern.hasMatch(text)) _die('${pattern.pattern} not found in ${file.path}');
    text = text.replaceAllMapped(
        pattern, (m) => value is String ? value : (value as String Function(Match))(m));
  });
  file.writeAsStringSync(text);
}

String _camel(String s) => s.replaceAllMapped(
    RegExp(r'_+([a-zA-Z0-9])'), (m) => m[1]!.toUpperCase()).replaceAll('_', '');

String _dartString(String s) => s
    .replaceAll(r'\', r'\\')
    .replaceAll("'", r"\'")
    .replaceAll(r'$', r'\$');

String _xml(String s) => s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

Map<String, String> _parse(List<String> args) {
  const known = {'name', 'display', 'org', 'out', 'description'};
  final result = <String, String>{};
  for (var i = 0; i < args.length; i++) {
    final key = args[i].replaceFirst('--', '');
    if (args[i] == '--in-place') {
      result[key] = '';
    } else if (args[i].startsWith('--') && known.contains(key) && i + 1 < args.length) {
      result[key] = args[++i];
    } else {
      _die('Unknown or incomplete option: ${args[i]}\n$_usage');
    }
  }
  return result;
}

Never _die(String message) {
  stderr.writeln(message);
  exit(2);
}
