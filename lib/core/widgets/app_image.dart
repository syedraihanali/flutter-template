import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../animations/loops.dart';
import '../ui/context_extensions.dart';
import '../ui/scale.dart';
import '../utils/strings.dart';

/// A picture from the internet, from the assets or from a file of the device.
///
/// Pictures from the internet are kept on the device, so they are also there
/// without a connection. Pass scaled sizes: `AppImage(url, height: 180.h)`.
class AppImage extends StatelessWidget {
  const AppImage(
    this.source, {
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.fallback,
    this.semanticLabel,
    super.key,
  });

  /// `https://...`, `assets/...` or the path of a file. Null and empty show the
  /// [fallback].
  final String? source;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  /// Shown when there is no picture.
  final Widget? fallback;

  /// What is on the picture, for screen readers. Null for decoration.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: semanticLabel,
    excludeSemantics: true,
    child: ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: _build(context),
    ),
  );

  Widget _build(BuildContext context) {
    final source = this.source ?? '';
    if (source.isEmpty) return _buildFallback(context);
    if (source.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: source,
        width: width,
        height: height,
        fit: fit,
        // Decoding a small version saves a lot of memory in long lists.
        memCacheWidth: _pixels(context, width),
        memCacheHeight: width == null ? _pixels(context, height) : null,
        fadeInDuration: const Duration(milliseconds: 200),
        fadeOutDuration: const Duration(milliseconds: 100),
        placeholder: (_, _) => Skeleton(width: width, height: height ?? 160.h),
        errorWidget: (context, _, _) => _buildFallback(context),
      );
    }
    final provider = source.startsWith('assets/')
        ? AssetImage(source) as ImageProvider
        : FileImage(File(source));
    return Image(
      image: provider,
      width: width,
      height: height,
      fit: fit,
      gaplessPlayback: true,
      errorBuilder: (context, _, _) => _buildFallback(context),
    );
  }

  int? _pixels(BuildContext context, double? size) =>
      size == null || !size.isFinite
      ? null
      : (size * MediaQuery.devicePixelRatioOf(context)).round();

  Widget _buildFallback(BuildContext context) =>
      fallback ??
      Container(
        width: width,
        height: height,
        color: context.colors.surfaceMuted,
        alignment: Alignment.center,
        child: Icon(
          Icons.image_outlined,
          color: context.colors.textFaint,
          size: 28.sp,
        ),
      );
}

/// A round picture of a person. Without a picture it shows the initials in a
/// color that is always the same for the same name.
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    required this.name,
    this.image,
    this.size = 44,
    this.isOnline,
    super.key,
  });

  final String name;

  /// The same sources as in [AppImage].
  final String? image;

  /// The number from the design. It is scaled by itself.
  final double size;

  /// Shows a green or gray dot. Null shows none.
  final bool? isOnline;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final side = size.r;
    final tones = [
      colors.primary,
      colors.success,
      colors.warning,
      colors.danger,
      colors.info,
    ];
    final tone = tones[name.steadyNumber % tones.length];
    return Semantics(
      label: name,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: side,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipOval(
              child: AppImage(
                image,
                width: side,
                height: side,
                fallback: ColoredBox(
                  color: colors.soft(tone),
                  child: Center(
                    child: Text(
                      name.initials,
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        color: tone,
                        fontSize: side * 0.38,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (isOnline != null)
              Align(
                alignment: AlignmentDirectional.bottomEnd,
                child: Container(
                  width: side * 0.28,
                  height: side * 0.28,
                  decoration: BoxDecoration(
                    color: isOnline! ? colors.success : colors.textFaint,
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.surface, width: 2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
