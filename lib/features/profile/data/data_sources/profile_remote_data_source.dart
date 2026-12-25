import "dart:math";
import "dart:typed_data";

import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:firebase_storage/firebase_storage.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/firebase/firebase_constants.dart";
import "package:wspace/core/firebase/firestore_parsing.dart";
import "package:wspace/core/firebase/google_sign_in_client.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/features/profile/data/models/app_settings_model.dart";
import "package:wspace/features/profile/data/models/user_profile_model.dart";
import "package:wspace/features/profile/data/models/voucher_model.dart";
import "package:wspace/features/profile/domain/entities/app_settings.dart";
import "package:wspace/features/profile/domain/entities/profile_update.dart";
import "package:wspace/features/profile/domain/entities/redemption_tier.dart";
import "package:wspace/features/profile/domain/entities/user_profile.dart";
import "package:wspace/features/profile/domain/entities/voucher.dart";

abstract class ProfileRemoteDataSource {
  /// Throws When Nobody Is Signed In.
  String get currentUid;

  Stream<UserProfile> watchProfile({required bool defaultNotifications});

  Future<void> updateProfile(ProfileUpdate update);

  Future<String> uploadPhoto(Uint8List bytes);

  Future<void> setNotificationsEnabled(bool isEnabled);

  Future<String> sendPasswordReset();

  Future<AppSettings> fetchAppSettings();

  Stream<List<Voucher>> watchVouchers();

  Future<Voucher> redeemPoints(RedemptionTier tier);

  Future<void> signOut();
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  ProfileRemoteDataSourceImpl(
    this._firestore,
    this._auth,
    this._storage,
    this._googleSignIn, {
    Random? random,
    DateTime Function()? clock,
  }) : _random = random ?? Random.secure(),
       _clock = clock ?? DateTime.now;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final FirebaseStorage _storage;
  final GoogleSignInClient _googleSignIn;
  final Random _random;
  final DateTime Function() _clock;

  static const String _passwordProvider = "password";
  static const String _avatarContentType = "image/jpeg";

