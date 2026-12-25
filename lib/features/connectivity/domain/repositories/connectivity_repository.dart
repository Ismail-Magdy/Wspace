import "package:wspace/core/firebase/app_result.dart";

abstract class ConnectivityRepository {
  /// True While Online. Emits Every Change, Starting With The Current State.
  Stream<AppResult<bool>> watchConnection();
}
