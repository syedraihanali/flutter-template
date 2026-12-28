import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/app/routes.dart';
import 'package:template_flutter/core/data.dart' show outboxProvider;
import 'package:template_flutter/core/ui.dart';
import 'package:template_flutter/features/chat/data/chat_repository.dart';

import '../helpers/fake_server.dart';
import '../helpers/pump.dart';
import '../helpers/started_app.dart';
import '../helpers/test_app.dart';

void main() {
  FakeServer server() => FakeServer(
    (request) => (
      200,
      {
        'data': [
          if (request.path == '/chats') {'id': 'ada', 'name': 'Ada'},
        ],
      },
    ),
  );
  const config = AppConfig(apiUrl: TestApp.url);

  Json incoming(String id, String text) => {
    'id': id,
    'chat_id': 'ada',
    'sender_id': 'ada',
    'text': text,
    'sent_at': '2026-05-01T10:00:00Z',
  };

  test('a message is saved first and sent later', () async {
    final app = startedApp(server: server(), config: config);
    final chats = app.read(chatRepositoryProvider);
    final message = await chats.send('ada', 'Hello', me: 'me');
    expect((await chats.watchChat('ada').first).single.body, 'Hello');
    final entry = await app.read(outboxProvider).next({'messages'});
    expect(entry!.recordId, message.id);
    expect(entry.body['text'], 'Hello');
  });

  test('unread messages, and the same one twice', () async {
    final app = startedApp(server: server(), config: config);
    final chats = app.read(chatRepositoryProvider);
    await chats.store([incoming('1', 'Hi')]);
    await chats.store([incoming('1', 'Hi'), incoming('2', 'There?')]);
    expect(await chats.watchUnread().first, {'ada': 2});
    await chats.markRead('ada');
    expect(await chats.watchUnread().first, isEmpty);
  });

  testWidgets('write a message', (tester) async {
    tester.useScreen(phone);
    final app = startedApp(server: server(), config: config);
    await app.open(tester, path: Routes.chat('ada'));
    await tester.enterText(find.byType(EditableText), 'Hello Ada');
    await tester.tap(find.byTooltip('Send'));
    await tester.wait();
    expect(find.text('Hello Ada'), findsOneWidget);
    expect(find.byIcon(Icons.schedule_rounded), findsOneWidget);
    await tester.closeApp();
  });
}
