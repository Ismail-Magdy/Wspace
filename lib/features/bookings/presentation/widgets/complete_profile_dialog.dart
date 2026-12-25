import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/widgets/custom_button.dart";

/// Explains That A Booking Needs The Missing Profile Data, Then Opens The
/// Edit Screen. Returns True Only When The User Saved Their Data There.
Future<bool> completeProfileForBooking(BuildContext context) async {
  final wantsToComplete = await showDialog<bool>(
    context: context,
    builder: (_) => const _CompleteProfileDialog(),
  );
  if (wantsToComplete != true || !context.mounted) {
    return false;
  }
  final saved = await context.pushNamed(Routes.editProfileScreen);
  return saved == true;
}

class _CompleteProfileDialog extends StatelessWidget {
  const _CompleteProfileDialog();

  static const double _iconFillAlpha = 0.1;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: .circular(20.r)),
      child: Padding(
        padding: .fromLTRB(20.w, 24.h, 20.w, 16.h),
        child: Column(
          mainAxisSize: .min,
          children: [
            Container(
              padding: .all(14.r),
              decoration: BoxDecoration(
                shape: .circle,
                color: AppColors.primaryColor.withValues(alpha: _iconFillAlpha),
              ),
              child: Icon(
                Icons.badge_outlined,
                size: 32.sp,
                color: AppColors.primaryColor,
              ),
            ),
            verticalSpace(14),
            Text(
              "استكمال البيانات المطلوبة",
              textAlign: .center,
              style: AppFonts.titleLarge,
            ),
            verticalSpace(8),
            Text(
              "يرجى استكمال رقم الهاتف وبياناتك الأساسية قبل إتمام الحجز",
              textAlign: .center,
              style: AppFonts.bodyMedium,
            ),
            verticalSpace(20),
            CustomButton(
              text: "استكمال البيانات",
              gradient: AppColors.primaryGradient,
              height: 46.h,
              borderRadius: 12.r,
              onPressed: () => context.pop(true),
            ),
            verticalSpace(4),
            TextButton(
              onPressed: () => context.pop(false),
              child: Text(
                "مش دلوقتي",
                style: AppFonts.bodyMedium.copyWith(color: AppColors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
