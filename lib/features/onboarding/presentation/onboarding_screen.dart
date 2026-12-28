import '../../../core/ui.dart';
import '../controller/onboarding_controller.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pages = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(onboardingDoneProvider.notifier).finish();
    if (mounted) context.go('/');
  }

  void _next() => _pages.nextPage(duration: Motion.medium, curve: Motion.move);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pages = [
      (
        Icons.cloud_off_rounded,
        l10n.onboardingOfflineTitle,
        l10n.onboardingOfflineText,
      ),
      (
        Icons.notifications_active_rounded,
        l10n.onboardingRemindTitle,
        l10n.onboardingRemindText,
      ),
      (
        Icons.emoji_events_rounded,
        l10n.onboardingProgressTitle,
        l10n.onboardingProgressText,
      ),
    ];
    final isLast = _index == pages.length - 1;
    return Scaffold(
      body: SafeArea(
        child: PageWidth(
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Visibility.maintain(
                  visible: !isLast,
                  child: TextButton(onPressed: _finish, child: Text(l10n.skip)),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pages,
                  onPageChanged: (index) => setState(() => _index = index),
                  children: [
                    for (final (icon, title, text) in pages)
                      _Page(icon: icon, title: title, text: text),
                  ],
                ),
              ),
              _Dots(count: pages.length, index: _index),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 16.h),
                child: AppButton(
                  label: isLast ? l10n.onboardingStart : l10n.next,
                  onPressed: isLast ? _finish : _next,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({required this.icon, required this.title, required this.text});

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          children: [
            Entrance(
              scale: 0.8,
              child: Container(
                width: 160.r,
                height: 160.r,
                decoration: BoxDecoration(
                  color: colors.soft(colors.primary),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 72.sp, color: colors.primary),
              ),
            ),
            const Gap(36),
            Entrance(
              index: 2,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: AppText.headline,
              ),
            ),
            const Gap(10),
            Entrance(
              index: 4,
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: AppText.s16.lineHeight(1.45).colored(colors.textMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (var dot = 0; dot < count; dot++)
        AnimatedContainer(
          duration: Motion.fast,
          width: (dot == index ? 22 : 8).r,
          height: 8.r,
          margin: EdgeInsets.symmetric(horizontal: 3.w),
          decoration: BoxDecoration(
            color: dot == index
                ? context.colors.primary
                : context.colors.border,
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
    ],
  );
}
