/// Turns this template into a new project with its own name.
///
///     dart run tool/create_project.dart --name foodie --display "Foodie" \
///         --org com.acme --out ../foodie
///
/// `--out` makes a copy, the template stays as it is. `--in-place` renames this
/// folder instead, for example after "Use this template" on GitHub.
///
/// It renames the package, the ids for both stores and the name below the icon,
/// deletes the features you do not want, adds the modules you want, and checks
/// that no old name is left. Guide: docs/getting-started.md
library;

import 'dart:io';

import 'src/native.dart';
import 'src/project.dart';
import 'update_core.dart' show writeStamp;

const _usage = '''
Usage: dart run tool/create_project.dart
  --name <words>         the name in code, such as foodie_app
  --display <text>       the name below the icon, such as "Foodie"
  --org <domain>         your domain turned around, such as com.acme. The id in
                         the stores becomes com.acme.foodie_app
  --out <dir> | --in-place
  [--description <text>]
  [--minimal]            without the sample features, only home and settings
  [--without <list>]     without these, such as gamification,showcase
  [--with <list>]        with these modules, such as firebase,location
  [--no-generate]        do not create code and do not check''';

/// Never copied: made by programs, only for one computer, or secret.
const _skipNames = {
  '.git', '.dart_tool', '.idea', '.DS_Store', '.gradle', '.kotlin', '.cxx', //
  'Pods', 'ephemeral', '.symlinks', '.flutter-plugins-dependencies',
  'local.properties', 'key.properties', 'Generated.xcconfig',
  'flutter_export_environment.sh', 'GeneratedPluginRegistrant.java',
  'new-project', // the skill that brought you here
};
const _skipEndings = ['.iml', '.jks', '.keystore', '.p8', '.p12'];
const _skipInRoot = {'build', 'coverage'};

/// They talk about the template and keep its name.
const _templateFolders = ['modules/', 'tool/', 'docs/', '.agents/'];

const _samples = 'onboarding,auth,tasks,gamification,showcase';

const _reserved = {
  // Dart
  'assert', 'break', 'case', 'catch', 'class', 'const', 'continue', 'default',
  'do', 'else', 'enum', 'extends', 'false', 'final', 'finally', 'for', 'if',
  'in', 'is', 'new', 'null', 'rethrow', 'return', 'super', 'switch', 'this',
  'throw', 'true', 'try', 'var', 'void', 'while', 'with', 'async', 'await',
  'yield', 'test', 'flutter', 'dart',
  // Java and Kotlin
  'abstract', 'boolean', 'byte', 'char', 'double', 'float', 'goto',
  'implements', 'import', 'instanceof', 'int', 'interface', 'long', 'native',
  'package', 'private', 'protected', 'public', 'short', 'static',
  'synchronized', 'throws', 'transient', 'volatile', 'fun', 'val', 'when',
  'object', 'typealias',
};

Future<void> main(List<String> args) async {
  final arguments = Arguments(
    args,
    usage: _usage,
    options: {
      'name',
      'display',
      'org',
      'out',
      'description',
      'without',
      'with',
    },
    flags: {'in-place', 'minimal', 'no-generate'},
  );
  final name = arguments.require('name');
  final display = arguments.require('display');
  final org = arguments.require('org');
  final out = arguments['out'];
  if ((out == null) != arguments.has('in-place')) {
    stop('Give either --out <dir> or --in-place.\n\n$_usage');
  }
  final template = Project.current();
  _checkNames(template, name, display, org);

  final project = out == null ? template : _copyTo(template, out);
  _rename(project, name, display, org, arguments['description'] ?? display);

  Future<void> tool(String name, List<String> words) =>
      project.run('dart', ['run', 'tool/$name.dart', ...words]);

  // The tools of the new project need its packages.
  await project.run('flutter', ['pub', 'get']);
  final without = [
    if (arguments.has('minimal')) ..._samples.split(','),
    ...?arguments['without']?.split(','),
  ];
  if (without.isNotEmpty) {
    await tool('remove_feature', ['--yes', '--no-generate', ...without]);
  }
  if (arguments['with'] case final modules?) {
    await tool('add_module', ['--no-generate', ...modules.split(',')]);
  }
  writeStamp(project);
  if (!arguments.has('no-generate')) {
    await tool('generate', const []);
    await tool('check', const []);
  }
  _showNext(project);
}

