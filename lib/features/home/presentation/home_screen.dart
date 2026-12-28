import 'package:intl/intl.dart';

import '../../../core/ui.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final cards = [
      for (final feature in ref.watch(featuresProvider)) ...feature.homeCards,
    ];
    final today = ref.watch(todayProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: PullToRefresh(
          onRefresh: () => ref.read(syncProvider.notifier).sync(),
          child: PageWidth(
            child: ListView(
              padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 24.h),
              children: [
                Text(
                  DateFormat.MMMMEEEEd(l10n.localeName).format(today),
                  style: AppText.caption.colored(context.colors.textMuted),
                ),
                const Gap(2),
                Text(_greeting(l10n), style: AppText.headline),
                const Gap(20),
                if (cards.isEmpty)
                  EmptyView(
                    icon: Icons.widgets_outlined,
                    title: l10n.homeEmptyTitle,
                    text: l10n.homeEmptyText,
                  ),
                for (final (index, card) in cards.indexed)
                  Padding(
                    padding: EdgeInsets.only(bottom: 14.h),
                    child: Entrance(index: index, child: card),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _greeting(AppLocalizations l10n) => switch (clock.now().hour) {
    < 5 => l10n.homeEvening,
    < 12 => l10n.homeMorning,
    < 18 => l10n.homeAfternoon,
    _ => l10n.homeEvening,
  };
}
