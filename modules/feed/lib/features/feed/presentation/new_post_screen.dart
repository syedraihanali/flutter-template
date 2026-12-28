import '../../../core/ui.dart';
import '../../../shared/media/photo_field.dart';
import '../controller/feed_controller.dart';

class NewPostScreen extends ConsumerStatefulWidget {
  const NewPostScreen({super.key});

  @override
  ConsumerState<NewPostScreen> createState() => _NewPostScreenState();
}

class _NewPostScreenState extends ConsumerState<NewPostScreen> {
  final TextEditingController _text = TextEditingController();
  final String _id = Id.create();
  String? _photo;

  bool get _isEmpty => _text.text.trim().isEmpty && _photo == null;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _addPhoto() => ref.read(messengerProvider).attempt(() async {
    final photo = await choosePhoto(context, ref);
    if (photo != null && mounted) setState(() => _photo = photo);
  });

  Future<void> _publish() async {
    final isSent = await ref
        .read(messengerProvider)
        .attempt(
          () => ref
              .read(feedProvider.notifier)
              .publish(id: _id, text: _text.text.trim(), photo: _photo),
        );
    if (!isSent || !mounted) return;
    _text.clear();
    setState(() => _photo = null); // nothing to lose anymore
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LeaveGuard(
      hasChanges: !_isEmpty,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.feedNew)),
        body: PageWidth(
          child: ListView(
            padding: EdgeInsets.all(16.w),
            children: [
              AppTextField(
                controller: _text,
                hint: l10n.feedWrite,
                capitalization: TextCapitalization.sentences,
                minLines: 5,
                maxLines: 12,
                onChanged: (_) => setState(() {}),
              ),
              const Gap(12),
              if (_photo case final photo?)
                Stack(
                  children: [
                    AppImage(
                      photo,
                      height: 220.h,
                      width: double.infinity,
                      borderRadius: context.corners.card,
                    ),
                    PositionedDirectional(
                      end: 8.w,
                      top: 8.h,
                      child: IconButton.filled(
                        tooltip: l10n.mediaRemove,
                        onPressed: () => setState(() => _photo = null),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ),
                  ],
                )
              else
                AppButton(
                  label: l10n.feedAddPhoto,
                  icon: Icons.add_a_photo_outlined,
                  style: AppButtonStyle.outlined,
                  onPressed: _addPhoto,
                ),
              const Gap(24),
              AppButton(
                label: l10n.feedPublish,
                onPressed: _isEmpty ? null : _publish,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
