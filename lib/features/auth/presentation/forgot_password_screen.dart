import '../../../core/ui.dart';
import '../data/auth_repository.dart';
import 'widget/auth_page.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final TextEditingController _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final email = _email.text.trim();
    final text = context.l10n.authLinkSent(email);
    await ref.read(authRepositoryProvider).sendResetLink(email);
    ref.read(messengerProvider).success(text);
    if (mounted && context.canPop()) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AuthPage(
      title: l10n.authForgotTitle,
      text: l10n.authForgotText,
      action: l10n.authSendLink,
      onSubmit: _send,
      fields: (errors) => [
        AppTextField(
          label: l10n.authEmail,
          controller: _email,
          error: errors['email'],
          validator: Validate(l10n).email,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
        ),
      ],
    );
  }
}
