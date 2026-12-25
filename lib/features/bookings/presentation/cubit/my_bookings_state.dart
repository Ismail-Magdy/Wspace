import "package:equatable/equatable.dart";
import "package:wspace/features/bookings/domain/entities/booking.dart";

sealed class MyBookingsState extends Equatable {
  const MyBookingsState();

  @override
  List<Object?> get props => [];
}

class MyBookingsLoading extends MyBookingsState {
  const MyBookingsLoading();
}

class MyBookingsFailure extends MyBookingsState {
  const MyBookingsFailure(this.message, {this.isOffline = false});

  final String message;
  final bool isOffline;

  @override
  List<Object?> get props => [message, isOffline];
}

class MyBookingsLoaded extends MyBookingsState {
  const MyBookingsLoaded({required this.bookings, required this.now});

  /// Newest Start First, As Firestore Returns Them.
  final List<Booking> bookings;
  final DateTime now;

  /// Waiting Or Confirmed And Not Over Yet, Soonest First.
  List<Booking> get upcoming =>
      bookings.where((booking) => booking.isUpcomingAt(now)).toList()
        ..sort((a, b) => a.startTime.compareTo(b.startTime));

  /// Finished, Cancelled, Or Past Their End Time, Latest First.
  List<Booking> get past =>
      bookings.where((booking) => !booking.isUpcomingAt(now)).toList();

  @override
  List<Object?> get props => [bookings, now];
}
