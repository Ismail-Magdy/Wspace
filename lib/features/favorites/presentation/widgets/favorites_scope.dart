import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:wspace/core/widgets/favorite_button_scope.dart";
import "package:wspace/features/favorites/presentation/cubit/favorites_cubit.dart";
import "package:wspace/features/favorites/presentation/cubit/favorites_state.dart";
import "package:wspace/features/favorites/presentation/widgets/favorite_heart_button.dart";

/// Placed Above The Navigator: Gives Every Screen The Live Heart, And
/// Reports A Change The Server Rejected.
class FavoritesScope extends StatelessWidget {
  const FavoritesScope({super.key, required this.child});

  final Widget child;

  static Widget _heart(String workspaceId) =>
      FavoriteHeartButton(workspaceId: workspaceId);

  @override
  Widget build(BuildContext context) {
    return BlocListener<FavoritesCubit, FavoritesState>(
      listenWhen: (previous, current) =>
          current is FavoritesReady &&
          current.failedToggles > 0 &&
          (previous is! FavoritesReady ||
              previous.failedToggles != current.failedToggles),
      listener: (context, state) {
        final message = (state as FavoritesReady).failureMessage;
        if (message != null) {
          ScaffoldMessenger.maybeOf(context)
            ?..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(message)));
        }
      },
      child: FavoriteButtonScope(builder: _heart, child: child),
    );
  }
}
