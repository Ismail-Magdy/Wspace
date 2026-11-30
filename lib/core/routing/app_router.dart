import "package:flutter/material.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/core/widgets/base_placeholder_screen.dart";
import "package:wspace/core/widgets/unknown_route_screen.dart";

class AppRouter {
  Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      // Example route for a screen
      // /// OnBoarding Screen
      // case Routes.onBoardingScreen:
      //   return MaterialPageRoute(
      //     builder: (_) => BlocProvider<OnBoardingCubit>(
      //       create: (context) => getIt<OnBoardingCubit>(),
      //       child: const OnBoardingScreen(),
      //     ),
      //   );

      case Routes.basePlaceholderScreen:
        return MaterialPageRoute(builder: (_) => BasePlaceholderScreen());

      default:
        return MaterialPageRoute(builder: (_) => const UnknownRouteScreen());
    }
  }
}
