import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:firebase_storage/firebase_storage.dart";
import "package:get_it/get_it.dart";
import "package:google_sign_in/google_sign_in.dart";
import "package:internet_connection_checker_plus/internet_connection_checker_plus.dart";
import "package:logger/logger.dart";
import "package:shared_preferences/shared_preferences.dart";
import "package:wspace/core/helpers/abstracts/network_info.dart";
import "package:wspace/core/helpers/shared_reference_helpers/session_helper.dart";
import "package:wspace/core/helpers/shared_reference_helpers/shared_pref_helper.dart";
import "package:wspace/features/auth/data/data_sources/auth_remote_data_source.dart";
import "package:wspace/features/auth/data/repositories/auth_repository_impl.dart";
import "package:wspace/features/auth/domain/repositories/auth_repository.dart";
import "package:wspace/features/auth/domain/use_cases/send_email_verification_use_case.dart";
import "package:wspace/features/auth/domain/use_cases/send_password_reset_email_use_case.dart";
import "package:wspace/features/auth/domain/use_cases/sign_in_with_email_use_case.dart";
import "package:wspace/features/auth/domain/use_cases/sign_in_with_google_use_case.dart";
import "package:wspace/features/auth/domain/use_cases/sign_out_use_case.dart";
import "package:wspace/features/auth/domain/use_cases/sign_up_with_email_use_case.dart";
import "package:wspace/features/auth/presentation/cubit/email_verification_cubit.dart";
import "package:wspace/features/auth/presentation/cubit/forgot_password_cubit.dart";
import "package:wspace/features/auth/presentation/cubit/sign_in_cubit.dart";
import "package:wspace/features/auth/presentation/cubit/sign_up_cubit.dart";
import "package:wspace/features/home/data/data_sources/home_remote_data_source.dart";
import "package:wspace/features/home/data/repositories/home_preferences_repository_impl.dart";
import "package:wspace/features/home/data/repositories/home_repository_impl.dart";
import "package:wspace/features/home/domain/repositories/home_preferences_repository.dart";
import "package:wspace/features/home/domain/repositories/home_repository.dart";
import "package:wspace/features/home/domain/use_cases/add_recent_search_use_case.dart";
import "package:wspace/features/home/domain/use_cases/clear_recent_searches_use_case.dart";
import "package:wspace/features/home/domain/use_cases/get_active_banners_use_case.dart";
import "package:wspace/features/home/domain/use_cases/get_home_profile_use_case.dart";
import "package:wspace/features/home/domain/use_cases/get_recent_searches_use_case.dart";
import "package:wspace/features/home/domain/use_cases/get_selected_governorate_use_case.dart";
import "package:wspace/features/home/domain/use_cases/get_workspaces_use_case.dart";
import "package:wspace/features/home/domain/use_cases/save_selected_governorate_use_case.dart";
import "package:wspace/features/home/presentation/cubit/home_cubit.dart";
import "package:wspace/features/home/presentation/cubit/search_cubit.dart";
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
  getIt.registerLazySingleton<GoogleSignIn>(() => GoogleSignIn.instance);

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
  _setupAuth();
  _setupHome();
}

