/// Builds the app for the stores, signed with your own key.
///
///     dart run tool/build_release.dart              for Google Play (.aab)
///     dart run tool/build_release.dart --apk        to send to testers (.apk)
///     dart run tool/build_release.dart --ios        for the App Store, on a Mac
///     dart run tool/build_release.dart --sha        fingerprints of the key,
///                                                   for Firebase and Google
///
/// The first time it creates a key with a random password. Both stay on this
/// computer: `android/upload-keystore.jks` and `android/key.properties` are in
/// .gitignore. Make a backup of the two in a password manager. Without them you
/// have to ask Google for a new key before you can publish an update.
library;

import 'dart:io';
import 'dart:math';

import 'src/project.dart';

const _usage = '''
Usage: dart run tool/build_release.dart [--apk | --ios | --sha]
  --config       the settings of the build, default config/prod.json
  --build        the build number, default from pubspec.yaml
  --skip-check   do not run tool/check.dart before''';

const _keystore = 'android/upload-keystore.jks';
const _properties = 'android/key.properties';
const _alias = 'upload';

/// Where readable error reports need them, see docs/upgrading.md.
const _symbols = 'build/symbols';

Future<void> main(List<String> args) async {
  final arguments = Arguments(
    args,
    usage: _usage,
    options: {'config', 'build'},
    flags: {'apk', 'ios', 'sha', 'skip-check'},
  );
  final project = Project.current();
  if (arguments.has('sha')) return _showFingerprints(project);

  final config = arguments['config'] ?? 'config/prod.json';
  if (!project.has(config)) stop('$config does not exist.');
  _checkConfig(project, config);
  final isIos = arguments.has('ios');
  if (isIos && !Platform.isMacOS) stop('Only a Mac can build for iOS.');
  if (!isIos) await _prepareKey(project);
  if (!arguments.has('skip-check')) {
    await project.run('dart', ['run', 'tool/check.dart']);
  }

  await project.run('flutter', [
    'build',
    if (isIos) 'ipa' else if (arguments.has('apk')) 'apk' else 'appbundle',
    '--release',
    '--dart-define-from-file=$config',
    if (arguments['build'] case final build?) '--build-number=$build',
    // Makes the app smaller and harder to read.
    '--obfuscate',
    '--split-debug-info=$_symbols',
  ]);
  good(
    isIos
        ? 'build/ios/ipa/'
        : arguments.has('apk')
        ? 'build/app/outputs/flutter-apk/app-release.apk'
        : 'build/app/outputs/bundle/release/app-release.aab',
  );
  say(
    'Keep $_symbols/ together with this version. It makes the error reports '
    'of this build readable.',
  );
}

/// The mistakes that are easy to make with the first release.
void _checkConfig(Project project, String path) {
  final config = project.readJson(path);
  if (config['ENV'] != 'prod') warn('$path does not say "ENV": "prod"');
  final address = '${config['API_URL'] ?? ''}';
  if (address.contains('example.com')) {
    stop('API_URL in $path is still an example.');
  }
  if (address.startsWith('http://')) {
    stop(
      'API_URL in $path has to start with https://, phones refuse the rest.',
    );
  }
  final gradle = project.read('android/app/build.gradle.kts');
  if (gradle.contains('applicationId = "com.example')) {
    warn(
      'The app is still called com.example.... Google Play refuses that. '
      'Run tool/create_project.dart --in-place first.',
    );
  }
}

// The key

Future<void> _prepareKey(Project project) async {
  if (project.has(_properties)) {
    if (!project.has(_keystore) && _read(project)['storeFile'] == null) {
      stop('$_properties is there, but the key is missing.');
    }
    return good('The key is ready');
  }
  if (project.has(_keystore)) {
    stop(
      '$_keystore is there without $_properties. Bring back both from your '
      'backup.',
    );
  }
  _requireIgnored(project);

  final password = _randomPassword();
  final result = await _keytool([
    '-genkeypair',
    '-keystore',
    project.file(_keystore).path,
    '-alias',
    _alias,
    '-keyalg',
    'RSA',
    '-keysize',
    '4096',
    '-validity',
    '10950', // 30 years, Google wants at least 25
    '-dname',
    'CN=${project.package}',
    // From the environment, so other programs do not see it in the list of
    // running commands.
    '-storepass:env',
    'KEY_PASSWORD',
    '-keypass:env',
    'KEY_PASSWORD',
  ], password);
  if (result.exitCode != 0) stop('No key: ${result.stdout}${result.stderr}');
  project.write(
    _properties,
    'storeFile=upload-keystore.jks\n'
    'storePassword=$password\n'
    'keyAlias=$_alias\n'
    'keyPassword=$password\n',
  );
  if (!Platform.isWindows) {
    for (final path in [_keystore, _properties]) {
      await Process.run('chmod', ['600', project.file(path).path]);
    }
  }
  good('Created a new key');
  warn(
    'Make a backup of $_keystore and $_properties now. They are not in git '
    'and must never be.',
  );
}

/// A key that gets into git can be used by anybody who sees the project.
void _requireIgnored(Project project) {
  for (final path in [_keystore, _properties]) {
    final result = Process.runSync('git', [
      'check-ignore',
      '-q',
      path,
    ], workingDirectory: project.root);
    // 128: not a git project
    if (result.exitCode == 1) {
      stop(
        '$path is not ignored by git. Add key.properties and *.jks to '
        'android/.gitignore first.',
      );
    }
  }
}

String _randomPassword() {
  const letters = 'abcdefghijkmnopqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final random = Random.secure();
  return List.generate(
    32,
    (_) => letters[random.nextInt(letters.length)],
  ).join();
}

Map<String, String> _read(Project project) => {
  for (final line in project.read(_properties).split('\n'))
    if (line.split('=') case [final key, ...final value] when value.isNotEmpty)
      key.trim(): value.join('=').trim(),
};

Future<void> _showFingerprints(Project project) async {
  if (!project.has(_properties)) {
    stop('There is no key yet. Build once: dart run tool/build_release.dart');
  }
  final key = _read(project);
  final result = await _keytool([
    '-list',
    '-v',
    '-keystore',
    '${project.root}/android/${key['storeFile']}',
    '-alias',
    key['keyAlias'] ?? _alias,
    '-storepass:env',
    'KEY_PASSWORD',
  ], key['storePassword'] ?? '');
  if (result.exitCode != 0) stop('${result.stdout}${result.stderr}');
  for (final line in '${result.stdout}'.split('\n')) {
    if (line.contains('SHA1:') || line.contains('SHA256:')) say(line.trim());
  }
  say(
    '\nWith Google Play App Signing, users get the app with a key of Google. '
    'Add those fingerprints too: Play Console > App integrity.',
  );
}

Future<ProcessResult> _keytool(List<String> words, String password) async {
  final home = Platform.environment['JAVA_HOME'];
  final names = [
    if (home != null) '$home/bin/keytool',
    if (Platform.isMacOS)
      '/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin/keytool',
    'keytool',
  ];
  for (final name in names) {
    try {
      return await Process.run(
        name,
        words,
        environment: {'KEY_PASSWORD': password},
      );
    } on ProcessException {
      continue;
    }
  }
  stop(
    'keytool was not found. It is part of Java, set JAVA_HOME to the one of '
    'Android Studio.',
  );
}
