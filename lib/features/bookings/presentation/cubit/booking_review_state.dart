import "package:equatable/equatable.dart";
import "package:wspace/features/bookings/domain/entities/booking.dart";
import "package:wspace/features/bookings/domain/entities/booking_draft.dart";

sealed class BookingReviewState extends Equatable {
  const BookingReviewState(this.draft);

  final BookingDraft draft;

  @override
  List<Object?> get props => [draft];
}

class BookingReviewEditing extends BookingReviewState {
  const BookingReviewEditing(
    super.draft, {
    this.isCheckingPromo = false,
    this.promoError,
    this.isSubmitting = false,
    this.submitError,
    this.mustChooseAgain = false,
    this.needsProfile = false,
  });

  final bool isCheckingPromo;
  final String? promoError;
  final bool isSubmitting;

  /// Shown Once As A Dialog.
  final String? submitError;

  /// The Time Was Booked By Someone Else Or The Room Changed, So The User
  /// Goes Back To Pick Again.
  final bool mustChooseAgain;

  /// The Profile Lacks Data A Booking Needs; Shown Once As A Dialog.
  final bool needsProfile;

  bool get isBusy => isCheckingPromo || isSubmitting;

  @override
  List<Object?> get props => [
    draft,
    isCheckingPromo,
    promoError,
    isSubmitting,
    submitError,
    mustChooseAgain,
    needsProfile,
  ];
}

class BookingReviewConfirmed extends BookingReviewState {
  const BookingReviewConfirmed(super.draft, this.booking);

  final Booking booking;

  @override
  List<Object?> get props => [draft, booking];
}
