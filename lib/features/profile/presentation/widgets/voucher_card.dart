import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/extensions/date_time_extension.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/features/profile/domain/entities/voucher.dart";

/// A Discount Code With Its Value. Tapping Copies The Code.
class VoucherCard extends StatelessWidget {
  const VoucherCard({
    super.key,
    required this.voucher,
    this.showDetails = true,
  });

  final Voucher voucher;
  final bool showDetails;

  static const double _iconFillAlpha = 0.1;

  static Future<void> copy(BuildContext context, String code) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: code));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text("تم نسخ الكود إلى الحافظة")));
  }

  @override
  Widget build(BuildContext context) {
    final until = voucher.validUntil;
    final radius = BorderRadius.circular(14.r);
    return Semantics(
      button: true,
      label: "كود الخصم ${voucher.code}، اضغط للنسخ",
      excludeSemantics: true,
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: const BorderSide(color: AppColors.lightGrey),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: () => copy(context, voucher.code),
          child: Padding(
            padding: .symmetric(horizontal: 14.w, vertical: 12.h),
            child: Row(
              children: [
                Container(
                  padding: .all(8.r),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryColor.withValues(
                      alpha: _iconFillAlpha,
                    ),
                    borderRadius: .circular(10.r),
                  ),
                  child: Icon(
                    Icons.confirmation_number_outlined,
                    size: 20.sp,
                    color: AppColors.secondaryColor,
                  ),
                ),
                horizontalSpace(12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Directionality(
                        textDirection: .ltr,
                        child: Text(
                          voucher.code,
                          style: AppFonts.titleMedium.copyWith(
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      if (showDetails) ...[
                        verticalSpace(2),
                        Text(
                          [
                            "خصم ${voucher.discountPercent}%",
                            if (until != null) "صالح لحد ${until.toArabicDate}",
                          ].join(" • "),
                          style: AppFonts.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(
                  Icons.copy_rounded,
                  size: 20.sp,
                  color: AppColors.secondaryColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
