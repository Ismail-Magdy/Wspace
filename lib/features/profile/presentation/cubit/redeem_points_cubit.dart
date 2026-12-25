import "dart:async";

import "package:flutter_bloc/flutter_bloc.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/profile/domain/entities/redemption_tier.dart";
import "package:wspace/features/profile/domain/entities/user_profile.dart";
import "package:wspace/features/profile/domain/use_cases/redeem_points_use_case.dart";
import "package:wspace/features/profile/domain/use_cases/watch_profile_use_case.dart";
import "package:wspace/features/profile/presentation/cubit/redeem_points_state.dart";

/// Picks A Discount Tier And Buys It With Points.
class RedeemPointsCubit extends Cubit<RedeemPointsState> {
  RedeemPointsCubit(this._watchProfile, this._redeemPoints)
    : super(const RedeemPointsLoading());

  final WatchProfileUseCase _watchProfile;
  final RedeemPointsUseCase _redeemPoints;

  StreamSubscription<AppResult<UserProfile>>? _subscription;

  void start() {
    unawaited(_subscription?.cancel());
    _subscription = _watchProfile(const NoParams()).listen((result) {
      switch ((result, state)) {
        case (AppSuccess(:final data), final RedeemPointsReady ready):
          // A Tier That Is No Longer Affordable Is Unselected
          final selected = ready.selected;
          emit(
            RedeemPointsReady(
              balance: data.points,
              selected:
                  selected != null && selected.isAffordableWith(data.points)
                  ? selected
                  : null,
              isRedeeming: ready.isRedeeming,
              errorId: ready.errorId,
            ),
          );
        case (AppSuccess(:final data), RedeemPointsLoading()):
          emit(RedeemPointsReady(balance: data.points));
        case (AppFailure(:final failure), RedeemPointsLoading()):
          emit(
            RedeemPointsFailure(
              failure.message,
              isOffline: failure is NetworkFailure,
            ),
          );
        default:
          break;
      }
    });
  }

  void select(RedemptionTier tier) {
    final current = state;
    if (current is RedeemPointsReady &&
        !current.isRedeeming &&
        tier.isAffordableWith(current.balance)) {
      emit(
        RedeemPointsReady(
          balance: current.balance,
          selected: tier,
          errorId: current.errorId,
        ),
      );
    }
  }

  Future<void> confirm() async {
    final current = state;
    if (current is! RedeemPointsReady || !current.canConfirm) {
      return;
    }
    final tier = current.selected!;
    emit(
      RedeemPointsReady(
        balance: current.balance,
        selected: tier,
        isRedeeming: true,
        errorId: current.errorId,
      ),
    );
    final result = await _redeemPoints(
      RedeemPointsParams(tier: tier, balance: current.balance),
    );
    if (isClosed) {
      return;
    }
    switch (result) {
      case AppSuccess(:final data):
        await _subscription?.cancel();
        emit(RedeemPointsDone(data));
      case AppFailure(:final failure):
        final latest = state;
        final balance = latest is RedeemPointsReady
            ? latest.balance
            : current.balance;
        emit(
          RedeemPointsReady(
            balance: balance,
            selected: tier.isAffordableWith(balance) ? tier : null,
            error: failure.message,
            errorId: current.errorId + 1,
          ),
        );
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
