import "package:wspace/core/firebase/firebase_constants.dart";
import "package:wspace/core/firebase/firestore_parsing.dart";
import "package:wspace/features/bookings/domain/entities/promo_code.dart";

abstract class PromoCodeModel {
  static PromoCode fromMap(Map<String, dynamic> map) {
    final minOrder = FirestoreParsing.number(
      map[FirebaseConstants.fieldMinOrderAmount],
    );
    final isActive = map[FirebaseConstants.fieldIsActive];
    final type = FirestoreParsing.string(
      map[FirebaseConstants.fieldDiscountType],
    );
    return PromoCode(
      code: FirestoreParsing.string(map[FirebaseConstants.fieldCode]),
      // The Admin App Defaults To A Percentage
      isPercentage:
          type.isEmpty || type == FirebaseConstants.discountTypePercentage,
      value: FirestoreParsing.number(map[FirebaseConstants.fieldDiscountValue]),
      // The Admin App Treats A Missing Flag As Active
      isActive: isActive is! bool || isActive,
      validUntil: FirestoreParsing.dateTime(
        map[FirebaseConstants.fieldValidUntil],
      ),
      maxUses: FirestoreParsing.integer(map[FirebaseConstants.fieldMaxUses]),
      usedCount: FirestoreParsing.integer(
        map[FirebaseConstants.fieldUsedCount],
      ),
      minOrderAmount: minOrder > 0 ? minOrder : null,
    );
  }
}
