// ignore_for_file: avoid_print
/// Imports colors and text styles from a Figma page or frame.
///
///   dart run tool/figma_import.dart --token TOKEN --url "FIGMA_LINK"
///   dart run tool/figma_import.dart --token TOKEN --url "FIGMA_LINK" --colors
///   dart run tool/figma_import.dart --token TOKEN --url "FIGMA_LINK" --text
///
/// TOKEN       Figma > Settings > Security > Personal access tokens.
///             It is only used for this run and never saved.
/// FIGMA_LINK  right-click the page or frame > Copy link. Keep the quotes.
///
/// It only adds what is missing. Existing colors and styles stay as they are.
library;

import 'dart:convert';
import 'dart:io';

const String colorsPath = 'assets/color/colors.xml';
const String stylesPath = 'lib/constants/text_font_style.dart';
const String fontsPath = 'lib/gen/fonts.gen.dart';

const String _usage = '''
Usage: dart run tool/figma_import.dart --token TOKEN --url "FIGMA_LINK" [--colors | --text]

  --token    Figma personal access token (Figma > Settings > Security)
  --url      link to a page or frame (right-click > Copy link), in quotes
  --colors   only colors
  --text     only text styles and the colors they use
  (neither)  both''';

Future<void> main(List<String> args) async {
  final Map<String, String> options = _parseArgs(args);
  final String? token = options['token'];
  final String? url = options['url'];
  if (token == null || url == null) _stop(_usage);
  final ({String file, String node})? link = parseFigmaUrl(url);
  if (link == null) {
    _stop(
      'This link has no file or no "node-id". In Figma, right-click the '
      'page or frame and choose Copy link. Keep the quotes around it.',
    );
  }
  for (final String path in [colorsPath, stylesPath, fontsPath]) {
    if (!File(path).existsSync()) {
      _stop('$path not found. Run this from the project root.');
    }
  }

  final bool onlyColors = options.containsKey('colors');
  final bool onlyText = options.containsKey('text');
  final bool both = onlyColors == onlyText;

  print('Reading Figma...');
  final Map<String, dynamic> page = await _fetchNode(token, link);

  final List<FigmaText> texts = both || onlyText
      ? collectTexts(page)
      : const <FigmaText>[];
  final Set<String> colors = {
    if (both || onlyColors) ...collectColors(page),
    for (final FigmaText text in texts) text.color,
  };

  final File colorsFile = File(colorsPath);
  final (String xml, int newColors) = addColors(
    colorsFile.readAsStringSync(),
    colors,
  );
  colorsFile.writeAsStringSync(xml);
  print('Colors: ${colors.length} in Figma, $newColors new');

  if (texts.isNotEmpty) {
    final File stylesFile = File(stylesPath);
    final Set<String> missingFonts = {};
    final (String dart, int newStyles) = addTextStyles(
      stylesFile.readAsStringSync(),
      texts,
      readFonts(File(fontsPath).readAsStringSync()),
      missingFonts,
    );
    stylesFile.writeAsStringSync(dart);
    print('Text styles: $newStyles new');
    for (final String font in missingFonts) {
      print(
        'WARNING: the font "$font" is not in pubspec.yaml, so its styles '
        'use $_defaultFont. Add the font and change those styles.',
      );
    }
  }

  if (newColors > 0) {
    print('Updating AppColors...');
    final ProcessResult result = await Process.run('dart', [
      'run',
      'build_runner',
      'build',
    ], runInShell: Platform.isWindows);
    if (result.exitCode != 0) {
      _stop(
        '${result.stdout}${result.stderr}\n'
        'Run "dart run build_runner build" yourself.',
      );
    }
  }
  print('Done.');
}

// ── Figma ───────────────────────────────────────────────────────────────────

/// Reads the file key and node id from a Figma link, or null.
({String file, String node})? parseFigmaUrl(String url) {
  final Uri? uri = Uri.tryParse(url.trim());
  final String? node = uri?.queryParameters['node-id'];
  if (uri == null || node == null || node.isEmpty) return null;
  if (uri.host != 'figma.com' && !uri.host.endsWith('.figma.com')) return null;

  final List<String> path = uri.pathSegments;
  if (path.length < 2) return null;
  final int branch = path.indexOf('branch');
  final String file = branch > 0 && branch + 1 < path.length
      ? path[branch + 1]
      : path[1];
  if (file.isEmpty) return null;
  return (file: file, node: node.replaceAll('-', ':'));
}

Future<Map<String, dynamic>> _fetchNode(
  String token,
  ({String file, String node}) link,
) async {
  final HttpClient client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 30);
  try {
    final HttpClientRequest request = await client.getUrl(
      Uri.https('api.figma.com', '/v1/files/${link.file}/nodes', {
        'ids': link.node,
      }),
    );
    request.headers.set('X-Figma-Token', token);
    final HttpClientResponse response = await request.close();
    final String body = await response.transform(utf8.decoder).join();
    switch (response.statusCode) {
      case 200:
        final dynamic node = json.decode(body)['nodes']?[link.node];
        if (node == null) _stop('Figma has no page or frame ${link.node}.');
        return node['document'] as Map<String, dynamic>;
      case 401 || 403:
        _stop(
          'Figma refused the token. It may be wrong or expired, or it may '
          'not have access to this file.',
        );
      case 404:
        _stop('Figma did not find this file. Check the link.');
      case 429:
        _stop('Too many requests to Figma. Try again in a few minutes.');
      default:
        _stop('Figma answered ${response.statusCode}: $body');
    }
  } on IOException catch (error) {
    _stop('Could not reach Figma: $error');
  } finally {
    client.close();
  }
}

