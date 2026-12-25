import "package:wspace/features/home/domain/entities/home_profile.dart";
import "package:wspace/features/home/domain/entities/promo_banner.dart";
import "package:wspace/features/home/domain/entities/workspace.dart";

/// Stand-In Content Shaped Like The Real Screen, Shown Only Under
/// Skeletonizer While Loading. Never Reaches Domain Or Data.
abstract class HomeSkeletonData {
  static const HomeProfile profile = HomeProfile(
    name: "اسم المستخدم",
    points: 250,
  );

  static final List<PromoBanner> banners = [
    PromoBanner(
      id: "skeleton",
      imageUrl: "",
      linkedWorkspaceId: "",
      linkedWorkspaceName: "",
      validUntil: DateTime(2100),
    ),
  ];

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
      address: "عنوان مساحة العمل",
      imageUrl: "",
      minHourlyPrice: 40,
      rating: 4.8,
      roomTypes: [],
    ),
  ];
}
