import "package:wspace/core/firebase/firebase_constants.dart";
import "package:wspace/features/home/data/models/firestore_parsing.dart";
import "package:wspace/features/home/domain/entities/promo_banner.dart";

class PromoBannerModel extends PromoBanner {
  const PromoBannerModel({
    required super.id,
    required super.imageUrl,
    required super.linkedWorkspaceId,
    required super.linkedWorkspaceName,
    required super.validUntil,
  });

  /// Null When The Banner Cannot Be Shown: No Image Or No Expiry Date.
  static PromoBannerModel? tryFromMap(String id, Map<String, dynamic> map) {
    final imageUrl = FirestoreParsing.string(
      map[FirebaseConstants.fieldImageUrl],
    );
    final validUntil = FirestoreParsing.dateTime(
      map[FirebaseConstants.fieldValidUntil],
    );
    if (imageUrl.isEmpty || validUntil == null) {
      return null;
    }

    return PromoBannerModel(
      id: id,
      imageUrl: imageUrl,
      linkedWorkspaceId: FirestoreParsing.string(
        map[FirebaseConstants.fieldLinkedWorkspaceId],
      ),
      linkedWorkspaceName: FirestoreParsing.string(
        map[FirebaseConstants.fieldLinkedWorkspaceName],
      ),
      validUntil: validUntil,
    );
  }
}
