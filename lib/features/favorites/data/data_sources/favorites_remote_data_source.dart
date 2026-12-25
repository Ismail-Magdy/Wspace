import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:wspace/core/firebase/firebase_constants.dart";
import "package:wspace/core/firebase/firestore_parsing.dart";
import "package:wspace/core/firebase/workspace.dart";
import "package:wspace/core/firebase/workspace_model.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";

abstract class FavoritesRemoteDataSource {
  /// The Signed In User's Uid, Or Null After Signing Out.
  Stream<String?> watchUserId();

  /// Newest First. Only Server Results Are Emitted, So An Empty Offline
  /// Cache Never Replaces The Favorites Saved On The Device.
  Stream<List<String>> watchFavoriteIds(String uid);

  /// Offline, Firestore Queues The Write And The Future Completes Once The
  /// Server Accepts It.
  Future<void> setFavorite(String uid, String workspaceId, bool isFavorite);

  /// Active Workspaces Among [ids], Keyed By Id.
  Future<Map<String, Workspace>> fetchWorkspaces(List<String> ids);
}

/// Each Favorite Is A Document At users/{uid}/favorites/{workspaceId}.
class FavoritesRemoteDataSourceImpl implements FavoritesRemoteDataSource {
  FavoritesRemoteDataSourceImpl(this._firestore, this._auth);

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> _favorites(String uid) => _firestore
      .collection(FirebaseConstants.usersCollection)
      .doc(uid)
      .collection(FirebaseConstants.favoritesCollection);

  @override
  Stream<String?> watchUserId() =>
      _auth.authStateChanges().map((user) => user?.uid).distinct();

  @override
  Stream<List<String>> watchFavoriteIds(String uid) {
    return _favorites(uid)
        .orderBy(FirebaseConstants.fieldCreatedAt, descending: true)
        .limit(AppConstants.favoritesLimit)
        .snapshots(includeMetadataChanges: true)
        .where((snapshot) => !snapshot.metadata.isFromCache)
        .map((snapshot) => [for (final doc in snapshot.docs) doc.id]);
  }

  @override
  Future<void> setFavorite(String uid, String workspaceId, bool isFavorite) {
    final doc = _favorites(uid).doc(workspaceId);
    if (!isFavorite) {
      return doc.delete();
    }
    return doc.set({
      FirebaseConstants.fieldWorkspaceId: workspaceId,
      FirebaseConstants.fieldCreatedAt: FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<Map<String, Workspace>> fetchWorkspaces(List<String> ids) async {
    final workspaces = _firestore.collection(
      FirebaseConstants.workspacesCollection,
    );
    final chunks = [
      for (var i = 0; i < ids.length; i += AppConstants.whereInLimit)
        ids.sublist(i, (i + AppConstants.whereInLimit).clamp(0, ids.length)),
    ];
    final snapshots = await Future.wait([
      for (final chunk in chunks)
        workspaces.where(FieldPath.documentId, whereIn: chunk).get(),
    ]);

    return {
      for (final snapshot in snapshots)
        for (final doc in snapshot.docs)
          if (FirestoreParsing.boolean(
            doc.data()[FirebaseConstants.fieldIsActive],
          ))
            doc.id: WorkspaceModel.fromMap(doc.id, doc.data()),
    }..removeWhere((_, workspace) => workspace.name.isEmpty);
  }
}
