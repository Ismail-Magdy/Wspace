import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:firebase_storage/firebase_storage.dart";
import "package:get_it/get_it.dart";
import "package:google_sign_in/google_sign_in.dart";
import "package:internet_connection_checker_plus/internet_connection_checker_plus.dart";
import "package:logger/logger.dart";
import "package:shared_preferences/shared_preferences.dart";
import "package:wspace/core/firebase/google_sign_in_client.dart";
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
import "package:wspace/features/bookings/data/data_sources/booking_remote_data_source.dart";
import "package:wspace/features/bookings/data/repositories/booking_repository_impl.dart";
import "package:wspace/features/bookings/domain/entities/booking_draft.dart";
import "package:wspace/features/bookings/domain/repositories/booking_repository.dart";
import "package:wspace/features/bookings/domain/use_cases/apply_promo_code_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/cancel_booking_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/check_booking_profile_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/create_booking_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/get_booking_target_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/get_booking_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/reschedule_booking_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/watch_booking_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/watch_my_bookings_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/watch_room_occupancy_use_case.dart";
import "package:wspace/features/bookings/presentation/cubit/booking_details_cubit.dart";
import "package:wspace/features/bookings/presentation/cubit/booking_review_cubit.dart";
import "package:wspace/features/bookings/presentation/cubit/booking_schedule_cubit.dart";
import "package:wspace/features/bookings/presentation/cubit/my_bookings_cubit.dart";
import "package:wspace/features/connectivity/data/repositories/connectivity_repository_impl.dart";
import "package:wspace/features/connectivity/domain/repositories/connectivity_repository.dart";
import "package:wspace/features/connectivity/domain/use_cases/watch_connection_use_case.dart";
import "package:wspace/features/connectivity/presentation/cubit/connectivity_cubit.dart";
import "package:wspace/features/favorites/data/data_sources/favorites_local_data_source.dart";
import "package:wspace/features/favorites/data/data_sources/favorites_remote_data_source.dart";
import "package:wspace/features/favorites/data/repositories/favorites_repository_impl.dart";
import "package:wspace/features/favorites/domain/repositories/favorites_repository.dart";
import "package:wspace/features/favorites/domain/use_cases/clear_saved_favorites_use_case.dart";
import "package:wspace/features/favorites/domain/use_cases/get_favorite_workspaces_use_case.dart";
import "package:wspace/features/favorites/domain/use_cases/set_favorite_use_case.dart";
import "package:wspace/features/favorites/domain/use_cases/watch_favorites_use_case.dart";
import "package:wspace/features/favorites/domain/use_cases/watch_signed_in_user_use_case.dart";
import "package:wspace/features/favorites/presentation/cubit/favorite_workspaces_cubit.dart";
import "package:wspace/features/favorites/presentation/cubit/favorites_cubit.dart";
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
import "package:wspace/features/profile/data/data_sources/profile_local_data_source.dart";
import "package:wspace/features/profile/data/data_sources/profile_remote_data_source.dart";
import "package:wspace/features/profile/data/repositories/profile_repository_impl.dart";
import "package:wspace/features/profile/domain/repositories/profile_repository.dart";
import "package:wspace/features/profile/domain/use_cases/get_app_settings_use_case.dart";
import "package:wspace/features/profile/domain/use_cases/log_out_use_case.dart";
import "package:wspace/features/profile/domain/use_cases/redeem_points_use_case.dart";
import "package:wspace/features/profile/domain/use_cases/send_password_reset_use_case.dart";
import "package:wspace/features/profile/domain/use_cases/set_notifications_enabled_use_case.dart";
import "package:wspace/features/profile/domain/use_cases/update_profile_photo_use_case.dart";
import "package:wspace/features/profile/domain/use_cases/update_profile_use_case.dart";
import "package:wspace/features/profile/domain/use_cases/watch_profile_use_case.dart";
import "package:wspace/features/profile/domain/use_cases/watch_vouchers_use_case.dart";
import "package:wspace/features/profile/presentation/cubit/app_settings_cubit.dart";
import "package:wspace/features/profile/presentation/cubit/edit_profile_cubit.dart";
import "package:wspace/features/profile/presentation/cubit/logout_cubit.dart";
import "package:wspace/features/profile/presentation/cubit/points_cubit.dart";
import "package:wspace/features/profile/presentation/cubit/profile_cubit.dart";
import "package:wspace/features/profile/presentation/cubit/redeem_points_cubit.dart";
import "package:wspace/features/splash/data/repositories/splash_repository_impl.dart";
import "package:wspace/features/splash/domain/repositories/splash_repository.dart";
import "package:wspace/features/splash/domain/use_cases/get_startup_destination_use_case.dart";
import "package:wspace/features/splash/presentation/cubit/splash_cubit.dart";
import "package:wspace/features/workspace_details/data/data_sources/workspace_details_remote_data_source.dart";
import "package:wspace/features/workspace_details/data/repositories/workspace_details_repository_impl.dart";
import "package:wspace/features/workspace_details/domain/repositories/workspace_details_repository.dart";
import "package:wspace/features/workspace_details/domain/use_cases/get_workspace_details_use_case.dart";
import "package:wspace/features/workspace_details/domain/use_cases/get_workspace_rooms_use_case.dart";
import "package:wspace/features/workspace_details/presentation/cubit/workspace_details_cubit.dart";

