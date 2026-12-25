import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/di/dependency_injection.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/routing/app_router.dart";
import "package:wspace/features/connectivity/presentation/cubit/connectivity_cubit.dart";
import "package:wspace/features/connectivity/presentation/widgets/connectivity_overlay.dart";
import "package:wspace/features/favorites/presentation/cubit/favorites_cubit.dart";
import "package:wspace/features/favorites/presentation/widgets/favorites_scope.dart";

class WspaceApp extends StatelessWidget {
  const WspaceApp({
    super.key,
    required this.appRouter,
    required this.initialRoute,
    this.showConnectivityOverlay = true,
    this.trackFavorites = true,
  });

  final AppRouter appRouter;
  final String initialRoute;

  /// Turned Off In Widget Tests, Which Have No Network To Watch.
  final bool showConnectivityOverlay;

  /// Turned Off In Widget Tests That Do Not Sign In. Favorites Live Above
  /// The Navigator So Every Screen Shares The Same Hearts.
  final bool trackFavorites;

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
              var screen = widget ?? const SizedBox.shrink();
              if (trackFavorites) {
                screen = BlocProvider<FavoritesCubit>(
                  lazy: false,
                  create: (_) => getIt<FavoritesCubit>()..start(),
                  child: FavoritesScope(child: screen),
                );
              }
              return Directionality(
                textDirection: .rtl,
                // Above The Navigator, So It Also Covers Dialogs
                child: showConnectivityOverlay
                    ? BlocProvider<ConnectivityCubit>(
                        create: (_) => getIt<ConnectivityCubit>()..start(),
                        child: ConnectivityOverlay(child: screen),
                      )
                    : screen,
              );
            },
          ),
        );
      },
    );
  }
}
