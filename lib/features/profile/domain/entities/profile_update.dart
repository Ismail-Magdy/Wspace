import "package:equatable/equatable.dart";

/// The Fields Edited In تعديل البيانات الأساسية.
class ProfileUpdate extends Equatable {
  const ProfileUpdate({
    required this.name,
    required this.phone,
    required this.governorate,
  });

  final String name;
  final String phone;
  final String governorate;

  @override
  List<Object?> get props => [name, phone, governorate];
}
