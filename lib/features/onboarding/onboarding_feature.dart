import 'package:flutter_riverpod/misc.dart' show ProviderListenable;

import '../../app/routes.dart';
import '../../core/ui.dart';
import 'controller/onboarding_controller.dart';
import 'presentation/onboarding_screen.dart';

/// A few pages that explain the app, shown once after the installation.
final class OnboardingFeature extends AppFeature {
  const OnboardingFeature();

  @override
  String get name => 'onboarding';

  @override
  List<RouteBase> get routes => [
    appRoute(
      Routes.welcome,
      (_) => const OnboardingScreen(),
      transition: AppTransition.fade,
    ),
  ];

  @override
  String? redirect(Ref ref, GoRouterState state) =>
      ref.read(onboardingDoneProvider) ? null : Routes.welcome;

  @override
  List<ProviderListenable<Object?>> get redirectTriggers => [
    onboardingDoneProvider,
  ];
}
