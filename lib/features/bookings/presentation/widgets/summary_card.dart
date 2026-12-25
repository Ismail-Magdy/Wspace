import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";

/// A Titled White Card Of Label/Value Rows.
class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key, required this.rows, this.title});

  final String? title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: .all(16.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: .circular(16.r),
        border: .all(color: AppColors.lightGrey),
      ),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          if (title != null) ...[
            Text(title!, style: AppFonts.titleMedium),
            verticalSpace(12),
          ],
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) verticalSpace(10),
            rows[i],
          ],
        ],
      ),
    );
  }
}

class SummaryRow extends StatelessWidget {
  const SummaryRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
    this.isEmphasized = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool isEmphasized;

  @override
  Widget build(BuildContext context) {
    final valueStyle = isEmphasized
        ? AppFonts.titleMedium.copyWith(color: AppColors.primaryColor)
        : AppFonts.bodyLarge.copyWith(color: valueColor ?? AppColors.black);
    return Row(
      crossAxisAlignment: .start,
      children: [
        Text(
          label,
          style: isEmphasized ? AppFonts.titleMedium : AppFonts.bodyMedium,
        ),
        horizontalSpace(12),
        Expanded(
          child: Text(value, textAlign: .end, style: valueStyle),
        ),
      ],
    );
  }
}

class SummaryDivider extends StatelessWidget {
  const SummaryDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return const Divider(height: 1, color: AppColors.lightGrey);
  }
}
