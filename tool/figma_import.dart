/// Brings the colors of a Figma page or frame into the project.
///
///     dart run tool/figma_import.dart --url "FIGMA_LINK"
///
/// It asks for a token: Figma > Settings > Security > Personal access tokens,
/// with the right to read files. The token is used for this run only and never
/// saved. In a script pass it as the variable FIGMA_TOKEN.
///
/// The link: right-click the page or frame > Copy link. Keep the quotes.
///
/// It adds new colors to `assets/color/colors.xml` and never changes one. Then
/// choose the main color in `lib/app/brand.dart`: light and dark mode are made
/// from it, so an app needs few fixed colors. Guide: docs/theming.md
library;

import 'dart:convert';
import 'dart:io';

import 'src/project.dart';

const _usage = 'Usage: dart run tool/figma_import.dart --url "FIGMA_LINK"';
const _colorsFile = 'assets/color/colors.xml';

Future<void> main(List<String> args) async {
  final arguments = Arguments(args, usage: _usage, options: {'url'});
  final project = Project.current();
  final link = parseFigmaUrl(arguments.require('url'));
  if (link == null) {
    stop(
      'This link has no file or no "node-id". In Figma, right-click the '
      'page or frame and choose Copy link. Keep the quotes around it.',
    );
  }

  final page = await _load(_askToken(), link);
  final used = <String, int>{};
  _countColors(page, used);
  if (used.isEmpty) stop('There are no colors on this page.');
  final sorted = used.keys.toList()
    ..sort((a, b) => used[b]!.compareTo(used[a]!));

  final xml = project.read(_colorsFile);
  final missing = [
    for (final color in sorted)
      if (!xml.toUpperCase().contains(color)) color,
  ];
  if (missing.isNotEmpty) {
    final end = xml.lastIndexOf('</colors>');
    project.write(
      _colorsFile,
      xml.replaceRange(
        end,
        end,
        [
          for (final color in missing)
            '    <color name="c$color">#FF$color</color>\n',
        ].join(),
      ),
    );
    await project.run('dart', ['run', 'build_runner', 'build']);
  }

  say('\nThe colors of the page, the most used first:');
  for (final color in sorted.take(20)) {
    say('  #$color  ${used[color]}x${missing.contains(color) ? '  new' : ''}');
  }
  good('${missing.length} new colors in $_colorsFile');
  say('Next: set `primary` in lib/app/brand.dart to the main color.');
}

String _askToken() {
  if (Platform.environment['FIGMA_TOKEN'] case final token?) return token;
  if (!stdin.hasTerminal) stop('Set FIGMA_TOKEN.\n\n$_usage');
  stdout.write('Figma token: ');
  // Not shown while it is typed.
  stdin.echoMode = false;
  final token = stdin.readLineSync()?.trim() ?? '';
  stdin.echoMode = true;
  say();
  return token.isEmpty ? stop('No token') : token;
}

/// The file and the node of a Figma link, or null.
({String file, String node})? parseFigmaUrl(String url) {
  final uri = Uri.tryParse(url.trim());
  final node = uri?.queryParameters['node-id'];
  if (uri == null || node == null || node.isEmpty) return null;
  if (uri.host != 'figma.com' && !uri.host.endsWith('.figma.com')) return null;
  final path = uri.pathSegments;
  if (path.length < 2) return null;
  final branch = path.indexOf('branch');
  final file = branch > 0 && branch + 1 < path.length
      ? path[branch + 1]
      : path[1];
  if (file.isEmpty) return null;
  return (file: file, node: node.replaceAll('-', ':'));
}

Future<Json> _load(String token, ({String file, String node}) link) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 30);
  try {
    final request = await client.getUrl(
      Uri.https('api.figma.com', '/v1/files/${link.file}/nodes', {
        'ids': link.node,
      }),
    );
    request.headers.set('X-Figma-Token', token);
    final response = await request.close();
    final body = await response.transform(utf8.decoder).join();
    switch (response.statusCode) {
      case 200:
        if (jsonDecode(body) case {'nodes': final Json nodes}) {
          if (nodes[link.node] case {'document': final Json page}) return page;
        }
        stop('Figma has no page or frame ${link.node}.');
      case 401 || 403:
        stop(
          'Figma refused the token. It may be wrong or expired, or it may '
          'not have access to this file.',
        );
      case 404:
        stop('Figma did not find this file. Check the link.');
      case 429:
        stop('Too many requests to Figma. Try again in a few minutes.');
      default:
        stop('Figma answered with ${response.statusCode}.');
    }
  } on IOException catch (error) {
    stop('Could not reach Figma: $error');
  } finally {
    client.close();
  }
}

/// Every visible solid color as RRGGBB, and how often it is used.
void _countColors(Json node, Map<String, int> used) {
  if (node['visible'] == false) return;
  for (final fill in (node['fills'] as List? ?? const []).cast<Json>()) {
    if (fill['type'] != 'SOLID' || fill['visible'] == false) continue;
    final color = fill['color'] as Json;
    final hex = [
      for (final part in ['r', 'g', 'b'])
        ((color[part] as num) * 255)
            .round()
            .toRadixString(16)
            .padLeft(2, '0')
            .toUpperCase(),
    ].join();
    used.update(hex, (count) => count + 1, ifAbsent: () => 1);
  }
  for (final child in (node['children'] as List? ?? const []).cast<Json>()) {
    _countColors(child, used);
  }
}
