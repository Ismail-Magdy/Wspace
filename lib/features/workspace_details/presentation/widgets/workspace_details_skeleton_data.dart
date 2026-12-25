import "package:wspace/features/workspace_details/domain/entities/room.dart";
import "package:wspace/features/workspace_details/domain/entities/workspace_details.dart";

/// Stand-In Content Shown Only Under Skeletonizer While Loading.
abstract class WorkspaceDetailsSkeletonData {
  static const WorkspaceDetails workspace = WorkspaceDetails(
    id: "skeleton",
    name: "اسم مساحة العمل",
    description: "وصف قصير للمكان يوضح طبيعة المساحة والخدمات المتاحة فيها",
    governorate: "المحافظة",
    city: "المدينة",
    address: "عنوان المكان بالتفصيل",
    googleMapsUrl: "",
    openTime: "09:00 AM",
    closeTime: "11:00 PM",
    offDays: [],
    amenities: ["wifi", "ac", "drinks"],
    galleryUrls: [],
    logoUrl: "",
    rating: 4.5,
  );

  static const List<Room> rooms = [
    Room(
      id: "skeleton-1",
      name: "اسم الغرفة",
      type: "shared",
      capacity: 10,
      hourlyPrice: 40,
      features: [],
      imageUrls: [],
    ),
    Room(
      id: "skeleton-2",
      name: "اسم غرفة أخرى",
      type: "private",
      capacity: 4,
      hourlyPrice: 80,
      features: [],
      imageUrls: [],
    ),
  ];
}
