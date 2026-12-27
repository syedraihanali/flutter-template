import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:template_flutter/common_widgets/custom_appbar.dart';
import 'package:template_flutter/common_widgets/custom_bottom_nav_bar.dart';
import 'package:template_flutter/common_widgets/custom_bottom_sheet.dart';
import 'package:template_flutter/common_widgets/custom_dialog.dart';
import 'package:template_flutter/common_widgets/custom_dropdown.dart';
import 'package:template_flutter/common_widgets/custom_rich_text_button.dart';
import 'package:template_flutter/common_widgets/custom_search_field.dart';
import 'package:template_flutter/common_widgets/no_data_widget.dart';
import 'package:template_flutter/helpers/loading_helper.dart';

import '../helpers/test_helpers.dart';

void main() {
  setUpAll(() async => await setUpTestDependencies());
  tearDownAll(() async => await tearDownTestDependencies());

  Widget page(Widget child) => testableWidget(Scaffold(body: child));

  /// A page with one button that runs [action] with a usable context.
  Widget opener(void Function(BuildContext context) action) => page(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => action(context),
            child: const Text('Open'),
          ),
        ),
      );

  testWidgets('CustomSearchField searches once after typing, and can clear',
      (tester) async {
    final List<String> searches = [];
    await tester.pumpWidget(page(CustomSearchField(onSearch: searches.add)));

    for (final String text in ['p', 'pi', 'pizza ']) {
      await tester.enterText(find.byType(TextField), text);
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(searches, isEmpty);
    await tester.pump(const Duration(milliseconds: 300));
    expect(searches, ['pizza']);

    await tester.tap(find.byTooltip('Clear'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(searches, ['pizza', '']);
    expect(find.byTooltip('Clear'), findsNothing);
  });

  testWidgets('CustomDropdown picks an item', (tester) async {
    int? picked;
    await tester.pumpWidget(page(CustomDropdown<int>(
      items: const [1, 2],
      hintText: 'Choose',
      itemLabel: (item) => 'Item $item',
      onChanged: (value) => picked = value,
    )));
    expect(find.text('Choose'), findsOneWidget);

    await tester.tap(find.byType(CustomDropdown<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Item 2').last);
    await tester.pumpAndSettle();
    expect(picked, 2);
  });

  testWidgets('showConfirmDialog is true only when confirmed', (tester) async {
    final List<bool> answers = [];
    await tester.pumpWidget(opener((context) async => answers.add(
        await showConfirmDialog(
            context: context, title: 'Delete?', message: 'Not undoable'))));

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5)); // outside
    await tester.pumpAndSettle();
    expect(answers, [true, false]);
  });

  testWidgets('showCustomBottomSheet shows tall content without overflow',
      (tester) async {
    await tester.pumpWidget(opener((context) => showCustomBottomSheet(
          context: context,
          title: 'Filters',
          child: const SizedBox(height: 3000, child: Text('Content')),
        )));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Filters'), findsOneWidget);
    expect(find.text('Content'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('CustomBottomNavBar reports the tapped tab', (tester) async {
    int? tapped;
    await tester.pumpWidget(testableWidget(Scaffold(
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 0,
        onTap: (index) => tapped = index,
        items: const [
          CustomNavItem(icon: Icon(Icons.home), label: 'Home'),
          CustomNavItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    )));
    await tester.tap(find.text('Profile'));
    expect(tapped, 1);
  });

  testWidgets('CustomAppBar back arrow closes the screen', (tester) async {
    await tester.pumpWidget(opener((context) => Navigator.of(context).push(
        MaterialPageRoute(
            builder: (_) => const Scaffold(
                appBar:
                    CustomAppBar(titleText: 'Second', showBackArrow: true))))));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_ios));
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsNothing);
  });

  testWidgets('NoInternetWidget and CustomRichTextButton are tappable',
      (tester) async {
    int taps = 0;
    await tester.pumpWidget(page(Column(children: [
      NoInternetWidget(onRetry: () => taps++),
      CustomRichTextButton(
        onPressed: () => taps++,
        additionalText: 'No account? ',
        buttonText: 'Sign Up',
      ),
    ])));
    await tester.tap(find.text('Try again'));
    await tester.tap(find.byType(CustomRichTextButton));
    expect(taps, 2);
  });

  testWidgets('a tap outside or back does not close the blocking loader',
      (tester) async {
    await tester.pumpWidget(opener((_) =>
        Future.delayed(const Duration(seconds: 5))
            .waitingForFutureWithoutBg()));
    await tester.tap(find.text('Open'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tapAt(const Offset(5, 5));
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Open').hitTestable(), findsNothing); // still covered

    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Open').hitTestable(), findsOneWidget);
  });
}
