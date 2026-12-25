import "package:wspace/core/firebase/firebase_constants.dart";
import "package:wspace/core/firebase/firestore_parsing.dart";
import "package:wspace/features/workspace_details/domain/entities/workspace_details.dart";

class WorkspaceDetailsModel {
  const WorkspaceDetailsModel(this.id, this.map);

  final String id;
  final Map<String, dynamic> map;

  /// The Admin App Defaults A New Workspace's Rating To Five.
  static const double _defaultRating = 5;

  bool get isActive =>
      FirestoreParsing.boolean(map[FirebaseConstants.fieldIsActive]);

  WorkspaceDetails toEntity() {
    String text(String key) => FirestoreParsing.string(map[key]);
    return WorkspaceDetails(
      id: id,
      name: text(FirebaseConstants.fieldName),
      description: text(FirebaseConstants.fieldDescription),
      governorate: text(FirebaseConstants.fieldGovernorate),
      city: text(FirebaseConstants.fieldCity),
      address: text(FirebaseConstants.fieldAddress),
      googleMapsUrl: text(FirebaseConstants.fieldGoogleMapsUrl),
      openTime: text(FirebaseConstants.fieldOpenTime),
      closeTime: text(FirebaseConstants.fieldCloseTime),
      offDays: FirestoreParsing.stringList(map[FirebaseConstants.fieldOffDays]),
      amenities: FirestoreParsing.stringList(
        map[FirebaseConstants.fieldAmenities],
      ),
      galleryUrls: FirestoreParsing.stringList(
        map[FirebaseConstants.fieldGalleryUrls],
      ),
      logoUrl: text(FirebaseConstants.fieldLogoUrl),
      rating: FirestoreParsing.number(
        map[FirebaseConstants.fieldRating],
        fallback: _defaultRating,
      ),
    );
  }
}
