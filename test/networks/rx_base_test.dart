import 'package:flutter_test/flutter_test.dart';
import 'package:rxdart/rxdart.dart';
import 'package:template_flutter/networks/rx_base.dart';

import '../helpers/test_helpers.dart';

final class _ListRx extends RxResponseInt<Map> {
  _ListRx() : super(empty: {}, dataFetcher: BehaviorSubject<Map>());

  Future<bool> load(Future<Map> answer) => fetch(() => answer);
  Future<bool> post(Future<Map> answer) => send(() => answer);
  Future<bool> more(Future<Map> answer) => fetchMore(
        () => answer,
        merge: (loaded, more) => {
          'items': [...loaded['items'], ...more['items']]
        },
      );
}

void main() {
  setUpAll(() async => await setUpTestDependencies());
  tearDownAll(() async => await tearDownTestDependencies());

  Future<Map> after(int milliseconds, List items) => Future.delayed(
      Duration(milliseconds: milliseconds), () => {'items': items});
  Future<Map> failing(int milliseconds) => Future.delayed(
      Duration(milliseconds: milliseconds), () => throw Exception('down'));

  late _ListRx rx;
  setUp(() => rx = _ListRx());
  tearDown(() => rx.dispose());
  List items() => rx.dataFetcher.value['items'];

  test('the newest fetch wins, even when an older one answers last', () async {
    final List<bool> results =
        await Future.wait([rx.load(after(40, [1])), rx.load(after(5, [2]))]);
    expect(results, [false, true]);
    expect(items(), [2]);

    await Future.wait([rx.load(failing(40)), rx.load(after(5, [3]))]);
    expect(rx.hasData, isTrue);
    expect(items(), [3]);
  });

  test('clean ignores answers that are still on their way', () async {
    final Future<bool> loading = rx.load(after(5, ['old user']));
    final Future<bool> sending = rx.post(after(5, ['old user']));
    rx.clean();
    expect(await Future.wait([loading, sending]), [false, false]);
    expect(rx.hasData, isFalse);
  });

  test('a failed first load is an error, a failed refresh keeps the data',
      () async {
    expect(await rx.load(failing(1)), isFalse);
    expect(rx.dataFetcher.isLastEventError, isTrue);

    expect(await rx.load(after(1, [1])), isTrue);
    expect(await rx.load(failing(1)), isFalse);
    expect(rx.hasData, isTrue);
    expect(items(), [1]);
  });

  test('every send counts, and a failure leaves the stream alone', () async {
    expect(await Future.wait([rx.post(after(20, [1])), rx.post(after(5, [2]))]),
        [true, true]);
    final Map before = rx.dataFetcher.value;
    expect(await rx.post(failing(1)), isFalse);
    expect(rx.dataFetcher.value, same(before));
  });

  test('fetchMore appends, runs once at a time and survives a failure',
      () async {
    expect(await rx.more(after(1, [9])), isFalse); // nothing loaded yet
    await rx.load(after(1, [1]));
    expect(await Future.wait([rx.more(after(5, [2])), rx.more(after(5, [2]))]),
        [true, false]);
    expect(items(), [1, 2]);
    expect(await rx.more(failing(1)), isFalse);
    expect(items(), [1, 2]);

    // A refresh in between: the old next page no longer fits.
    final Future<bool> more = rx.more(after(20, [3]));
    await rx.load(after(1, [7]));
    expect(await more, isFalse);
    expect(items(), [7]);
  });
}
