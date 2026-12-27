import 'package:flutter_test/flutter_test.dart';

import '../../tool/figma_import.dart';

Map<String, dynamic> _fill(double r, double g, double b, {bool? visible}) => {
      'type': 'SOLID',
      if (visible != null) 'visible': visible,
      'color': {'r': r, 'g': g, 'b': b},
    };

Map<String, dynamic> _text(String font, num weight, num size) => {
      'type': 'TEXT',
      'style': {'fontFamily': font, 'fontWeight': weight, 'fontSize': size},
      'fills': [_fill(1, 0, 0)],
    };

void main() {
  test('reads the file and page from a Figma link', () {
    expect(
      parseFigmaUrl('https://www.figma.com/design/KEY/My-App?node-id=72-167&t=x'),
      (file: 'KEY', node: '72:167'),
    );
    expect(
      parseFigmaUrl('https://figma.com/design/KEY/branch/BRANCH/App?node-id=1-2'),
      (file: 'BRANCH', node: '1:2'),
    );
    expect(parseFigmaUrl('https://www.figma.com/design/KEY/My-App'), isNull);
    expect(parseFigmaUrl('https://example.com/design/KEY/A?node-id=1-2'), isNull);
  });

  test('collects visible colors only', () {
    expect(
      collectColors({
        'fills': [_fill(1, 1, 1), _fill(0, 0, 0, visible: false)],
        'children': [
          {'fills': [_fill(0, 0.5, 1)]},
          {'visible': false, 'fills': [_fill(1, 0, 0)]},
        ],
      }),
      {'FFFFFF', '0080FF'},
    );
  });

  test('adds only missing colors and keeps the rest of the file', () {
    const String xml = '<colors>\n    <!-- Brand -->\n'
        '    <color name="cFFFFFF">#FFFFFFFF</color>\n</colors>\n';
    final (String result, int count) = addColors(xml, {'FFFFFF', '0080FF'});
    expect(count, 1);
    expect(result, contains('<!-- Brand -->'));
    expect(result, contains('    <color name="c0080FF">#FF0080FF</color>\n</colors>'));
    expect(addColors(result, {'FFFFFF', '0080FF'}), (result, 0));
  });

  test('adds only missing text styles and reports unknown fonts', () {
    final List<FigmaText> texts = collectTexts({
      'children': [
        _text('DM Sans', 450, 14),
        _text('DM Sans', 450, 14),
        _text('Poppins', 700, 20),
      ],
    });
    const String dart = 'class TextFontStyle {\n  static final mine = 1;\n}\n';
    final Set<String> missing = {};
    final (String result, int count) =
        addTextStyles(dart, texts, {'dmsans': 'dMSans'}, missing);
    expect(count, 2);
    expect(missing, {'Poppins'});
    expect(result, contains('static final mine = 1;'));
    expect(result, contains('textStyle14cFF0000DMSans500 = TextStyle('));
    expect(result, isNot(contains('w450')));
    expect(result.trimRight(), endsWith('}'));
    expect(addTextStyles(result, texts, {'dmsans': 'dMSans'}, {}), (result, 0));
  });
}
