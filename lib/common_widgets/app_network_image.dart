import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import '../gen/assets.gen.dart';
import '../gen/colors.gen.dart';

/// Network image with caching, a loading state and a fallback picture.
/// Pass scaled sizes: `AppNetworkImage(imageUrl: url, height: 120.h)`.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholder,
    this.errorWidget,
  });

  final String imageUrl;
  final double? height;
  final double? width;
  final BoxFit fit;
  final BorderRadiusGeometry? borderRadius;
  final Widget? placeholder;
  final Widget? errorWidget;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        height: height,
        width: width,
        fit: fit,
        placeholder: (_, __) => placeholder ?? _buildPlaceholder(),
        errorWidget: (_, __, ___) => errorWidget ?? _buildError(),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      height: height,
      width: width,
      color: AppColors.cF5F5F5,
      alignment: Alignment.center,
      child: SizedBox.square(
        dimension: 24.r,
        child: CircularProgressIndicator(
          strokeWidth: 2.r,
          color: AppColors.c949494,
        ),
      ),
    );
  }

  Widget _buildError() {
    return Assets.images.placeholderImage
        .image(height: height, width: width, fit: BoxFit.cover);
  }
}
