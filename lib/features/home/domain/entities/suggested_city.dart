import "package:equatable/equatable.dart";

class SuggestedCity extends Equatable {
  const SuggestedCity({
    required this.name,
    required this.imageUrl,
    required this.workspaceCount,
  });

  final String name;

  /// A Photo Of One Of The City's Workspaces. Empty When None Has A Photo.
  final String imageUrl;
  final int workspaceCount;

  @override
  List<Object?> get props => [name, imageUrl, workspaceCount];
}
