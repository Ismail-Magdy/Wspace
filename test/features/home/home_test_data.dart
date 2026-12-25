import "package:wspace/features/home/domain/entities/workspace.dart";

Workspace workspace({
  required String id,
  String name = "مكان",
  String city = "بنها",
  String address = "شارع فريد ندا",
  List<String> roomTypes = const [],
  String imageUrl = "",
  double rating = 5,
}) {
  return Workspace(
    id: id,
    name: name,
    governorate: "القليوبية",
    city: city,
    address: address,
    imageUrl: imageUrl,
    minHourlyPrice: 40,
    rating: rating,
    roomTypes: roomTypes,
  );
}

final List<Workspace> sampleWorkspaces = [
  workspace(
    id: "a",
    name: "أكاديمية النور",
    roomTypes: ["shared", "private"],
    imageUrl: "https://img/a.jpg",
  ),
  workspace(id: "b", name: "Study Hub", roomTypes: ["meeting"]),
  workspace(
    id: "c",
    name: "مساحة طوخ",
    city: "طوخ",
    address: "الكورنيش",
    imageUrl: "https://img/c.jpg",
  ),
];
