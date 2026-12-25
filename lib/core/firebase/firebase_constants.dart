abstract class FirebaseConstants {
  // Collections
  static const String usersCollection = "users";
  static const String workspacesCollection = "workspaces";
  static const String bannersCollection = "banners";
  static const String roomsCollection = "rooms";
  static const String slotsCollection = "slots";
  static const String bookingsCollection = "bookings";
  static const String offersCollection = "offers";
  static const String notificationsCollection = "notifications";
  static const String favoritesCollection = "favorites";
  static const String promoCodesCollection = "promo_codes";
  static const String pointsTransactionsCollection = "points_transactions";
  static const String appSettingsCollection = "app_settings";

  /// The Single Settings Document Written By The Admin App.
  static const String appSettingsGlobalDoc = "global";

  // Storage Paths
  static const String userAvatarsPath = "users/avatars";
  static const String workspaceImagesPath = "workspaces/images";
  static const String roomImagesPath = "rooms/images";

  // Common Document Fields
  static const String fieldId = "id";
  static const String fieldCreatedAt = "createdAt";
  static const String fieldUpdatedAt = "updatedAt";
  static const String fieldUserId = "userId";
  static const String fieldIsActive = "isActive";

  // User Document Fields
  static const String fieldUid = "uid";
  static const String fieldName = "name";
  static const String fieldEmail = "email";
  static const String fieldPhone = "phone";
  static const String fieldPhotoUrl = "photoUrl";
  static const String fieldPoints = "points";
  static const String fieldNotificationsEnabled = "notificationsEnabled";

  /// The Promo Code Of The Latest Points Redemption. The Security Rules
  /// Use It To Match The Points Taken With The Code Created.
  static const String fieldLastRedeemedCode = "lastRedeemedCode";

  // Workspace Document Fields
  static const String fieldGovernorate = "governorate";
  static const String fieldCity = "city";
  static const String fieldAddress = "address";
  static const String fieldLogoUrl = "logoUrl";
  static const String fieldGalleryUrls = "galleryUrls";
  static const String fieldMinHourlyPrice = "minHourlyPrice";
  static const String fieldRating = "rating";
  static const String fieldDescription = "description";
  static const String fieldGoogleMapsUrl = "googleMapsUrl";
  static const String fieldOpenTime = "openTime";
  static const String fieldCloseTime = "closeTime";
  static const String fieldOffDays = "offDays";
  static const String fieldAmenities = "amenities";

  /// Distinct Room Types Of The Active Rooms ("shared", "private",
  /// "meeting"). The Admin App Keeps It In Sync Like [fieldMinHourlyPrice].
  static const String fieldRoomTypes = "roomTypes";

  // Room Document Fields
  static const String fieldRoomType = "roomType";
  static const String fieldCapacity = "capacity";
  static const String fieldHourlyPrice = "hourlyPrice";
  static const String fieldDailyPrice = "dailyPrice";
  static const String fieldWeeklyPrice = "weeklyPrice";
  static const String fieldMonthlyPrice = "monthlyPrice";
  static const String fieldDiscountedHourlyPrice = "discountedHourlyPrice";
  static const String fieldDiscountValidUntil = "discountValidUntil";
  static const String fieldFeatures = "features";
  static const String fieldImageUrls = "imageUrls";

  // Booking Document Fields
  static const String fieldBookingCode = "bookingCode";
  static const String fieldUserName = "userName";
  static const String fieldUserEmail = "userEmail";
  static const String fieldUserPhone = "userPhone";
  static const String fieldWorkspaceId = "workspaceId";
  static const String fieldWorkspaceName = "workspaceName";
  static const String fieldWorkspaceImageUrl = "workspaceImageUrl";
  static const String fieldWorkspaceLocation = "workspaceLocation";
  static const String fieldWorkspaceRating = "workspaceRating";
  static const String fieldRoomId = "roomId";
  static const String fieldRoomName = "roomName";
  static const String fieldStartTime = "startTime";
  static const String fieldEndTime = "endTime";
  static const String fieldDateKey = "dateKey";
  static const String fieldStartHour = "startHour";
  static const String fieldDurationHours = "durationHours";
  static const String fieldTotalPrice = "totalPrice";
  static const String fieldDiscountAmount = "discountAmount";
  static const String fieldPromoCode = "promoCode";
  static const String fieldFinalPrice = "finalPrice";
  static const String fieldStatus = "status";
  static const String fieldPaymentStatus = "paymentStatus";
  static const String fieldSeatLimit = "seatLimit";
  static const String fieldSlotIds = "slotIds";
  static const String fieldCancelledAt = "cancelledAt";
  static const String fieldCancelledBy = "cancelledBy";
  static const String fieldRescheduledAt = "rescheduledAt";

  // Booking Status Values Shared With The Admin App
  static const String statusPending = "pending";
  static const String statusConfirmed = "confirmed";
  static const String statusCompleted = "completed";
  static const String statusCancelled = "cancelled";
  static const String paymentUnpaid = "unpaid";
  static const String paymentPaid = "paid";
  static const String paymentRefunded = "refunded";
  static const String cancelledByUser = "user";

  // Slot Document Fields: One Document Per Room Hour, Holding The Codes Of
  // The Bookings That Use It
  static const String fieldHour = "hour";
  static const String fieldEpochHour = "epochHour";
  static const String fieldBookingIds = "bookingIds";
  static const String fieldLastBookingId = "lastBookingId";

  // Promo Code Document Fields
  static const String fieldCode = "code";
  static const String fieldDiscountType = "discountType";
  static const String fieldDiscountValue = "discountValue";
  static const String fieldMaxUses = "maxUses";
  static const String fieldUsedCount = "usedCount";
  static const String fieldMinOrderAmount = "minOrderAmount";
  static const String discountTypePercentage = "percentage";

  /// Codes Bought With Points Belong To One User.
  static const String fieldSource = "source";
  static const String fieldOwnerUserId = "ownerUserId";
  static const String fieldOwnerUserName = "ownerUserName";
  static const String fieldPointsSpent = "pointsSpent";

  /// The Booking That Used The Code Last. The Security Rules Use It To Count
  /// A Use Only Together With A New Booking Of The Same User.
  static const String fieldLastUsedBookingId = "lastUsedBookingId";
  static const String promoSourcePointsRedemption = "points_redemption";

  // Points Transaction Fields: users/{uid}/points_transactions/{code}
  static const String fieldType = "type";
  static const String fieldAmount = "amount";
  static const String pointsTransactionRedeem = "redeem";

  // App Settings Fields: app_settings/global
  static const String fieldSupportPhone = "supportPhone";
  static const String fieldSupportWhatsApp = "supportWhatsApp";
  static const String fieldPointsPerCompletedBooking =
      "pointsPerCompletedBooking";

  // Banner Document Fields
  static const String fieldImageUrl = "imageUrl";
  static const String fieldLinkedWorkspaceId = "linkedWorkspaceId";
  static const String fieldLinkedWorkspaceName = "linkedWorkspaceName";
  static const String fieldValidUntil = "validUntil";
}
