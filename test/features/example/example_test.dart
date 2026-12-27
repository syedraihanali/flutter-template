import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/common_widgets/no_data_widget.dart';
import 'package:template_flutter/common_widgets/not_found_widget.dart';
import 'package:template_flutter/common_widgets/waiting_widget.dart';
import 'package:template_flutter/features/example/presentation/example.dart';
import 'package:template_flutter/networks/api_acess.dart';

import '../../helpers/fake_api.dart';
import '../../helpers/test_helpers.dart';

void main() {
  setUpAll(() async => await setUpTestDependencies());
  tearDownAll(() async => await tearDownTestDependencies());
  setUp(() => getExampleRxObj.clean()); // Rx objects outlive a test

  Map<String, dynamic> examples(List<String> titles) => {
        'success': true,
        'data': [
          for (final String title in titles) {'id': 1, 'title': title}
        ],
      };

  testWidgets('loads, then shows the list', (tester) async {
    final FakeApi server = FakeApi((_) => (200, examples(['First'])));

    await tester.pumpWidget(testableWidget(const ExampleScreen()));
    expect(find.byType(WaitingWidget), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('First'), findsOneWidget);
    expect(server.requests.single.queryParameters, {'page': 1});
  });

  testWidgets('shows the empty state', (tester) async {
    FakeApi((_) => (200, examples([])));

    await tester.pumpWidget(testableWidget(const ExampleScreen()));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.byType(NoDataWidget), findsOneWidget);
  });

  testWidgets('a failure shows the server message and can be retried',
      (tester) async {
    final FakeApi server = FakeApi((_) => (500, {'message': 'Server is down'}));

    await tester.pumpWidget(testableWidget(const ExampleScreen()));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.byType(NotFoundWidget), findsOneWidget);
    expect(find.text('Server is down'), findsOneWidget);

    server.reply = (_) => (200, examples(['Back again']));
    await tester.ensureVisible(find.text('Try again'));
    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(find.byType(WaitingWidget), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('Back again'), findsOneWidget);
  });

  testWidgets('the button posts, then reloads the list', (tester) async {
    final List<String> titles = ['First'];
    final FakeApi server = FakeApi((request) {
      if (request.method == 'POST') titles.add(request.data['title']);
      return (200, examples(titles));
    });

    await tester.pumpWidget(testableWidget(const ExampleScreen()));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    await tester.tap(find.text('Add example'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('New example'), findsOneWidget);
    expect(find.text('Example added'), findsOneWidget);
    expect(find.byType(ExampleScreen), findsOneWidget);
    expect(server.requests.map((r) => r.method), ['GET', 'POST', 'GET']);
  });
}
