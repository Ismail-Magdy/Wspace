import "package:cloud_firestore/cloud_firestore.dart";
import "package:wspace/core/firebase/firebase_constants.dart";
import "package:wspace/core/firebase/firestore_parsing.dart";
import "package:wspace/features/profile/domain/entities/redemption_tier.dart";
import "package:wspace/features/profile/domain/entities/voucher.dart";

abstract class VoucherModel {
  static Voucher fromMap(Map<String, dynamic> map) {
    final isActive = map[FirebaseConstants.fieldIsActive];
    return Voucher(
      code: FirestoreParsing.string(map[FirebaseConstants.fieldCode]),
      discountPercent: FirestoreParsing.integer(
        map[FirebaseConstants.fieldDiscountValue],
      ),
      validUntil: FirestoreParsing.dateTime(
        map[FirebaseConstants.fieldValidUntil],
      ),
      // The Admin App Treats A Missing Flag As Active
      isActive: isActive is! bool || isActive,
      usedCount: FirestoreParsing.integer(
        map[FirebaseConstants.fieldUsedCount],
      ),
      maxUses: FirestoreParsing.integer(map[FirebaseConstants.fieldMaxUses]),
    );
  }

  /// A Single-Use Percentage Code In The Admin App's promo_codes Schema,
  /// Plus Who Owns It And The Points It Cost.
  static Map<String, dynamic> toNewMap({
    required String code,
    required RedemptionTier tier,
    required String ownerUserId,
    required String ownerUserName,
    required DateTime validUntil,
  }) {
    return {
      FirebaseConstants.fieldId: code,
      FirebaseConstants.fieldCode: code,
      FirebaseConstants.fieldDiscountType:
          FirebaseConstants.discountTypePercentage,
      FirebaseConstants.fieldDiscountValue: tier.discountPercent,
      FirebaseConstants.fieldMaxUses: 1,
      FirebaseConstants.fieldUsedCount: 0,
      FirebaseConstants.fieldIsActive: true,
      FirebaseConstants.fieldSource:
          FirebaseConstants.promoSourcePointsRedemption,
      FirebaseConstants.fieldOwnerUserId: ownerUserId,
      FirebaseConstants.fieldOwnerUserName: ownerUserName,
      FirebaseConstants.fieldPointsSpent: tier.points,
      FirebaseConstants.fieldValidUntil: Timestamp.fromDate(validUntil),
      FirebaseConstants.fieldCreatedAt: FieldValue.serverTimestamp(),
    };
  }
}
