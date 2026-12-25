import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:wspace/core/di/dependency_injection.dart";
import "package:wspace/core/routing/route_arguments.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/core/widgets/unknown_route_screen.dart";
import "package:wspace/features/auth/presentation/cubit/forgot_password_cubit.dart";
import "package:wspace/features/auth/presentation/cubit/sign_in_cubit.dart";
import "package:wspace/features/auth/presentation/cubit/sign_up_cubit.dart";
import "package:wspace/features/auth/presentation/screens/auth_entry_screen.dart";
import "package:wspace/features/auth/presentation/screens/forgot_password_screen.dart";
import "package:wspace/features/auth/presentation/screens/login_screen.dart";
import "package:wspace/features/auth/presentation/screens/sign_up_screen.dart";
import "package:wspace/features/bookings/domain/entities/booking.dart";
import "package:wspace/features/bookings/domain/entities/booking_draft.dart";
import "package:wspace/features/bookings/presentation/cubit/booking_details_cubit.dart";
import "package:wspace/features/bookings/presentation/cubit/booking_review_cubit.dart";
import "package:wspace/features/bookings/presentation/cubit/booking_schedule_cubit.dart";
import "package:wspace/features/bookings/presentation/cubit/my_bookings_cubit.dart";
import "package:wspace/features/bookings/presentation/screens/booking_details_screen.dart";
import "package:wspace/features/bookings/presentation/screens/booking_done_screen.dart";
import "package:wspace/features/bookings/presentation/screens/booking_review_screen.dart";
import "package:wspace/features/bookings/presentation/screens/booking_schedule_screen.dart";
import "package:wspace/features/bookings/presentation/screens/my_bookings_screen.dart";
import "package:wspace/features/favorites/presentation/cubit/favorite_workspaces_cubit.dart";
import "package:wspace/features/favorites/presentation/screens/favorites_screen.dart";
import "package:wspace/features/home/presentation/cubit/home_cubit.dart";
import "package:wspace/features/home/presentation/cubit/search_cubit.dart";
import "package:wspace/features/home/presentation/screens/home_screen.dart";
import "package:wspace/features/home/presentation/screens/search_screen.dart";
import "package:wspace/features/notifications/presentation/screens/notifications_screen.dart";
import "package:wspace/features/onboarding/presentation/cubit/onboarding_cubit.dart";
import "package:wspace/features/onboarding/presentation/screens/onboarding_screen.dart";
import "package:wspace/features/profile/domain/entities/voucher.dart";
import "package:wspace/features/profile/presentation/cubit/app_settings_cubit.dart";
import "package:wspace/features/profile/presentation/cubit/edit_profile_cubit.dart";
import "package:wspace/features/profile/presentation/cubit/logout_cubit.dart";
import "package:wspace/features/profile/presentation/cubit/points_cubit.dart";
import "package:wspace/features/profile/presentation/cubit/profile_cubit.dart";
import "package:wspace/features/profile/presentation/cubit/redeem_points_cubit.dart";
import "package:wspace/features/profile/presentation/screens/edit_profile_screen.dart";
import "package:wspace/features/profile/presentation/screens/logout_screen.dart";
import "package:wspace/features/profile/presentation/screens/personal_info_screen.dart";
import "package:wspace/features/profile/presentation/screens/points_screen.dart";
import "package:wspace/features/profile/presentation/screens/profile_screen.dart";
import "package:wspace/features/profile/presentation/screens/redeem_points_screen.dart";
import "package:wspace/features/profile/presentation/screens/redeem_success_screen.dart";
import "package:wspace/features/root/presentation/screens/root_screen.dart";
import "package:wspace/features/splash/presentation/cubit/splash_cubit.dart";
import "package:wspace/features/splash/presentation/screens/splash_screen.dart";
import "package:wspace/features/workspace_details/presentation/cubit/workspace_details_cubit.dart";
import "package:wspace/features/workspace_details/presentation/screens/photo_viewer_screen.dart";
import "package:wspace/features/workspace_details/presentation/screens/room_details_screen.dart";
import "package:wspace/features/workspace_details/presentation/screens/workspace_details_screen.dart";

