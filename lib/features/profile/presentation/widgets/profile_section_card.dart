import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:flutter_svg/flutter_svg.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/theming/font_weight_helper.dart";

/// A White Rounded Card Of Rows, Split By Thin Lines, With An Optional
/// Heading.
class ProfileSectionCard extends StatelessWidget {
  const ProfileSectionCard({super.key, required this.children, this.title});

  final List<Widget> children;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: .symmetric(horizontal: 14.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: .circular(16.r),
        border: .all(color: AppColors.lightGrey),
      ),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          if (title case final title?)
            Padding(
              padding: .only(top: 10.h, bottom: 4.h),
              child: Text(title, style: AppFonts.titleMedium),
            ),
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.lightGrey),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// One Row: A Round Icon, A Title With A Subtitle, And An Optional End
/// Widget Such As An Arrow, An Edit Pen, Or A Switch.
class ProfileTile extends StatelessWidget {
  const ProfileTile({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon,
    this.svgIcon,
    this.trailing,
    this.onTap,
    this.subtitleDirection,
  });

  final String title;
  final String subtitle;
  final IconData? icon;
  final String? svgIcon;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Left To Right For Emails And Phone Numbers.
  final TextDirection? subtitleDirection;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: .circular(12.r),
      child: Padding(
        padding: .symmetric(vertical: 12.h),
        child: Row(
          children: [
            TileIcon(icon: icon, svgIcon: svgIcon),
            horizontalSpace(12),
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  Text(
                    title,
                    style: AppFonts.bodyLarge.copyWith(
                      fontWeight: FontWeightHelper.semiBold,
                    ),
                  ),
                  verticalSpace(2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: .ellipsis,
                    textDirection: subtitleDirection,
                    style: AppFonts.bodySmall,
                  ),
                ],
              ),
            ),
            if (trailing case final trailing?) ...[
              horizontalSpace(8),
              trailing,
            ],
          ],
        ),
      ),
    );
  }
}

/// The Grey-Ringed Circle Holding A Row's Icon.
class TileIcon extends StatelessWidget {
  const TileIcon({super.key, this.icon, this.svgIcon});

  final IconData? icon;
  final String? svgIcon;

  @override
  Widget build(BuildContext context) {
    final svg = svgIcon;
    return Container(
      width: 38.r,
      height: 38.r,
      alignment: .center,
      decoration: BoxDecoration(
        shape: .circle,
        color: AppColors.scaffoldBackground,
        border: .all(color: AppColors.lightGrey),
      ),
      child: svg != null
          ? SvgPicture.asset(svg, width: 18.r, height: 18.r)
          : Icon(icon, size: 20.sp, color: AppColors.grey),
    );
  }
}

/// The Arrow At The End Of A Menu Row.
class TileArrow extends StatelessWidget {
  const TileArrow({super.key});

  @override
  Widget build(BuildContext context) {
    return Icon(Icons.chevron_left_rounded, size: 22.sp, color: AppColors.grey);
  }
}
