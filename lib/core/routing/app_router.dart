import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:wspace/core/di/dependency_injection.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/core/widgets/base_placeholder_screen.dart";
import "package:wspace/core/widgets/unknown_route_screen.dart";
import "package:wspace/features/splash/presentation/cubit/splash_cubit.dart";
import "package:wspace/features/splash/presentation/screens/splash_screen.dart";

class AppRouter {
  Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.splashScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider<SplashCubit>(
            create: (_) => getIt<SplashCubit>(),
            child: const SplashScreen(),
          ),
        );

      // Placeholders Until The Onboarding, Auth, And Home Features Are Built
      case Routes.onBoardingScreen:
        return MaterialPageRoute(
          builder: (_) =>
              const BasePlaceholderScreen(title: "التعريف بالتطبيق"),
        );

      case Routes.loginScreen:
        return MaterialPageRoute(
          builder: (_) => const BasePlaceholderScreen(title: "تسجيل الدخول"),
        );

      case Routes.homeScreen:
        return MaterialPageRoute(
          builder: (_) => const BasePlaceholderScreen(title: "الرئيسية"),
        );

      default:
        return MaterialPageRoute(builder: (_) => const UnknownRouteScreen());
    }
  }
}
