import "package:cached_network_image/cached_network_image.dart";
import "package:flutter/cupertino.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:flutter_svg/flutter_svg.dart";
import "package:skeletonizer/skeletonizer.dart";
import "package:wspace/core/helpers/constants/app_assets.dart";
import "package:wspace/core/theming/app_colors.dart";

/// The Round Photo With A Pen To Change It. Shows A Person Icon Until A
/// Photo Is Set.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.photoUrl,
    required this.isUploading,
    required this.onEdit,
  });

  final String? photoUrl;
  final bool isUploading;
  final VoidCallback onEdit;

  static const double _size = 64;
  static const double _uploadingAlpha = 0.45;

  @override
  Widget build(BuildContext context) {
    final url = photoUrl;
    return SizedBox(
      width: (_size + 6).r,
      height: (_size + 6).r,
      child: Stack(
        children: [
          Container(
            width: _size.r,
            height: _size.r,
            decoration: BoxDecoration(
              shape: .circle,
              color: AppColors.inactiveIndicator,
              border: .all(color: AppColors.white, width: 2),
            ),
            clipBehavior: .antiAlias,
            child: Stack(
              fit: .expand,
              children: [
                Skeleton.replace(
                  child: url == null
                      ? Icon(
                          Icons.person_rounded,
                          size: 36.sp,
                          color: AppColors.white,
                        )
                      : CachedNetworkImage(
                          imageUrl: url,
                          fit: BoxFit.cover,
                          errorWidget: (_, _, _) => Icon(
                            Icons.person_rounded,
                            size: 36.sp,
                            color: AppColors.white,
                          ),
                        ),
                ),
                if (isUploading)
                  ColoredBox(
                    color: AppColors.black.withValues(alpha: _uploadingAlpha),
                    child: const CupertinoActivityIndicator(
                      color: AppColors.white,
                    ),
                  ),
              ],
            ),
          ),
          PositionedDirectional(
            bottom: 0,
            end: 0,
            child: Semantics(
              button: true,
              label: "غيّر صورتك",
              child: GestureDetector(
                onTap: isUploading ? null : onEdit,
                child: Container(
                  padding: .all(6.r),
                  decoration: BoxDecoration(
                    shape: .circle,
                    color: AppColors.white,
                    border: .all(color: AppColors.lightGrey),
                  ),
                  child: SvgPicture.asset(
                    AppAssets.penIcon,
                    width: 12.r,
                    height: 12.r,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
