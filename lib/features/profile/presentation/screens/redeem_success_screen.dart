import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/constants/app_assets.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/widgets/custom_button.dart";
import "package:wspace/features/profile/domain/entities/voucher.dart";
import "package:wspace/features/profile/presentation/widgets/voucher_card.dart";

/// تم استبدال النقاط بنجاح: The New Code, Ready To Copy.
class RedeemSuccessScreen extends StatelessWidget {
  const RedeemSuccessScreen({super.key, required this.voucher});

  final Voucher voucher;

  static const double _infoFillAlpha = 0.08;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: .fromLTRB(20.w, 24.h, 20.w, 16.h),
                children: [
                  Image.asset(AppAssets.pointsRedeemed, height: 170.h),
                  verticalSpace(16),
                  Text(
                    "تم استبدال النقاط بنجاح!",
                    textAlign: .center,
                    style: AppFonts.titleLarge,
                  ),
                  verticalSpace(6),
                  Text(
                    "كود الخصم بتاعك جاهز للاستخدام في حجزك الجاي",
                    textAlign: .center,
                    style: AppFonts.bodySmall,
                  ),
                  verticalSpace(20),
                  VoucherCard(voucher: voucher, showDetails: false),
                  verticalSpace(12),
                  Text(
                    "خصم ${voucher.discountPercent}% على حجزك",
                    textAlign: .center,
                    style: AppFonts.bodyMedium.copyWith(color: AppColors.black),
                  ),
                  Text(
                    "صالح لمدة ${AppConstants.voucherValidityDays} يوم",
                    textAlign: .center,
                    style: AppFonts.bodySmall,
                  ),
                  verticalSpace(18),
                  Container(
                    padding: .all(14.r),
                    decoration: BoxDecoration(
                      color: AppColors.secondaryColor.withValues(
                        alpha: _infoFillAlpha,
                      ),
                      borderRadius: .circular(12.r),
                    ),
                    child: Text(
                      "الكود صالح للاستخدام مرة واحدة ويطبق على الحجوزات القادمة فقط",
                      textAlign: .center,
                      style: AppFonts.bodySmall.copyWith(
                        color: AppColors.secondaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: .fromLTRB(20.w, 8.h, 20.w, 12.h),
              child: CustomButton(
                text: "حسناً",
                gradient: AppColors.primaryGradient,
                height: 48.h,
                borderRadius: 12.r,
                onPressed: () => context.pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
