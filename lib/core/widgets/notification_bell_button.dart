import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:flutter_svg/flutter_svg.dart";
import "package:wspace/core/helpers/constants/app_assets.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/core/theming/app_colors.dart";

/// The Round Bell In Tab Headers. Opens The Notifications Screen.
class NotificationBellButton extends StatelessWidget {
  const NotificationBellButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: "الإشعارات",
      child: Material(
        color: AppColors.white,
        shape: const CircleBorder(side: BorderSide(color: AppColors.lightGrey)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => context.pushNamed(Routes.notificationsScreen),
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
