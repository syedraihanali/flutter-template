import '../../../core/core.dart';

@immutable
final class Post {
  const Post({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.text,
    required this.createdAt,
    this.authorImage,
    this.image,
    this.likes = 0,
    this.isLiked = false,
  });

  factory Post.fromJson(Json json) => Post(
    id: json.requireString('id'),
    authorId: json.getString('author.id'),
    authorName: json.getString('author.name'),
    authorImage: json.getStringOrNull('author.image'),
    text: json.getString('text'),
    image: json.getStringOrNull('image'),
    likes: json.getInt('likes'),
    isLiked: json.getBool('is_liked'),
    createdAt: json.getDate('created_at'),
  );

  final String id;
  final String authorId;
  final String authorName;
  final String? authorImage;
  final String text;
  final String? image;
  final int likes;
  final bool isLiked;
  final DateTime createdAt;

  Post withLike({required bool isLiked}) => Post(
    id: id,
    authorId: authorId,
    authorName: authorName,
    authorImage: authorImage,
    text: text,
    image: image,
    createdAt: createdAt,
    isLiked: isLiked,
    likes: isLiked == this.isLiked ? likes : likes + (isLiked ? 1 : -1),
  );
}
