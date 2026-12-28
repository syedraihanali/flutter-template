import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/core/ui.dart';

import '../helpers/pump.dart';

void main() {
  group('AppButton', () {
    testWidgets('shows its progress and cannot be tapped twice', (
      tester,
    ) async {
      final done = Completer<void>();
      var taps = 0;
      await tester.show(
        AppButton(
          label: 'Save',
          onPressed: () {
            taps++;
            return done.future;
          },
        ),
      );
      final size = tester.getSize(find.byType(AppButton));
      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(tester.getSize(find.byType(AppButton)), size);
      await tester.tap(find.byType(AppButton));
      expect(taps, 1);

      done.complete();
      await tester.wait();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await tester.tap(find.text('Save'));
      expect(taps, 2);
    });

    testWidgets('tells the user why it failed', (tester) async {
      await tester.show(
        AppButton(
          label: 'Save',
          onPressed: () => throw const Failure(FailureType.noInternet),
        ),
      );
      await tester.tap(find.text('Save'));
      await tester.wait();
      expect(
        find.text('Please check your internet connection.'),
        findsOneWidget,
      );
      await tester.wait(const Duration(seconds: 10)); // starts to close
      await tester.wait();
      expect(find.text('Please check your internet connection.'), findsNothing);
    });

    testWidgets('is off without onPressed, in every style', (tester) async {
      await tester.show(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final style in AppButtonStyle.values) ...[
              AppButton(label: style.name, onPressed: null, style: style),
              AppButton(
                label: '${style.name} danger',
                icon: Icons.delete,
                onPressed: () {},
                style: style,
                isDangerous: true,
              ),
            ],
          ],
        ),
      );
      for (final style in AppButtonStyle.values) {
        final button = tester.widget<ButtonStyleButton>(
          find
              .ancestor(
                of: find.text(style.name),
                matching: find.bySubtype<ButtonStyleButton>(),
              )
              .first,
        );
        expect(button.enabled, isFalse, reason: style.name);
      }
    });
  });

  group('AppTextField', () {
    testWidgets('a password can be shown', (tester) async {
      await tester.show(
        const AppTextField(label: 'Password', isPassword: true),
      );
      bool isHidden() =>
          tester.widget<EditableText>(find.byType(EditableText)).obscureText;
      expect(isHidden(), isTrue);
      await tester.tap(find.byTooltip('Show password'));
      await tester.pump();
      expect(isHidden(), isFalse);
    });

    testWidgets('an error of the server goes away while typing', (
      tester,
    ) async {
      await tester.show(
        const AppTextField(label: 'Email', error: 'Already taken'),
      );
      expect(find.text('Already taken'), findsOneWidget);
      await tester.enterText(find.byType(AppTextField), 'a');
      await tester.wait();
      expect(find.text('Already taken'), findsNothing);
    });

    testWidgets('a screen reader hears the label at the field', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.show(const AppTextField(label: 'Email', hint: 'a@b.co'));
      final data = tester
          .getSemantics(find.byType(EditableText))
          .getSemanticsData();
      expect(data.flagsCollection.isTextField, isTrue);
      expect(data.label, contains('Email'));
      handle.dispose();
    });
  });

  testWidgets('the dropdown returns the chosen item', (tester) async {
    int? chosen;
    await tester.show(
      AppDropdown<int>(
        label: 'Size',
        items: const [1, 2],
        text: (item) => 'Size $item',
        value: 1,
        onChanged: (value) => chosen = value,
      ),
    );
    await tester.tap(find.text('Size 1'));
    await tester.wait();
    await tester.tap(find.text('Size 2').last);
    await tester.wait();
    expect(chosen, 2);
  });

  testWidgets('the search waits until the user stops typing', (tester) async {
    final searches = <String>[];
    await tester.show(AppSearchField(onSearch: searches.add));
    await tester.enterText(find.byType(EditableText), 'p');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(find.byType(EditableText), 'pizza ');
    await tester.pump(const Duration(seconds: 1));
    expect(searches, ['pizza']);
    await tester.tap(find.byTooltip('Clear'));
    await tester.pump(const Duration(seconds: 1));
    expect(searches, ['pizza', '']);
  });

  testWidgets('the code field reports a complete code', (tester) async {
    String? code;
    await tester.show(
      CodeField(length: 4, onCompleted: (value) => code = value),
    );
    await tester.enterText(find.byType(EditableText), '12');
    await tester.pump();
    expect(code, isNull);
    await tester.enterText(find.byType(EditableText), '1234');
    await tester.pump();
    expect(code, '1234');
  });

  group('Messenger', () {
    testWidgets('undo runs once', (tester) async {
      var count = 0;
      final app = await tester.show(const SizedBox());
      app.read(messengerProvider).undo('Deleted', () => count++);
      await tester.wait();
      expect(find.text('Deleted'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.wait();
      expect(count, 1);
      expect(find.text('Deleted'), findsNothing);
    });

    testWidgets('asks before something dangerous', (tester) async {
      final app = await tester.show(const SizedBox());
      final messenger = app.read(messengerProvider);
      final yes = messenger.confirm(title: 'Sure?', confirmLabel: 'Do it');
      await tester.wait();
      await tester.tap(find.text('Do it'));
      await tester.wait();
      expect(await yes, isTrue);

      final no = messenger.confirm(title: 'Sure?');
      await tester.wait();
      await tester.tapAt(const Offset(5, 5));
      await tester.wait();
      expect(await no, isFalse);
    });

    testWidgets('a new message replaces the old one', (tester) async {
      final app = await tester.show(const SizedBox());
      app.read(messengerProvider)
        ..success('One')
        ..warning('Two');
      await tester.wait();
      expect(find.text('One'), findsNothing);
      expect(find.text('Two'), findsOneWidget);
      app.read(messengerProvider).close();
      await tester.pump();
    });

    testWidgets('blocks the screen while something runs', (tester) async {
      final app = await tester.show(const Text('Page'));
      final job = Completer<int>();
      final result = app.read(messengerProvider).whileLoading(job.future);
      await tester.wait();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.wait();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      job.complete(7);
      await tester.wait();
      expect(await result, 7);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });

  testWidgets('AsyncView keeps old data when loading again fails', (
    tester,
  ) async {
    Widget view(AsyncValue<int> value) => AsyncView(
      value: value,
      onRetry: () {},
      isEmpty: (data) => data == 0,
      empty: const Text('Empty'),
      builder: (data) => Text('Data $data'),
    );
    final app = await tester.show(view(const AsyncLoading()));
    expect(find.byType(LoadingView), findsOneWidget);
    await tester.show(view(const AsyncData(0)), app: app);
    expect(find.text('Empty'), findsOneWidget);
    await tester.show(view(const AsyncData(5)), app: app);
    expect(find.text('Data 5'), findsOneWidget);
    await tester.show(
      view(const AsyncError(Failure(FailureType.server), StackTrace.empty)),
      app: app,
    );
    await tester.wait();
    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('an option sheet returns the tapped option', (tester) async {
    late BuildContext page;
    await tester.show(
      Builder(
        builder: (context) {
          page = context;
          return const SizedBox();
        },
      ),
    );
    final answer = showOptions(
      page,
      title: 'Photo',
      options: const [
        SheetOption(1, 'Share', icon: Icons.share),
        SheetOption(2, 'Delete', isDangerous: true),
      ],
    );
    await tester.wait();
    await tester.tap(find.text('Delete'));
    await tester.wait();
    expect(await answer, 2);
  });

  testWidgets('leaving with unsaved changes needs a yes', (tester) async {
    late BuildContext page;
    await tester.show(
      Builder(
        builder: (context) {
          page = context;
          return const Text('First');
        },
      ),
    );
    unawaited(
      Navigator.push(
        page,
        MaterialPageRoute<void>(
          builder: (_) => const LeaveGuard(
            hasChanges: true,
            child: Scaffold(body: Text('Form')),
          ),
        ),
      ),
    );
    await tester.wait();
    await tester.binding.handlePopRoute();
    await tester.wait();
    await tester.tap(find.text('Stay'));
    await tester.wait();
    expect(find.text('Form'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.wait();
    await tester.tap(find.text('Leave'));
    await tester.wait();
    expect(find.text('Form'), findsNothing);
  });

  testWidgets('animations end, and stand still for people who want that', (
    tester,
  ) async {
    Widget all({required bool isCalm}) => MediaQuery(
      data: MediaQueryData(disableAnimations: isCalm),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Entrance(index: 3, child: Text('Entrance')),
          const FadeSwitch(child: Text('Switch')),
          const ExpandArea(isOpen: true, child: Text('Open')),
          PressScale(onTap: () {}, child: const Text('Press')),
          const CountUp(from: 0, value: 100),
          const ProgressRing(value: 0.5, size: 40),
          const ProgressBar(value: 0.5),
        ],
      ),
    );
    final app = await tester.show(all(isCalm: false));
    expect(find.text('100'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('100'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.show(all(isCalm: true), app: app);
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.text('100'), findsOneWidget);
  });

  testWidgets('endless animations run without errors', (tester) async {
    await tester.show(
      const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 200, child: SkeletonList()),
          Pulse(child: Icon(Icons.call)),
          SizedBox(height: 80, child: RippleRings(child: Icon(Icons.call))),
          TypingDots(),
        ],
      ),
    );
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('a countdown ends once', (tester) async {
    var ends = 0;
    await tester.show(
      Countdown(
        until: clock.now().add(const Duration(seconds: 3)),
        onDone: () => ends++,
        builder: (_, left) => Text(left.clockText),
      ),
    );
    expect(find.text('0:03'), findsOneWidget);
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.text('0:00'), findsOneWidget);
    expect(ends, 1);
  });

  testWidgets('small pieces work', (tester) async {
    var quantity = 1;
    var stars = 0;
    await tester.show(
      StatefulBuilder(
        builder: (context, setState) => ListView(
          shrinkWrap: true,
          children: [
            QuantityStepper(
              value: quantity,
              onChanged: (value) => setState(() => quantity = value),
            ),
            StarRating(
              value: stars.toDouble(),
              onChanged: (value) => setState(() => stars = value),
            ),
            const AppBadge('New', icon: Icons.star),
            NoticeBox(text: 'Look', actionLabel: 'Fix', onAction: () {}),
            SectionTitle('Popular', onAction: () {}),
            const AppAvatar(name: 'Ada Lovelace'),
            SettingsGroup(
              title: 'Group',
              children: [
                SettingsTile(icon: Icons.info, title: 'A', value: 'B'),
                SettingsSwitch(
                  icon: Icons.info,
                  title: 'C',
                  value: true,
                  onChanged: (_) {},
                ),
              ],
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.byTooltip('More'));
    await tester.pump();
    expect(find.text('2'), findsOneWidget);
    await tester.tap(find.byTooltip('Less'));
    await tester.pump();
    expect(quantity, 1);
    await tester.tap(find.byIcon(Icons.star_outline_rounded).at(3));
    await tester.pump();
    expect(stars, 4);
    expect(find.text('AL'), findsOneWidget);
  });

  testWidgets('big text does not break the pieces', (tester) async {
    await tester.show(
      ListView(
        children: [
          AppButton(label: 'A rather long label', onPressed: () {}),
          const AppTextField(label: 'Label', hint: 'Hint'),
          const EmptyView(title: 'Nothing here', text: 'Add something first.'),
          const AppBadge('Something long that does not fit in one line at all'),
          NoticeBox(text: 'A hint with many words', onAction: () {}),
        ],
      ),
      textScale: 1.6,
      brightness: Brightness.dark,
    );
    expect(tester.takeException(), isNull);
  });

  test('validators and texts exist in the main entry', () {
    // Pages only import ui.dart.
    expect(InputFormat.digits, isA<TextInputFormatter>());
    expect(SemanticsAction.values, isNotEmpty);
  });
}
