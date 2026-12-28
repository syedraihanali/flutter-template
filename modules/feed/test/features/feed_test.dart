import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/app/routes.dart';
import 'package:template_flutter/core/ui.dart';
import 'package:template_flutter/features/feed/controller/feed_controller.dart';

import '../helpers/fake_server.dart';
import '../helpers/pump.dart';
import '../helpers/started_app.dart';

Json _post(String id, {String author = 'ada'}) => {
  'id': id,
  'author': {'id': author, 'name': author.capitalized},
  'text': 'Post $id',
  'likes': 3,
  'is_liked': false,
  'created_at': '2026-05-01T10:00:00Z',
};

void main() {
  Answer answer(dynamic request) => switch ((request.method, request.path)) {
    ('GET', '/posts') when request.queryParameters['cursor'] == null => (
      200,
      {
        'data': [_post('1'), _post('2', author: 'bob')],
        'next_cursor': 'b',
      },
    ),
    ('GET', '/posts') => (
      200,
      {
        'data': [_post('3')],
      },
    ),
    ('PUT', '/posts/2/like') => (500, <String, Object>{}),
    ('POST', '/posts') => (200, _post('new')),
    _ => (200, <String, Object>{}),
  };

  test('loads page after page', () async {
    final app = startedApp(server: FakeServer(answer));
    final controller = app.container.read(feedProvider.notifier);
    await app.container.read(feedProvider.future);
    await controller.loadMore();
    final feed = app.container.read(feedProvider).requireValue;
    expect(feed.items.map((post) => post.id), ['1', '2', '3']);
    expect(feed.hasMore, isFalse);
  });

  test('a like is shown at once and taken back when it fails', () async {
    final app = startedApp(server: FakeServer(answer));
    final controller = app.container.read(feedProvider.notifier);
    final posts = (await app.container.read(feedProvider.future)).items;
    List<int> likes() => [
      for (final post in app.container.read(feedProvider).requireValue.items)
        post.likes,
    ];

    final sent = controller.setLiked(posts[0], isLiked: true);
    expect(likes(), [4, 3]);
    await sent;
    expect(likes(), [4, 3]);

    await expectLater(
      controller.setLiked(posts[1], isLiked: true),
      throwsA(isA<Failure>()),
    );
    expect(likes(), [4, 3]);
  });

  test('a new post is on top, a hidden person is gone', () async {
    final app = startedApp(server: FakeServer(answer));
    final controller = app.container.read(feedProvider.notifier);
    await app.container.read(feedProvider.future);
    await controller.publish(id: 'x', text: 'Hello');
    await controller.hidePerson('bob');
    final feed = app.container.read(feedProvider).requireValue;
    expect(feed.items.map((post) => post.id), ['new', '1']);
  });

  testWidgets('shows the posts', (tester) async {
    tester.useScreen(phone);
    final app = startedApp(server: FakeServer(answer));
    await app.open(tester, path: Routes.feed);
    await tester.runAsync(() => app.container.read(feedProvider.future));
    await tester.wait();
    expect(find.text('Post 1'), findsOneWidget);
    await tester.closeApp();
  });
}
