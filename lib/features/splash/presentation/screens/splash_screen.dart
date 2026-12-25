import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/features/splash/domain/entities/startup_destination.dart";
import "package:wspace/features/splash/presentation/cubit/splash_cubit.dart";
import "package:wspace/features/splash/presentation/cubit/splash_state.dart";
import "package:wspace/features/splash/presentation/widgets/splash_brand.dart";
import "package:wspace/features/splash/presentation/widgets/splash_shapes.dart";

/// Plays The Intro Animation While The Destination Is Resolved,
/// And Leaves Only When Both Are Done.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppConstants.splashAnimationDuration,
    )..addStatusListener(_onAnimationStatusChanged);

    context.read<SplashCubit>().resolveDestination();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onAnimationStatusChanged(AnimationStatus status) {
    if (status.isCompleted) {
      _navigateIfReady();
    }
  }

  void _navigateIfReady() {
    if (!mounted || _hasNavigated || !_controller.isCompleted) {
      return;
    }

    final state = context.read<SplashCubit>().state;
    if (state is! SplashResolved) {
      return;
    }

    _hasNavigated = true;
    context.pushNamedAndRemoveUntil(
      _routeFor(state.destination),
      predicate: (_) => false,
    );
  }

  String _routeFor(StartupDestination destination) {
    return switch (destination) {
      .onboarding => Routes.onBoardingScreen,
      .auth => Routes.authEntryScreen,
      .home => Routes.homeScreen,
    };
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: BlocListener<SplashCubit, SplashState>(
        listener: (_, _) => _navigateIfReady(),
        child: Scaffold(
          backgroundColor: AppColors.white,
          body: Stack(
            fit: .expand,
            children: [
              SplashShapes(animation: _controller),
              Center(child: SplashBrand(animation: _controller)),
            ],
          ),
        ),
      ),
    );
  }
}
