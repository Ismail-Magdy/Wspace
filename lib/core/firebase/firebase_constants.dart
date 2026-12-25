abstract class FirebaseConstants {
  // Collections
  static const String usersCollection = "users";
  static const String spacesCollection = "spaces";
  static const String roomsCollection = "rooms";
  static const String bookingsCollection = "bookings";
  static const String offersCollection = "offers";
  static const String notificationsCollection = "notifications";
  static const String favoritesCollection = "favorites";
  static const String promoCodesCollection = "promo_codes";
  static const String pointsTransactionsCollection = "points_transactions";

  // Storage Paths
  static const String userAvatarsPath = "users/avatars";
  static const String spaceImagesPath = "spaces/images";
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
}
