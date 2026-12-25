import "package:equatable/equatable.dart";

sealed class FavoritesState extends Equatable {
  const FavoritesState();

  /// Favorite Workspace Ids, Newest First.
  List<String> get ids => const [];

  bool contains(String workspaceId) => ids.contains(workspaceId);
}

final class FavoritesSignedOut extends FavoritesState {
  const FavoritesSignedOut();

  @override
  List<Object?> get props => [];
}

final class FavoritesReady extends FavoritesState {
  const FavoritesReady({
    required this.uid,
    required this.ids,
    this.failedToggles = 0,
    this.failureMessage,
  });

  final String uid;

  @override
  final List<String> ids;

  /// Counts Toggles The Server Rejected, So Each One Is Reported Once.
  final int failedToggles;
  final String? failureMessage;

  FavoritesReady copyWith({
    List<String>? ids,
    int? failedToggles,
    String? failureMessage,
  }) {
    return FavoritesReady(
      uid: uid,
      ids: ids ?? this.ids,
      failedToggles: failedToggles ?? this.failedToggles,
      failureMessage: failureMessage ?? this.failureMessage,
    );
  }

  @override
  List<Object?> get props => [uid, ids, failedToggles, failureMessage];
}
