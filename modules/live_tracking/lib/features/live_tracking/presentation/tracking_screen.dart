import '../../../core/ui.dart';
import '../controller/tracking_controller.dart';
import '../model/tracking.dart';
import 'widget/tracking_map.dart';

class TrackingScreen extends ConsumerWidget {
  const TrackingScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.trackingTitle)),
    body: AsyncView(
      value: ref.watch(trackingProvider(id)),
      onRetry: () => ref.invalidate(trackingProvider(id)),
      builder: (tracking) => Column(
        children: [
          Expanded(child: TrackingMap(tracking)),
          _Status(tracking),
        ],
      ),
    ),
  );
}

class _Status extends StatelessWidget {
  const _Status(this.tracking);

  final Tracking tracking;

  static const Duration _old = Duration(minutes: 2);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final position = tracking.position;
    final timeLeft = tracking.timeLeft;
    final isOld =
        position != null && clock.now().difference(position.at) > _old;
    return Material(
      color: context.colors.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Row(
            children: [
              Icon(
                tracking.hasArrived
                    ? Icons.check_circle_rounded
                    : Icons.near_me_rounded,
                color: tracking.hasArrived
                    ? context.colors.success
                    : context.colors.primary,
                size: 32.sp,
              ),
              const Gap(14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      timeLeft == null
                          ? l10n.trackingWaiting
                          : tracking.hasArrived
                          ? l10n.trackingArrived
                          : '${l10n.trackingArrival} ${timeLeft.text(l10n)}',
                      style: AppText.subtitle,
                    ),
                    if (tracking.metersLeft case final meters?
                        when !tracking.hasArrived)
                      Text(
                        meters.distance(l10n.localeName),
                        style: AppText.body.colored(context.colors.textMuted),
                      ),
                    if (isOld)
                      Text(
                        l10n.trackingOld(position.at.agoText(l10n)),
                        style: AppText.caption.colored(context.colors.warning),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
