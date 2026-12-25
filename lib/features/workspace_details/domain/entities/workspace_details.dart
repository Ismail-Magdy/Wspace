import "package:equatable/equatable.dart";

class WorkspaceDetails extends Equatable {
  const WorkspaceDetails({
    required this.id,
    required this.name,
    required this.description,
    required this.governorate,
    required this.city,
    required this.address,
    required this.googleMapsUrl,
    required this.openTime,
    required this.closeTime,
    required this.offDays,
    required this.amenities,
    required this.galleryUrls,
    required this.logoUrl,
    required this.rating,
  });

  final String id;
  final String name;
  final String description;
  final String governorate;
  final String city;
  final String address;
  final String googleMapsUrl;

  /// Clock Text As The Admin App Stores It, Like "09:00 AM".
  final String openTime;
  final String closeTime;

  /// Arabic Day Names, Like "الجمعة".
  final List<String> offDays;

  /// Amenity Keys, Like "wifi".
  final List<String> amenities;
  final List<String> galleryUrls;
  final String logoUrl;
  final double rating;

  String get coverImageUrl =>
      galleryUrls.isNotEmpty ? galleryUrls.first : logoUrl;

  String get location =>
      [governorate, city, address].where((part) => part.isNotEmpty).join("، ");

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    governorate,
    city,
    address,
    googleMapsUrl,
    openTime,
    closeTime,
    offDays,
    amenities,
    galleryUrls,
    logoUrl,
    rating,
  ];
}
