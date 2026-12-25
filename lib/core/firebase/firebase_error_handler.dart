import "dart:async";
import "dart:io";

import "package:firebase_auth/firebase_auth.dart";
import "package:google_sign_in/google_sign_in.dart";
import "package:wspace/core/firebase/failure.dart";

abstract class FirebaseErrorHandler {
  /// The User Closed The Google Picker. Not An Error To Show.
  static const String signInCanceledCode = "sign-in-canceled";

  static Failure handle(Object error) {
    if (error is Failure) {
      return error;
    }

    if (error is FirebaseAuthException) {
      return _handleAuthException(error);
    }

    if (error is FirebaseException) {
      return _handleFirebaseException(error);
    }

    if (error is GoogleSignInException) {
      return _handleGoogleSignInException(error);
    }

    if (error is SocketException) {
      return const NetworkFailure(
        "لا يوجد اتصال بالإنترنت، يرجى التحقق من الشبكة والمحاولة مرة أخرى",
        code: "network-error",
      );
    }

    if (error is TimeoutException) {
      return const TimeoutFailure(
        "انتهت مهلة الاتصال، يرجى المحاولة مرة أخرى",
        code: "timeout",
      );
    }

    return const UnknownFailure(
      "حدث خطأ غير متوقع، يرجى المحاولة لاحقاً",
      code: "unknown",
    );
  }

  static Failure _handleAuthException(FirebaseAuthException error) {
    return switch (error.code) {
      "invalid-credential" ||
      "wrong-password" ||
      "user-not-found" => AuthFailure(
        "البريد الإلكتروني أو كلمة المرور غير صحيحة",
        code: error.code,
      ),
      "email-already-in-use" => AuthFailure(
        "هذا البريد الإلكتروني مستخدم بالفعل",
        code: error.code,
      ),
      "weak-password" => AuthFailure(
        "كلمة المرور ضعيفة جداً، يرجى اختيار كلمة مرور أقوى",
        code: error.code,
      ),
      "invalid-email" => AuthFailure(
        "البريد الإلكتروني غير صالح",
        code: error.code,
      ),
      "user-disabled" => AuthFailure(
        "تم تعطيل هذا الحساب، يرجى التواصل مع الدعم",
        code: error.code,
      ),
      "too-many-requests" => AuthFailure(
        "تم إرسال طلبات كثيرة جداً، يرجى الانتظار قليلاً والمحاولة مرة أخرى",
        code: error.code,
      ),
      "requires-recent-login" => AuthFailure(
        "تتطلب هذه العملية تسجيل الدخول مرة أخرى حديثاً",
        code: error.code,
      ),
      "network-request-failed" => NetworkFailure(
        "لا يوجد اتصال بالإنترنت، يرجى التحقق من الشبكة",
        code: error.code,
      ),
      "account-exists-with-different-credential" => AuthFailure(
        "هذا البريد مسجل بطريقة دخول أخرى، جرّب تسجيل الدخول بالبريد وكلمة السر",
        code: error.code,
      ),
      "missing-email" => AuthFailure(
        "برجاء إدخال البريد الإلكتروني",
        code: error.code,
      ),
      "user-token-expired" || "no-current-user" => AuthFailure(
        "انتهت جلسة تسجيل الدخول، يرجى تسجيل الدخول مرة أخرى",
        code: error.code,
      ),
      "operation-not-allowed" => AuthFailure(
        "طريقة تسجيل الدخول هذه غير مفعلة حالياً",
        code: error.code,
      ),
      _ => AuthFailure(
        "حدث خطأ أثناء المصادقة، يرجى المحاولة مرة أخرى",
        code: error.code,
      ),
    };
  }

  static Failure _handleFirebaseException(FirebaseException error) {
    return switch (error.code) {
      "permission-denied" => PermissionFailure(
        "ليس لديك صلاحية للوصول إلى هذه البيانات",
        code: error.code,
      ),
      "unauthenticated" => AuthFailure(
        "انتهت جلسة تسجيل الدخول، يرجى تسجيل الدخول مرة أخرى",
        code: error.code,
      ),
      "not-found" || "object-not-found" => NotFoundFailure(
        "البيانات المطلوبة غير موجودة",
        code: error.code,
      ),
      "unavailable" => NetworkFailure(
        "الخدمة غير متاحة حالياً أو لا يوجد اتصال بالإنترنت",
        code: error.code,
      ),
      "deadline-exceeded" => TimeoutFailure(
        "انتهت مهلة الطلب، يرجى المحاولة مرة أخرى",
        code: error.code,
      ),
      "already-exists" => UnknownFailure(
        "هذه البيانات مسجلة بالفعل",
        code: error.code,
      ),
      "resource-exhausted" => UnknownFailure(
        "تم تجاوز الحد المسموح من الطلبات، يرجى المحاولة لاحقاً",
        code: error.code,
      ),
      _ => UnknownFailure(
        "حدث خطأ في الخادم، يرجى المحاولة لاحقاً",
        code: error.code,
      ),
    };
  }

  static Failure _handleGoogleSignInException(GoogleSignInException error) {
    return switch (error.code) {
      .canceled || .interrupted => const AuthFailure(
        "تم إلغاء تسجيل الدخول",
        code: signInCanceledCode,
      ),
      .clientConfigurationError || .providerConfigurationError => AuthFailure(
        "تسجيل الدخول بجوجل غير متاح حالياً، يرجى المحاولة لاحقاً",
        code: error.code.name,
      ),
      _ => AuthFailure(
        "تعذر تسجيل الدخول بجوجل، يرجى المحاولة مرة أخرى",
        code: error.code.name,
      ),
    };
  }
}