void _setupAuth() {
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(
      getIt<FirebaseAuth>(),
      getIt<FirebaseFirestore>(),
      getIt<GoogleSignIn>(),
    ),
  );
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(getIt<AuthRemoteDataSource>()),
  );

  getIt.registerLazySingleton<SignInWithEmailUseCase>(
    () => SignInWithEmailUseCase(getIt<AuthRepository>()),
  );
  getIt.registerLazySingleton<SignUpWithEmailUseCase>(
    () => SignUpWithEmailUseCase(getIt<AuthRepository>()),
  );
  getIt.registerLazySingleton<SignInWithGoogleUseCase>(
    () => SignInWithGoogleUseCase(getIt<AuthRepository>()),
  );
  getIt.registerLazySingleton<SendEmailVerificationUseCase>(
    () => SendEmailVerificationUseCase(getIt<AuthRepository>()),
  );
  getIt.registerLazySingleton<SendPasswordResetEmailUseCase>(
    () => SendPasswordResetEmailUseCase(getIt<AuthRepository>()),
  );
  getIt.registerLazySingleton<SignOutUseCase>(
    () => SignOutUseCase(getIt<AuthRepository>()),
  );

  getIt.registerFactory<SignInCubit>(
    () => SignInCubit(
      getIt<SignInWithEmailUseCase>(),
      getIt<SignInWithGoogleUseCase>(),
    ),
  );
  getIt.registerFactory<SignUpCubit>(
    () => SignUpCubit(
      getIt<SignUpWithEmailUseCase>(),
      getIt<SignInWithGoogleUseCase>(),
    ),
  );
  getIt.registerFactory<ForgotPasswordCubit>(
    () => ForgotPasswordCubit(getIt<SendPasswordResetEmailUseCase>()),
  );
  getIt.registerFactory<EmailVerificationCubit>(
    () => EmailVerificationCubit(
      getIt<SendEmailVerificationUseCase>(),
      getIt<SignOutUseCase>(),
    ),
  );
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

void _setupHome() {
  getIt.registerLazySingleton<HomeRemoteDataSource>(
    () => HomeRemoteDataSourceImpl(
      getIt<FirebaseFirestore>(),
      getIt<FirebaseAuth>(),
    ),
  );
  // Singleton So The In-Memory Workspace Cache Outlives Each Screen
  getIt.registerLazySingleton<HomeRepository>(
    () => HomeRepositoryImpl(getIt<HomeRemoteDataSource>()),
  );
  getIt.registerLazySingleton<HomePreferencesRepository>(
    () => HomePreferencesRepositoryImpl(getIt<SharedPrefHelper>()),
  );

  getIt.registerLazySingleton<GetWorkspacesUseCase>(
    () => GetWorkspacesUseCase(getIt<HomeRepository>()),
  );
  getIt.registerLazySingleton<GetActiveBannersUseCase>(
    () => GetActiveBannersUseCase(getIt<HomeRepository>()),
  );
  getIt.registerLazySingleton<GetHomeProfileUseCase>(
    () => GetHomeProfileUseCase(getIt<HomeRepository>()),
  );
  getIt.registerLazySingleton<GetSelectedGovernorateUseCase>(
    () => GetSelectedGovernorateUseCase(getIt<HomePreferencesRepository>()),
  );
  getIt.registerLazySingleton<SaveSelectedGovernorateUseCase>(
    () => SaveSelectedGovernorateUseCase(getIt<HomePreferencesRepository>()),
  );
  getIt.registerLazySingleton<GetRecentSearchesUseCase>(
    () => GetRecentSearchesUseCase(getIt<HomePreferencesRepository>()),
  );
  getIt.registerLazySingleton<AddRecentSearchUseCase>(
    () => AddRecentSearchUseCase(getIt<HomePreferencesRepository>()),
  );
  getIt.registerLazySingleton<ClearRecentSearchesUseCase>(
    () => ClearRecentSearchesUseCase(getIt<HomePreferencesRepository>()),
  );

  getIt.registerFactory<HomeCubit>(
    () => HomeCubit(
      getIt<GetWorkspacesUseCase>(),
      getIt<GetActiveBannersUseCase>(),
      getIt<GetHomeProfileUseCase>(),
      getIt<GetSelectedGovernorateUseCase>(),
      getIt<SaveSelectedGovernorateUseCase>(),
      getIt<NetworkInfo>(),
    ),
  );
  getIt.registerFactory<SearchCubit>(
    () => SearchCubit(
      getIt<GetWorkspacesUseCase>(),
      getIt<GetSelectedGovernorateUseCase>(),
      getIt<GetRecentSearchesUseCase>(),
      getIt<AddRecentSearchUseCase>(),
      getIt<ClearRecentSearchesUseCase>(),
    ),
  );
}
