import "dart:typed_data";

import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/features/profile/domain/entities/app_settings.dart";
import "package:wspace/features/profile/domain/entities/profile_update.dart";
import "package:wspace/features/profile/domain/entities/redemption_tier.dart";
import "package:wspace/features/profile/domain/entities/user_profile.dart";
import "package:wspace/features/profile/domain/entities/voucher.dart";

abstract class ProfileRepository {
  /// The Signed In User's Profile, Updated Live.
  Stream<AppResult<UserProfile>> watchProfile();

  Future<AppResult<void>> updateProfile(ProfileUpdate update);

  /// Uploads A New Photo And Returns Its Address.
  Future<AppResult<String>> updatePhoto(Uint8List bytes);

  /// Saved On The Device At Once And In Firestore As Soon As It Can.
  Future<AppResult<void>> setNotificationsEnabled(bool isEnabled);

  /// Emails A Password Reset Link To The Account's Address.
  Future<AppResult<String>> sendPasswordReset();

  Future<AppResult<AppSettings>> getAppSettings();

  /// The User's Own Codes That Can Still Be Used.
  Stream<AppResult<List<Voucher>>> watchVouchers();

  /// Takes The Tier's Points And Creates Its Code In One Transaction.
  Future<AppResult<Voucher>> redeemPoints(RedemptionTier tier);

  Future<AppResult<void>> signOut();
}
