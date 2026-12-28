import '../../../app/routes.dart';
import '../../../core/ui.dart';

/// The texts are not translated, because no user sees this page.
class ShowcaseScreen extends ConsumerStatefulWidget {
  const ShowcaseScreen({super.key});

  @override
  ConsumerState<ShowcaseScreen> createState() => _ShowcaseScreenState();
}

class _ShowcaseScreenState extends ConsumerState<ShowcaseScreen> {
  int _quantity = 1;
  int _stars = 4;
  int _mistakes = 0;
  int _number = 1250;
  double _progress = 0.4;
  bool _isOpen = false;
  bool _hasConfetti = false;
  String? _size;

  Future<void> _wait() => Future<void>.delayed(const Duration(seconds: 1));

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(themeProvider).mode;
    final isDark = context.isDark;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Showcase'),
        actions: [
          IconButton(
            tooltip: 'Light or dark',
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => ref
                .read(themeProvider.notifier)
                .setMode(isDark ? ThemeMode.light : ThemeMode.dark),
          ),
        ],
      ),
      body: Stack(
        children: [
          PageWidth(
            child: ListView(
              padding: EdgeInsets.all(16.w),
              children: [
                _Section('Colors (${mode.name})', const _Colors()),
                const _Section('Texts', _Texts()),
                _Section('Buttons', _buildButtons()),
                _Section('Input', _buildInput()),
                _Section('Messages', _buildMessages(context)),
                _Section('Pieces', _buildPieces(context)),
                _Section('Pictures', _buildPictures()),
                _Section('Animations', _buildAnimations()),
                _Section('Loading', _buildLoading()),
                _Section('Pages', _buildPages(context)),
              ],
            ),
          ),
          if (_hasConfetti)
            Positioned.fill(
              child: Confetti(
                onDone: () => setState(() => _hasConfetti = false),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildButtons() => Column(
    children: [
      for (final style in AppButtonStyle.values) ...[
        AppButton(
          label: style.name.capitalized,
          style: style,
          icon: Icons.bolt_rounded,
          onPressed: _wait,
        ),
        const Gap(8),
      ],
      AppButton(
        label: 'Dangerous, and it fails',
        isDangerous: true,
        onPressed: () async {
          await _wait();
          throw const Failure(FailureType.noInternet);
        },
      ),
      const Gap(8),
      const AppButton(label: 'Switched off', onPressed: null),
    ],
  );

  Widget _buildInput() => Column(
    children: [
      const AppTextField(
        label: 'Email',
        hint: 'name@example.com',
        icon: Icons.mail_outline,
      ),
      const Gap(12),
      const AppTextField(label: 'Password', isPassword: true),
      const Gap(12),
      const AppTextField(label: 'With an error', error: 'Already taken'),
      const Gap(12),
      AppTextField(
        label: 'Card number',
        keyboardType: TextInputType.number,
        formatters: [InputFormat.cardNumber],
      ),
      const Gap(12),
      AppDropdown<String>(
        label: 'Size',
        hint: 'Choose one',
        items: const ['Small', 'Medium', 'Large'],
        text: (size) => size,
        value: _size,
        onChanged: (size) => setState(() => _size = size),
      ),
      const Gap(12),
      AppSearchField(onSearch: (_) {}),
      const Gap(16),
      Shake(
        trigger: _mistakes,
        child: CodeField(
          length: 4,
          hasFocusAtStart: false,
          hasError: _mistakes > 0,
          onCompleted: (_) => setState(() => _mistakes++),
        ),
      ),
    ],
  );

  Widget _buildMessages(BuildContext context) {
    final messenger = ref.read(messengerProvider);
    return Wrap(
      spacing: 8.w,
      children: [
        for (final MapEntry(:key, :value) in <String, VoidCallback>{
          'Success': () => messenger.success('Saved'),
          'Info': () => messenger.info('A new version is ready'),
          'Warning': () => messenger.warning('Almost full'),
          'Error': () =>
              messenger.error(const Failure(FailureType.maintenance)),
          'Undo': () => messenger.undo('Deleted', () {}),
          'Question': () => messenger.confirm(title: 'Are you sure?'),
          'Block': () => messenger.whileLoading(_wait()),
          'Sheet': () => _openSheet(context),
        }.entries)
          ActionChip(label: Text(key), onPressed: value),
      ],
    );
  }

  Future<void> _openSheet(BuildContext context) => showOptions<int>(
    context,
    title: 'Photo',
    options: const [
      SheetOption(1, 'Share', icon: Icons.share_outlined),
      SheetOption(2, 'Delete', icon: Icons.delete_outline, isDangerous: true),
    ],
  );

  Widget _buildPieces(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            const AppBadge('New'),
            AppBadge('Paid', color: colors.success, icon: Icons.check),
            AppBadge('Late', color: colors.danger),
            AppBadge('Waiting', color: colors.warning),
          ],
        ),
        const Gap(12),
        NoticeBox(text: 'Something to know.', onAction: () {}),
        const Gap(12),
        AppCard(onTap: () {}, child: const Text('A card that can be tapped')),
        const Gap(12),
        Row(
          children: [
            QuantityStepper(
              value: _quantity,
              onChanged: (value) => setState(() => _quantity = value),
            ),
            const Gap(12),
            Expanded(
              child: FittedBox(
                child: StarRating(
                  value: _stars.toDouble(),
                  onChanged: (stars) => setState(() => _stars = stars),
                ),
              ),
            ),
          ],
        ),
        const Gap(12),
        Text(
          '${const Money(129900, 'USD').text('en')}   '
          '${1234567.compact('en')}   ${2350.distance('en')}   '
          '${(1.5 * 1024 * 1024).fileSize('en')}',
        ),
      ],
    );
  }

  Widget _buildPictures() => Row(
    children: [
      AppImage(
        Assets.images.placeholderImage.path,
        width: 90.w,
        height: 64.h,
        borderRadius: context.corners.small,
      ),
      const Gap(12),
      AppImage(null, width: 64.r, height: 64.r),
      const Gap(12),
      const AppAvatar(name: 'Ada Lovelace', isOnline: true),
      const Gap(8),
      const AppAvatar(name: 'Alan Turing', isOnline: false),
    ],
  );

  Widget _buildAnimations() => Column(
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ProgressRing(
            value: _progress,
            child: Text('${(_progress * 100).round()}%'),
          ),
          CountUp(value: _number, style: AppText.headline.steadyDigits),
          const Pulse(child: Icon(Icons.favorite, size: 32)),
          const TypingDots(),
          SizedBox.square(
            dimension: 72.r,
            child: Center(
              child: RippleRings(
                spread: 16,
                child: Icon(Icons.call, size: 28.sp),
              ),
            ),
          ),
        ],
      ),
      const Gap(12),
      ProgressBar(value: _progress),
      const Gap(12),
      ExpandArea(
        isOpen: _isOpen,
        child: const NoticeBox(text: 'This part opens and closes.'),
      ),
      Wrap(
        spacing: 8.w,
        children: [
          ActionChip(
            label: const Text('Change'),
            onPressed: () => setState(() {
              _progress = _progress > 0.9 ? 0.1 : _progress + 0.2;
              _number += 375;
            }),
          ),
          ActionChip(
            label: const Text('Open'),
            onPressed: () => setState(() => _isOpen = !_isOpen),
          ),
          ActionChip(
            label: const Text('Confetti'),
            onPressed: () => setState(() => _hasConfetti = true),
          ),
        ],
      ),
    ],
  );

  Widget _buildLoading() =>
      SizedBox(height: 220.h, child: const SkeletonList(count: 3));

  Widget _buildPages(BuildContext context) => Wrap(
    spacing: 8.w,
    children: [
      for (final (label, path) in const [
        ('Welcome', Routes.welcome),
        ('Login', Routes.login),
        ('Sign up', Routes.register),
        ('Not found', '/no-such-page'),
      ])
        ActionChip(label: Text(label), onPressed: () => context.push(path)),
    ],
  );
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.child);

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: 28.h),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [SectionTitle(title), const Gap(12), child],
    ),
  );
}

