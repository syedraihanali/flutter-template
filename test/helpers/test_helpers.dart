import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:get_storage/get_storage.dart';
import 'package:template_flutter/constants/custome_theme.dart';
import 'package:template_flutter/helpers/all_routes.dart';
import 'package:template_flutter/helpers/navigation_service.dart';
import 'package:template_flutter/helpers/session.dart';

/// Sets up both storages, empty, and a logged-out session.
///
/// Call in `setUpAll()`.
Future<void> setUpTestDependencies() async {
  TestWidgetsFlutterBinding.ensureInitialized();

  // A folder of its own: test files run at the same time.
  final Directory storage = Directory.systemTemp.createTempSync('app_test');
  addTearDown(() => storage.deleteSync(recursive: true));

  // Stub the path_provider channel so GetStorage.init() doesn't throw
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/path_provider'),
    (MethodCall methodCall) async {
      if (methodCall.method == 'getApplicationDocumentsDirectory') {
        return storage.path;
      }
      return null;
    },
  );

  await GetStorage.init();

  final GetIt locator = GetIt.instance;
  await locator.reset();
  locator.registerSingleton<GetStorage>(GetStorage());
  FlutterSecureStorage.setMockInitialValues({});
  await Session.load();
}

/// Tears down GetIt after tests.
///
/// Call in `tearDownAll()`.
Future<void> tearDownTestDependencies() async {
  await GetIt.instance.reset();
}

/// Wraps a widget in the necessary ScreenUtilInit + MaterialApp shell
/// so it can be tested in isolation with proper ScreenUtil, navigation,
/// and routing support.
Widget testableWidget(Widget child) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    minTextAdapt: true,
    splitScreenMode: true,
    builder: (_, __) {
      return MaterialApp(
        theme: CustomTheme.mainTheme,
        navigatorKey: NavigationService.navigatorKey,
        onGenerateRoute: RouteGenerator.generateRoute,
        onUnknownRoute: RouteGenerator.unknownRoute,
        home: child,
      );
    },
  );
}

/// Wraps a widget in a minimal MaterialApp (no ScreenUtil) for testing
/// simple widgets that don't depend on .h/.w/.r/.sp.
Widget simpleTestableWidget(Widget child) {
  return MaterialApp(
    home: Scaffold(body: child),
  );
}
