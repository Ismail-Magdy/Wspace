import "package:bloc_test/bloc_test.dart";
import "package:flutter_test/flutter_test.dart";
import "package:mocktail/mocktail.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/firebase/firebase_error_handler.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/auth/domain/entities/auth_user.dart";
import "package:wspace/features/auth/domain/entities/sign_up_data.dart";
import "package:wspace/features/auth/domain/use_cases/send_email_verification_use_case.dart";
import "package:wspace/features/auth/domain/use_cases/send_password_reset_email_use_case.dart";
import "package:wspace/features/auth/domain/use_cases/sign_in_with_email_use_case.dart";
import "package:wspace/features/auth/domain/use_cases/sign_in_with_google_use_case.dart";
import "package:wspace/features/auth/domain/use_cases/sign_out_use_case.dart";
import "package:wspace/features/auth/domain/use_cases/sign_up_with_email_use_case.dart";
import "package:wspace/features/auth/presentation/cubit/email_verification_cubit.dart";
import "package:wspace/features/auth/presentation/cubit/email_verification_state.dart";
import "package:wspace/features/auth/presentation/cubit/forgot_password_cubit.dart";
import "package:wspace/features/auth/presentation/cubit/forgot_password_state.dart";
import "package:wspace/features/auth/presentation/cubit/sign_in_cubit.dart";
import "package:wspace/features/auth/presentation/cubit/sign_in_state.dart";
import "package:wspace/features/auth/presentation/cubit/sign_up_cubit.dart";
import "package:wspace/features/auth/presentation/cubit/sign_up_state.dart";

class MockSignInWithEmail extends Mock implements SignInWithEmailUseCase {}

class MockSignUpWithEmail extends Mock implements SignUpWithEmailUseCase {}

class MockSignInWithGoogle extends Mock implements SignInWithGoogleUseCase {}

class MockSendEmailVerification extends Mock
    implements SendEmailVerificationUseCase {}

class MockSignOut extends Mock implements SignOutUseCase {}

class MockSendPasswordReset extends Mock
    implements SendPasswordResetEmailUseCase {}

const verifiedUser = AuthUser(
  uid: "uid",
  email: "a@b.com",
  isEmailVerified: true,
);
const unverifiedUser = AuthUser(
  uid: "uid",
  email: "a@b.com",
  isEmailVerified: false,
);
const canceledFailure = AuthFailure(
  "canceled",
  code: FirebaseErrorHandler.signInCanceledCode,
);

