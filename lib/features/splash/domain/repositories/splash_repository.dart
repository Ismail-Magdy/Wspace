import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/features/splash/domain/entities/session_status.dart";

abstract class SplashRepository {
  Future<AppResult<SessionStatus>> getSessionStatus();
}
