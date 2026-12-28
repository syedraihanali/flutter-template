/// Changes the settings of Android and iOS for a module.
library;

import 'project.dart';

const _manifest = 'android/app/src/main/AndroidManifest.xml';
const _gradle = 'android/app/build.gradle.kts';
const _plist = 'ios/Runner/Info.plist';

/// [json] is the part `android` of a `module.json`.
void changeAndroid(Project project, Json json) {
  List<String> list(String key) => (json[key] as List? ?? const []).cast();

  _addLines(project, _manifest, '<!-- <permissions>', [
    for (final name in list('permissions'))
      '<uses-permission android:name="$name"/>',
    // Without this the store hides the app from devices that lack one.
    for (final name in list('features'))
      '<uses-feature android:name="$name" android:required="false"/>',
  ]);
  _addLines(project, _manifest, '<!-- <queries>', list('queries'));
  _addLines(project, _manifest, '<!-- <activity>', list('activity'));
  _addLines(project, _manifest, '<!-- <application>', list('application'));
  _addLines(project, _gradle, '// <modules>', list('dependencies'));

  if (json['fragmentActivity'] == true) {
    final activity = project
        .files('android/app/src/main/kotlin', ending: 'MainActivity.kt')
        .single;
    project.edit(
      activity,
      (text) => text.contains('FlutterFragmentActivity')
          ? text
          : text.replaceAll('FlutterActivity', 'FlutterFragmentActivity'),
    );
  }
  if (json['appCompatTheme'] == true) {
    for (final path in project.files(
      'android/app/src/main/res',
      ending: 'styles.xml',
    )) {
      final isDark = path.contains('night');
      project.edit(
        path,
        (text) => text.replaceAllMapped(
          RegExp('(<style name="NormalTheme" parent=")[^"]*'),
          (match) =>
              '${match[1]}Theme.AppCompat.${isDark ? '' : 'Light.'}NoActionBar',
        ),
      );
    }
  }
}

/// Writes [lines] below the comment that starts with [anchor], without those
/// that are already there.
void _addLines(
  Project project,
  String path,
  String anchor,
  List<String> lines,
) => project.edit(path, (text) {
  final missing = lines.where((line) => !text.contains(line)).toList();
  if (missing.isEmpty) return text;
  final start = text.indexOf(anchor);
  if (start < 0) stop('$path has no comment "$anchor" anymore');
  final lineStart = text.lastIndexOf('\n', start) + 1;
  final space = text.substring(lineStart, start);
  final end = text.indexOf('\n', start) + 1;
  return text.replaceRange(
    end,
    end,
    missing.map((line) => '$space$line\n').join(),
  );
});

/// [json] is the part `ios` of a `module.json`.
void changeIos(Project project, Json json) {
  final info = json['info'] as Json? ?? {};
  project.edit(_plist, (text) {
    var result = text;
    for (final MapEntry(:key, :value) in info.entries) {
      result = _setInfo(result, key, value);
    }
    return result;
  });
}

String _setInfo(String plist, String key, Object? value) {
  final place = plist.indexOf('<key>$key</key>');
  if (place < 0) {
    final end = plist.lastIndexOf('</dict>');
    return plist.replaceRange(
      end,
      end,
      '\t<key>$key</key>\n${_plistValue(value, '\t')}',
    );
  }
  // Lists grow, everything else was maybe changed by hand and stays.
  if (value is! List) return plist;
  final end = plist.indexOf('</array>', place);
  final now = plist.substring(place, end);
  final missing = value.where((entry) {
    final text = entry is Map ? '${entry.values.last}' : '$entry';
    return !now.contains(text.replaceAll(RegExp(r'[\[\]]'), ''));
  });
  return plist.replaceRange(
    end - 1,
    end - 1,
    missing.map((entry) => _plistValue(entry, '\t\t')).join(),
  );
}

String _plistValue(Object? value, String space) => switch (value) {
  bool() => '$space<$value/>\n',
  int() => '$space<integer>$value</integer>\n',
  List() =>
    '$space<array>\n'
        '${value.map((item) => _plistValue(item, '$space\t')).join()}'
        '$space</array>\n',
  Map() =>
    '$space<dict>\n'
        '${[for (final MapEntry(:key, :value) in value.entries) '$space\t<key>$key</key>\n${_plistValue(value, '$space\t')}'].join()}'
        '$space</dict>\n',
  _ => '$space<string>${escapeXml('$value')}</string>\n',
};

String escapeXml(String text) => text
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');
