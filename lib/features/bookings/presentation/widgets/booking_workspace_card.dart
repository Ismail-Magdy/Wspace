import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:flutter_svg/flutter_svg.dart";
import "package:wspace/core/helpers/constants/app_assets.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/widgets/network_photo.dart";
import "package:wspace/core/widgets/rating_badge.dart";

/// The Workspace A Booking Is For: Photo, Name, Location, And Rating.
class BookingWorkspaceCard extends StatelessWidget {
  const BookingWorkspaceCard({
    super.key,
    required this.name,
    required this.imageUrl,
    required this.location,
    required this.rating,
    this.roomName,
  });

  final String name;
  final String imageUrl;
  final String location;
  final double rating;
  final String? roomName;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: .all(12.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: .circular(16.r),
        border: .all(color: AppColors.lightGrey),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: .circular(12.r),
            child: SizedBox.square(
              dimension: 72.r,
              child: NetworkPhoto(url: imageUrl),
            ),
          ),
          horizontalSpace(12),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: .ellipsis,
                        style: AppFonts.titleMedium,
                      ),
                    ),
                    RatingBadge(rating: rating),
                  ],
                ),
                if (roomName != null) ...[
                  verticalSpace(2),
                  Text(
                    roomName!,
                    maxLines: 1,
                    overflow: .ellipsis,
                    style: AppFonts.bodyMedium.copyWith(
                      color: AppColors.primaryColor,
                    ),
                  ),
                ],
                if (location.isNotEmpty) ...[
                  verticalSpace(4),
                  Row(
                    children: [
                      SvgPicture.asset(
                        AppAssets.locationPin,
                        width: 14.w,
                        colorFilter: const ColorFilter.mode(
                          AppColors.grey,
                          BlendMode.srcIn,
                        ),
                      ),
                      horizontalSpace(4),
                      Expanded(
                        child: Text(
                          location,
                          maxLines: 1,
                          overflow: .ellipsis,
                          style: AppFonts.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
