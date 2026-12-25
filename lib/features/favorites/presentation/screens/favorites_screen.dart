import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:skeletonizer/skeletonizer.dart";
import "package:wspace/core/firebase/workspace.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/widgets/curved_header.dart";
import "package:wspace/core/widgets/error_screen.dart";
import "package:wspace/core/widgets/notification_bell_button.dart";
import "package:wspace/core/widgets/offline_mode_widget.dart";
import "package:wspace/core/widgets/workspace_card.dart";
import "package:wspace/features/favorites/presentation/cubit/favorite_workspaces_cubit.dart";
import "package:wspace/features/favorites/presentation/cubit/favorite_workspaces_state.dart";
import "package:wspace/features/favorites/presentation/cubit/favorites_cubit.dart";
import "package:wspace/features/favorites/presentation/cubit/favorites_state.dart";
import "package:wspace/features/favorites/presentation/widgets/favorites_skeleton_data.dart";

/// The المفضلة Tab. Follows The App-Wide Favorites, So A Heart Tapped On Any
/// Screen Adds Or Removes Its Card Here.
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    context.read<FavoriteWorkspacesCubit>().show(
      context.read<FavoritesCubit>().state.ids,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<FavoritesCubit, FavoritesState>(
      listenWhen: (previous, current) => previous.ids != current.ids,
      listener: (context, state) =>
          context.read<FavoriteWorkspacesCubit>().show(state.ids),
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: Column(
          children: [
            const _Header(),
            Expanded(
              child:
                  BlocBuilder<FavoriteWorkspacesCubit, FavoriteWorkspacesState>(
                    builder: (context, state) {
                      final cubit = context.read<FavoriteWorkspacesCubit>();
                      return switch (state) {
                        FavoriteWorkspacesLoading() => const Skeletonizer(
                          child: _WorkspaceList(
                            workspaces: FavoritesSkeletonData.workspaces,
                          ),
                        ),
                        FavoriteWorkspacesFailure(isOffline: true) =>
                          OfflineModeWidget(onRetry: cubit.refresh),
                        FavoriteWorkspacesFailure() => ErrorScreen(
                          onRetry: cubit.refresh,
                        ),
                        FavoriteWorkspacesLoaded(:final workspaces)
                            when workspaces.isEmpty =>
                          const _EmptyFavorites(),
                        FavoriteWorkspacesLoaded(:final workspaces) =>
                          RefreshIndicator(
                            color: AppColors.primaryColor,
                            onRefresh: cubit.refresh,
                            child: _WorkspaceList(workspaces: workspaces),
                          ),
                      };
                    },
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return CurvedHeader(
      child: Row(
        crossAxisAlignment: .start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text("المساحات المفضلة", style: AppFonts.titleLarge),
                verticalSpace(4),
                Text(
                  "المساحات اللي عجبتك وحفظتها، عشان ترجع لها وقت ما تحتاج",
                  style: AppFonts.bodySmall,
                ),
              ],
            ),
          ),
          horizontalSpace(12),
          const NotificationBellButton(),
        ],
      ),
    );
  }
}

class _WorkspaceList extends StatelessWidget {
  const _WorkspaceList({required this.workspaces});

  final List<Workspace> workspaces;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: .fromLTRB(
        20.w,
        16.h,
        20.w,
        AppConstants.floatingNavBarClearance.h,
      ),
      itemCount: workspaces.length,
      separatorBuilder: (_, _) => verticalSpace(16),
      itemBuilder: (_, index) => WorkspaceCard(
        key: ValueKey(workspaces[index].id),
        workspace: workspaces[index],
      ),
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: .fromLTRB(32.w, 0, 32.w, AppConstants.floatingNavBarClearance.h),
      child: Center(
        child: Column(
          mainAxisSize: .min,
          children: [
            Text(
              "لسه مفيش مساحات مفضلة",
              textAlign: .center,
              style: AppFonts.titleMedium,
            ),
            verticalSpace(8),
            Text(
              "استكشف المساحات واحفظ اللي يعجبك عشان تلاقيه بسهولة بعدين",
              textAlign: .center,
              style: AppFonts.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
