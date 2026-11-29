import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/font_weight_helper.dart";

abstract class AppFonts {
  static const String cairo = "Cairo";

  static TextStyle get displayLarge => TextStyle(
    fontFamily: cairo,
    fontSize: 28.sp,
    fontWeight: FontWeightHelper.bold,
    color: AppColors.black,
  );

  static TextStyle get headlineMedium => TextStyle(
    fontFamily: cairo,
    fontSize: 22.sp,
    fontWeight: FontWeightHelper.bold,
    color: AppColors.primaryColor,
  );

  static TextStyle get titleLarge => TextStyle(
    fontFamily: cairo,
    fontSize: 18.sp,
    fontWeight: FontWeightHelper.bold,
    color: AppColors.black,
  );

  static TextStyle get titleMedium => TextStyle(
    fontFamily: cairo,
    fontSize: 16.sp,
    fontWeight: FontWeightHelper.semiBold,
    color: AppColors.black,
  );

  static TextStyle get bodyLarge => TextStyle(
    fontFamily: cairo,
    fontSize: 15.sp,
    fontWeight: FontWeightHelper.regular,
    color: AppColors.black,
  );

  static TextStyle get bodyMedium => TextStyle(
    fontFamily: cairo,
    fontSize: 14.sp,
    fontWeight: FontWeightHelper.regular,
    color: AppColors.grey,
  );

  static TextStyle get bodySmall => TextStyle(
    fontFamily: cairo,
    fontSize: 12.sp,
    fontWeight: FontWeightHelper.regular,
    color: AppColors.grey,
  );

  static TextStyle get labelLarge => TextStyle(
    fontFamily: cairo,
    fontSize: 14.sp,
    fontWeight: FontWeightHelper.bold,
    color: AppColors.white,
  );

  static ThemeData get appTheme => ThemeData(
    useMaterial3: true,
    fontFamily: cairo,
    scaffoldBackgroundColor: AppColors.scaffoldBackground,
    primaryColor: AppColors.primaryColor,
    colorScheme: const ColorScheme.light(
      primary: AppColors.primaryColor,
      secondary: AppColors.secondaryColor,
      surface: AppColors.white,
      error: AppColors.errorRed,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.white,
      foregroundColor: AppColors.primaryColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
    ),
  );
}
