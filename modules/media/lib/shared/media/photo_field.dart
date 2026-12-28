import '../../core/ui.dart';
import 'media_picker.dart';

enum _Choice { camera, gallery, remove }

/// Asks where the photo comes from and returns its path. Null when the user
/// closed the sheet.
Future<String?> choosePhoto(BuildContext context, WidgetRef ref) async {
  final picker = ref.read(mediaPickerProvider);
  final choice = await _ask(context, canRemove: false);
  return choice == null
      ? null
      : picker.photo(fromCamera: choice == _Choice.camera);
}

Future<_Choice?> _ask(BuildContext context, {required bool canRemove}) {
  final l10n = context.l10n;
  return showOptions(
    context,
    options: [
      SheetOption(
        _Choice.camera,
        l10n.mediaCamera,
        icon: Icons.photo_camera_outlined,
      ),
      SheetOption(
        _Choice.gallery,
        l10n.mediaGallery,
        icon: Icons.photo_library_outlined,
      ),
      if (canRemove)
        SheetOption(
          _Choice.remove,
          l10n.mediaRemove,
          icon: Icons.delete_outline,
          isDangerous: true,
        ),
    ],
  );
}

/// A round photo that can be changed, for a profile.
class PhotoField extends ConsumerWidget {
  const PhotoField({
    required this.name,
    required this.photo,
    required this.onChanged,
    this.size = 96,
    super.key,
  });

  /// Its initials are shown without a photo.
  final String name;

  /// An address, a path or null.
  final String? photo;

  /// Receives the path of the new photo, or null when it was removed.
  final ValueChanged<String?> onChanged;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) => PressScale(
    semanticLabel: context.l10n.mediaGallery,
    onTap: () => _change(context, ref),
    child: Stack(
      children: [
        AppAvatar(name: name, image: photo, size: size),
        PositionedDirectional(
          end: 0,
          bottom: 0,
          child: Container(
            padding: EdgeInsets.all(6.r),
            decoration: BoxDecoration(
              color: context.colors.primary,
              shape: BoxShape.circle,
              border: Border.all(color: context.colors.background, width: 2),
            ),
            child: Icon(
              Icons.photo_camera_rounded,
              size: 16.sp,
              color: context.colors.onPrimary,
            ),
          ),
        ),
      ],
    ),
  );

  Future<void> _change(BuildContext context, WidgetRef ref) async {
    final messenger = ref.read(messengerProvider);
    final picker = ref.read(mediaPickerProvider);
    final choice = await _ask(context, canRemove: photo != null);
    if (choice == null) return;
    if (choice == _Choice.remove) return onChanged(null);
    await messenger.attempt(() async {
      final path = await picker.photo(fromCamera: choice == _Choice.camera);
      if (path != null) onChanged(path);
    });
  }
}
