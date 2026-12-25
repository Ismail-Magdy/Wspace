import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/constants/egypt_locations.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/theming/font_weight_helper.dart";

/// Lists Egypt's Governorates. Returns The Picked One, Or Null When The
/// Sheet Is Dismissed.
Future<String?> showGovernoratePicker(
  BuildContext context, {
  required String selected,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    shape: RoundedRectangleBorder(
      borderRadius: .vertical(top: Radius.circular(24.r)),
    ),
    builder: (_) => _GovernoratePickerSheet(selected: selected),
  );
}

class _GovernoratePickerSheet extends StatelessWidget {
  const _GovernoratePickerSheet({required this.selected});

  final String selected;

  static const double _maxHeightFactor = 0.75;
  static const double _selectedAlpha = 0.08;

  @override
  Widget build(BuildContext context) {
    final governorates = EgyptLocations.governoratesAndCities.keys.toList();

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * _maxHeightFactor,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: .min,
          children: [
            verticalSpace(10),
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.lightGrey,
                borderRadius: .circular(4.r),
              ),
            ),
            verticalSpace(14),
            Text("اختار المحافظة", style: AppFonts.titleLarge),
            verticalSpace(8),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                padding: .symmetric(horizontal: 16.w, vertical: 8.h),
                itemCount: governorates.length,
                itemBuilder: (context, index) {
                  final governorate = governorates[index];
                  final isSelected = governorate == selected;
                  return ListTile(
                    onTap: () => context.pop(governorate),
                    selected: isSelected,
                    selectedTileColor: AppColors.primaryColor.withValues(
                      alpha: _selectedAlpha,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: .circular(12.r),
                    ),
                    leading: Icon(
                      Icons.location_on_outlined,
                      color: isSelected
                          ? AppColors.primaryColor
                          : AppColors.grey,
                    ),
                    title: Text(
                      governorate,
                      style: AppFonts.bodyLarge.copyWith(
                        color: isSelected
                            ? AppColors.primaryColor
                            : AppColors.black,
                        fontWeight: isSelected
                            ? FontWeightHelper.bold
                            : FontWeightHelper.regular,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.primaryColor,
                          )
                        : null,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
