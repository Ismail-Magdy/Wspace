import "package:wspace/core/firebase/firebase_constants.dart";
import "package:wspace/core/firebase/firestore_parsing.dart";
import "package:wspace/core/helpers/constants/room_types.dart";
import "package:wspace/features/workspace_details/domain/entities/room.dart";

class RoomModel {
  const RoomModel(this.id, this.map);

  final String id;
  final Map<String, dynamic> map;

  Room toEntity() {
    double? optionalPrice(String key) {
      final value = FirestoreParsing.number(map[key]);
      return value > 0 ? value : null;
    }

    final type = FirestoreParsing.string(map[FirebaseConstants.fieldRoomType]);
    final capacity = FirestoreParsing.integer(
      map[FirebaseConstants.fieldCapacity],
    );
    return Room(
      id: id,
      name: FirestoreParsing.string(map[FirebaseConstants.fieldName]),
      type: type.isEmpty ? RoomTypes.shared : type,
      capacity: capacity < 1 ? 1 : capacity,
      hourlyPrice: FirestoreParsing.number(
        map[FirebaseConstants.fieldHourlyPrice],
      ),
      discountedHourlyPrice: optionalPrice(
        FirebaseConstants.fieldDiscountedHourlyPrice,
      ),
      discountValidUntil: FirestoreParsing.dateTime(
        map[FirebaseConstants.fieldDiscountValidUntil],
      ),
      dailyPrice: optionalPrice(FirebaseConstants.fieldDailyPrice),
      weeklyPrice: optionalPrice(FirebaseConstants.fieldWeeklyPrice),
      monthlyPrice: optionalPrice(FirebaseConstants.fieldMonthlyPrice),
      features: FirestoreParsing.stringList(
        map[FirebaseConstants.fieldFeatures],
      ),
      imageUrls: FirestoreParsing.stringList(
        map[FirebaseConstants.fieldImageUrls],
      ),
    );
  }
}
