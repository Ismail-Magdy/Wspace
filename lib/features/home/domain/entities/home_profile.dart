import "package:equatable/equatable.dart";

/// The Parts Of The User Profile The Home Header And Points Card Show.
class HomeProfile extends Equatable {
  const HomeProfile({required this.name, this.photoUrl, this.points = 0});

  final String name;
  final String? photoUrl;
  final int points;

  /// The First Word Of The Name, For The Greeting.
  String get firstName {
    final trimmed = name.trim();
    return trimmed.isEmpty ? "" : trimmed.split(RegExp(r"\s+")).first;
  }

  @override
  List<Object?> get props => [name, photoUrl, points];
}
