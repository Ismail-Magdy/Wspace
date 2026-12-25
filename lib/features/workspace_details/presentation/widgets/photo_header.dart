import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/widgets/favorite_button_scope.dart";
import "package:wspace/core/widgets/network_photo.dart";

/// A Full-Width Photo With A Back Button, And The Favorite Heart When
/// [favoriteWorkspaceId] Is Given.
class PhotoHeader extends StatelessWidget {
  const PhotoHeader({
    super.key,
    required this.imageUrl,
    this.favoriteWorkspaceId,
    this.onTap,
  });

  final String imageUrl;
  final String? favoriteWorkspaceId;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final favoriteButton = favoriteWorkspaceId == null
        ? null
        : FavoriteButtonScope.buttonFor(context, favoriteWorkspaceId!);

    return SizedBox(
      height: 250.h,
      child: Stack(
        fit: .expand,
        children: [
          GestureDetector(
            onTap: onTap,
            child: NetworkPhoto(url: imageUrl),
          ),
          PositionedDirectional(
            top: MediaQuery.paddingOf(context).top + 10.h,
            start: 16.w,
            child: _CircleButton(
              tooltip: "رجوع",
              icon: Icons.arrow_back_ios_new_rounded,
              onTap: () => context.pop(),
            ),
          ),
          if (favoriteButton != null)
            PositionedDirectional(
              top: MediaQuery.paddingOf(context).top + 14.h,
              end: 16.w,
              child: favoriteButton,
            ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        icon: Icon(icon, size: 20.sp, color: AppColors.black),
      ),
    );
  }
}
