import "package:wspace/core/firebase/firebase_constants.dart";
import "package:wspace/core/firebase/firestore_parsing.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/features/profile/domain/entities/app_settings.dart";

abstract class AppSettingsModel {
  static AppSettings fromMap(Map<String, dynamic>? map) {
    final data = map ?? const <String, dynamic>{};
    final points = FirestoreParsing.integer(
      data[FirebaseConstants.fieldPointsPerCompletedBooking],
    );
    return AppSettings(
      supportPhone: FirestoreParsing.string(
        data[FirebaseConstants.fieldSupportPhone],
      ),
      supportWhatsApp: FirestoreParsing.string(
        data[FirebaseConstants.fieldSupportWhatsApp],
      ),
      pointsPerCompletedBooking: points > 0
          ? points
          : AppConstants.defaultPointsPerCompletedBooking,
    );
  }
}
