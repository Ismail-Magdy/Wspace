import "dart:async";

import "package:flutter_bloc/flutter_bloc.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/profile/domain/entities/user_profile.dart";
import "package:wspace/features/profile/domain/entities/voucher.dart";
import "package:wspace/features/profile/domain/use_cases/watch_profile_use_case.dart";
import "package:wspace/features/profile/domain/use_cases/watch_vouchers_use_case.dart";
import "package:wspace/features/profile/presentation/cubit/points_state.dart";

/// نشاطك: The Live Balance And The User's Own Discount Codes.
class PointsCubit extends Cubit<PointsState> {
  PointsCubit(this._watchProfile, this._watchVouchers)
    : super(const PointsLoading());

  final WatchProfileUseCase _watchProfile;
  final WatchVouchersUseCase _watchVouchers;

  StreamSubscription<AppResult<UserProfile>>? _profileSubscription;
  StreamSubscription<AppResult<List<Voucher>>>? _vouchersSubscription;
  int? _balance;
  List<Voucher>? _vouchers;

  void start() {
    unawaited(_profileSubscription?.cancel());
    unawaited(_vouchersSubscription?.cancel());
    emit(const PointsLoading());

    _profileSubscription = _watchProfile(const NoParams()).listen((result) {
      switch (result) {
        case AppSuccess(:final data):
          _balance = data.points;
          _emitLoaded();
        case AppFailure(:final failure) when _balance == null:
          emit(
            PointsFailure(
              failure.message,
              isOffline: failure is NetworkFailure,
            ),
          );
        case AppFailure():
          break;
      }
    });
    _vouchersSubscription = _watchVouchers(const NoParams()).listen((result) {
      // Without Codes The Section Shows Its Empty State
      _vouchers = switch (result) {
        AppSuccess(:final data) => data,
        AppFailure() => _vouchers ?? const [],
      };
      _emitLoaded();
    });
  }

  void _emitLoaded() {
    final balance = _balance;
    if (balance != null) {
      emit(PointsLoaded(balance: balance, vouchers: _vouchers));
    }
  }

  @override
  Future<void> close() async {
    await _profileSubscription?.cancel();
    await _vouchersSubscription?.cancel();
    return super.close();
  }
}
