import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../errors/error_reporting.dart';
import '../errors/failure.dart';

/// One page of a long list.
@immutable
final class PageResult<T> {
  const PageResult(this.items, {required this.hasMore, this.cursor});

  final List<T> items;
  final bool hasMore;

  /// Whatever the server wants to see for the next page. Null when it counts
  /// pages.
  final String? cursor;
}

/// The part of a long list that is loaded.
@immutable
final class Paged<T> {
  const Paged({
    this.items = const [],
    this.hasMore = false,
    this.isLoadingMore = false,
    this.failure,
  });

  final List<T> items;
  final bool hasMore;
  final bool isLoadingMore;

  /// Why the next page could not be loaded.
  final Failure? failure;

  Paged<T> withItems(List<T> items) => Paged(
    items: items,
    hasMore: hasMore,
    isLoadingMore: isLoadingMore,
    failure: failure,
  );
}

/// A long list that loads more when the user scrolls: a feed, orders, search
/// results. Show it with `PagedListView`.
///
/// ```dart
/// class OrdersController extends PagedNotifier<Order> {
///   @override
///   Future<PageResult<Order>> loadPage(int page, String? cursor) async {
///     final json = await ref
///         .read(apiClientProvider)
///         .get('/orders', query: {'page': page});
///     return PageResult(
///       json.getList('data', Order.fromJson),
///       hasMore: json.getBool('has_more'),
///     );
///   }
/// }
/// ```
///
/// For a list that also works offline wrap the request in
/// `ResponseCache.loadOrSaved`.
abstract class PagedNotifier<T> extends AsyncNotifier<Paged<T>> {
  /// Loads one page. [page] starts at 1, [cursor] is the one of the page
  /// before.
  Future<PageResult<T>> loadPage(int page, String? cursor);

  int _page = 0;
  String? _cursor;

  /// Changes with every refresh, so an old answer is recognised.
  int _round = 0;

  @override
  Future<Paged<T>> build() => _first();

  Future<Paged<T>> _first() async {
    final round = ++_round;
    final result = await loadPage(1, null);
    if (round == _round) {
      _page = 1;
      _cursor = result.cursor;
    }
    return Paged(items: result.items, hasMore: result.hasMore);
  }

  /// Starts again with the first page. The page keeps showing the old items
  /// until then, and also when it fails. Returns whether it worked.
  Future<bool> refresh() async {
    try {
      final data = await _first();
      if (ref.mounted && _page == 1) state = AsyncData(data);
      return true;
    } catch (error, stackTrace) {
      ErrorReporting.report(error, stackTrace, reason: 'A list failed');
      if (ref.mounted) state = AsyncError(Failure.from(error), stackTrace);
      return false;
    }
  }

  /// Adds the next page. It is safe to call it often: only one page is loaded
  /// at a time.
  Future<void> loadMore() async {
    final before = state.value;
    if (before == null || !before.hasMore || before.isLoadingMore) return;
    final round = _round;
    state = AsyncData(
      Paged(items: before.items, hasMore: true, isLoadingMore: true),
    );
    PageResult<T>? result;
    Failure? failure;
    try {
      result = await loadPage(_page + 1, _cursor);
    } catch (error, stackTrace) {
      failure = Failure.from(error);
      ErrorReporting.report(failure, stackTrace, reason: 'A page failed');
    }
    // A refresh started in the meantime. Its list has nothing to do with this
    // page.
    if (!ref.mounted || round != _round) return;
    final items = state.value?.items ?? before.items;
    if (result == null) {
      state = AsyncData(Paged(items: items, hasMore: true, failure: failure));
      return;
    }
    _page++;
    _cursor = result.cursor;
    state = AsyncData(
      Paged(items: [...items, ...result.items], hasMore: result.hasMore),
    );
  }

  /// Changes the shown items at once, for example after a like or a delete.
  @protected
  void changeItems(List<T> Function(List<T> items) update) {
    if (state.value case final paged?) {
      state = AsyncData(paged.withItems(update(paged.items)));
    }
  }
}
