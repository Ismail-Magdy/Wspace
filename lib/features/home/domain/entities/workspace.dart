import "package:equatable/equatable.dart";

class Workspace extends Equatable {
  const Workspace({
    required this.id,
    required this.name,
    required this.governorate,
    required this.city,
    required this.address,
    required this.imageUrl,
    required this.minHourlyPrice,
    required this.rating,
    required this.roomTypes,
  });

  final String id;
  final String name;
  final String governorate;
  final String city;
  final String address;

  /// First Gallery Photo, Or The Logo When There Is No Gallery. Empty When
  /// The Workspace Has Neither.
  final String imageUrl;

  /// Zero When The Workspace Has No Active Rooms Yet.
  final double minHourlyPrice;
  final double rating;

  /// Room Types Offered ("shared", "private", "meeting"). Empty Until The
  /// Admin App Writes The Field.
  final List<String> roomTypes;

  @override
  List<Object?> get props => [
    id,
    name,
    governorate,
    city,
    address,
    imageUrl,
    minHourlyPrice,
    rating,
    roomTypes,
  ];
}
