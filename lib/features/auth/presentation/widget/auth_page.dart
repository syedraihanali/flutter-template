import '../../../../core/ui.dart';

/// What login, registration and "forgot password" have in common: a title, a
/// form that stays above the keyboard, and the messages of the server at the
/// right fields.
class AuthPage extends StatefulWidget {
  const AuthPage({
    required this.title,
    required this.text,
    required this.action,
    required this.onSubmit,
    required this.fields,
    this.notice,
    this.footer,
    super.key,
  });

  final String title;
  final String text;

  /// The label of the button.
  final String action;

  /// Runs when all fields are fine.
  final Future<void> Function() onSubmit;

  /// Builds the fields. `errors` holds what the server said about each of them.
  final List<Widget> Function(Map<String, String> errors) fields;

  /// Shown above the fields.
  final String? notice;

  /// Shown below the button.
  final Widget? footer;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final GlobalKey<FormState> _form = GlobalKey();
  Map<String, String> _errors = const {};

  Future<void> _submit() async {
    hideKeyboard();
    setState(() => _errors = const {});
    if (!_form.currentState!.validate()) return;
    try {
      await widget.onSubmit();
    } on Failure catch (failure) {
      if (failure.fields.isEmpty) rethrow; // the button shows it
      if (mounted) setState(() => _errors = failure.fields);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: SafeArea(
      child: PageWidth(
        maxWidth: 480,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
          child: AutofillGroup(
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.title, style: AppText.headline),
                  const Gap(6),
                  Text(
                    widget.text,
                    style: AppText.body.colored(context.colors.textMuted),
                  ),
                  const Gap(24),
                  if (widget.notice case final notice?) ...[
                    NoticeBox(text: notice, color: context.colors.warning),
                    const Gap(20),
                  ],
                  ...widget.fields(_errors).separatedBy(const Gap(16)),
                  const Gap(24),
                  AppButton(label: widget.action, onPressed: _submit),
                  if (widget.footer case final footer?) ...[
                    const Gap(12),
                    Center(child: footer),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
