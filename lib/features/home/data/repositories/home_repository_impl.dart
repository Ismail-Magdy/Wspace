import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/firebase_error_handler.dart";
import "package:wspace/features/home/data/data_sources/home_remote_data_source.dart";
import "package:wspace/features/home/domain/entities/home_profile.dart";
import "package:wspace/features/home/domain/entities/promo_banner.dart";
import "package:wspace/features/home/domain/entities/workspace.dart";
import "package:wspace/features/home/domain/repositories/home_repository.dart";

/// Holds Workspaces Per Governorate And The Banners In Memory, So Switching
/// Tabs, Searching, And Filtering Never Read Firestore Again. Only A Pull To
/// Refresh Or A Governorate Seen For The First Time Does. The Cache Holds
/// Public Data Only, Never User Data.
class HomeRepositoryImpl implements HomeRepository {
  HomeRepositoryImpl(this._remoteDataSource, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final HomeRemoteDataSource _remoteDataSource;
  final DateTime Function() _clock;

  final Map<String, List<Workspace>> _workspacesByGovernorate = {};
  List<PromoBanner>? _banners;

  @override
  Future<AppResult<List<Workspace>>> getWorkspaces(
    String governorate, {
    bool forceRefresh = false,
  }) async {
    final cached = _workspacesByGovernorate[governorate];
    if (cached != null && !forceRefresh) {
      return AppSuccess(cached);
    }

    try {
      final workspaces = List<Workspace>.unmodifiable(
        await _remoteDataSource.fetchWorkspaces(governorate),
      );
      _workspacesByGovernorate[governorate] = workspaces;
      return AppSuccess(workspaces);
    } catch (error) {
      return AppFailure(FirebaseErrorHandler.handle(error));
    }
  }

  @override
  Future<AppResult<List<PromoBanner>>> getActiveBanners({
    bool forceRefresh = false,
  }) async {
    if (_banners == null || forceRefresh) {
      try {
        _banners = List.unmodifiable(
          await _remoteDataSource.fetchActiveBanners(),
        );
      } catch (error) {
        return AppFailure(FirebaseErrorHandler.handle(error));
      }
    }

    final now = _clock();
    return AppSuccess(
      _banners!.where((banner) => banner.isValidAt(now)).toList(),
    );
  }

  @override
  Future<AppResult<HomeProfile>> getProfile() async {
    try {
      return AppSuccess(await _remoteDataSource.fetchProfile());
    } catch (error) {
      return AppFailure(FirebaseErrorHandler.handle(error));
    }
  }
}
