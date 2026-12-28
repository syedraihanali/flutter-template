import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../animations/loops.dart';
import '../l10n/failure_text.dart';
import '../state/paged_notifier.dart';
import '../theme/app_text.dart';
import '../ui/context_extensions.dart';
import '../ui/gap.dart';
import '../ui/scale.dart';
import 'app_button.dart';
import 'async_view.dart';
import 'page_states.dart';

/// Shows the list of a `PagedNotifier` and loads the next page shortly before
/// the user reaches the end.
///
/// ```dart
/// PagedListView(
///   value: ref.watch(ordersProvider),
///   onRefresh: ref.read(ordersProvider.notifier).refresh,
///   onLoadMore: ref.read(ordersProvider.notifier).loadMore,
///   empty: EmptyView(title: l10n.noOrders),
///   itemBuilder: (context, order) => OrderTile(order),
/// )
/// ```
class PagedListView<T> extends StatelessWidget {
  const PagedListView({
    required this.value,
    required this.itemBuilder,
    required this.onRefresh,
    required this.onLoadMore,
    this.empty,
    this.loading = const SkeletonList(),
    this.padding,
    this.gap = 12,
    this.isReversed = false,
    super.key,
  });

  final AsyncValue<Paged<T>> value;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final Future<void> Function() onRefresh;
  final Future<void> Function() onLoadMore;
  final Widget? empty;
  final Widget loading;
  final EdgeInsets? padding;

  /// The space between two items.
  final double gap;

  /// Starts at the bottom and loads older items at the top, for a chat.
  final bool isReversed;

  /// How many items before the end the next page is loaded.
  static const int _early = 5;

  @override
  Widget build(BuildContext context) => AsyncView(
    value: value,
    onRetry: onRefresh,
    loading: loading,
    isEmpty: (paged) => paged.items.isEmpty && !paged.hasMore,
    empty: empty,
    builder: (paged) {
      final list = ListView.separated(
        reverse: isReversed,
        padding: padding ?? EdgeInsets.all(16.w),
        itemCount: paged.items.length + (paged.hasMore ? 1 : 0),
        separatorBuilder: (_, _) => Gap(gap),
        itemBuilder: (context, index) {
          final isNearEnd = index >= paged.items.length - _early;
          if (isNearEnd &&
              paged.hasMore &&
              !paged.isLoadingMore &&
              paged.failure == null) {
            // Not while the list is being built.
            WidgetsBinding.instance.addPostFrameCallback((_) => onLoadMore());
          }
          return index < paged.items.length
              ? itemBuilder(context, paged.items[index])
              : _Footer(paged: paged, onRetry: onLoadMore);
        },
      );
      return isReversed
          ? list
          : PullToRefresh(onRefresh: onRefresh, child: list);
    },
  );
}

class _Footer extends StatelessWidget {
  const _Footer({required this.paged, required this.onRetry});

  final Paged<Object?> paged;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final failure = paged.failure;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: failure == null
          ? const LoadingView()
          : Column(
              children: [
                Text(
                  failure.text(context.l10n),
                  textAlign: TextAlign.center,
                  style: AppText.caption.colored(context.colors.textMuted),
                ),
                AppButton(
                  label: context.l10n.tryAgain,
                  onPressed: onRetry,
                  style: AppButtonStyle.text,
                  isWide: false,
                ),
              ],
            ),
    );
  }
}
