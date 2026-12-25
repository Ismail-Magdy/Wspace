import "dart:ui";

import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/constants/app_assets.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/features/connectivity/presentation/cubit/connectivity_cubit.dart";
import "package:wspace/features/connectivity/presentation/cubit/connectivity_state.dart";

/// Covers The Whole App While Offline With A Blurred Backdrop And A Card,
/// Then Shows A Short "Back Online" Card When The Connection Returns.
class ConnectivityOverlay extends StatelessWidget {
  const ConnectivityOverlay({super.key, required this.child});

  final Widget child;

  static const double _blurSigma = 6;
  static const double _dimAlpha = 0.35;
  static const String _backdropKey = "connectivity-backdrop";

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        BlocBuilder<ConnectivityCubit, ConnectivityState>(
          builder: (context, state) {
            final isVisible = state is! ConnectivityOnline;
            return Positioned.fill(
              child: IgnorePointer(
                ignoring: state is! ConnectivityOffline,
                // Keeps The Last Card While It Fades Out
                child: AnimatedSwitcher(
                  duration: AppConstants.animationDuration,
                  child: isVisible
                      ? _Backdrop(
                          key: const ValueKey(_backdropKey),
                          isOffline: state is ConnectivityOffline,
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _Backdrop extends StatelessWidget {
  const _Backdrop({super.key, required this.isOffline});

  final bool isOffline;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: ConnectivityOverlay._blurSigma,
          sigmaY: ConnectivityOverlay._blurSigma,
        ),
        child: ColoredBox(
          color: AppColors.navy.withValues(
            alpha: ConnectivityOverlay._dimAlpha,
          ),
          child: Center(
            child: AnimatedSwitcher(
              duration: AppConstants.animationDuration,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(scale: animation, child: child),
              ),
              child: _StatusCard(
                key: ValueKey(isOffline),
                isOffline: isOffline,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({super.key, required this.isOffline});

  final bool isOffline;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Material(
        color: AppColors.white,
        borderRadius: .circular(24.r),
        child: Container(
          width: 300.w,
          padding: .symmetric(horizontal: 24.w, vertical: 28.h),
          child: Column(
            mainAxisSize: .min,
            children: [
              Image.asset(
                isOffline ? AppAssets.offlineWifi : AppAssets.onlineWifi,
                width: 84.w,
                excludeFromSemantics: true,
              ),
              verticalSpace(16),
              Text(
                isOffline ? "الاتصال بالإنترنت انقطع" : "رجعنا أونلاين!",
                textAlign: .center,
                style: AppFonts.titleLarge,
              ),
              verticalSpace(8),
              Text(
                isOffline
                    ? "تأكد من اتصالك، وهنقدر نكمل أول ما النت يرجع"
                    : "تقدر تكمل استخدام Wspace عادي",
                textAlign: .center,
                style: AppFonts.bodyMedium.copyWith(height: 1.6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
