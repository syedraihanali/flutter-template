import '../../../app/routes.dart';
import '../../../core/ui.dart';
import '../data/auth_repository.dart';
import 'widget/auth_page.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final session = ref.read(sessionProvider.notifier);
    final tokens = await ref
        .read(authRepositoryProvider)
        .register(
          name: _name.text.trim(),
          email: _email.text.trim(),
          password: _password.text,
        );
    await session.signIn(tokens);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AuthPage(
      title: l10n.authRegisterTitle,
      text: l10n.authRegisterText,
      action: l10n.authRegister,
      onSubmit: _register,
      fields: (errors) => [
        AppTextField(
          label: l10n.authName,
          controller: _name,
          error: errors['name'],
          validator: Validate(l10n).required,
          capitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
        ),
        AppTextField(
          label: l10n.authEmail,
          controller: _email,
          error: errors['email'],
          validator: Validate(l10n).email,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email],
        ),
        AppTextField(
          label: l10n.authPassword,
          controller: _password,
          error: errors['password'],
          validator: Validate(l10n).password,
          isPassword: true,
          autofillHints: const [AutofillHints.newPassword],
        ),
      ],
      footer: LinkText(
        text: l10n.authHasAccount,
        link: l10n.authLogin,
        onTap: () =>
            context.canPop() ? context.pop() : context.go(Routes.login),
      ),
    );
  }
}