void main() {
  late MockSignInWithEmail signInWithEmail;
  late MockSignUpWithEmail signUpWithEmail;
  late MockSignInWithGoogle signInWithGoogle;
  late MockSendEmailVerification sendEmailVerification;
  late MockSignOut signOut;
  late MockSendPasswordReset sendPasswordReset;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const SignInWithEmailParams(email: "", password: ""));
    registerFallbackValue(
      const SignUpData(name: "", email: "", phone: "", password: ""),
    );
  });

  setUp(() {
    signInWithEmail = MockSignInWithEmail();
    signUpWithEmail = MockSignUpWithEmail();
    signInWithGoogle = MockSignInWithGoogle();
    sendEmailVerification = MockSendEmailVerification();
    signOut = MockSignOut();
    sendPasswordReset = MockSendPasswordReset();
  });

  group("SignInCubit", () {
    SignInCubit build() => SignInCubit(signInWithEmail, signInWithGoogle);

    blocTest<SignInCubit, SignInState>(
      "lets a verified user in",
      setUp: () =>
          when(() => signInWithEmail(any()))
              .thenAnswer((_) async => const AppSuccess(verifiedUser)),
      build: build,
      act: (cubit) => cubit.signInWithEmail(email: "a@b.com", password: "p"),
      expect: () => [isA<SignInLoading>(), isA<SignInSuccess>()],
    );

    blocTest<SignInCubit, SignInState>(
      "blocks an unverified user",
      setUp: () =>
          when(() => signInWithEmail(any()))
              .thenAnswer((_) async => const AppSuccess(unverifiedUser)),
      build: build,
      act: (cubit) => cubit.signInWithEmail(email: "a@b.com", password: "p"),
      expect: () => [isA<SignInLoading>(), isA<SignInEmailNotVerified>()],
    );

    blocTest<SignInCubit, SignInState>(
      "shows the failure message",
      setUp: () => when(() => signInWithEmail(any())).thenAnswer(
        (_) async => const AppFailure(AuthFailure("wrong credentials")),
      ),
      build: build,
      act: (cubit) => cubit.signInWithEmail(email: "a@b.com", password: "p"),
      expect: () => [
        isA<SignInLoading>(),
        isA<SignInFailure>().having(
          (state) => state.message,
          "message",
          "wrong credentials",
        ),
      ],
    );

    blocTest<SignInCubit, SignInState>(
      "returns quietly when the Google picker is closed",
      setUp: () =>
          when(() => signInWithGoogle(any()))
              .thenAnswer((_) async => const AppFailure(canceledFailure)),
      build: build,
      act: (cubit) => cubit.signInWithGoogle(),
      expect: () => [isA<SignInGoogleLoading>(), isA<SignInInitial>()],
    );

    blocTest<SignInCubit, SignInState>(
      "ignores a second submit while one is running",
      setUp: () =>
          when(() => signInWithEmail(any()))
              .thenAnswer((_) async => const AppSuccess(verifiedUser)),
      build: build,
      act: (cubit) {
        cubit.signInWithEmail(email: "a@b.com", password: "p");
        cubit.signInWithGoogle();
      },
      expect: () => [isA<SignInLoading>(), isA<SignInSuccess>()],
      verify: (_) => verifyNever(() => signInWithGoogle(any())),
    );
  });

  group("SignUpCubit", () {
    SignUpCubit build() => SignUpCubit(signUpWithEmail, signInWithGoogle);

    blocTest<SignUpCubit, SignUpState>(
      "asks the new user to verify the email",
      setUp: () =>
          when(() => signUpWithEmail(any()))
              .thenAnswer((_) async => const AppSuccess(null)),
      build: build,
      act: (cubit) => cubit.signUp(
        name: " Ali ",
        email: " ali@example.com ",
        phone: "01012345678",
        password: "password123",
      ),
      expect: () => [
        isA<SignUpLoading>(),
        isA<SignUpVerificationSent>().having(
          (state) => state.email,
          "email",
          "ali@example.com",
        ),
      ],
      verify: (_) => verify(
        () => signUpWithEmail(
          const SignUpData(
            name: "Ali",
            email: "ali@example.com",
            phone: "01012345678",
            password: "password123",
          ),
        ),
      ).called(1),
    );

    blocTest<SignUpCubit, SignUpState>(
      "lets a Google user straight in",
      setUp: () =>
          when(() => signInWithGoogle(any()))
              .thenAnswer((_) async => const AppSuccess(verifiedUser)),
      build: build,
      act: (cubit) => cubit.signInWithGoogle(),
      expect: () => [isA<SignUpGoogleLoading>(), isA<SignUpGoogleSuccess>()],
    );
  });

  group("EmailVerificationCubit", () {
    EmailVerificationCubit build() =>
        EmailVerificationCubit(sendEmailVerification, signOut);

    blocTest<EmailVerificationCubit, EmailVerificationState>(
      "resends the link and then holds a cooldown",
      setUp: () =>
          when(() => sendEmailVerification(any()))
              .thenAnswer((_) async => const AppSuccess(null)),
      build: build,
      act: (cubit) async {
        await cubit.resend();
        await cubit.resend();
      },
      expect: () => [
        isA<EmailVerificationResending>(),
        isA<EmailVerificationResent>(),
      ],
      verify: (_) => verify(() => sendEmailVerification(any())).called(1),
    );

    blocTest<EmailVerificationCubit, EmailVerificationState>(
      "allows retrying after a failed resend",
      setUp: () => when(() => sendEmailVerification(any())).thenAnswer(
        (_) async => const AppFailure(AuthFailure("too many requests")),
      ),
      build: build,
      act: (cubit) async {
        await cubit.resend();
        await cubit.resend();
      },
      expect: () => [
        isA<EmailVerificationResending>(),
        isA<EmailVerificationResendFailure>(),
        isA<EmailVerificationResending>(),
        isA<EmailVerificationResendFailure>(),
      ],
    );

    blocTest<EmailVerificationCubit, EmailVerificationState>(
      "signs out when the notice is closed, even if signing out fails",
      setUp: () => when(() => signOut(any()))
          .thenAnswer((_) async => const AppFailure(UnknownFailure("error"))),
      build: build,
      act: (cubit) => cubit.signOut(),
      expect: () => [
        isA<EmailVerificationSigningOut>(),
        isA<EmailVerificationSignedOut>(),
      ],
    );
  });

  group("ForgotPasswordCubit", () {
    blocTest<ForgotPasswordCubit, ForgotPasswordState>(
      "sends the reset link to the trimmed email",
      setUp: () =>
          when(() => sendPasswordReset(any()))
              .thenAnswer((_) async => const AppSuccess(null)),
      build: () => ForgotPasswordCubit(sendPasswordReset),
      act: (cubit) => cubit.sendResetLink(" a@b.com "),
      expect: () => [
        isA<ForgotPasswordLoading>(),
        isA<ForgotPasswordSuccess>(),
      ],
      verify: (_) => verify(() => sendPasswordReset("a@b.com")).called(1),
    );
  });
}
