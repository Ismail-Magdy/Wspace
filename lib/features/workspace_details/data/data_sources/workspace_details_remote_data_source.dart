import "package:cloud_firestore/cloud_firestore.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/firebase/firebase_constants.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/features/workspace_details/data/models/room_model.dart";
import "package:wspace/features/workspace_details/data/models/workspace_details_model.dart";

abstract class WorkspaceDetailsRemoteDataSource {
  Future<WorkspaceDetailsModel> fetchWorkspace(String workspaceId);

  Future<List<RoomModel>> fetchActiveRooms(String workspaceId);
}

class WorkspaceDetailsRemoteDataSourceImpl
    implements WorkspaceDetailsRemoteDataSource {
  WorkspaceDetailsRemoteDataSourceImpl(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _workspace(String id) =>
      _firestore.collection(FirebaseConstants.workspacesCollection).doc(id);

  @override
  Future<WorkspaceDetailsModel> fetchWorkspace(String workspaceId) async {
    final doc = await _workspace(workspaceId).get();
    final data = doc.data();
    final model = data == null ? null : WorkspaceDetailsModel(doc.id, data);
    if (model == null || !model.isActive) {
      throw const NotFoundFailure(
        "المكان ده مش متاح حالياً",
        code: "workspace-unavailable",
      );
    }
    return model;
  }

  @override
  Future<List<RoomModel>> fetchActiveRooms(String workspaceId) async {
    final snapshot = await _workspace(workspaceId)
        .collection(FirebaseConstants.roomsCollection)
        .where(FirebaseConstants.fieldIsActive, isEqualTo: true)
        .limit(AppConstants.roomsQueryLimit)
        .get();
    return snapshot.docs.map((doc) => RoomModel(doc.id, doc.data())).toList();
  }
}
