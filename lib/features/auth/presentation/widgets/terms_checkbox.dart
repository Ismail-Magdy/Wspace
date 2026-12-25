import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/theming/font_weight_helper.dart";

class TermsCheckbox extends StatelessWidget {
  const TermsCheckbox({
    super.key,
    required this.isAccepted,
    required this.showError,
    required this.onChanged,
  });

  final bool isAccepted;
  final bool showError;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        InkWell(
          onTap: () => onChanged(!isAccepted),
          borderRadius: .circular(8.r),
          child: Row(
            children: [
              Checkbox(
                value: isAccepted,
                onChanged: (value) => onChanged(value ?? false),
                activeColor: AppColors.primaryColor,
                side: BorderSide(
                  color: showError ? AppColors.errorRed : AppColors.grey,
                ),
                visualDensity: .compact,
              ),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: "أوافق على ",
                    style: AppFonts.bodySmall.copyWith(color: AppColors.black),
                    children: [
                      TextSpan(
                        text: "الشروط والأحكام وسياسة الخصوصية",
                        style: AppFonts.bodySmall.copyWith(
                          color: AppColors.warningOrange,
                          fontWeight: FontWeightHelper.semiBold,
                          decoration: .underline,
                          decorationColor: AppColors.warningOrange,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showError)
          Padding(
            padding: .symmetric(horizontal: 12.w),
            child: Text(
              "برجاء الموافقة على الشروط والأحكام للمتابعة",
              style: AppFonts.bodySmall.copyWith(color: AppColors.errorRed),
            ),
          ),
      ],
    );
  }
}
