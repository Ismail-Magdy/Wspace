import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/theming/app_fonts.dart";

class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, this.trailing});

  final String title;

  /// Shown At The End Of The Row, Such As A Clear Button.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: .symmetric(horizontal: 20.w),
      child: Row(
        children: [
          Expanded(child: Text(title, style: AppFonts.titleLarge)),
          ?trailing,
        ],
      ),
    );
  }
}
