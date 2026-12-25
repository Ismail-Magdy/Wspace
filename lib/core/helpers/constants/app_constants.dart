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

  // Home And Search
  /// Shown Until The User Picks A Governorate From The Home Header.
  static const String defaultGovernorate = "القليوبية";
  static const Duration searchDebounceDuration = Duration(milliseconds: 300);
  static const int maxRecentSearches = 8;
  static const int maxSuggestedCities = 4;

  /// Upper Bound For One Governorate. Search And Filters Run On This Cached
  /// List, So It Is Fetched Once Instead Of Paged.
  static const int workspacesQueryLimit = 100;
  static const int bannersQueryLimit = 10;

  /// Points That Fill The Activity Progress Bar. Placeholder Until The
  /// Points Policy Is Approved (PRD: Points Are P2).
  static const int pointsProgressTarget = 1000;

  // Points Redemption. The Security Rules Accept Exactly These Tiers, Each
  // Worth One Percent Off Per [pointsPerDiscountPercent] Points, So Change
  // Both Together.
  static const List<int> redemptionTiers = [100, 200, 300, 400];
  static const int pointsPerDiscountPercent = 10;
  static const int voucherValidityDays = 30;
  static const String voucherCodePrefix = "WSP-";
  static const int voucherCodeLength = 5;

  /// No 0/O Or 1/I, So A Code Read Aloud Or Typed Is Not Mistaken.
  static const String voucherCodeAlphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
  static const int voucherCodeAttempts = 3;
  static const int vouchersQueryLimit = 20;

  /// Shown In "How To Earn Points" Until The Admin App Sets Its Own Value.
  static const int defaultPointsPerCompletedBooking = 50;
  static const int pointsPerReview = 20;
  static const int pointsPerSocialFollow = 10;

  // Profile
  static const int maxNameLength = 100;
  static const int avatarMaxSize = 512;
  static const int avatarImageQuality = 80;

  // Booking
  /// Days Ahead A Booking Can Start, Counting Today.
  static const int bookingWindowDays = 30;

  /// Each Booked Hour Costs One Lookup In The Security Rules, Which Allow
  /// Ten Per Check, So Longer Bookings Would Be Rejected.
  static const int maxBookingHours = 8;
  static const int millisecondsPerHour = 3600000;
  static const int minutesPerHour = 60;
  static const int hoursPerDay = 24;
  static const int bookingCodeDigits = 5;
  static const String bookingCodePrefix = "WSP-";

  /// Fresh Codes Tried When A Generated Booking Code Is Already Taken.
  static const int bookingCodeAttempts = 3;
  static const int myBookingsLimit = 50;
  static const int roomsQueryLimit = 50;

  // Favorites
  static const int favoritesLimit = 100;

  /// Most Values Firestore Accepts In One whereIn Filter.
  static const int whereInLimit = 30;
  static const Duration backOnlineDisplayDuration = Duration(
    milliseconds: 1800,
  );

  /// Placeholder Until The Business Approves A Policy (BRD Open Question).
  static const String bookingCancellationPolicy =
      "تقدر تلغي الحجز أو تغيّر موعده في أي وقت قبل ما يبدأ. لو الحجز مدفوع، المبلغ بيترد بعد مراجعة الإدارة.";
  static const int phoneNumberLength = 11;

  static const double defaultPadding = 16.0;
  static const double defaultRadius = 14.0;
}
