import "package:equatable/equatable.dart";

/// The Parts Of app_settings/global The User App Shows.
class AppSettings extends Equatable {
  const AppSettings({
    required this.supportPhone,
    required this.supportWhatsApp,
    required this.pointsPerCompletedBooking,
  });

  /// Empty When The Admin App Has Not Set It.
  final String supportPhone;
  final String supportWhatsApp;
  final int pointsPerCompletedBooking;

  bool get hasSupportContact =>
      supportPhone.isNotEmpty || supportWhatsApp.isNotEmpty;

  @override
  List<Object?> get props => [
    supportPhone,
    supportWhatsApp,
    pointsPerCompletedBooking,
  ];
}
