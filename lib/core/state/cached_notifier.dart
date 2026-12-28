import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../errors/error_reporting.dart';
import '../errors/failure.dart';
import '../logging/log.dart';
import '../network/json.dart';
import '../network/response_cache.dart';

/// Data of the server that a page only shows: a news list, a profile, prices.
///
/// The last answer is on the device. It is shown at once, also without
/// internet, and replaced as soon as the new one is there.
///
/// ```dart
/// final newsProvider = AsyncNotifierProvider<NewsController, List<News>>(
///   NewsController.new,
/// );
///
/// class NewsController extends CachedNotifier<List<News>> {
///   @override
///   String get cacheKey => 'news';
///
///   @override
///   Future<Json> download() => ref.read(apiClientProvider).get('/news');
///
///   @override
///   List<News> parse(Json json) => json.getList('data', News.fromJson);
/// }
/// ```
///
/// Data that the user can change needs its own table instead, see
/// docs/database.md.
abstract class CachedNotifier<T> extends AsyncNotifier<T> {
  /// The name of the saved answer: `news`, or `news/$id` for a single one.
  String get cacheKey;

  /// Asks the server.
  Future<Json> download();

  /// Turns the answer into what the page needs.
  T parse(Json json);

  /// The answer is not asked for again while it is younger than this.
  Duration get freshFor => Duration.zero;

  int _newest = 0;

  @override
  Future<T> build() async {
    final saved = await ref.watch(responseCacheProvider).read(cacheKey);
    if (saved != null) {
      try {
        final data = parse(saved.body);
        if (clock.now().difference(saved.savedAt) >= freshFor) {
          Timer.run(refresh);
        }
        return data;
      } catch (error) {
        // Saved by an older version of the app.
        Log.w('"$cacheKey" is outdated', tag: 'cache', error: error);
      }
    }
    return _load();
  }

  /// Asks the server again. The page keeps showing the old data until then,
  /// and also when it fails. Returns whether it worked.
  Future<bool> refresh() async {
    if (!ref.mounted) return false;
    final number = ++_newest;
    try {
      final data = await _load();
      // An older answer that arrives late must not replace a newer one.
      if (ref.mounted && number == _newest) state = AsyncData(data);
      return true;
    } catch (error, stackTrace) {
      ErrorReporting.report(error, stackTrace, reason: '"$cacheKey" failed');
      if (ref.mounted && number == _newest) {
        state = AsyncError(Failure.from(error), stackTrace);
      }
      return false;
    }
  }

  Future<T> _load() async {
    final cache = ref.read(responseCacheProvider);
    final json = await download();
    final data = parse(json);
    await cache.write(cacheKey, json);
    return data;
  }

  /// Changes the shown data at once, for example after a like. The next refresh
  /// replaces it.
  @protected
  void change(T Function(T data) update) {
    if (state case AsyncValue(:final value, hasValue: true)) {
      state = AsyncData(update(value as T));
    }
  }
}
