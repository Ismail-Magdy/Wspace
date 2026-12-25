import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:wspace/core/di/dependency_injection.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/core/widgets/base_placeholder_screen.dart";
import "package:wspace/core/widgets/unknown_route_screen.dart";
import "package:wspace/features/auth/presentation/cubit/forgot_password_cubit.dart";
import "package:wspace/features/auth/presentation/cubit/sign_in_cubit.dart";
import "package:wspace/features/auth/presentation/cubit/sign_up_cubit.dart";
import "package:wspace/features/auth/presentation/screens/auth_entry_screen.dart";
import "package:wspace/features/auth/presentation/screens/forgot_password_screen.dart";
import "package:wspace/features/auth/presentation/screens/login_screen.dart";
import "package:wspace/features/auth/presentation/screens/sign_up_screen.dart";
import "package:wspace/features/home/presentation/cubit/home_cubit.dart";
import "package:wspace/features/home/presentation/cubit/search_cubit.dart";
import "package:wspace/features/home/presentation/screens/home_screen.dart";
import "package:wspace/features/home/presentation/screens/search_screen.dart";
import "package:wspace/features/notifications/presentation/screens/notifications_screen.dart";
import "package:wspace/features/onboarding/presentation/cubit/onboarding_cubit.dart";
import "package:wspace/features/onboarding/presentation/screens/onboarding_screen.dart";
import "package:wspace/features/root/presentation/screens/root_screen.dart";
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

      case Routes.onBoardingScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider<OnboardingCubit>(
            create: (_) => getIt<OnboardingCubit>(),
            child: const OnboardingScreen(),
          ),
        );

      case Routes.authEntryScreen:
        return MaterialPageRoute(builder: (_) => const AuthEntryScreen());

      case Routes.signUpScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider<SignUpCubit>(
            create: (_) => getIt<SignUpCubit>(),
            child: const SignUpScreen(),
          ),
        );

      case Routes.loginScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider<SignInCubit>(
            create: (_) => getIt<SignInCubit>(),
            child: LoginScreen(initialEmail: _stringArgument(settings)),
          ),
        );

      case Routes.forgotPasswordScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider<ForgotPasswordCubit>(
            create: (_) => getIt<ForgotPasswordCubit>(),
            child: ForgotPasswordScreen(
              initialEmail: _stringArgument(settings),
            ),
          ),
        );

      case Routes.rootScreen:
        return MaterialPageRoute(
          builder: (_) => RootScreen(
            homeTab: BlocProvider<HomeCubit>(
              create: (_) => getIt<HomeCubit>()..load(),
              child: const HomeScreen(),
            ),
          ),
        );

      case Routes.searchScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider<SearchCubit>(
            create: (_) => getIt<SearchCubit>()..load(),
            child: const SearchScreen(),
          ),
        );

      case Routes.notificationsScreen:
        return MaterialPageRoute(builder: (_) => const NotificationsScreen());

      // Placeholder Until The Space Details Feature Is Built
      case Routes.workspaceDetailsScreen:
        final name = _stringArgument(settings);
        return MaterialPageRoute(
          builder: (_) => BasePlaceholderScreen(
            title: (name == null || name.isEmpty) ? "تفاصيل المكان" : name,
          ),
        );

      default:
        return MaterialPageRoute(builder: (_) => const UnknownRouteScreen());
    }
  }

  String? _stringArgument(RouteSettings settings) {
    final argument = settings.arguments;
    return argument is String ? argument : null;
  }
}
