import "package:equatable/equatable.dart";

class PromoBanner extends Equatable {
  const PromoBanner({
    required this.id,
    required this.imageUrl,
    required this.linkedWorkspaceId,
    required this.linkedWorkspaceName,
    required this.validUntil,
  });

  final String id;
  final String imageUrl;
  final String linkedWorkspaceId;
  final String linkedWorkspaceName;
  final DateTime validUntil;

  bool isValidAt(DateTime now) => validUntil.isAfter(now);

  @override
  List<Object?> get props => [
    id,
    imageUrl,
    linkedWorkspaceId,
    linkedWorkspaceName,
    validUntil,
  ];
}
