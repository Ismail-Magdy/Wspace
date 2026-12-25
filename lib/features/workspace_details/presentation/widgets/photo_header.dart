import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/widgets/network_photo.dart";

/// A Full-Width Photo With A Back Button And An Optional Favorite Heart.
class PhotoHeader extends StatefulWidget {
  const PhotoHeader({
    super.key,
    required this.imageUrl,
    this.showFavorite = false,
    this.onTap,
  });

  final String imageUrl;
  final bool showFavorite;
  final VoidCallback? onTap;

  @override
  State<PhotoHeader> createState() => _PhotoHeaderState();
}

class _PhotoHeaderState extends State<PhotoHeader> {
  // Local Only Until The Favorites Feature Stores It
  bool _isFavorite = false;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 250.h,
      child: Stack(
        fit: .expand,
        children: [
          GestureDetector(
            onTap: widget.onTap,
            child: NetworkPhoto(url: widget.imageUrl),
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
          if (widget.showFavorite)
            PositionedDirectional(
              top: MediaQuery.paddingOf(context).top + 10.h,
              end: 16.w,
              child: _CircleButton(
                tooltip: "المفضلة",
                icon: _isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: _isFavorite ? AppColors.errorRed : AppColors.black,
                onTap: () => setState(() => _isFavorite = !_isFavorite),
              ),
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
    this.color = AppColors.black,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        icon: Icon(icon, size: 20.sp, color: color),
      ),
    );
  }
}
