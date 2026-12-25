import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";

/// The Amber Booking Code Card. Tapping Copies The Code.
class BookingCodeCard extends StatelessWidget {
  const BookingCodeCard({super.key, required this.code});

  final String code;

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: code));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text("تم نسخ كود الحجز")));
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: "كود الحجز $code، اضغط للنسخ",
      excludeSemantics: true,
      child: Material(
        color: AppColors.amberSurface,
        shape: RoundedRectangleBorder(
          borderRadius: .circular(16.r),
          side: const BorderSide(color: AppColors.amberBorder),
        ),
        child: InkWell(
          borderRadius: .circular(16.r),
          onTap: () => _copy(context),
          child: Padding(
            padding: .symmetric(horizontal: 16.w, vertical: 14.h),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text("كود الحجز", style: AppFonts.bodyMedium),
                      verticalSpace(4),
                      Directionality(
                        textDirection: .ltr,
                        child: Text(
                          code,
                          style: AppFonts.headlineMedium.copyWith(
                            color: AppColors.warningOrange,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.copy_rounded,
                  color: AppColors.warningOrange,
                  size: 22.sp,
                ),
                horizontalSpace(6),
                Text(
                  "نسخ",
                  style: AppFonts.bodyLarge.copyWith(
                    color: AppColors.warningOrange,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