void _showNext(Project project) => say('''

${project.root} is ready.

Next:
  1. The color and the font: lib/app/brand.dart
  2. The icon: replace the pictures in android/app/src/main/res/mipmap-*/ and
     ios/Runner/Assets.xcassets/AppIcon.appiconset/, see docs/getting-started.md
  3. The address of the server, if there is one: config/dev.json
  4. Support address, privacy page: lib/app/app_info.dart
  5. flutter run --dart-define-from-file=config/dev.json
  6. The first own feature: dart run tool/make_feature.dart <name>''');

// Names

void _checkNames(Project project, String name, String display, String org) {
  if (!RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(name) ||
      _reserved.contains(name)) {
    stop(
      '--name "$name" has to be small letters, numbers and _, start with a '
      'letter and not be a word of the language.',
    );
  }
  if (RegExp(
    '^  $name:',
    multiLine: true,
  ).hasMatch(project.read('pubspec.yaml'))) {
    stop('--name "$name" is also a package this project uses. Choose another.');
  }
  final parts = org.split('.');
  final isValid = RegExp(r'^[a-zA-Z][a-zA-Z0-9_]*$');
  if (parts.length < 2 ||
      parts.any(
        (part) => !isValid.hasMatch(part) || _reserved.contains(part),
      )) {
    stop('--org "$org" has to look like com.acme, without a hyphen.');
  }
  if (display.trim().isEmpty || display.contains('\n')) {
    stop('--display has to be one line.');
  }
}

void _rename(
  Project project,
  String name,
  String display,
  String org,
  String description,
) {
  const gradle = 'android/app/build.gradle.kts';
  const xcode = 'ios/Runner.xcodeproj/project.pbxproj';
  const info = 'ios/Runner/Info.plist';
  final androidId = '$org.$name';
  // Apple does not allow _ in an id.
  final iosId = androidId
      .split('.')
      .map((part) {
        return part.contains('_') ? Name(part).variable : part;
      })
      .join('.');

  String find(String path, String pattern) =>
      RegExp(pattern).firstMatch(project.read(path))?.group(1) ??
      stop('$path looks different than expected');
  void change(String path, Map<String, String Function(Match match)> all) =>
      project.edit(path, (text) {
        var result = text;
        for (final MapEntry(key: pattern, :value) in all.entries) {
          result = replaceOnce(
            result,
            RegExp(pattern, multiLine: true),
            value,
            where: path,
          );
        }
        return result;
      });

  final oldPrefix = project.packagePrefix;
  final oldName = project.package;
  final oldAndroidId = find(gradle, r'namespace\s*=\s*"([^"]+)"');
  final oldIosId = find(
    xcode,
    r'PRODUCT_BUNDLE_IDENTIFIER = "?([\w.\-]+?)(?:\.RunnerTests)?"?;',
  );

  change('pubspec.yaml', {
    r'^name:.*$': (_) => 'name: $name',
    r'^description:.*$': (_) =>
        'description: "${description.replaceAll('"', r'\"')}"',
    r'^version:.*$': (_) => 'version: 1.0.0+1',
  });
  change('lib/app/app_info.dart', {
    r"^  name: '.*',$": (_) => "  name: '${_dartText(display)}',",
  });
  for (final path in [
    ...project.files('lib', ending: '.dart'),
    ...project.files('test', ending: '.dart'),
  ]) {
    project.edit(path, (text) {
      if (!text.contains(oldPrefix)) return text;
      return sortImports(text.replaceAll(oldPrefix, project.packagePrefix));
    });
  }

  change(gradle, {
    r'namespace\s*=\s*"[^"]+"': (_) => 'namespace = "$androidId"',
    r'applicationId\s*=\s*"[^"]+"': (_) => 'applicationId = "$androidId"',
  });
  change('android/app/src/main/AndroidManifest.xml', {
    'android:label="[^"]*"': (_) => 'android:label="${escapeXml(display)}"',
  });
  _moveMainActivity(project, oldAndroidId, androidId);

  project.edit(
    xcode,
    (text) => text.replaceAllMapped(
      RegExp(
        'PRODUCT_BUNDLE_IDENTIFIER = "?${RegExp.escape(oldIosId)}'
        r'(\.RunnerTests)?"?;',
      ),
      (match) => 'PRODUCT_BUNDLE_IDENTIFIER = $iosId${match[1] ?? ''};',
    ),
  );
  change(info, {
    r'(<key>CFBundleDisplayName</key>\s*<string>)[^<]*': (match) =>
        '${match[1]}${escapeXml(display)}',
    r'(<key>CFBundleName</key>\s*<string>)[^<]*': (match) => '${match[1]}$name',
  });
  _writeReadme(project, display, description);

  good('Name in code     $oldName -> $name');
  good('Id on Android    $oldAndroidId -> $androidId');
  good('Id on iOS        $oldIosId -> $iosId');
  good('Below the icon   $display');
  _checkLeftovers(project, {
    if (oldName != name) oldName,
    if (oldAndroidId != androidId) oldAndroidId,
    if (oldIosId != iosId) oldIosId,
  });
}

