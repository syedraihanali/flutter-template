import '../../gen/l10n/app_localizations.dart';
import '../errors/failure.dart';

extension FailureText on Failure {
  /// What the user reads. The reason of the server comes first, because it
  /// knows more.
  String text(AppLocalizations l10n) =>
      serverMessage ??
      switch (type) {
        FailureType.noInternet => l10n.errorNoInternet,
        FailureType.timeout => l10n.errorTimeout,
        FailureType.cancelled => l10n.errorCancelled,
        FailureType.sessionExpired => l10n.errorSessionExpired,
        FailureType.unauthorised => l10n.errorUnauthorised,
        FailureType.forbidden => l10n.errorForbidden,
        FailureType.notFound => l10n.errorNotFound,
        FailureType.conflict => l10n.errorConflict,
        FailureType.validation => l10n.errorValidation,
        FailureType.tooLarge => l10n.errorTooLarge,
        FailureType.tooManyRequests => l10n.errorTooManyRequests,
        FailureType.maintenance => l10n.errorMaintenance,
        FailureType.server => l10n.errorServer,
        FailureType.badData => l10n.errorBadData,
        FailureType.outdatedApp => l10n.errorOutdatedApp,
        FailureType.noServer => l10n.errorNoServer,
        FailureType.storage => l10n.errorStorage,
        FailureType.permission => l10n.errorPermission,
        FailureType.unknown => l10n.errorUnknown,
      };
}
