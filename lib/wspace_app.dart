import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/routing/app_router.dart";

class WspaceApp extends StatelessWidget {
  const WspaceApp({
    super.key,
    required this.appRouter,
    required this.initialRoute,
  });

  final AppRouter appRouter;
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: ThemeData(useMaterial3: true, fontFamily: "Cairo"),
            onGenerateRoute: appRouter.onGenerateRoute,
            initialRoute: initialRoute,
            builder: (context, widget) {
              return Directionality(
                textDirection: .rtl,
                child: widget ?? const SizedBox.shrink(),
              );
            },
          ),
        );
      },
    );
  }
}
