import "package:wspace/core/firebase/workspace.dart";

/// Placeholder Cards Drawn By The Skeleton While Favorites Load.
abstract class FavoritesSkeletonData {
  static const List<Workspace> workspaces = [
    Workspace(
      id: "skeleton-1",
      name: "اسم مساحة العمل هنا",
      governorate: "المحافظة",
      city: "المدينة",
      address: "عنوان مساحة العمل بالتفصيل",
      imageUrl: "",
      minHourlyPrice: 50,
      rating: 4.5,
      roomTypes: [],
    ),
    Workspace(
      id: "skeleton-2",
      name: "اسم مساحة عمل أخرى",
      governorate: "المحافظة",
      city: "المدينة",
      address: "عنوان مساحة العمل بالتفصيل",
      imageUrl: "",
      minHourlyPrice: 40,
      rating: 4.8,
      roomTypes: [],
    ),
  ];
}
