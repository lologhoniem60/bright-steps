import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import 'config/theme/theme_manager.dart';
import 'core/api/api_manager.dart';
import 'core/prefs_manager/prefs_manager.dart';
import 'core/resources/routes_manager.dart';
import 'core/resources/strings_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ScreenUtilPlus.ensureScreenSize();
  await PrefsManager.init();
  ApiManager.init();
  runApp(const BrightStepsApp());
}

class BrightStepsApp extends StatelessWidget {
  const BrightStepsApp({super.key});



  @override
  Widget build(BuildContext context) {
    return  ScreenUtilPlusInit(
      designSize: const Size(452, 958),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          title: StringsManager.appTitle,
          debugShowCheckedModeBanner: false,
          theme: ThemeManager.light,
          onGenerateRoute: RouteGenerator.getRoute,
          initialRoute: Routes.splashRoute,
        );
      },
    );
  }
}
