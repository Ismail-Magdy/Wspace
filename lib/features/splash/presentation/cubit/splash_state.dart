import "package:wspace/features/splash/domain/entities/startup_destination.dart";

sealed class SplashState {
  const SplashState();
}

class SplashInitial extends SplashState {
  const SplashInitial();
}

class SplashResolved extends SplashState {
  const SplashResolved(this.destination);
  final StartupDestination destination;
}
