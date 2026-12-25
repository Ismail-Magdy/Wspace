import "package:wspace/core/firebase/firebase_constants.dart";
import "package:wspace/features/home/data/models/firestore_parsing.dart";
import "package:wspace/features/home/domain/entities/workspace.dart";

class WorkspaceModel extends Workspace {
  const WorkspaceModel({
    required super.id,
    required super.name,
    required super.governorate,
    required super.city,
    required super.address,
    required super.imageUrl,
    required super.minHourlyPrice,
    required super.rating,
    required super.roomTypes,
  });

  /// The Admin App Defaults A New Workspace's Rating To Five.
  static const double _defaultRating = 5;

  factory WorkspaceModel.fromMap(String id, Map<String, dynamic> map) {
    final gallery = FirestoreParsing.stringList(
      map[FirebaseConstants.fieldGalleryUrls],
    );
    final logo = FirestoreParsing.string(map[FirebaseConstants.fieldLogoUrl]);

    return WorkspaceModel(
      id: id,
      name: FirestoreParsing.string(map[FirebaseConstants.fieldName]),
      governorate: FirestoreParsing.string(
        map[FirebaseConstants.fieldGovernorate],
      ),
      city: FirestoreParsing.string(map[FirebaseConstants.fieldCity]),
      address: FirestoreParsing.string(map[FirebaseConstants.fieldAddress]),
      imageUrl: gallery.isNotEmpty ? gallery.first : logo,
      minHourlyPrice: FirestoreParsing.number(
        map[FirebaseConstants.fieldMinHourlyPrice],
      ),
      rating: FirestoreParsing.number(
        map[FirebaseConstants.fieldRating],
        fallback: _defaultRating,
      ),
      roomTypes: FirestoreParsing.stringList(
        map[FirebaseConstants.fieldRoomTypes],
      ),
    );
  }
}