final GetIt getIt = GetIt.instance;

Future<void> setupDependencies() async {
  // Firebase Instances
  getIt.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  getIt.registerLazySingleton<FirebaseFirestore>(
    () => FirebaseFirestore.instance,
  );
  getIt.registerLazySingleton<FirebaseStorage>(() => FirebaseStorage.instance);
  getIt.registerLazySingleton<GoogleSignIn>(() => GoogleSignIn.instance);
  getIt.registerLazySingleton<GoogleSignInClient>(
    () => GoogleSignInClient(getIt<GoogleSignIn>()),
  );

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
  _setupConnectivity();
  _setupWorkspaceDetails();
  _setupBookings();
  _setupFavorites();
  _setupProfile();
}

void _setupAuth() {
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(
      getIt<FirebaseAuth>(),
      getIt<FirebaseFirestore>(),
      getIt<GoogleSignInClient>(),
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

void _setupConnectivity() {
  getIt.registerLazySingleton<ConnectivityRepository>(
    () => ConnectivityRepositoryImpl(getIt<NetworkInfo>()),
  );
  getIt.registerLazySingleton<WatchConnectionUseCase>(
    () => WatchConnectionUseCase(getIt<ConnectivityRepository>()),
  );
  getIt.registerFactory<ConnectivityCubit>(
    () => ConnectivityCubit(getIt<WatchConnectionUseCase>()),
  );
}

void _setupWorkspaceDetails() {
  getIt.registerLazySingleton<WorkspaceDetailsRemoteDataSource>(
    () => WorkspaceDetailsRemoteDataSourceImpl(getIt<FirebaseFirestore>()),
  );
  getIt.registerLazySingleton<WorkspaceDetailsRepository>(
    () => WorkspaceDetailsRepositoryImpl(
      getIt<WorkspaceDetailsRemoteDataSource>(),
    ),
  );
  getIt.registerLazySingleton<GetWorkspaceDetailsUseCase>(
    () => GetWorkspaceDetailsUseCase(getIt<WorkspaceDetailsRepository>()),
  );
  getIt.registerLazySingleton<GetWorkspaceRoomsUseCase>(
    () => GetWorkspaceRoomsUseCase(getIt<WorkspaceDetailsRepository>()),
  );
  getIt.registerFactory<WorkspaceDetailsCubit>(
    () => WorkspaceDetailsCubit(
      getIt<GetWorkspaceDetailsUseCase>(),
      getIt<GetWorkspaceRoomsUseCase>(),
    ),
  );
}

void _setupBookings() {
  getIt.registerLazySingleton<BookingRemoteDataSource>(
    () => BookingRemoteDataSourceImpl(
      getIt<FirebaseFirestore>(),
      getIt<FirebaseAuth>(),
    ),
  );
  getIt.registerLazySingleton<BookingRepository>(
    () => BookingRepositoryImpl(
      getIt<BookingRemoteDataSource>(),
      getIt<NetworkInfo>(),
    ),
  );

  getIt.registerLazySingleton<GetBookingTargetUseCase>(
    () => GetBookingTargetUseCase(getIt<BookingRepository>()),
  );
  getIt.registerLazySingleton<WatchRoomOccupancyUseCase>(
    () => WatchRoomOccupancyUseCase(getIt<BookingRepository>()),
  );
  getIt.registerLazySingleton<ApplyPromoCodeUseCase>(
    () => ApplyPromoCodeUseCase(getIt<BookingRepository>()),
  );
  getIt.registerLazySingleton<CreateBookingUseCase>(
    () => CreateBookingUseCase(getIt<BookingRepository>()),
  );
  getIt.registerLazySingleton<GetBookingUseCase>(
    () => GetBookingUseCase(getIt<BookingRepository>()),
  );
  getIt.registerLazySingleton<RescheduleBookingUseCase>(
    () => RescheduleBookingUseCase(getIt<BookingRepository>()),
  );
  getIt.registerLazySingleton<CancelBookingUseCase>(
    () => CancelBookingUseCase(getIt<BookingRepository>()),
  );
  getIt.registerLazySingleton<WatchMyBookingsUseCase>(
    () => WatchMyBookingsUseCase(getIt<BookingRepository>()),
  );
  getIt.registerLazySingleton<WatchBookingUseCase>(
    () => WatchBookingUseCase(getIt<BookingRepository>()),
  );
  getIt.registerLazySingleton<CheckBookingProfileUseCase>(
    () => CheckBookingProfileUseCase(getIt<BookingRepository>()),
  );

  getIt.registerFactory<BookingScheduleCubit>(
    () => BookingScheduleCubit(
      getIt<GetBookingTargetUseCase>(),
      getIt<GetBookingUseCase>(),
      getIt<WatchRoomOccupancyUseCase>(),
      getIt<RescheduleBookingUseCase>(),
      getIt<CheckBookingProfileUseCase>(),
    ),
  );
  getIt.registerFactory<MyBookingsCubit>(
    () => MyBookingsCubit(getIt<WatchMyBookingsUseCase>()),
  );
  getIt.registerFactory<BookingDetailsCubit>(
    () => BookingDetailsCubit(
      getIt<WatchBookingUseCase>(),
      getIt<CancelBookingUseCase>(),
    ),
  );
  // The Draft Comes From The Schedule Screen Through The Route
  getIt.registerFactoryParam<BookingReviewCubit, BookingDraft, void>(
    (draft, _) => BookingReviewCubit(
      getIt<ApplyPromoCodeUseCase>(),
      getIt<CreateBookingUseCase>(),
      getIt<CheckBookingProfileUseCase>(),
      draft,
    ),
  );
}

void _setupFavorites() {
  getIt.registerLazySingleton<FavoritesRemoteDataSource>(
    () => FavoritesRemoteDataSourceImpl(
      getIt<FirebaseFirestore>(),
      getIt<FirebaseAuth>(),
    ),
  );
  getIt.registerLazySingleton<FavoritesLocalDataSource>(
    () => FavoritesLocalDataSourceImpl(getIt<SharedPrefHelper>()),
  );
  getIt.registerLazySingleton<FavoritesRepository>(
    () => FavoritesRepositoryImpl(
      getIt<FavoritesRemoteDataSource>(),
      getIt<FavoritesLocalDataSource>(),
    ),
  );

  getIt.registerLazySingleton<WatchSignedInUserUseCase>(
    () => WatchSignedInUserUseCase(getIt<FavoritesRepository>()),
  );
  getIt.registerLazySingleton<WatchFavoritesUseCase>(
    () => WatchFavoritesUseCase(getIt<FavoritesRepository>()),
  );
  getIt.registerLazySingleton<SetFavoriteUseCase>(
    () => SetFavoriteUseCase(getIt<FavoritesRepository>()),
  );
  getIt.registerLazySingleton<ClearSavedFavoritesUseCase>(
    () => ClearSavedFavoritesUseCase(getIt<FavoritesRepository>()),
  );
  getIt.registerLazySingleton<GetFavoriteWorkspacesUseCase>(
    () => GetFavoriteWorkspacesUseCase(getIt<FavoritesRepository>()),
  );

  // Created Once Above The Navigator; Every Heart Reads The Same Instance
  getIt.registerFactory<FavoritesCubit>(
    () => FavoritesCubit(
      getIt<WatchSignedInUserUseCase>(),
      getIt<WatchFavoritesUseCase>(),
      getIt<SetFavoriteUseCase>(),
      getIt<ClearSavedFavoritesUseCase>(),
    ),
  );
  getIt.registerFactory<FavoriteWorkspacesCubit>(
    () => FavoriteWorkspacesCubit(getIt<GetFavoriteWorkspacesUseCase>()),
  );
}

void _setupProfile() {
  getIt.registerLazySingleton<ProfileRemoteDataSource>(
    () => ProfileRemoteDataSourceImpl(
      getIt<FirebaseFirestore>(),
      getIt<FirebaseAuth>(),
      getIt<FirebaseStorage>(),
      getIt<GoogleSignInClient>(),
    ),
  );
  getIt.registerLazySingleton<ProfileLocalDataSource>(
    () => ProfileLocalDataSourceImpl(getIt<SharedPrefHelper>()),
  );
  getIt.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(
      getIt<ProfileRemoteDataSource>(),
      getIt<ProfileLocalDataSource>(),
      getIt<NetworkInfo>(),
    ),
  );

  getIt.registerLazySingleton<WatchProfileUseCase>(
    () => WatchProfileUseCase(getIt<ProfileRepository>()),
  );
  getIt.registerLazySingleton<UpdateProfileUseCase>(
    () => UpdateProfileUseCase(getIt<ProfileRepository>()),
  );
  getIt.registerLazySingleton<UpdateProfilePhotoUseCase>(
    () => UpdateProfilePhotoUseCase(getIt<ProfileRepository>()),
  );
  getIt.registerLazySingleton<SetNotificationsEnabledUseCase>(
    () => SetNotificationsEnabledUseCase(getIt<ProfileRepository>()),
  );
  getIt.registerLazySingleton<SendPasswordResetUseCase>(
    () => SendPasswordResetUseCase(getIt<ProfileRepository>()),
  );
  getIt.registerLazySingleton<GetAppSettingsUseCase>(
    () => GetAppSettingsUseCase(getIt<ProfileRepository>()),
  );
  getIt.registerLazySingleton<WatchVouchersUseCase>(
    () => WatchVouchersUseCase(getIt<ProfileRepository>()),
  );
  getIt.registerLazySingleton<RedeemPointsUseCase>(
    () => RedeemPointsUseCase(getIt<ProfileRepository>()),
  );
  getIt.registerLazySingleton<LogOutUseCase>(
    () => LogOutUseCase(getIt<ProfileRepository>()),
  );

  getIt.registerFactory<ProfileCubit>(
    () => ProfileCubit(
      getIt<WatchProfileUseCase>(),
      getIt<UpdateProfilePhotoUseCase>(),
      getIt<SetNotificationsEnabledUseCase>(),
      getIt<SendPasswordResetUseCase>(),
    ),
  );
  getIt.registerFactory<AppSettingsCubit>(
    () => AppSettingsCubit(getIt<GetAppSettingsUseCase>()),
  );
  getIt.registerFactory<EditProfileCubit>(
    () => EditProfileCubit(
      getIt<WatchProfileUseCase>(),
      getIt<UpdateProfileUseCase>(),
    ),
  );
  getIt.registerFactory<PointsCubit>(
    () => PointsCubit(
      getIt<WatchProfileUseCase>(),
      getIt<WatchVouchersUseCase>(),
    ),
  );
  getIt.registerFactory<RedeemPointsCubit>(
    () => RedeemPointsCubit(
      getIt<WatchProfileUseCase>(),
      getIt<RedeemPointsUseCase>(),
    ),
  );
  getIt.registerFactory<LogoutCubit>(() => LogoutCubit(getIt<LogOutUseCase>()));
}
