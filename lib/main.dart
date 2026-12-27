import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'constants/app_constants.dart';
import 'constants/custome_theme.dart';
import 'helpers/all_routes.dart';
import 'helpers/di.dart';
import 'helpers/error_reporting.dart';
import 'helpers/helper_methods.dart';
import 'helpers/navigation_service.dart';
import 'helpers/session.dart';
import 'loading_screen.dart';
import 'networks/dio/dio.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setUpErrorReporting();
  await GetStorage.init();
  diSetup();
  await Session.load();
  DioSingleton.instance.create();
  await lockPortrait();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, __) => MaterialApp(
        title: kAppName,
        theme: CustomTheme.mainTheme,
        debugShowCheckedModeBanner: false,
        navigatorKey: NavigationService.navigatorKey,
        onGenerateRoute: RouteGenerator.generateRoute,
        onUnknownRoute: RouteGenerator.unknownRoute,
        builder: (_, child) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: kStatusBarStyle,
          child: child!,
        ),
        home: const Loading(),
      ),
    );
  }
}
