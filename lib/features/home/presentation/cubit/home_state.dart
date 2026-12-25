import "package:wspace/features/home/domain/entities/home_profile.dart";
import "package:wspace/features/home/domain/entities/promo_banner.dart";
import "package:wspace/features/home/domain/entities/workspace.dart";
import "package:wspace/features/home/domain/entities/workspace_category.dart";
import "package:wspace/features/home/domain/workspace_filter.dart";

sealed class HomeState {
  const HomeState(this.governorate);

  final String governorate;
}

class HomeLoading extends HomeState {
  const HomeLoading(super.governorate);
}

class HomeLoaded extends HomeState {
  HomeLoaded({
    required String governorate,
    required this.profile,
    required this.banners,
    required this.workspaces,
    required this.category,
  }) : visibleWorkspaces = WorkspaceFilter.apply(
         workspaces,
         category: category,
       ),
       super(governorate);

  /// Null When The Profile Could Not Be Read; The Header Still Shows.
  final HomeProfile? profile;
  final List<PromoBanner> banners;

  /// Every Active Workspace Of The Governorate.
  final List<Workspace> workspaces;
  final WorkspaceCategory category;

  /// [workspaces] Narrowed To The Selected [category].
  final List<Workspace> visibleWorkspaces;

  HomeLoaded copyWith({WorkspaceCategory? category}) {
    return HomeLoaded(
      governorate: governorate,
      profile: profile,
      banners: banners,
      workspaces: workspaces,
      category: category ?? this.category,
    );
  }
}

class HomeOffline extends HomeState {
  const HomeOffline(super.governorate);
}

class HomeError extends HomeState {
  const HomeError(super.governorate, this.message);

  final String message;
}
