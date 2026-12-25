import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:firebase_storage/firebase_storage.dart";
import "package:get_it/get_it.dart";
import "package:internet_connection_checker_plus/internet_connection_checker_plus.dart";
import "package:logger/logger.dart";
import "package:shared_preferences/shared_preferences.dart";
import "package:wspace/core/helpers/abstracts/network_info.dart";
import "package:wspace/core/helpers/shared_reference_helpers/session_helper.dart";
import "package:wspace/core/helpers/shared_reference_helpers/shared_pref_helper.dart";
import "package:wspace/features/onboarding/data/repositories/onboarding_repository_impl.dart";
import "package:wspace/features/onboarding/domain/repositories/onboarding_repository.dart";
import "package:wspace/features/onboarding/domain/use_cases/complete_onboarding_use_case.dart";
import "package:wspace/features/onboarding/presentation/cubit/onboarding_cubit.dart";
import "package:wspace/features/splash/data/repositories/splash_repository_impl.dart";
import "package:wspace/features/splash/domain/repositories/splash_repository.dart";
import "package:wspace/features/splash/domain/use_cases/get_startup_destination_use_case.dart";
import "package:wspace/features/splash/presentation/cubit/splash_cubit.dart";

final GetIt getIt = GetIt.instance;

Future<void> setupDependencies() async {
  // Firebase Instances
  getIt.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  getIt.registerLazySingleton<FirebaseFirestore>(
    () => FirebaseFirestore.instance,
  );
  getIt.registerLazySingleton<FirebaseStorage>(() => FirebaseStorage.instance);

  // Core External Services
  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerLazySingleton<SharedPreferences>(() => sharedPreferences);
  getIt.registerLazySingleton<InternetConnection>(() => InternetConnection());
  getIt.registerLazySingleton<Logger>(() => Logger());

  // Core Helpers
  getIt.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(getIt<InternetConnection>()),
  );
  getIt.registerLazySingleton<SharedPrefHelper>(
    () => SharedPrefHelper(getIt<SharedPreferences>()),
  );
  getIt.registerLazySingleton<SessionHelper>(
    () => SessionHelper(getIt<FirebaseAuth>(), getIt<SharedPrefHelper>()),
  );

  _setupSplash();
  _setupOnboarding();
}

void _setupOnboarding() {
  getIt.registerLazySingleton<OnboardingRepository>(
    () => OnboardingRepositoryImpl(getIt<SessionHelper>()),
  );
  getIt.registerLazySingleton<CompleteOnboardingUseCase>(
    () => CompleteOnboardingUseCase(getIt<OnboardingRepository>()),
  );
  getIt.registerFactory<OnboardingCubit>(
    () => OnboardingCubit(getIt<CompleteOnboardingUseCase>()),
  );
}

void _setupSplash() {
  getIt.registerLazySingleton<SplashRepository>(
    () => SplashRepositoryImpl(getIt<SessionHelper>()),
  );
  getIt.registerLazySingleton<GetStartupDestinationUseCase>(
    () => GetStartupDestinationUseCase(getIt<SplashRepository>()),
  );
  getIt.registerFactory<SplashCubit>(
    () => SplashCubit(getIt<GetStartupDestinationUseCase>()),
  );
}
