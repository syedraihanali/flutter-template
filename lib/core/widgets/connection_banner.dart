import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../animations/entrance.dart';
import '../network/connectivity.dart';
import '../sync/sync_controller.dart';
import '../theme/app_text.dart';
import '../ui/context_extensions.dart';
import '../ui/gap.dart';
import '../ui/scale.dart';

/// A thin line above the page while there is no connection. It also says how
/// many changes wait on the device, so nobody worries about losing them.
///
/// An app without a server never shows it.
class ConnectionBanner extends ConsumerWidget {
  const ConnectionBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOnline = ref.watch(onlineProvider);
    final sync = ref.watch(
      syncProvider.select((sync) => (sync.isEnabled, sync.waiting)),
    );
    final (isEnabled, waiting) = sync;
    final colors = context.colors;
    return ExpandArea(
      isOpen: isEnabled && !isOnline,
      child: Semantics(
        liveRegion: true,
        child: Container(
          width: double.infinity,
          color: colors.soft(colors.warning),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.cloud_off_rounded, size: 16.sp, color: colors.warning),
              const Gap(8),
              Flexible(
                child: Text(
                  waiting == 0
                      ? context.l10n.offlineBanner
                      : context.l10n.offlineBannerWaiting(waiting),
                  style: AppText.caption.colored(colors.text),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
