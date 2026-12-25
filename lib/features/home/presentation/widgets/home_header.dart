import "package:cached_network_image/cached_network_image.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:flutter_svg/flutter_svg.dart";
import "package:wspace/core/helpers/constants/app_assets.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/features/home/domain/entities/home_profile.dart";

/// Avatar And Greeting On The Right, The Governorate Picker Under The
/// Greeting, And The Notifications Bell On The Left.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.profile,
    required this.governorate,
    required this.onGovernorateTap,
  });

  final HomeProfile? profile;
  final String governorate;
  final VoidCallback onGovernorateTap;

  static const int _noonHour = 12;

  @override
  Widget build(BuildContext context) {
    final firstName = profile?.firstName ?? "";
    final greeting = DateTime.now().hour < _noonHour
        ? "صباح الخير"
        : "مساء الخير";

    return Padding(
      padding: .symmetric(horizontal: 20.w),
      child: Row(
        children: [
          _Avatar(profile: profile),
          horizontalSpace(12),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(
                  firstName.isEmpty ? greeting : "$greeting يا $firstName",
                  maxLines: 1,
                  overflow: .ellipsis,
                  style: AppFonts.titleMedium,
                ),
                verticalSpace(2),
                _GovernorateButton(
                  governorate: governorate,
                  onTap: onGovernorateTap,
                ),
              ],
            ),
          ),
          horizontalSpace(12),
          _NotificationButton(
            onTap: () => context.pushNamed(Routes.notificationsScreen),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.profile});

  final HomeProfile? profile;

  static const double _fillAlpha = 0.12;

  @override
  Widget build(BuildContext context) {
    final photoUrl = profile?.photoUrl;
    final name = profile?.name.trim() ?? "";

    return CircleAvatar(
      radius: 24.r,
      backgroundColor: AppColors.primaryColor.withValues(alpha: _fillAlpha),
      foregroundImage: photoUrl == null
          ? null
          : CachedNetworkImageProvider(photoUrl),
      child: name.isEmpty
          ? Icon(
              Icons.person_rounded,
              color: AppColors.primaryColor,
              size: 26.sp,
            )
          : Text(
              name.characters.first,
              style: AppFonts.titleLarge.copyWith(
                color: AppColors.primaryColor,
              ),
            ),
    );
  }
}

class _GovernorateButton extends StatelessWidget {
  const _GovernorateButton({required this.governorate, required this.onTap});

  final String governorate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: "تغيير المحافظة",
      child: GestureDetector(
        onTap: onTap,
        behavior: .opaque,
        child: Row(
          mainAxisSize: .min,
          children: [
            Icon(
              Icons.location_on_rounded,
              size: 16.sp,
              color: AppColors.primaryColor,
            ),
            horizontalSpace(2),
            Flexible(
              child: Text(
                governorate,
                maxLines: 1,
                overflow: .ellipsis,
                style: AppFonts.bodySmall.copyWith(color: AppColors.darkGrey),
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18.sp,
              color: AppColors.darkGrey,
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationButton extends StatelessWidget {
  const _NotificationButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: "الإشعارات",
      child: Material(
        color: AppColors.white,
        shape: CircleBorder(side: BorderSide(color: AppColors.lightGrey)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: .all(10.r),
            child: SvgPicture.asset(
              AppAssets.notificationIcon,
              width: 22.w,
              height: 22.w,
            ),
          ),
        ),
      ),
    );
  }
}
