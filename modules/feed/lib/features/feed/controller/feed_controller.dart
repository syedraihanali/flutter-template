import '../../../core/core.dart';
import '../../../core/data.dart' show responseCacheProvider;
import '../model/post.dart';

/// The newest posts. The pages that were loaded before are also shown without
/// internet.
final feedProvider = AsyncNotifierProvider<FeedController, Paged<Post>>(
  FeedController.new,
);

class FeedController extends PagedNotifier<Post> {
  ApiClient get _api => ref.read(apiClientProvider);

  @override
  Future<PageResult<Post>> loadPage(int page, String? cursor) async {
    final json = await ref
        .read(responseCacheProvider)
        .loadOrSaved(
          'feed-${cursor ?? 'start'}',
          () => _api.get('/posts', query: {'cursor': cursor}),
        );
    final next = json.getStringOrNull('next_cursor');
    return PageResult(
      json.getList('data', Post.fromJson),
      hasMore: next != null,
      cursor: next,
    );
  }

  /// The heart changes at once. It changes back when the server says no.
  Future<void> setLiked(Post post, {required bool isLiked}) async {
    _show(post.id, isLiked: isLiked);
    try {
      await (isLiked
          ? _api.put('/posts/${post.id}/like')
          : _api.delete('/posts/${post.id}/like'));
      if (isLiked) ref.read(eventsProvider).emit('post_liked');
    } catch (_) {
      if (ref.mounted) _show(post.id, isLiked: !isLiked);
      rethrow;
    }
  }

  /// The [id] is created with the form. When the answer got lost and the user
  /// taps again, the server recognises it and does not publish twice.
  Future<void> publish({
    required String id,
    required String text,
    String? photo,
  }) async {
    final fields = {'id': id, 'text': text};
    final json = photo == null
        ? await _api.post('/posts', data: fields, idempotencyKey: id)
        : await _api.upload(
            '/posts',
            fields: fields,
            files: [UploadFile('image', photo)],
          );
    final post = Post.fromJson(json.getMapOrNull('data') ?? json);
    if (ref.mounted) changeItems((posts) => [post, ...posts]);
    ref.read(eventsProvider).emit('post_published');
  }

  Future<void> report(Post post) async {
    await _api.post('/posts/${post.id}/report');
    _remove((other) => other.id == post.id);
  }

  Future<void> hidePerson(String personId) async {
    await _api.post('/people/$personId/block');
    _remove((post) => post.authorId == personId);
  }

  void _show(String id, {required bool isLiked}) => changeItems(
    (posts) => [
      for (final post in posts)
        post.id == id ? post.withLike(isLiked: isLiked) : post,
    ],
  );

  void _remove(bool Function(Post post) test) =>
      changeItems((posts) => posts.whereNot(test).toList());
}
