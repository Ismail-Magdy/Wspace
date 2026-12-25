import "dart:async";

import "package:internet_connection_checker_plus/internet_connection_checker_plus.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/firebase_error_handler.dart";
import "package:wspace/core/helpers/abstracts/network_info.dart";
import "package:wspace/features/connectivity/domain/repositories/connectivity_repository.dart";

class ConnectivityRepositoryImpl implements ConnectivityRepository {
  ConnectivityRepositoryImpl(this._networkInfo);

  final NetworkInfo _networkInfo;

  @override
  Stream<AppResult<bool>> watchConnection() {
    return _networkInfo.onStatusChange
        .map<AppResult<bool>>(
          (status) => AppSuccess(status == InternetStatus.connected),
        )
        .transform(
          StreamTransformer<AppResult<bool>, AppResult<bool>>.fromHandlers(
            handleError: (error, stackTrace, sink) =>
                sink.add(AppFailure(FirebaseErrorHandler.handle(error))),
          ),
        );
  }
}
