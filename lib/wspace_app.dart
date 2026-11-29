import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/routing/app_router.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/widgets/custom_app_bar_with_no_leading.dart";

class WspaceApp extends StatelessWidget {
  const WspaceApp({super.key, required this.appRouter});

  final AppRouter appRouter;

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          navigatorKey: AppRouter.navigatorKey,
          theme: AppFonts.appTheme,
          onGenerateRoute: appRouter.onGenerateRoute,
          builder: (context, widget) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: widget ?? const SizedBox.shrink(),
            );
          },
          home: const _BaseSetupPlaceholderScreen(),
        );
      },
    );
  }
}

class _BaseSetupPlaceholderScreen extends StatelessWidget {
  const _BaseSetupPlaceholderScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBarWithNoLeading(text: AppConstants.appName),
      body: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.check_circle_outline_rounded,
                size: 72.sp,
                color: AppColors.successGreen,
              ),
              verticalSpace(16),
              Text(
                "تم تهيئة البنية الأساسية للتطبيق بنجاح",
                textAlign: TextAlign.center,
                style: AppFonts.headlineMedium,
              ),
              verticalSpace(8),
              Text(
                "تطبيق Wspace جاهز الآن لبدء تطوير المميزات",
                textAlign: TextAlign.center,
                style: AppFonts.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
