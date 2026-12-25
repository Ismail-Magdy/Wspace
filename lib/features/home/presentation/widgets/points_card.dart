import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";

/// The User's Points Balance With Progress Toward The Next Target.
class PointsCard extends StatelessWidget {
  const PointsCard({super.key, required this.points, this.onTap});

  final int points;
  final VoidCallback? onTap;

  static const double _mutedAlpha = 0.7;
  static const double _trackAlpha = 0.15;
  static const double _iconFillAlpha = 0.15;

  @override
  Widget build(BuildContext context) {
    const target = AppConstants.pointsProgressTarget;
    final progress = (points / target).clamp(0.0, 1.0);
    final muted = AppColors.white.withValues(alpha: _mutedAlpha);

    final radius = BorderRadius.circular(18.r);

    return Padding(
      padding: .symmetric(horizontal: 20.w),
      child: Material(
        color: AppColors.navy,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: .all(18.r),
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: .start,
                        children: [
                          Text(
                            "رصيد نقاطك",
                            style: AppFonts.bodySmall.copyWith(color: muted),
                          ),
                          verticalSpace(4),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: "$points",
                                  style: AppFonts.displayLarge.copyWith(
                                    color: AppColors.highlightYellow,
                                  ),
                                ),
                                TextSpan(
                                  text: " نقطة",
                                  style: AppFonts.bodyMedium.copyWith(
                                    color: muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: .all(12.r),
                      decoration: BoxDecoration(
                        shape: .circle,
                        color: AppColors.highlightYellow.withValues(
                          alpha: _iconFillAlpha,
                        ),
                      ),
                      child: Icon(
                        Icons.workspace_premium_rounded,
                        color: AppColors.highlightYellow,
                        size: 28.sp,
                      ),
                    ),
                  ],
                ),
                verticalSpace(14),
                ClipRRect(
                  borderRadius: .circular(8.r),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8.h,
                    color: AppColors.highlightYellow,
                    backgroundColor: AppColors.white.withValues(
                      alpha: _trackAlpha,
                    ),
                  ),
                ),
                verticalSpace(8),
                Text(
                  "$points / $target نقطة",
                  style: AppFonts.bodySmall.copyWith(color: muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
