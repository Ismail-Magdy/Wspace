import "package:flutter/material.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";

/// Stands In For A Route Whose Feature Is Not Built Yet.
class BasePlaceholderScreen extends StatelessWidget {
  const BasePlaceholderScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: Center(child: Text(title, style: AppFonts.headlineMedium)),
    );
  }
}
