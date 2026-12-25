import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/theming/font_weight_helper.dart";

/// Navy Header With A Title, A Subtitle And A Switch Link, Above A Rounded
/// White Sheet Holding The Form. Everything Scrolls Together With The Keyboard.
class AuthHeaderLayout extends StatelessWidget {
  const AuthHeaderLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.promptText,
    required this.linkText,
    required this.onLinkTap,
    required this.child,
  });

  final String title;
  final String subtitle;
  final String promptText;
  final String linkText;
  final VoidCallback onLinkTap;
  final Widget child;

  static const double _subtitleLineHeight = 1.6;
  static const double _mutedTextAlpha = 0.75;

  @override
  Widget build(BuildContext context) {
    final mutedStyle = AppFonts.bodySmall.copyWith(
      color: AppColors.white.withValues(alpha: _mutedTextAlpha),
      height: _subtitleLineHeight,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.navy,
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: .fromLTRB(20.w, 24.h, 20.w, 28.h),
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(
                        title,
                        style: AppFonts.titleLarge.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                      verticalSpace(8),
                      Text(subtitle, style: mutedStyle),
                      verticalSpace(16),
                      Wrap(
                        crossAxisAlignment: .center,
                        children: [
                          Text(promptText, style: mutedStyle),
                          horizontalSpace(4),
                          GestureDetector(
                            onTap: onLinkTap,
                            behavior: .opaque,
                            child: Text(
                              linkText,
                              style: mutedStyle.copyWith(
                                color: AppColors.highlightYellow,
                                fontWeight: FontWeightHelper.semiBold,
                                decoration: .underline,
                                decorationColor: AppColors.highlightYellow,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverFillRemaining(
              hasScrollBody: false,
              child: Container(
                padding: .fromLTRB(20.w, 28.h, 20.w, 24.h),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: .vertical(top: .circular(28.r)),
                ),
                child: SafeArea(top: false, child: child),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