class FigmaText {
  const FigmaText(this.font, this.weight, this.size, this.color);

  final String font;
  final int weight;
  final int size;
  final String color;

  String get name =>
      'textStyle${size}c$color${font.replaceAll(RegExp(r'\W+'), '')}$weight';
}

/// Every visible solid color, as RRGGBB.
Set<String> collectColors(Map<String, dynamic> node) => {
  for (final Map<String, dynamic> layer in _visible(node))
    for (final Map<String, dynamic> fill in _solidFills(layer))
      _hex(fill['color']),
};

/// Every different combination of font, weight, size and color.
List<FigmaText> collectTexts(Map<String, dynamic> node) {
  final Map<String, FigmaText> found = {};
  for (final Map<String, dynamic> layer in _visible(node)) {
    if (layer['type'] != 'TEXT') continue;
    final Map<String, dynamic> style = layer['style'] ?? {};
    final Iterable<Map<String, dynamic>> fills = _solidFills(layer);
    final num weight = style['fontWeight'] ?? 400;
    final FigmaText text = FigmaText(
      style['fontFamily'] ?? 'DMSans',
      // Flutter only has w100, w200 ... w900
      ((weight / 100).round() * 100).clamp(100, 900),
      (style['fontSize'] as num? ?? 14).round(),
      fills.isEmpty ? '000000' : _hex(fills.first['color']),
    );
    found[text.name] = text;
  }
  return found.values.toList()..sort(
    (a, b) =>
        a.size != b.size ? a.size.compareTo(b.size) : a.name.compareTo(b.name),
  );
}

Iterable<Map<String, dynamic>> _visible(Map<String, dynamic> node) sync* {
  if (node['visible'] == false) return;
  yield node;
  for (final dynamic child in node['children'] ?? const []) {
    yield* _visible(child as Map<String, dynamic>);
  }
}

Iterable<Map<String, dynamic>> _solidFills(Map<String, dynamic> node) =>
    ((node['fills'] as List?) ?? const []).cast<Map<String, dynamic>>().where(
      (fill) => fill['type'] == 'SOLID' && fill['visible'] != false,
    );

String _hex(dynamic color) => [color['r'], color['g'], color['b']]
    .map(
      (part) => ((part as num) * 255)
          .round()
          .toRadixString(16)
          .padLeft(2, '0')
          .toUpperCase(),
    )
    .join();

// ── Project files ───────────────────────────────────────────────────────────

const String _defaultFont = 'dMSans';

/// Adds the colors that [xml] does not have yet.
(String, int) addColors(String xml, Set<String> colors) {
  final List<String> missing =
      colors.where((color) => !xml.contains('name="c$color"')).toList()..sort();
  if (missing.isEmpty) return (xml, 0);
  final int end = xml.lastIndexOf('</colors>');
  if (end < 0) _stop('$colorsPath has no </colors> line.');
  final String lines = missing
      .map((color) => '    <color name="c$color">#FF$color</color>\n')
      .join();
  return (xml.substring(0, end) + lines + xml.substring(end), missing.length);
}

/// FlutterGen's font names: {'dmsans': 'dMSans'}.
Map<String, String> readFonts(String fontsGen) => {
  for (final RegExpMatch match in RegExp(
    r"static const String (\w+) = '([^']+)'",
  ).allMatches(fontsGen))
    _fontKey(match[2]!): match[1]!,
};

/// Figma writes "DM Sans", pubspec.yaml "DMSans": compare without spaces.
String _fontKey(String family) =>
    family.replaceAll(RegExp(r'\W+'), '').toLowerCase();

/// Adds the styles that [dart] does not have yet. Fonts that are not bundled
/// are reported in [missingFonts].
(String, int) addTextStyles(
  String dart,
  List<FigmaText> texts,
  Map<String, String> fonts,
  Set<String> missingFonts,
) {
  final StringBuffer added = StringBuffer();
  int count = 0;
  for (final FigmaText text in texts) {
    if (RegExp('\\b${text.name}\\b').hasMatch(dart)) continue;
    final String? font = fonts[_fontKey(text.font)];
    if (font == null) missingFonts.add(text.font);
    count++;
    added.write('''

  static final ${text.name} = TextStyle(
    fontFamily: FontFamily.${font ?? _defaultFont},
    fontFamilyFallback: const [FontFamily.openSans],
    color: AppColors.c${text.color},
    fontSize: ${text.size}.sp,
    fontWeight: FontWeight.w${text.weight},
  );
''');
  }
  if (count == 0) return (dart, 0);
  final int end = dart.lastIndexOf('}');
  return (
    dart.substring(0, end) + added.toString() + dart.substring(end),
    count,
  );
}

// ── Command line ────────────────────────────────────────────────────────────

Map<String, String> _parseArgs(List<String> args) {
  final Map<String, String> options = {};
  for (int i = 0; i < args.length; i++) {
    switch (args[i]) {
      case '--colors' || '--text':
        options[args[i].substring(2)] = '';
      case '--token' || '--url'
          when i + 1 < args.length && !args[i + 1].startsWith('--'):
        options[args[i].substring(2)] = args[++i];
      case '--help' || '-h':
        print(_usage);
        exit(0);
      default:
        // Do not repeat the argument: it could be the token.
        _stop('Unknown or incomplete option.\n\n$_usage');
    }
  }
  return options;
}

Never _stop(String message) {
  stderr.writeln(message);
  exit(1);
}
