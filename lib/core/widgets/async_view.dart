import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'page_states.dart';

/// Shows a value that may still be loading, may have failed or may be empty.
///
/// ```dart
/// AsyncView(
///   value: ref.watch(notesProvider),
///   onRetry: () => ref.invalidate(notesProvider),
///   isEmpty: (notes) => notes.isEmpty,
///   empty: EmptyView(title: l10n.noNotes),
///   builder: (notes) => ListView(...),
/// )
/// ```
///
/// Data that was loaded once stays visible, also while it is loaded again and
/// when that fails.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    required this.value,
    required this.builder,
    this.onRetry,
    this.loading = const LoadingView(),
    this.isEmpty,
    this.empty,
    super.key,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) builder;

  /// Adds a "Try again" button to the error.
  final FutureOr<void> Function()? onRetry;

  /// For lists use `SkeletonList()`.
  final Widget loading;
  final bool Function(T data)? isEmpty;
  final Widget? empty;

  @override
  Widget build(BuildContext context) {
    if (value.hasValue) {
      final data = value.requireValue;
      final isEmpty = this.isEmpty?.call(data) ?? false;
      return isEmpty ? empty ?? const SizedBox.shrink() : builder(data);
    }
    if (value.hasError && !value.isLoading) {
      return ErrorView(error: value.error!, onRetry: onRetry);
    }
    return loading;
  }
}

/// Lets the user pull down to load again. [child] has to be scrollable.
class PullToRefresh extends StatelessWidget {
  const PullToRefresh({
    required this.onRefresh,
    required this.child,
    super.key,
  });

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      RefreshIndicator.adaptive(onRefresh: onRefresh, child: child);
}
