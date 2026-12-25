import "package:flutter/material.dart";
import "package:wspace/core/helpers/extensions/double_extension.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/features/workspace_details/domain/entities/room.dart";

/// The Hourly Price, With The Old Price Struck Through During A Discount.
class RoomPriceText extends StatelessWidget {
  const RoomPriceText({super.key, required this.room, this.isLarge = false});

  final Room room;
  final bool isLarge;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final priceStyle = (isLarge ? AppFonts.titleLarge : AppFonts.titleMedium)
        .copyWith(color: AppColors.primaryColor);

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: room.hourlyPriceAt(now).toPriceText,
            style: priceStyle,
          ),
          TextSpan(text: " / ساعة", style: AppFonts.bodySmall),
          if (room.hasActiveDiscountAt(now))
            TextSpan(
              text: "  ${room.hourlyPrice.toPriceText}",
              style: AppFonts.bodySmall.copyWith(
                decoration: TextDecoration.lineThrough,
              ),
            ),
        ],
      ),
      maxLines: 1,
      overflow: .ellipsis,
    );
  }
}
