abstract class StorageKeys {
  static const String hasSeenOnboarding = "has_seen_onboarding";
  static const String selectedGovernorate = "selected_governorate";
  static const String selectedCity = "selected_city";
  static const String recentSearches = "recent_searches";

  /// Favorite Workspace Ids, Kept Per Account: Followed By The User's Uid.
  static const String favoriteIdsPrefix = "fav_ids_";

  /// The Notifications Switch, Per Account: Followed By The User's Uid.
  static const String notificationsEnabledPrefix = "notifications_enabled_";
}
