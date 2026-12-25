import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/features/onboarding/presentation/widgets/onboarding_page_data.dart";

class OnboardingPageItem extends StatelessWidget {
  const OnboardingPageItem({super.key, required this.page});

  final OnboardingPageData page;

  static const double _illustrationHeight = 230;
  static const double _illustrationWidth = 280;
  static const double _descriptionLineHeight = 1.7;

  /// Decodes The Large Illustration At Its Display Size Instead Of Full
  /// Resolution. The Screen Precaches With The Same Provider.
  static ImageProvider illustrationProvider(
    BuildContext context,
    String asset,
  ) {
    final cacheWidth =
        (_illustrationWidth.w * MediaQuery.devicePixelRatioOf(context)).round();
    return ResizeImage(AssetImage(asset), width: cacheWidth);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: .symmetric(horizontal: 24.w),
      child: Column(
        children: [
          verticalSpace(64),
          Image(
            image: illustrationProvider(context, page.image),
            height: _illustrationHeight.h,
            width: _illustrationWidth.w,
            fit: .contain,
          ),
          verticalSpace(40),
          Text(page.title, textAlign: .center, style: AppFonts.titleLarge),
          verticalSpace(12),
          Text(
            page.description,
            textAlign: .center,
            style: AppFonts.bodyMedium.copyWith(
              color: AppColors.darkGrey,
              height: _descriptionLineHeight,
            ),
          ),
        ],
      ),
    );
  }
}
