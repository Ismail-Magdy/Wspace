abstract class AppConstants {
  static const String appName = "Wspace";
  static const String appTitleAr = "Wspace";

  static const int defaultPageLimit = 15;
  static const int maxUploadFileSizeBytes = 5 * 1024 * 1024;

  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration snackBarDuration = Duration(seconds: 3);
  static const Duration feedbackDialogDuration = Duration(milliseconds: 2500);
  static const Duration splashAnimationDuration = Duration(milliseconds: 2800);
  static const Duration sessionRefreshTimeout = Duration(seconds: 5);
  static const Duration verificationResendCooldown = Duration(seconds: 60);

  static const int minPasswordLength = 8;

  /// Space Scrolling Content Leaves At The Bottom So It Clears The Floating
  /// Navigation Bar.
  static const double floatingNavBarClearance = 110;
  static const int phoneNumberLength = 11;

  static const double defaultPadding = 16.0;
  static const double defaultRadius = 14.0;
}
