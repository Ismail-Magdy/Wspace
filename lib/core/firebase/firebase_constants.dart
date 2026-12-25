abstract class FirebaseConstants {
  // Collections
  static const String usersCollection = "users";
  static const String workspacesCollection = "workspaces";
  static const String bannersCollection = "banners";
  static const String roomsCollection = "rooms";
  static const String bookingsCollection = "bookings";
  static const String offersCollection = "offers";
  static const String notificationsCollection = "notifications";
  static const String favoritesCollection = "favorites";
  static const String promoCodesCollection = "promo_codes";
  static const String pointsTransactionsCollection = "points_transactions";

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

  // Workspace Document Fields
  static const String fieldGovernorate = "governorate";
  static const String fieldCity = "city";
  static const String fieldAddress = "address";
  static const String fieldLogoUrl = "logoUrl";
  static const String fieldGalleryUrls = "galleryUrls";
  static const String fieldMinHourlyPrice = "minHourlyPrice";
  static const String fieldRating = "rating";

  /// Distinct Room Types Of The Active Rooms ("shared", "private",
  /// "meeting"). The Admin App Keeps It In Sync Like [fieldMinHourlyPrice].
  static const String fieldRoomTypes = "roomTypes";

  // Banner Document Fields
  static const String fieldImageUrl = "imageUrl";
  static const String fieldLinkedWorkspaceId = "linkedWorkspaceId";
  static const String fieldLinkedWorkspaceName = "linkedWorkspaceName";
  static const String fieldValidUntil = "validUntil";
}
