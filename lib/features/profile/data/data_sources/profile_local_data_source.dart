import "package:wspace/core/helpers/constants/storage_keys.dart";
import "package:wspace/core/helpers/shared_reference_helpers/shared_pref_helper.dart";

/// The Notifications Switch Of Each Account, Shown Before Firestore Answers.
abstract class ProfileLocalDataSource {
  bool notificationsEnabled(String uid);

  Future<void> saveNotificationsEnabled(String uid, bool isEnabled);
}

class ProfileLocalDataSourceImpl implements ProfileLocalDataSource {
  ProfileLocalDataSourceImpl(this._prefs);

  final SharedPrefHelper _prefs;

  static String _key(String uid) =>
      "${StorageKeys.notificationsEnabledPrefix}$uid";

  @override
  bool notificationsEnabled(String uid) =>
      _prefs.getBool(_key(uid), defaultValue: true);

  @override
  Future<void> saveNotificationsEnabled(String uid, bool isEnabled) =>
      _prefs.setBool(_key(uid), isEnabled);
}