  User get _user {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthFailure(
        "انتهت جلستك، يرجى تسجيل الدخول مرة أخرى",
        code: "no-current-user",
      );
    }
    return user;
  }

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection(FirebaseConstants.usersCollection).doc(uid);

  CollectionReference<Map<String, dynamic>> get _promoCodes =>
      _firestore.collection(FirebaseConstants.promoCodesCollection);

  @override
  String get currentUid => _user.uid;

  @override
  Stream<UserProfile> watchProfile({required bool defaultNotifications}) {
    final user = _user;
    final canChangePassword = user.providerData.any(
      (info) => info.providerId == _passwordProvider,
    );
    return _userDoc(user.uid).snapshots().map(
      (snapshot) => UserProfileModel.fromMap(
        user.uid,
        snapshot.data(),
        email: user.email ?? "",
        displayName: user.displayName,
        authPhotoUrl: user.photoURL,
        canChangePassword: canChangePassword,
        defaultNotifications: defaultNotifications,
      ),
    );
  }

  @override
  Future<void> updateProfile(ProfileUpdate update) {
    return _userDoc(_user.uid).update({
      FirebaseConstants.fieldName: update.name,
      FirebaseConstants.fieldPhone: update.phone,
      FirebaseConstants.fieldGovernorate: update.governorate,
      FirebaseConstants.fieldUpdatedAt: FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<String> uploadPhoto(Uint8List bytes) async {
    final uid = _user.uid;
    final reference = _storage.ref(
      "${FirebaseConstants.userAvatarsPath}/$uid.jpg",
    );
    await reference.putData(
      bytes,
      SettableMetadata(contentType: _avatarContentType),
    );
    final url = await reference.getDownloadURL();
    await _userDoc(uid).update({
      FirebaseConstants.fieldPhotoUrl: url,
      FirebaseConstants.fieldUpdatedAt: FieldValue.serverTimestamp(),
    });
    return url;
  }

  @override
  Future<void> setNotificationsEnabled(bool isEnabled) {
    return _userDoc(_user.uid).update({
      FirebaseConstants.fieldNotificationsEnabled: isEnabled,
      FirebaseConstants.fieldUpdatedAt: FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<String> sendPasswordReset() async {
    final email = _user.email ?? "";
    if (email.isEmpty) {
      throw const ValidationFailure("مفيش بريد إلكتروني مرتبط بحسابك");
    }
    await _auth.sendPasswordResetEmail(email: email);
    return email;
  }

  @override
  Future<AppSettings> fetchAppSettings() async {
    final snapshot = await _firestore
        .collection(FirebaseConstants.appSettingsCollection)
        .doc(FirebaseConstants.appSettingsGlobalDoc)
        .get();
    return AppSettingsModel.fromMap(snapshot.data());
  }

  @override
  Stream<List<Voucher>> watchVouchers() {
    // Equality Only, So No Composite Index Is Needed; The Rest Is Filtered
    // Here
    return _promoCodes
        .where(FirebaseConstants.fieldOwnerUserId, isEqualTo: _user.uid)
        .limit(AppConstants.vouchersQueryLimit)
        .snapshots()
        .map((snapshot) {
          final now = _clock();
          final vouchers = [
            for (final doc in snapshot.docs) VoucherModel.fromMap(doc.data()),
          ].where((voucher) => voucher.isUsableAt(now)).toList();
          final farFuture = DateTime(now.year + 100);
          return vouchers..sort(
            (a, b) => (a.validUntil ?? farFuture).compareTo(
              b.validUntil ?? farFuture,
            ),
          );
        });
  }

  /// The Points Come Off And The Code Is Created In One Transaction, And
  /// The Security Rules Only Accept The Two Together, So Points Are Never
  /// Lost Without A Code Or Spent Twice.
  @override
  Future<Voucher> redeemPoints(RedemptionTier tier) async {
    final user = _user;
    for (var attempt = 1; ; attempt++) {
      final code = _newCode();
      try {
        return await _redeem(user, tier, code);
      } on _CodeTaken {
        if (attempt >= AppConstants.voucherCodeAttempts) {
          throw const ConflictFailure(
            "معرفناش نعمل كود جديد، جرّب تاني",
            code: "voucher-code-taken",
          );
        }
      }
    }
  }

  Future<Voucher> _redeem(User user, RedemptionTier tier, String code) async {
    // Admin Codes Use Random Ids, So The Code Text Is Checked Too
    final sameCode = await _promoCodes
        .where(FirebaseConstants.fieldCode, isEqualTo: code)
        .limit(1)
        .get();
    if (sameCode.docs.isNotEmpty) {
      throw const _CodeTaken();
    }

    final userRef = _userDoc(user.uid);
    final promoRef = _promoCodes.doc(code);
    final validUntil = _clock().add(
      const Duration(days: AppConstants.voucherValidityDays),
    );

    return _firestore.runTransaction((transaction) async {
      final profile = await transaction.get(userRef);
      final existing = await transaction.get(promoRef);
      if (existing.exists) {
        throw const _CodeTaken();
      }
      final data = profile.data() ?? const <String, dynamic>{};
      final balance = FirestoreParsing.integer(
        data[FirebaseConstants.fieldPoints],
      );
      if (balance < tier.points) {
        throw const ValidationFailure(
          "رصيد نقاطك مش كفاية للخصم ده",
          code: "not-enough-points",
        );
      }
      final storedName = FirestoreParsing.string(
        data[FirebaseConstants.fieldName],
      );

      transaction.set(
        promoRef,
        VoucherModel.toNewMap(
          code: code,
          tier: tier,
          ownerUserId: user.uid,
          ownerUserName: storedName.isNotEmpty
              ? storedName
              : (user.displayName ?? ""),
          validUntil: validUntil,
        ),
      );
      transaction.update(userRef, {
        FirebaseConstants.fieldPoints: balance - tier.points,
        FirebaseConstants.fieldLastRedeemedCode: code,
      });
      transaction.set(
        userRef
            .collection(FirebaseConstants.pointsTransactionsCollection)
            .doc(code),
        {
          FirebaseConstants.fieldType:
              FirebaseConstants.pointsTransactionRedeem,
          FirebaseConstants.fieldAmount: -tier.points,
          FirebaseConstants.fieldCode: code,
          FirebaseConstants.fieldDescription:
              "استبدال ${tier.points} نقطة بخصم ${tier.discountPercent}%",
          FirebaseConstants.fieldCreatedAt: FieldValue.serverTimestamp(),
        },
      );

      return Voucher(
        code: code,
        discountPercent: tier.discountPercent,
        validUntil: validUntil,
        isActive: true,
        usedCount: 0,
        maxUses: 1,
      );
    });
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
    await _googleSignIn.signOut();
  }

  String _newCode() {
    const alphabet = AppConstants.voucherCodeAlphabet;
    final suffix = String.fromCharCodes([
      for (var i = 0; i < AppConstants.voucherCodeLength; i++)
        alphabet.codeUnitAt(_random.nextInt(alphabet.length)),
    ]);
    return "${AppConstants.voucherCodePrefix}$suffix";
  }
}

class _CodeTaken implements Exception {
  const _CodeTaken();
}
