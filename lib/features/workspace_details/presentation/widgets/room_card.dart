import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:skeletonizer/skeletonizer.dart";
import "package:wspace/core/helpers/constants/room_types.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/widgets/network_photo.dart";
import "package:wspace/features/workspace_details/domain/entities/room.dart";
import "package:wspace/features/workspace_details/presentation/widgets/room_price_text.dart";

class RoomCard extends StatelessWidget {
  const RoomCard({super.key, required this.room, required this.onTap});

  final Room room;
  final VoidCallback onTap;

  static const double _borderAlpha = 0.25;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: .circular(16.r),
      child: InkWell(
        borderRadius: .circular(16.r),
        onTap: onTap,
        child: Container(
          padding: .all(10.r),
          decoration: BoxDecoration(
            borderRadius: .circular(16.r),
            border: Border.all(
              color: AppColors.inactiveIndicator.withValues(
                alpha: _borderAlpha,
              ),
            ),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: .circular(12.r),
                child: SizedBox(
                  width: 84.w,
                  height: 84.w,
                  child: Skeleton.replace(
                    child: NetworkPhoto(url: room.coverImageUrl),
                  ),
                ),
              ),
              horizontalSpace(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      room.name,
                      maxLines: 1,
                      overflow: .ellipsis,
                      style: AppFonts.titleMedium,
                    ),
                    verticalSpace(2),
                    Text(
                      "${RoomTypes.label(room.type)} • ${_capacityText(room)}",
                      maxLines: 1,
                      overflow: .ellipsis,
                      style: AppFonts.bodySmall,
                    ),
                    verticalSpace(6),
                    RoomPriceText(room: room),
                  ],
                ),
              ),
              Container(
                padding: .all(6.r),
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  shape: .circle,
                ),
                child: Icon(
                  Icons.add_rounded,
                  color: AppColors.white,
                  size: 18.sp,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _capacityText(Room room) => RoomTypes.isBookedBySeat(room.type)
      ? "${room.capacity} كرسي"
      : "حتى ${room.capacity} أفراد";
}
