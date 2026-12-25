import "package:flutter/material.dart";

abstract class AppColors {
  static const Color primaryColor = Color(0xFF8B5CF6);
  static const Color secondaryColor = Color(0xFF2B6BFF);
  static const Color accentColor = Color(0xFF22D3EE);

  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF111827);
  static const Color scaffoldBackground = Color(0xFFF8FAFC);

  static const Color grey = Color(0xFF6B7280);
  static const Color lightGrey = Color(0xFFE5E7EB);
  static const Color darkGrey = Color(0xFF374151);

  static const Color successGreen = Color(0xFF16A34A);
  static const Color errorRed = Color(0xFFDC2626);
  static const Color warningOrange = Color(0xFFD97706);

  static const Color navy = Color(0xFF0F1235);
  static const Color highlightYellow = Color(0xFFFFC857);

  static const Color inactiveIndicator = Color(0xFFC4B5FD);

  // Drawn Map Preview
  static const Color mapLand = Color(0xFFEFF3EC);
  static const Color mapPark = Color(0xFFCFE8C6);

  // Booking Code Card And Policy Notes
  static const Color amberSurface = Color(0xFFFFF4D6);
  static const Color amberBorder = Color(0xFFF5D58A);

  /// Purple On The Left Fading To Cyan On The Right, As In The Design.
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [primaryColor, accentColor],
  );

  /// Purple, Blue, Then Cyan Across The Floating Navigation Bar.
  static const LinearGradient navigationGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [primaryColor, secondaryColor, accentColor],
  );
}
