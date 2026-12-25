import "package:flutter_test/flutter_test.dart";
import "package:mocktail/mocktail.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/shared_reference_helpers/session_helper.dart";
import "package:wspace/features/onboarding/data/repositories/onboarding_repository_impl.dart";

class MockSessionHelper extends Mock implements SessionHelper {}

void main() {
  late MockSessionHelper sessionHelper;
  late OnboardingRepositoryImpl repository;

  setUp(() {
    sessionHelper = MockSessionHelper();
    repository = OnboardingRepositoryImpl(sessionHelper);
  });

  test("marks onboarding as seen", () async {
    when(() => sessionHelper.markOnboardingSeen()).thenAnswer((_) async {});

    final result = await repository.markOnboardingSeen();

    expect(result, isA<AppSuccess<void>>());
    verify(() => sessionHelper.markOnboardingSeen()).called(1);
  });

  test("returns AppFailure when local storage throws", () async {
    when(() => sessionHelper.markOnboardingSeen()).thenThrow(Exception());

    final result = await repository.markOnboardingSeen();

    expect(result, isA<AppFailure<void>>());
  });
}
