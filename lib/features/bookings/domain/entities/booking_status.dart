/// Matches The Statuses The Admin App Manages.
enum BookingStatus {
  pending,
  confirmed,
  completed,
  cancelled;

  /// Still Coming Up: The User Can Reschedule Or Cancel It.
  bool get isActive => this == pending || this == confirmed;
}

enum PaymentStatus { unpaid, paid, refunded }
