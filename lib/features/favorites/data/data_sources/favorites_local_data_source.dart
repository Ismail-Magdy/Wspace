import "package:wspace/core/helpers/constants/storage_keys.dart";
import "package:wspace/core/helpers/shared_reference_helpers/shared_pref_helper.dart";

/// The Last Known Favorites Of Each Account, So The Hearts And The Tab Show
/// Instantly, Even Offline.
abstract class FavoritesLocalDataSource {
  List<String> read(String uid);

  Future<void> write(String uid, List<String> ids);

  Future<void> clear(String uid);
}

class FavoritesLocalDataSourceImpl implements FavoritesLocalDataSource {
  FavoritesLocalDataSourceImpl(this._prefs);

  final SharedPrefHelper _prefs;

  static String _key(String uid) => "${StorageKeys.favoriteIdsPrefix}$uid";

  @override
  List<String> read(String uid) => _prefs.getStringList(_key(uid));

  @override
  Future<void> write(String uid, List<String> ids) =>
      _prefs.setStringList(_key(uid), ids);

  @override
  Future<void> clear(String uid) => _prefs.remove(_key(uid));
}