class _Colors extends StatelessWidget {
  const _Colors();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: [
        for (final (name, color) in [
          ('primary', colors.primary),
          ('secondary', colors.secondary),
          ('background', colors.background),
          ('surface', colors.surface),
          ('surfaceMuted', colors.surfaceMuted),
          ('border', colors.border),
          ('text', colors.text),
          ('textMuted', colors.textMuted),
          ('textFaint', colors.textFaint),
          ('success', colors.success),
          ('warning', colors.warning),
          ('danger', colors.danger),
          ('info', colors.info),
        ])
          Container(
            width: 104.w,
            padding: EdgeInsets.all(8.r),
            decoration: BoxDecoration(
              color: color,
              borderRadius: context.corners.small,
              border: Border.all(color: colors.border),
            ),
            child: Text(
              '$name\n${color.hex}',
              style: AppText.size(11).colored(color.readableText),
            ),
          ),
      ],
    );
  }
}

class _Texts extends StatelessWidget {
  const _Texts();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (name, style) in [
        ('display', AppText.display),
        ('headline', AppText.headline),
        ('title', AppText.title),
        ('subtitle', AppText.subtitle),
        ('body', AppText.body),
        ('label', AppText.label),
        ('caption', AppText.caption),
      ])
        Text('AppText.$name', style: style),
    ],
  );
}
