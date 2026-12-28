import '../../../app/routes.dart';
import '../../../core/ui.dart';
import '../data/auth_repository.dart';
import 'widget/auth_page.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final session = ref.read(sessionProvider.notifier);
    final tokens = await ref
        .read(authRepositoryProvider)
        .login(email: _email.text.trim(), password: _password.text);
    // The router leaves this page as soon as somebody is logged in.
    await session.signIn(tokens);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final from = GoRouterState.of(context).uri.queryParameters['from'];
    return AuthPage(
      title: l10n.authLoginTitle,
      text: l10n.authLoginText,
      notice: ref.watch(sessionProvider).isExpired ? l10n.authExpired : null,
      action: l10n.authLogin,
      onSubmit: _login,
      fields: (errors) => [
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
          validator: Validate(l10n).required,
          isPassword: true,
          autofillHints: const [AutofillHints.password],
        ),
      ],
      footer: Column(
        children: [
          for (final feature in ref.watch(featuresProvider))
            ...feature.loginOptions,
          TextButton(
            onPressed: () => context.push(Routes.forgotPassword),
            child: Text(l10n.authForgot),
          ),
          LinkText(
            text: l10n.authNoAccount,
            link: l10n.authRegister,
            onTap: () => context.push(
              Uri(
                path: Routes.register,
                queryParameters: from == null ? null : {'from': from},
              ).toString(),
            ),
          ),
        ],
      ),
    );
  }
}
