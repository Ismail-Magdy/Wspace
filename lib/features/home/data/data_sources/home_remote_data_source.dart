import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/firebase/firebase_constants.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/features/home/data/models/firestore_parsing.dart";
import "package:wspace/features/home/data/models/promo_banner_model.dart";
import "package:wspace/features/home/data/models/workspace_model.dart";
import "package:wspace/features/home/domain/entities/home_profile.dart";

abstract class HomeRemoteDataSource {
  Future<List<WorkspaceModel>> fetchWorkspaces(String governorate);

  /// Active Banners Including Expired Ones. Expiry Is Checked When They Are
  /// Shown, So A Cached Banner Disappears On Time.
  Future<List<PromoBannerModel>> fetchActiveBanners();

  Future<HomeProfile> fetchProfile();
}

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  HomeRemoteDataSourceImpl(this._firestore, this._auth);

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  @override
  Future<List<WorkspaceModel>> fetchWorkspaces(String governorate) async {
    final snapshot = await _firestore
        .collection(FirebaseConstants.workspacesCollection)
        .where(FirebaseConstants.fieldGovernorate, isEqualTo: governorate)
        .where(FirebaseConstants.fieldIsActive, isEqualTo: true)
        .limit(AppConstants.workspacesQueryLimit)
        .get();

    return snapshot.docs
        .map((doc) => WorkspaceModel.fromMap(doc.id, doc.data()))
        .where((workspace) => workspace.name.isNotEmpty)
        .toList()
      ..sort((a, b) => b.rating.compareTo(a.rating));
  }

  @override
  Future<List<PromoBannerModel>> fetchActiveBanners() async {
    // Equality Only, So No Composite Index Is Needed
    final snapshot = await _firestore
        .collection(FirebaseConstants.bannersCollection)
        .where(FirebaseConstants.fieldIsActive, isEqualTo: true)
        .limit(AppConstants.bannersQueryLimit)
        .get();

    return snapshot.docs
        .map((doc) => PromoBannerModel.tryFromMap(doc.id, doc.data()))
        .nonNulls
        .toList()
      ..sort((a, b) => a.validUntil.compareTo(b.validUntil));
  }

  @override
  Future<HomeProfile> fetchProfile() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthFailure(
        "انتهت جلستك، يرجى تسجيل الدخول مرة أخرى",
        code: "no-current-user",
      );
    }

    final doc = await _firestore
        .collection(FirebaseConstants.usersCollection)
        .doc(user.uid)
        .get();
    final data = doc.data() ?? const <String, dynamic>{};

    final storedName = FirestoreParsing.string(
      data[FirebaseConstants.fieldName],
    );
    final storedPhoto = FirestoreParsing.string(
      data[FirebaseConstants.fieldPhotoUrl],
    );
    final photoUrl = storedPhoto.isNotEmpty ? storedPhoto : user.photoURL;

    return HomeProfile(
      name: storedName.isNotEmpty ? storedName : (user.displayName ?? ""),
      photoUrl: (photoUrl?.isEmpty ?? true) ? null : photoUrl,
      points: FirestoreParsing.integer(data[FirebaseConstants.fieldPoints]),
    );
  }
}