class AppRouter {
  Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.splashScreen:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider<SplashCubit>(
            create: (_) => getIt<SplashCubit>(),
            child: const SplashScreen(),
          ),
        );

      case Routes.onBoardingScreen:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider<OnboardingCubit>(
            create: (_) => getIt<OnboardingCubit>(),
            child: const OnboardingScreen(),
          ),
        );

      case Routes.authEntryScreen:
        return _page(settings, const AuthEntryScreen());

      case Routes.signUpScreen:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider<SignUpCubit>(
            create: (_) => getIt<SignUpCubit>(),
            child: const SignUpScreen(),
          ),
        );

      case Routes.loginScreen:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider<SignInCubit>(
            create: (_) => getIt<SignInCubit>(),
            child: LoginScreen(initialEmail: _stringArgument(settings)),
          ),
        );

      case Routes.forgotPasswordScreen:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider<ForgotPasswordCubit>(
            create: (_) => getIt<ForgotPasswordCubit>(),
            child: ForgotPasswordScreen(
              initialEmail: _stringArgument(settings),
            ),
          ),
        );

      case Routes.rootScreen:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => RootScreen(
            initialTab: switch (settings.arguments) {
              final RootTab tab => tab,
              _ => RootTab.home,
            },
            homeTab: BlocProvider<HomeCubit>(
              create: (_) => getIt<HomeCubit>()..load(),
              child: const HomeScreen(),
            ),
            bookingsTab: BlocProvider<MyBookingsCubit>(
              create: (_) => getIt<MyBookingsCubit>()..start(),
              child: const MyBookingsScreen(),
            ),
            favoritesTab: BlocProvider<FavoriteWorkspacesCubit>(
              create: (_) => getIt<FavoriteWorkspacesCubit>(),
              child: const FavoritesScreen(),
            ),
            profileTab: MultiBlocProvider(
              providers: [
                BlocProvider<ProfileCubit>(
                  create: (_) => getIt<ProfileCubit>()..start(),
                ),
                BlocProvider<AppSettingsCubit>(
                  create: (_) => getIt<AppSettingsCubit>()..load(),
                ),
              ],
              child: const ProfileScreen(),
            ),
          ),
        );

      case Routes.searchScreen:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider<SearchCubit>(
            create: (_) => getIt<SearchCubit>()..load(),
            child: const SearchScreen(),
          ),
        );

      case Routes.notificationsScreen:
        return _page(settings, const NotificationsScreen());

      case Routes.workspaceDetailsScreen:
        final workspaceId = _stringArgument(settings);
        if (workspaceId == null || workspaceId.isEmpty) {
          return _unknown(settings);
        }
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider<WorkspaceDetailsCubit>(
            create: (_) => getIt<WorkspaceDetailsCubit>()..load(workspaceId),
            child: WorkspaceDetailsScreen(workspaceId: workspaceId),
          ),
        );

      case Routes.roomDetailsScreen:
        return switch (settings.arguments) {
          final RoomDetailsArgs args => _page(
            settings,
            RoomDetailsScreen(args: args),
          ),
          _ => _unknown(settings),
        };

      case Routes.photoViewerScreen:
        return switch (settings.arguments) {
          final PhotoViewerArgs args => _page(
            settings,
            PhotoViewerScreen(args: args),
          ),
          _ => _unknown(settings),
        };

      case Routes.bookingScheduleScreen:
        return switch (settings.arguments) {
          final BookingScheduleArgs args => MaterialPageRoute(
            settings: settings,
            builder: (_) => BlocProvider<BookingScheduleCubit>(
              create: (_) => getIt<BookingScheduleCubit>()..load(args),
              child: BookingScheduleScreen(args: args),
            ),
          ),
          _ => _unknown(settings),
        };

      case Routes.bookingReviewScreen:
        return switch (settings.arguments) {
          final BookingDraft draft => MaterialPageRoute(
            settings: settings,
            builder: (_) => BlocProvider<BookingReviewCubit>(
              create: (_) => getIt<BookingReviewCubit>(param1: draft),
              child: const BookingReviewScreen(),
            ),
          ),
          _ => _unknown(settings),
        };

      case Routes.bookingDoneScreen:
        return switch (settings.arguments) {
          final Booking booking => _page(
            settings,
            BookingDoneScreen(booking: booking),
          ),
          _ => _unknown(settings),
        };

      case Routes.bookingDetailsScreen:
        final code = _stringArgument(settings);
        if (code == null || code.isEmpty) {
          return _unknown(settings);
        }
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider<BookingDetailsCubit>(
            create: (_) => getIt<BookingDetailsCubit>()..watch(code),
            child: BookingDetailsScreen(code: code),
          ),
        );

      case Routes.personalInfoScreen:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider<ProfileCubit>(
            create: (_) => getIt<ProfileCubit>()..start(),
            child: const PersonalInfoScreen(),
          ),
        );

      // Pops With True Once Saved
      case Routes.editProfileScreen:
        return MaterialPageRoute<bool>(
          settings: settings,
          builder: (_) => BlocProvider<EditProfileCubit>(
            create: (_) => getIt<EditProfileCubit>()..load(),
            child: const EditProfileScreen(),
          ),
        );

      case Routes.pointsScreen:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider<PointsCubit>(
                create: (_) => getIt<PointsCubit>()..start(),
              ),
              BlocProvider<AppSettingsCubit>(
                create: (_) => getIt<AppSettingsCubit>()..load(),
              ),
            ],
            child: const PointsScreen(),
          ),
        );

      case Routes.redeemPointsScreen:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider<RedeemPointsCubit>(
            create: (_) => getIt<RedeemPointsCubit>()..start(),
            child: const RedeemPointsScreen(),
          ),
        );

      case Routes.redeemSuccessScreen:
        return switch (settings.arguments) {
          final Voucher voucher => _page(
            settings,
            RedeemSuccessScreen(voucher: voucher),
          ),
          _ => _unknown(settings),
        };

      case Routes.logoutScreen:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider<LogoutCubit>(
            create: (_) => getIt<LogoutCubit>(),
            child: const LogoutScreen(),
          ),
        );

      default:
        return _unknown(settings);
    }
  }

  MaterialPageRoute<dynamic> _page(RouteSettings settings, Widget screen) =>
      MaterialPageRoute(settings: settings, builder: (_) => screen);

  MaterialPageRoute<dynamic> _unknown(RouteSettings settings) =>
      _page(settings, const UnknownRouteScreen());

  String? _stringArgument(RouteSettings settings) {
    final argument = settings.arguments;
    return argument is String ? argument : null;
  }
}
