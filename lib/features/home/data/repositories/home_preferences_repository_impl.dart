import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/firebase_error_handler.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/helpers/constants/egypt_locations.dart";
import "package:wspace/core/helpers/constants/storage_keys.dart";
import "package:wspace/core/helpers/shared_reference_helpers/shared_pref_helper.dart";
import "package:wspace/features/home/domain/repositories/home_preferences_repository.dart";

class HomePreferencesRepositoryImpl implements HomePreferencesRepository {
  HomePreferencesRepositoryImpl(this._prefs);

  final SharedPrefHelper _prefs;

  @override
  Future<AppResult<String>> getSelectedGovernorate() async {
    final stored = _prefs.getString(StorageKeys.selectedGovernorate);
    final isKnown =
        stored != null &&
        EgyptLocations.governoratesAndCities.containsKey(stored);
    return AppSuccess(isKnown ? stored : AppConstants.defaultGovernorate);
  }

  @override
  Future<AppResult<void>> saveSelectedGovernorate(String governorate) {
    return _guard(
      () => _prefs.setString(StorageKeys.selectedGovernorate, governorate),
    );
  }

  @override
  Future<AppResult<List<String>>> getRecentSearches() async {
    return AppSuccess(_prefs.getStringList(StorageKeys.recentSearches));
  }

  @override
  Future<AppResult<List<String>>> addRecentSearch(String term) async {
    final trimmed = term.trim();
    final current = _prefs.getStringList(StorageKeys.recentSearches);
    if (trimmed.isEmpty) {
      return AppSuccess(current);
    }

    final updated = [
      trimmed,
      ...current.where((item) => item != trimmed),
    ].take(AppConstants.maxRecentSearches).toList();

    final saved = await _guard(
      () => _prefs.setStringList(StorageKeys.recentSearches, updated),
    );
    return switch (saved) {
      AppSuccess() => AppSuccess(updated),
      AppFailure(:final failure) => AppFailure(failure),
    };
  }

  @override
  Future<AppResult<void>> clearRecentSearches() {
    return _guard(() => _prefs.remove(StorageKeys.recentSearches));
  }

  Future<AppResult<void>> _guard(Future<bool> Function() write) async {
    try {
      await write();
      return const AppSuccess(null);
    } catch (error) {
      return AppFailure(FirebaseErrorHandler.handle(error));
    }
  }
}
