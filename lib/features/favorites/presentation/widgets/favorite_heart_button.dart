import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:wspace/core/widgets/favorite_button_scope.dart";
import "package:wspace/features/favorites/presentation/cubit/favorites_cubit.dart";
import "package:wspace/features/favorites/presentation/cubit/favorites_state.dart";

/// The Live Heart Of One Workspace. Rebuilds Only When That Workspace Is
/// Added To Or Removed From The Favorites.
class FavoriteHeartButton extends StatelessWidget {
  const FavoriteHeartButton({super.key, required this.workspaceId});

  final String workspaceId;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<FavoritesCubit, FavoritesState, bool>(
      selector: (state) => state.contains(workspaceId),
      builder: (context, isFavorite) => FavoriteToggle(
        isFavorite: isFavorite,
        onTap: () => context.read<FavoritesCubit>().toggle(workspaceId),
      ),
    );
  }
}
