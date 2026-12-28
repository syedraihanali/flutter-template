import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/core/errors/failure.dart';
import 'package:template_flutter/core/network/api_client.dart';
import 'package:template_flutter/core/network/json.dart';
import 'package:template_flutter/core/network/response_cache.dart';
import 'package:template_flutter/core/state/cached_notifier.dart';
import 'package:template_flutter/core/state/paged_notifier.dart';

import '../helpers/fake_server.dart';
import '../helpers/test_app.dart';

final newsProvider = AsyncNotifierProvider<NewsController, List<String>>(
  NewsController.new,
);

class NewsController extends CachedNotifier<List<String>> {
  @override
  String get cacheKey => 'news';

  @override
  Future<Json> download() => ref.read(apiClientProvider).get('/news');

  @override
  List<String> parse(Json json) => json.getStrings('data');

  void add(String text) => change((news) => [...news, text]);
}

final ordersProvider = AsyncNotifierProvider<OrdersController, Paged<int>>(
  OrdersController.new,
);

class OrdersController extends PagedNotifier<int> {
  @override
  Future<PageResult<int>> loadPage(int page, String? cursor) async {
    final json = await ref
        .read(apiClientProvider)
        .get('/orders', query: {'page': page, 'cursor': cursor});
    return PageResult(
      json.getList('data', (order) => order.getInt('id')),
      hasMore: json.getBool('has_more'),
      cursor: json.getStringOrNull('next'),
    );
  }

  void removeOrder(int id) =>
      changeItems((items) => items.where((item) => item != id).toList());
}

void main() {
  late FakeServer server;
  late TestApp app;

  setUp(() {
    server = FakeServer(
      (_) => (
        200,
        {
          'data': ['new'],
        },
      ),
    );
    app = TestApp(server: server);
  });

  group('CachedNotifier', () {
    List<String>? news() => app.container.read(newsProvider).value;

    test('shows the saved answer at once and then the new one', () async {
      await app.read(responseCacheProvider).write('news', {
        'data': ['old'],
      });
      final seen = <List<String>?>[];
      app.container.listen(
        newsProvider,
        (_, value) => seen.add(value.value),
        fireImmediately: true,
      );
      await eventually(() => seen.nonNulls.length == 2);
      expect(seen.nonNulls, [
        ['old'],
        ['new'],
      ]);
      final saved = await app.read(responseCacheProvider).read('news');
      expect(saved!.body, {
        'data': ['new'],
      });
    });

    test('works without a connection after the first time', () async {
      await app.container.read(newsProvider.future);
      server.isOffline = true;
      app.container.invalidate(newsProvider);
      expect(await app.container.read(newsProvider.future), ['new']);
      expect(
        await app.container.read(newsProvider.notifier).refresh(),
        isFalse,
      );
      await eventually(() => app.container.read(newsProvider).hasError);
      expect(news(), ['new']);
    });

    test('the newest refresh wins, even when an older one ends last', () async {
      await app.container.read(newsProvider.future);
      final first = Completer<Answer>();
      final second = Completer<Answer>();
      final answers = [first, second];
      server.answer = (_) => answers.removeAt(0).future;
      final controller = app.container.read(newsProvider.notifier);
      final a = controller.refresh();
      final b = controller.refresh();
      second.complete((
        200,
        {
          'data': ['second'],
        },
      ));
      await b;
      first.complete((
        200,
        {
          'data': ['first'],
        },
      ));
      await a;
      expect(news(), ['second']);
    });

    test('a saved answer of an old version is ignored', () async {
      await app.read(responseCacheProvider).write('news', {'data': 'text'});
      expect(await app.container.read(newsProvider.future), isNotNull);
    });

    test('a first load that fails is an error', () async {
      server.isOffline = true;
      await expectLater(
        app.container.read(newsProvider.future),
        throwsA(isA<Failure>()),
      );
      expect(app.container.read(newsProvider).hasValue, isFalse);
    });

    test('can be changed at once', () async {
      await app.container.read(newsProvider.future);
      app.container.read(newsProvider.notifier).add('mine');
      expect(news(), ['new', 'mine']);
    });
  });

  group('PagedNotifier', () {
    Paged<int> orders() => app.container.read(ordersProvider).requireValue;
    OrdersController controller() =>
        app.container.read(ordersProvider.notifier);

    setUp(() async {
      server.answer = (request) {
        final page = request.queryParameters['page'] as int;
        return (
          200,
          {
            'data': [
              {'id': page * 10},
              {'id': page * 10 + 1},
            ],
            'has_more': page < 3,
            'next': 'after$page',
          },
        );
      };
      await app.container.read(ordersProvider.future);
    });

    test('adds pages until there are no more', () async {
      await controller().loadMore();
      expect(server.requests.last.queryParameters['cursor'], 'after1');
      await controller().loadMore();
      await controller().loadMore();
      expect(orders().items, [10, 11, 20, 21, 30, 31]);
      expect(orders().hasMore, isFalse);
      expect(server.requests, hasLength(3));
    });

    test('loads one page at a time', () async {
      await Future.wait([
        controller().loadMore(),
        controller().loadMore(),
        controller().loadMore(),
      ]);
      expect(orders().items, [10, 11, 20, 21]);
    });

    test('a failed page keeps the list and can be tried again', () async {
      server.isOffline = true;
      await controller().loadMore();
      expect(orders().items, [10, 11]);
      expect(orders().failure?.type, FailureType.noInternet);
      server.isOffline = false;
      await controller().loadMore();
      expect(orders().items, [10, 11, 20, 21]);
      expect(orders().failure, isNull);
    });

    test('a refresh starts again, also while a page is loading', () async {
      final answer = Completer<Answer>();
      final normal = server.answer;
      server.answer = (request) => request.queryParameters['page'] == 2
          ? answer.future
          : normal(request);
      final more = controller().loadMore();
      await pumpEventQueue();
      expect(orders().isLoadingMore, isTrue);
      expect(await controller().refresh(), isTrue);
      answer.complete((
        200,
        {
          'data': [
            {'id': 99},
          ],
          'has_more': true,
        },
      ));
      await more;
      expect(orders().items, [10, 11]);
      expect(orders().isLoadingMore, isFalse);

      server.answer = normal;
      await controller().loadMore();
      expect(orders().items, [10, 11, 20, 21]);
    });

    test('a failed refresh keeps the list', () async {
      server.isOffline = true;
      expect(await controller().refresh(), isFalse);
      expect(orders().items, [10, 11]);
      server.isOffline = false;
      await controller().loadMore();
      expect(orders().items, [10, 11, 20, 21]);
    });

    test('items can be changed at once', () {
      controller().removeOrder(10);
      expect(orders().items, [11]);
      expect(orders().hasMore, isTrue);
    });
  });

  test('loadOrSaved uses the last answer without a connection', () async {
    final cache = app.read(responseCacheProvider);
    Future<Json> load() =>
        cache.loadOrSaved('x', () => app.read(apiClientProvider).get('/x'));
    expect(await load(), {
      'data': ['new'],
    });
    server.isOffline = true;
    expect(await load(), {
      'data': ['new'],
    });
    await cache.forget('x');
    await expectLater(load(), throwsA(isA<Failure>()));
  });
}
