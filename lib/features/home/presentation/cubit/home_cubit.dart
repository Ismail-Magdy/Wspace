import "dart:async";

import "package:flutter_bloc/flutter_bloc.dart";
import "package:internet_connection_checker_plus/internet_connection_checker_plus.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/helpers/abstracts/network_info.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/features/home/domain/entities/home_profile.dart";
import "package:wspace/features/home/domain/entities/workspace_category.dart";
import "package:wspace/features/home/domain/use_cases/get_active_banners_use_case.dart";
import "package:wspace/features/home/domain/use_cases/get_home_profile_use_case.dart";
import "package:wspace/features/home/domain/use_cases/get_selected_governorate_use_case.dart";
import "package:wspace/features/home/domain/use_cases/get_workspaces_use_case.dart";
import "package:wspace/features/home/domain/use_cases/save_selected_governorate_use_case.dart";
import "package:wspace/features/home/presentation/cubit/home_state.dart";

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(
    this._getWorkspaces,
    this._getActiveBanners,
    this._getHomeProfile,
    this._getSelectedGovernorate,
    this._saveSelectedGovernorate,
    this._networkInfo,
  ) : super(const HomeLoading(AppConstants.defaultGovernorate));

  final GetWorkspacesUseCase _getWorkspaces;
  final GetActiveBannersUseCase _getActiveBanners;
  final GetHomeProfileUseCase _getHomeProfile;
  final GetSelectedGovernorateUseCase _getSelectedGovernorate;
  final SaveSelectedGovernorateUseCase _saveSelectedGovernorate;
  final NetworkInfo _networkInfo;

  StreamSubscription<InternetStatus>? _connectionSubscription;

  /// Last Known Connection State. Null Until Checked Once.
  bool? _isOnline;

  /// Read Once, Then Again Only On Pull To Refresh.
  HomeProfile? _profile;
  WorkspaceCategory _category = WorkspaceCategory.all;

  Future<void> load() async {
    _connectionSubscription ??= _networkInfo.onStatusChange.listen(
      _onConnectionChanged,
    );

    final saved = await _getSelectedGovernorate(const NoParams());
    if (isClosed) {
      return;
    }
    final governorate = switch (saved) {
      AppSuccess(:final data) => data,
      AppFailure() => AppConstants.defaultGovernorate,
    };
    await _fetch(governorate);
  }

  /// The Offline And Error Retry Button. Always Checks The Connection Again.
  Future<void> retry() {
    _isOnline = null;
    return _fetch(state.governorate);
  }

  /// Pull To Refresh: Reads Firestore Again And Keeps The Current Content
  /// On The Screen Until The New Data Arrives.
  Future<void> refresh() {
    return _fetch(state.governorate, forceRefresh: true, showLoading: false);
  }

  Future<void> changeGovernorate(String governorate) async {
    if (governorate == state.governorate && state is HomeLoaded) {
      return;
    }
    await _saveSelectedGovernorate(governorate);
    if (isClosed) {
      return;
    }
    await _fetch(governorate);
  }

  void selectCategory(WorkspaceCategory category) {
    _category = category;
    final current = state;
    if (current is HomeLoaded && current.category != category) {
      emit(current.copyWith(category: category));
    }
  }

  Future<void> _fetch(
    String governorate, {
    bool forceRefresh = false,
    bool showLoading = true,
  }) async {
    if (showLoading) {
      emit(HomeLoading(governorate));
    }

    // An Offline Firestore Read Returns An Empty Cache Instead Of Failing,
    // Which Would Look Like "No Workspaces". Check The Connection First.
    final isOnline = _isOnline ?? await _networkInfo.isConnected;
    _isOnline = isOnline;
    if (isClosed) {
      return;
    }
    if (!isOnline) {
      emit(HomeOffline(governorate));
      return;
    }

    final cachedProfile = _profile;
    final (workspaces, banners, profile) = await (
      _getWorkspaces(
        GetWorkspacesParams(
          governorate: governorate,
          forceRefresh: forceRefresh,
        ),
      ),
      _getActiveBanners(GetActiveBannersParams(forceRefresh: forceRefresh)),
      cachedProfile != null && !forceRefresh
          ? Future.value(AppSuccess(cachedProfile))
          : _getHomeProfile(const NoParams()),
    ).wait;
    if (isClosed) {
      return;
    }

    if (profile case AppSuccess(:final data)) {
      _profile = data;
    }

    switch (workspaces) {
      case AppSuccess(:final data):
        emit(
          HomeLoaded(
            governorate: governorate,
            profile: _profile,
            banners: switch (banners) {
              AppSuccess(:final data) => data,
              AppFailure() => const [],
            },
            workspaces: data,
            category: _category,
          ),
        );
      case AppFailure(:final failure) when failure is NetworkFailure:
        emit(HomeOffline(governorate));
      case AppFailure(:final failure):
        // A Failed Refresh Keeps What Is Already On The Screen
        if (showLoading || state is! HomeLoaded) {
          emit(HomeError(governorate, failure.message));
        }
    }
  }

  void _onConnectionChanged(InternetStatus status) {
    final isOnline = status == InternetStatus.connected;
    final wasOnline = _isOnline;
    _isOnline = isOnline;
    if (isClosed || wasOnline == isOnline) {
      return;
    }

    final current = state;
    if (!isOnline && current is! HomeOffline) {
      emit(HomeOffline(current.governorate));
    } else if (isOnline && current is HomeOffline) {
      // Cached Governorates Come Back Without A Firestore Read
      _fetch(current.governorate);
    }
  }

  @override
  Future<void> close() async {
    await _connectionSubscription?.cancel();
    return super.close();
  }
}