void _moveMainActivity(Project project, String oldId, String newId) {
  if (oldId == newId) return;
  const base = 'android/app/src/main/kotlin';
  final from = '$base/${oldId.replaceAll('.', '/')}/MainActivity.kt';
  project.write(
    '$base/${newId.replaceAll('.', '/')}/MainActivity.kt',
    replaceOnce(
      project.read(from),
      RegExp(r'^package .*$', multiLine: true),
      (_) => 'package $newId',
      where: from,
    ),
  );
  project.file(from).deleteSync();
  // Removes the folders that are empty now.
  var folder = project.file(from).parent;
  while (nameOf(folder) != 'kotlin' && folder.listSync().isEmpty) {
    folder.deleteSync();
    folder = folder.parent;
  }
}

/// The README of the template explains the template. A project gets its own.
void _writeReadme(Project project, String display, String description) {
  for (final path in ['ARCHITECTURE_REPORT.md']) {
    if (project.has(path)) project.file(path).deleteSync();
  }
  project.write('README.md', '''
# $display

${description == display ? '' : '$description\n\n'}Flutter app, made from
[flutter-template](https://github.com/syedraihanali/flutter-template).

```sh
flutter pub get
flutter run --dart-define-from-file=config/dev.json
dart run tool/check.dart        # before every commit
```

- [Getting started](docs/getting-started.md)
- [How the code is organised](docs/architecture.md)
- [All guides](docs/README.md)
''');
}

void _checkLeftovers(Project project, Set<String> oldNames) {
  final found = <String>[];
  for (final path in project.files('.')) {
    final clean = path.startsWith('./') ? path.substring(2) : path;
    if (_skipInRoot.contains(clean.split('/').first) ||
        clean.split('/').any(_skipNames.contains) ||
        _templateFolders.any(clean.startsWith) ||
        !_textEndings.any(clean.endsWith)) {
      continue;
    }
    for (final (index, line) in project.read(clean).split('\n').indexed) {
      for (final old in oldNames) {
        if (RegExp('(?<!\\w)${RegExp.escape(old)}(?!\\w)').hasMatch(line)) {
          found.add('$clean:${index + 1}  ${line.trim()}');
        }
      }
    }
  }
  if (found.isEmpty) return good('No old name is left');
  found.forEach(bad);
  stop('Old names are left. Change them by hand.');
}

const _textEndings = [
  '.dart', '.yaml', '.yml', '.kt', '.kts', '.java', '.gradle', '.xml', //
  '.plist', '.pbxproj', '.swift', '.h', '.m', '.xcscheme', '.xcconfig',
  '.json', '.properties', '.entitlements', '.storyboard', '.arb',
];

String _dartText(String text) =>
    text.replaceAll(r'\', r'\\').replaceAll("'", r"\'").replaceAll(r'$', r'\$');

// The copy

Project _copyTo(Project template, String out) {
  final target = Directory(out).absolute;
  if (target.existsSync() && target.listSync().isNotEmpty) {
    stop('${target.path} is already there and not empty.');
  }
  target.createSync(recursive: true);
  final from = Directory(template.root).resolveSymbolicLinksSync();
  final to = target.resolveSymbolicLinksSync();
  if ('$to/'.startsWith('$from/')) {
    target.deleteSync();
    stop('--out has to be outside of the template.');
  }
  _copy(Directory(from), to, isRoot: true);
  if (!Platform.isWindows) {
    Process.runSync('chmod', ['+x', '$to/android/gradlew']);
  }
  good('Copied to $to');
  return Project(to);
}

void _copy(Directory from, String to, {bool isRoot = false}) {
  for (final item in from.listSync(followLinks: false)) {
    final name = nameOf(item);
    if (_skipNames.contains(name) ||
        (isRoot && _skipInRoot.contains(name)) ||
        _skipEndings.any(name.endsWith)) {
      continue;
    }
    switch (item) {
      case Link():
        Link('$to/$name').createSync(item.targetSync());
      case Directory():
        Directory('$to/$name').createSync();
        _copy(item, '$to/$name');
      case File():
        item.copySync('$to/$name');
    }
  }
}
