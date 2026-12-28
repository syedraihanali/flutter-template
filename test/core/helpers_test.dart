import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:template_flutter/core/config/app_version.dart';
import 'package:template_flutter/core/network/json.dart';
import 'package:template_flutter/core/theme/color_tools.dart';
import 'package:template_flutter/core/utils/dates.dart';
import 'package:template_flutter/core/utils/geo.dart';
import 'package:template_flutter/core/utils/id.dart';
import 'package:template_flutter/core/utils/input_format.dart';
import 'package:template_flutter/core/utils/lists.dart';
import 'package:template_flutter/core/utils/money.dart';
import 'package:template_flutter/core/utils/numbers.dart';
import 'package:template_flutter/core/utils/strings.dart';
import 'package:template_flutter/core/utils/timing.dart';
import 'package:template_flutter/core/utils/validate.dart';
import 'package:template_flutter/gen/l10n/app_localizations_en.dart';

enum Status { open, inProgress }

void main() {
  final l10n = AppLocalizationsEn();

  setUpAll(initializeDateFormatting);

  group('Json', () {
    test('reads values in every shape servers send', () {
      final json = <String, dynamic>{
        'id': 7,
        'price': '12.5',
        'count': '3',
        'flag': 1,
        'name': null,
        'address': {'city': 'Dhaka'},
        'tags': ['a', 2, null],
        'items': [
          {'id': 1},
          'broken',
          {'id': 2},
        ],
        'status': 'in_progress',
        'a.b': 'key with a dot',
      };
      expect(json.getString('id'), '7');
      expect(json.getDouble('price'), 12.5);
      expect(json.getInt('count'), 3);
      expect(json.getInt('price'), 13);
      expect(json.getBool('flag'), isTrue);
      expect(json.getString('name', or: '-'), '-');
      expect(json.getString('address.city'), 'Dhaka');
      expect(json.getString('address.city.zip'), '');
      expect(json.getStrings('tags'), ['a', '2']);
      expect(json.getList('items', (item) => item.getInt('id')), [1, 2]);
      expect(
        json.getEnum('status', Status.values, or: Status.open),
        Status.inProgress,
      );
      expect(json.getString('a.b'), 'key with a dot');
      expect(() => json.requireString('name'), throwsException);
    });

    test('dates become UTC, a plain day stays that day', () {
      DateTime? read(Object? value) =>
          <String, dynamic>{'at': value}.getDateOrNull('at');
      final expected = DateTime.utc(2026, 5, 1, 10);
      expect(read('2026-05-01T10:00:00Z'), expected);
      expect(read('2026-05-01T12:00:00+02:00'), expected);
      expect(read('2026-05-01 10:00:00'), expected);
      expect(read(expected.millisecondsSinceEpoch), expected);
      expect(read(expected.millisecondsSinceEpoch ~/ 1000), expected);
      expect(read('${expected.millisecondsSinceEpoch ~/ 1000}'), expected);
      expect(read('2026-05-01'), DateTime(2026, 5));
      expect(read('20260501'), DateTime(2026, 5));
      expect(read(0), isNull);
      expect(read('soon'), isNull);
      expect(read(null), isNull);
    });
  });

  test('ids are unique and sort by time', () {
    final ids = [for (var i = 0; i < 1000; i++) Id.create()];
    expect(ids.toSet(), hasLength(1000));
    expect(
      ids.first,
      matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab]')),
    );
    final early = withClock(Clock.fixed(DateTime(2020)), Id.create);
    expect(early.compareTo(Id.create()), isNegative);
    expect(Id.number('task-1'), Id.number('task-1'));
    expect(Id.number('task-1'), isNot(Id.number('task-2')));
    expect(Id.code(length: 8), hasLength(8));
  });

  test('versions compare by number, not by text', () {
    const version = AppVersion(name: '1.9.0');
    expect(version.isOlderThan('1.10.0'), isTrue);
    expect(version.isOlderThan('1.9'), isFalse);
    expect(version.isOlderThan('1.9.1-beta+3'), isTrue);
  });

  test('strings', () {
    expect('ada king lovelace'.initials, 'AL');
    expect(''.initials, '?');
    expect('👩‍🚀 mission'.capitalized, '👩‍🚀 mission');
    expect('hello world'.titleCase, 'Hello World');
    expect('A long text'.shortened(6), 'A long…');
    expect('4242424242424242'.masked(), '•••• 4242');
    expect('  '.orNull, isNull);
    expect('Crème brûlée, 2 pcs!'.slug, 'crème-brûlée-2-pcs');
    expect('a@b.co'.isEmail, isTrue);
    expect('a@b'.isEmail, isFalse);
    expect('https://example.com/a'.isWebAddress, isTrue);
    expect('example'.isWebAddress, isFalse);
  });

  test('lists', () {
    expect([1, 2, 3].separatedBy(0), [1, 0, 2, 0, 3]);
    expect(['a', 'bb', 'c'].distinctBy((s) => s.length), ['a', 'bb']);
    expect([1, 2, 3].sumBy((n) => n * 2), 12);
    expect([1, 2, 3].moved(0, 2), [2, 3, 1]);
    expect([1, 2, 3].moved(2, 0), [3, 1, 2]);
    expect([1, 2, 3].replaceWhere((n) => n == 2, 9), [1, 9, 3]);
    expect([1, 2, 3].firstWhereOrNull((n) => n > 5), isNull);
  });

  test('calendar math survives months, years and summer time', () {
    expect(DateTime(2026, 1, 31).plusMonths(1), DateTime(2026, 2, 28));
    expect(DateTime(2026, 11, 30).plusMonths(3), DateTime(2027, 2, 28));
    expect(DateTime(2026, 12, 31, 8).plusDays(1), DateTime(2027, 1, 1, 8));
    expect(DateTime(2026, 5, 6).weekStart(), DateTime(2026, 5, 4));
    expect(
      DateTime(2026, 5, 6).weekStart(firstDay: DateTime.sunday),
      DateTime(2026, 5, 3),
    );
    expect(DateTime(2026, 5, 2, 1).daysFrom(DateTime(2026, 5, 1, 23)), 1);
    withClock(Clock.fixed(DateTime(2026, 5)), () {
      expect(DateTime(2000, 5, 2).age, 25);
      expect(DateTime(2026, 5, 1, 23).isToday, isTrue);
    });
    expect(DateTime(2026, 5, 2).isoDay, '2026-05-02');
  });

  test('dates as text', () {
    final now = DateTime(2026, 5, 6, 12); // a Wednesday
    String day(DateTime date) =>
        withClock(Clock.fixed(now), () => date.friendlyDay(l10n));
    expect(day(DateTime(2026, 5, 6, 23)), 'Today');
    expect(day(DateTime(2026, 5, 7)), 'Tomorrow');
    expect(day(DateTime(2026, 5, 5)), 'Yesterday');
    expect(day(DateTime(2026, 5, 9)), 'Saturday');
    expect(day(DateTime(2026, 6, 9)), 'Jun 9');
    expect(day(DateTime(2027, 6, 9)), 'Jun 9, 2027');
    String ago(Duration time) =>
        withClock(Clock.fixed(now), () => now.subtract(time).agoText(l10n));
    expect(ago(const Duration(seconds: 20)), 'now');
    expect(ago(const Duration(minutes: 5)), '5 min');
    expect(ago(const Duration(hours: 3)), '3 h');
    expect(ago(const Duration(days: 2)), '2 d');
    expect(ago(const Duration(days: 20)), 'Apr 16');
    expect(const Duration(seconds: 65).clockText, '1:05');
    expect(const Duration(hours: 1, seconds: 5).clockText, '1:00:05');
    expect(const Duration(minutes: 80).text(l10n), '1 h 20 min');
    expect(Duration.zero.text(l10n), '0 min');
  });

  test('numbers as text', () {
    expect(1234.5.text('en'), '1,234.5');
    expect(1234.5.text('de'), '1.234,5');
    expect(1200000.compact('en'), '1.2M');
    expect(0.256.percent('en'), '26%');
    expect(1536.fileSize('en'), '1.5 KB');
    expect(850.distance('en'), '850 m');
    expect(1250.distance('en'), '1.3 km');
    expect(1.2345.roundTo(2), 1.23);
    expect(15.progress(10, 20), 0.5);
  });

  test('money never loses a cent', () {
    const price = Money(1299, 'USD');
    expect((price * 3).minor, 3897);
    expect(Money.of(0.1, 'USD') + Money.of(0.2, 'USD'), Money.of(0.3, 'USD'));
    expect(const Money(1000, 'USD').split(3).map((part) => part.minor), [
      334,
      333,
      333,
    ]);
    expect(const Money(-100, 'USD').split(3).map((part) => part.minor), [
      -34,
      -33,
      -33,
    ]);
    expect(price.percent(10).minor, 130);
    expect(price.text('en'), r'$12.99');
    expect(const Money(1200, 'USD').text('en', hideZeroDecimals: true), r'$12');
    expect(const Money(1200, 'JPY').text('en'), '¥1,200');
    expect(() => price + const Money(1, 'EUR'), throwsArgumentError);
    expect(price > const Money(1298, 'USD'), isTrue);
  });

  test('money understands what people type', () {
    int? read(String text) => Money.tryParse(text, 'USD')?.minor;
    expect(read('12.99'), 1299);
    expect(read('12,99'), 1299);
    expect(read('1,299'), 129900);
    expect(read('1.299,50'), 129950);
    expect(read(r'$ 1,299.00'), 129900);
    expect(read('1.234.567'), 123456700);
    expect(read('5'), 500);
    expect(read('abc'), isNull);
    expect(read(''), isNull);
  });

  test('distance, direction and areas', () {
    const berlin = GeoPoint(52.52, 13.405);
    const paris = GeoPoint(48.8566, 2.3522);
    expect(berlin.distanceTo(paris), closeTo(877500, 1000));
    expect(const GeoPoint(0, 0).bearingTo(const GeoPoint(0, 1)), 90);
    expect(const GeoPoint(0, 0).bearingTo(const GeoPoint(1, 0)), 0);
    const square = [
      GeoPoint(0, 0),
      GeoPoint(0, 2),
      GeoPoint(2, 2),
      GeoPoint(2, 0),
    ];
    expect(const GeoPoint(1, 1).isInside(square), isTrue);
    expect(const GeoPoint(3, 1).isInside(square), isFalse);
    expect(square.bounds?.northEast, const GeoPoint(2, 2));
    expect(travelTime(800), const Duration(seconds: 100));
  });

  test('routes in the short form', () {
    // The example of the format's documentation.
    const text = '_p~iF~ps|U_ulLnnqC_mqNvxq`@';
    const points = [
      GeoPoint(38.5, -120.2),
      GeoPoint(40.7, -120.95),
      GeoPoint(43.252, -126.453),
    ];
    expect(decodePolyline(text), points);
    expect(encodePolyline(points), text);
    expect(decodePolyline(''), isEmpty);
  });

  test('validators', () {
    final validate = Validate(l10n);
    expect(validate.email('a@b.co'), isNull);
    expect(validate.email('a@b'), l10n.validateEmail);
    expect(validate.email(''), l10n.validateRequired);
    expect(validate.phone('+880 1712-345678'), isNull);
    expect(validate.phone('12'), l10n.validatePhone);
    expect(validate.phone('call me 1234567'), l10n.validatePhone);
    expect(validate.password('1234567'), isNotNull);
    expect(validate.same('a', 'b'), l10n.validateSame);
    expect(validate.webAddress(''), isNull);
    expect(validate.number(min: 1, max: 5)('3,5'), isNull);
    expect(validate.number(min: 1, max: 5)('6'), l10n.validateNumber);
    expect(
      validate.all([validate.required, validate.minLength(3)])('ab'),
      l10n.validateLength(3),
    );
  });

  test('input is formatted while typing, and the cursor stays', () {
    TextEditingValue type(
      TextInputFormatter formatter,
      String text, {
      String before = '',
      int? cursor,
    }) => formatter.formatEditUpdate(
      TextEditingValue(text: before),
      TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: cursor ?? text.length),
      ),
    );
    final card = type(InputFormat.cardNumber, '42424');
    expect(card.text, '4242 4');
    expect(card.selection.baseOffset, 6);
    // A digit is added in the middle.
    final middle = type(InputFormat.cardNumber, '42942 4', cursor: 3);
    expect(middle.text, '4294 24');
    expect(middle.selection.baseOffset, 3);
    expect(type(InputFormat.expiryDate, '12282').text, '12/28');
    expect(type(InputFormat.decimal(), '1.234', before: '1.23').text, '1.23');
    expect(type(InputFormat.userName, 'Ada_1').text, 'ada_1');
    expect(type(InputFormat.userName, 'a b', before: 'a').text, 'a');
  });

  test('colors stay readable', () {
    const blue = Color(0xFF2563EB);
    const yellow = Color(0xFFFACC15);
    const navy = Color(0xFF0B1B4D);
    const dark = Color(0xFF181B20);
    expect(blue.readableText, const Color(0xFFFFFFFF));
    expect(yellow.readableText, const Color(0xFF111111));
    expect(navy.readableOn(dark).contrastWith(dark), greaterThanOrEqualTo(4.5));
    expect(blue.hex, '#2563EB');
    expect(colorFromHex('#26E'), const Color(0xFF2266EE));
    expect(colorFromHex('blue'), isNull);
  });

  test('backoff grows up to its limit', () {
    const backoff = Backoff(
      first: Duration(seconds: 1),
      max: Duration(seconds: 10),
      jitter: 0,
    );
    expect(
      [for (var i = 1; i < 7; i++) backoff.delay(i).inSeconds],
      [1, 2, 4, 8, 10, 10],
    );
  });

  test('retry gives up after a while, and at once for a mistake', () async {
    const backoff = Backoff(first: Duration(milliseconds: 1));
    var count = 0;
    Future<int> job(Object error, int failures) async {
      count++;
      // ignore: only_throw_errors
      if (count <= failures) throw error;
      return count;
    }

    expect(await retry(() => job(Exception(), 2), backoff: backoff), 3);
    count = 0;
    await expectLater(
      retry(() => job(Exception(), 9), backoff: backoff),
      throwsException,
    );
    expect(count, 3);
    count = 0;
    await expectLater(
      retry(() => job(StateError('bug'), 9), backoff: backoff),
      throwsStateError,
    );
    expect(count, 1);
  });
}
