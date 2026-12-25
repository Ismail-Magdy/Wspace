import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/widgets/empty_state_widget.dart";
import "package:wspace/features/home/domain/entities/workspace.dart";
import "package:wspace/features/home/domain/entities/workspace_category.dart";
import "package:wspace/features/home/presentation/widgets/category_chips.dart";
import "package:wspace/features/home/presentation/widgets/workspace_card.dart";

/// The Active Query Or City With A Clear Button, A Category Filter, And The
/// Matching Workspaces.
class SearchResultsView extends StatelessWidget {
  const SearchResultsView({
    super.key,
    required this.filterLabel,
    required this.isCityFilter,
    required this.category,
    required this.results,
    required this.onClear,
    required this.onCategorySelected,
  });

  final String filterLabel;
  final bool isCityFilter;
  final WorkspaceCategory category;
  final List<Workspace> results;
  final VoidCallback onClear;
  final ValueChanged<WorkspaceCategory> onCategorySelected;

  Future<void> _openFilter(BuildContext context) async {
    final picked = await showModalBottomSheet<WorkspaceCategory>(
      context: context,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: .vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: .fromLTRB(20.w, 20.h, 20.w, 24.h),
          child: Column(
            mainAxisSize: .min,
            crossAxisAlignment: .start,
            children: [
              Text("نوع المكان", style: AppFonts.titleLarge),
              verticalSpace(16),
              Wrap(
                spacing: 8.w,
                runSpacing: 10.h,
                children: [
                  for (final option in WorkspaceCategory.values)
                    SizedBox(
                      height: 38.h,
                      child: CategoryChip(
                        label: option.label,
                        isSelected: option == category,
                        onTap: () => sheetContext.pop(option),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) {
      onCategorySelected(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFiltered = category != WorkspaceCategory.all;

    return Column(
      children: [
        Padding(
          padding: .symmetric(horizontal: 20.w, vertical: 8.h),
          child: Row(
            children: [
              Flexible(
                child: _ActiveFilterChip(
                  label: filterLabel,
                  icon: isCityFilter
                      ? Icons.location_on_rounded
                      : Icons.search_rounded,
                  onClear: onClear,
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: "تصفية النتائج",
                onPressed: () => _openFilter(context),
                style: IconButton.styleFrom(
                  backgroundColor: isFiltered
                      ? AppColors.primaryColor
                      : AppColors.white,
                  side: BorderSide(color: AppColors.lightGrey),
                ),
                icon: Icon(
                  Icons.tune_rounded,
                  color: isFiltered ? AppColors.white : AppColors.darkGrey,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: results.isEmpty
              ? const Center(
                  child: SingleChildScrollView(
                    child: EmptyStateWidget(
                      icon: Icons.search_off_rounded,
                      message: "مفيش أماكن مطابقة لبحثك",
                      subtitle: "جرّب كلمة تانية أو غيّر نوع المكان",
                    ),
                  ),
                )
              : ListView.separated(
                  padding: .fromLTRB(20.w, 8.h, 20.w, 24.h),
                  itemCount: results.length,
                  separatorBuilder: (_, _) => verticalSpace(16),
                  itemBuilder: (_, index) => WorkspaceCard(
                    key: ValueKey(results[index].id),
                    workspace: results[index],
                  ),
                ),
        ),
      ],
    );
  }
}

class _ActiveFilterChip extends StatelessWidget {
  const _ActiveFilterChip({
    required this.label,
    required this.icon,
    required this.onClear,
  });

  final String label;
  final IconData icon;
  final VoidCallback onClear;

  static const double _fillAlpha = 0.1;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsetsDirectional.only(start: 12.w, end: 4.w),
      height: 38.h,
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withValues(alpha: _fillAlpha),
        borderRadius: .circular(20.r),
      ),
      child: Row(
        mainAxisSize: .min,
        children: [
          Icon(icon, size: 16.sp, color: AppColors.primaryColor),
          horizontalSpace(6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: .ellipsis,
              style: AppFonts.bodyMedium.copyWith(
                color: AppColors.primaryColor,
              ),
            ),
          ),
          IconButton(
            tooltip: "مسح البحث",
            visualDensity: VisualDensity.compact,
            onPressed: onClear,
            icon: Icon(
              Icons.close_rounded,
              size: 18.sp,
              color: AppColors.primaryColor,
            ),
          ),
        ],
      ),
    );
  }
}
