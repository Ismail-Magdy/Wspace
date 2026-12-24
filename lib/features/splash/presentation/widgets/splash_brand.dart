import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:flutter_svg/flutter_svg.dart";
import "package:wspace/core/helpers/constants/app_assets.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";

/// The Logo Icon Pops In First, Then The Wordmark And Tagline Rise Beneath It.
/// Their Space Is Reserved From The Start So The Icon Never Shifts.
class SplashBrand extends StatelessWidget {
  const SplashBrand({super.key, required this.animation});

  final Animation<double> animation;

  static const String _tagline = "ذاكر • اشتغل • اجتمع";

  static const Interval _iconFadeInterval = Interval(
    0.08,
    0.26,
    curve: Curves.easeOut,
  );
  static const Interval _iconScaleInterval = Interval(
    0.08,
    0.34,
    curve: Curves.easeOutBack,
  );
  static const Interval _wordmarkInterval = Interval(
    0.62,
    0.80,
    curve: Curves.easeOut,
  );
  static const Interval _taglineInterval = Interval(
    0.72,
    0.90,
    curve: Curves.easeOut,
  );
  static const double _iconStartScale = 0.6;
  static const Offset _revealStartOffset = Offset(0, 0.3);
  static const double _logoWidth = 120;

  // logo-word.svg Is 129x116: The Icon Fills The Top 79 And The Word The Rest
  static const double _logoAspectRatio = 129 / 116;
  static const double _iconHeightFactor = 79 / 116;
  static const double _wordmarkHeightFactor = 37 / 116;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: .min,
      children: [
        FadeTransition(
          opacity: animation.drive(CurveTween(curve: _iconFadeInterval)),
          child: ScaleTransition(
            scale: animation.drive(
              Tween<double>(
                begin: _iconStartScale,
                end: 1,
              ).chain(CurveTween(curve: _iconScaleInterval)),
            ),
            child: _buildLogoSlice(
              alignment: .topCenter,
              heightFactor: _iconHeightFactor,
            ),
          ),
        ),
        _buildReveal(
          interval: _wordmarkInterval,
          child: _buildLogoSlice(
            alignment: .bottomCenter,
            heightFactor: _wordmarkHeightFactor,
          ),
        ),
        verticalSpace(8),
        _buildReveal(
          interval: _taglineInterval,
          child: Text(
            _tagline,
            style: AppFonts.bodySmall.copyWith(
              color: AppColors.secondaryColor.withValues(alpha: 0.6),
            ),
          ),
        ),
      ],
    );
  }

  /// Shows One Part Of The Shared Logo Image, So The Icon And The Wordmark
  /// Line Up Exactly As In The Design.
  Widget _buildLogoSlice({
    required Alignment alignment,
    required double heightFactor,
  }) {
    return ClipRect(
      child: Align(
        alignment: alignment,
        heightFactor: heightFactor,
        child: SizedBox(
          width: _logoWidth.w,
          height: _logoWidth.w / _logoAspectRatio,
          child: SvgPicture.asset(AppAssets.splashLogoWithWord),
        ),
      ),
    );
  }

  Widget _buildReveal({required Interval interval, required Widget child}) {
    return FadeTransition(
      opacity: animation.drive(CurveTween(curve: interval)),
      child: SlideTransition(
        position: animation.drive(
          Tween<Offset>(
            begin: _revealStartOffset,
            end: Offset.zero,
          ).chain(CurveTween(curve: interval)),
        ),
        child: child,
      ),
    );
  }
}
