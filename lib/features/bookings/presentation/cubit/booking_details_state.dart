import "package:equatable/equatable.dart";
import "package:wspace/features/bookings/domain/entities/booking.dart";

enum CancelPhase { idle, cancelling, done }

sealed class BookingDetailsState extends Equatable {
  const BookingDetailsState();

  @override
  List<Object?> get props => [];
}

class BookingDetailsLoading extends BookingDetailsState {
  const BookingDetailsLoading();
}

class BookingDetailsFailure extends BookingDetailsState {
  const BookingDetailsFailure(this.message, {this.isOffline = false});

  final String message;
  final bool isOffline;

  @override
  List<Object?> get props => [message, isOffline];
}

class BookingDetailsLoaded extends BookingDetailsState {
  const BookingDetailsLoaded({
    required this.booking,
    required this.now,
    this.cancelPhase = CancelPhase.idle,
    this.cancelError,
  });

  final Booking booking;
  final DateTime now;
  final CancelPhase cancelPhase;
  final String? cancelError;

  bool get canChange => booking.canChangeAt(now);

  BookingDetailsLoaded copyWith({
    Booking? booking,
    CancelPhase? cancelPhase,
    String? cancelError,
  }) => BookingDetailsLoaded(
    booking: booking ?? this.booking,
    now: now,
    cancelPhase: cancelPhase ?? this.cancelPhase,
    cancelError: cancelError,
  );

  @override
  List<Object?> get props => [booking, now, cancelPhase, cancelError];
}
