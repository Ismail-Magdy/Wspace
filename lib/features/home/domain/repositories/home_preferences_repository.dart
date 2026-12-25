import "package:wspace/core/firebase/app_result.dart";

/// Choices Kept On The Device: The Governorate And Recent Searches.
abstract class HomePreferencesRepository {
  Future<AppResult<String>> getSelectedGovernorate();

  Future<AppResult<void>> saveSelectedGovernorate(String governorate);

  /// Most Recent First.
  Future<AppResult<List<String>>> getRecentSearches();

  /// Moves [term] To The Front And Returns The Updated List.
  Future<AppResult<List<String>>> addRecentSearch(String term);

  Future<AppResult<void>> clearRecentSearches();
}
