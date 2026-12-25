import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/widgets/custom_text_field.dart";
import "package:wspace/features/home/presentation/widgets/home_search_bar.dart";

class SearchFieldHeader extends StatelessWidget {
  const SearchFieldHeader({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: .fromLTRB(12.w, 8.h, 20.w, 8.h),
      child: Row(
        children: [
          IconButton(
            tooltip: "رجوع",
            onPressed: () => context.pop(),
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.black,
            ),
          ),
          horizontalSpace(4),
          Expanded(
            child: CustomTextFormField(
              controller: controller,
              hintText: HomeSearchBar.hint,
              prefixIcon: Icons.search_rounded,
              autofocus: true,
              textInputAction: .search,
              onChanged: onChanged,
              onFieldSubmitted: onSubmitted,
            ),
          ),
        ],
      ),
    );
  }
}
