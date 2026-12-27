import '../common_widgets/custom_toast.dart';
import '../networks/exception_handler/failure.dart';

/// Messages for the user. The texts are in exception_handler/failure.dart.
class ErrorMessageHandler {
  static String getErrorMessage(Object error) => Failure.from(error).message;

  static void showErrorToast(Object error) =>
      customToastMessage('Error', getErrorMessage(error));
}
