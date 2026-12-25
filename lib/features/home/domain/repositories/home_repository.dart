import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/features/home/domain/entities/home_profile.dart";
import "package:wspace/features/home/domain/entities/promo_banner.dart";
import "package:wspace/features/home/domain/entities/workspace.dart";

abstract class HomeRepository {
  /// Active Workspaces Of [governorate]. Served From Memory After The First
  /// Fetch Unless [forceRefresh] Is True.
  Future<AppResult<List<Workspace>>> getWorkspaces(
    String governorate, {
    bool forceRefresh = false,
  });

  /// Active Banners That Have Not Expired. Cached Like Workspaces.
  Future<AppResult<List<PromoBanner>>> getActiveBanners({
    bool forceRefresh = false,
  });

  Future<AppResult<HomeProfile>> getProfile();
}
