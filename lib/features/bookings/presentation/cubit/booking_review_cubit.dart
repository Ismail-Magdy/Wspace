import "package:flutter_bloc/flutter_bloc.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/features/bookings/domain/entities/booking_draft.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/apply_promo_code_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/check_booking_profile_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/create_booking_use_case.dart";
import "package:wspace/features/bookings/presentation/cubit/booking_review_state.dart";

class BookingReviewCubit extends Cubit<BookingReviewState> {
  BookingReviewCubit(
    this._applyPromo,
    this._createBooking,
    this._checkProfile,
    BookingDraft draft,
  ) : super(BookingReviewEditing(draft));

  final ApplyPromoCodeUseCase _applyPromo;
  final CreateBookingUseCase _createBooking;
  final CheckBookingProfileUseCase _checkProfile;

  Future<void> applyPromo(String code) async {
    final current = state;
    if (current is! BookingReviewEditing || current.isBusy) {
      return;
    }

    emit(BookingReviewEditing(current.draft, isCheckingPromo: true));
    final result = await _applyPromo(
      ApplyPromoCodeParams(code: code, totalPrice: current.draft.totalPrice),
    );
    if (isClosed) {
      return;
    }
    emit(switch (result) {
      AppSuccess(:final data) => BookingReviewEditing(
        current.draft.withPromo(data),
      ),
      AppFailure(:final failure) => BookingReviewEditing(
        current.draft.withPromo(null),
        promoError: failure.message,
      ),
    });
  }

  void removePromo() {
    final current = state;
    if (current is BookingReviewEditing && !current.isBusy) {
      emit(BookingReviewEditing(current.draft.withPromo(null)));
    }
  }

  Future<void> confirm() async {
    final current = state;
    if (current is! BookingReviewEditing || current.isBusy) {
      return;
    }

    emit(BookingReviewEditing(current.draft, isSubmitting: true));
    final profile = await _checkProfile(const NoParams());
    if (isClosed) {
      return;
    }
    if (profile case AppSuccess(data: false)) {
      return emit(BookingReviewEditing(current.draft, needsProfile: true));
    }

    final result = await _createBooking(current.draft);
    if (isClosed) {
      return;
    }
    emit(switch (result) {
      AppSuccess(:final data) => BookingReviewConfirmed(current.draft, data),
      AppFailure(:final failure)
          when failure.code ==
              CheckBookingProfileUseCase.incompleteProfileCode =>
        BookingReviewEditing(current.draft, needsProfile: true),
      AppFailure(:final failure) => BookingReviewEditing(
        current.draft,
        submitError: failure.message,
        mustChooseAgain: failure is ConflictFailure,
      ),
    });
  }
}
