import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/theming/font_weight_helper.dart";
import "package:wspace/features/home/domain/entities/workspace_category.dart";

extension WorkspaceCategoryLabel on WorkspaceCategory {
  String get label => switch (this) {
    WorkspaceCategory.all => "الكل",
    WorkspaceCategory.privateOffices => "مكاتب فردية",
    WorkspaceCategory.sharedSpaces => "مساحات مشتركة",
    WorkspaceCategory.meetingRooms => "قاعات اجتماعات",
  };
}

/// Horizontal Category Filter. Filtering Happens On The Device.
class CategoryChips extends StatelessWidget {
  const CategoryChips({
    super.key,
    required this.selected,
    required this.onSelected,
    this.padding,
  });

  final WorkspaceCategory selected;
  final ValueChanged<WorkspaceCategory> onSelected;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38.h,
      child: ListView.separated(
        scrollDirection: .horizontal,
        padding: padding ?? .symmetric(horizontal: 20.w),
        itemCount: WorkspaceCategory.values.length,
        separatorBuilder: (_, _) => SizedBox(width: 8.w),
        itemBuilder: (context, index) {
          final category = WorkspaceCategory.values[index];
          return CategoryChip(
            label: category.label,
            isSelected: category == selected,
            onTap: () => onSelected(category),
          );
        },
      ),
    );
  }
}

class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  static const double _borderAlpha = 0.25;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppConstants.animationDuration,
          alignment: .center,
          padding: .symmetric(horizontal: 18.w),
          decoration: BoxDecoration(
            gradient: isSelected ? AppColors.primaryGradient : null,
            color: isSelected ? null : AppColors.white,
            borderRadius: .circular(20.r),
            border: isSelected
                ? null
                : Border.all(
                    color: AppColors.grey.withValues(alpha: _borderAlpha),
                  ),
          ),
          child: Text(
            label,
            style: AppFonts.bodyMedium.copyWith(
              color: isSelected ? AppColors.white : AppColors.darkGrey,
              fontWeight: isSelected
                  ? FontWeightHelper.bold
                  : FontWeightHelper.medium,
            ),
          ),
        ),
      ),
    );
  }
}
