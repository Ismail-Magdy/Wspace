import "dart:async";

import "package:flutter_bloc/flutter_bloc.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/features/connectivity/domain/use_cases/watch_connection_use_case.dart";
import "package:wspace/features/connectivity/presentation/cubit/connectivity_state.dart";

class ConnectivityCubit extends Cubit<ConnectivityState> {
  ConnectivityCubit(this._watchConnection) : super(const ConnectivityOnline());

  final WatchConnectionUseCase _watchConnection;

  StreamSubscription<AppResult<bool>>? _subscription;
  Timer? _dismissTimer;

  void start() {
    _subscription ??= _watchConnection(const NoParams()).listen((result) {
      // A Failed Check Is Not Proof Of Being Offline, So It Is Ignored
      if (result case AppSuccess(:final data)) {
        _onConnectionChanged(isOnline: data);
      }
    });
  }

  void _onConnectionChanged({required bool isOnline}) {
    if (isClosed) {
      return;
    }
    _dismissTimer?.cancel();

    if (!isOnline) {
      emit(const ConnectivityOffline());
      return;
    }
    if (state is ConnectivityOffline) {
      emit(const ConnectivityBackOnline());
      _dismissTimer = Timer(AppConstants.backOnlineDisplayDuration, () {
        if (!isClosed) {
          emit(const ConnectivityOnline());
        }
      });
    }
  }

  @override
  Future<void> close() async {
    _dismissTimer?.cancel();
    await _subscription?.cancel();
    return super.close();
  }
}
