/// Opens The Booking Screen For A Room. With [bookingId] It Reschedules That
/// Booking Instead Of Creating A New One.
class BookingScheduleArgs {
  const BookingScheduleArgs({
    required this.workspaceId,
    required this.roomId,
    this.bookingId,
  });

  final String workspaceId;
  final String roomId;
  final String? bookingId;

  bool get isReschedule => bookingId != null;
}

/// The Tabs Of The Root Shell, In Their Bar Order.
enum RootTab { home, bookings, favorites, profile }
