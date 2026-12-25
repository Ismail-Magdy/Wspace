import "package:flutter/material.dart";
import "package:wspace/features/workspace_details/domain/entities/room_filter.dart";

typedef LabeledIcon = ({String label, IconData icon});

/// Arabic Labels For The Keys The Admin App Stores. Unknown Keys Are Shown
/// As They Are.
abstract class DetailLabels {
  static const Map<String, LabeledIcon> _amenities = {
    "wifi": (label: "واي فاي", icon: Icons.wifi_rounded),
    "ac": (label: "تكييف", icon: Icons.ac_unit_rounded),
    "drinks": (label: "مشروبات وكافيه", icon: Icons.local_cafe_rounded),
    "prayer_room": (label: "مكان للصلاة", icon: Icons.mosque_rounded),
    "parking": (label: "باركينج", icon: Icons.local_parking_rounded),
    "waiting_area": (label: "منطقة انتظار", icon: Icons.weekend_rounded),
  };

  static const Map<String, LabeledIcon> _roomFeatures = {
    "ac": (label: "تكييف", icon: Icons.ac_unit_rounded),
    "projector": (label: "شاشة عرض", icon: Icons.connected_tv_rounded),
    "whiteboard": (label: "سبورة بيضاء", icon: Icons.edit_note_rounded),
    "natural_light": (label: "إضاءة طبيعية", icon: Icons.wb_sunny_rounded),
  };

  static LabeledIcon amenity(String key) =>
      _amenities[key] ?? (label: key, icon: Icons.check_circle_outline);

  static LabeledIcon roomFeature(String key) =>
      _roomFeatures[key] ?? (label: key, icon: Icons.check_circle_outline);
}

extension RoomFilterLabel on RoomFilter {
  String get label => switch (this) {
    RoomFilter.all => "الكل",
    RoomFilter.privateOffices => "مكاتب فردية",
    RoomFilter.meetingRooms => "غرف اجتماعات",
    RoomFilter.sharedSpaces => "مساحات مشتركة",
  };
}
