import "package:firebase_core/firebase_core.dart";
import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/di/dependency_injection.dart";
import "package:wspace/core/routing/app_router.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/firebase_options.dart";
import "package:wspace/wspace_app.dart";

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([.portraitUp, .portraitDown]);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await setupDependencies();
  await ScreenUtil.ensureScreenSize();

  String initialRoute = Routes.basePlaceholderScreen;

  runApp(WspaceApp(appRouter: AppRouter(), initialRoute: initialRoute));
}
