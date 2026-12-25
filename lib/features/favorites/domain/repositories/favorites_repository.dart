import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/workspace.dart";

abstract class FavoritesRepository {
  Stream<AppResult<String?>> watchSignedInUser();

  /// The Saved Favorites First, Then Every Server Update, Which Is Saved On
  /// The Device Too.
  Stream<AppResult<List<String>>> watchFavorites(String uid);

  /// Saves [favorites] On The Device Right Away, Then Adds Or Removes
  /// [workspaceId] In Firestore.
  Future<AppResult<void>> setFavorite({
    required String uid,
    required String workspaceId,
    required bool isFavorite,
    required List<String> favorites,
  });

  Future<AppResult<void>> clearSavedFavorites(String uid);

  Future<AppResult<Map<String, Workspace>>> getWorkspaces(List<String> ids);
}
