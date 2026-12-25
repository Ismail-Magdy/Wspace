import "package:equatable/equatable.dart";

sealed class LogoutState extends Equatable {
  const LogoutState();

  @override
  List<Object?> get props => [];
}

final class LogoutIdle extends LogoutState {
  const LogoutIdle({this.error});

  final String? error;

  @override
  List<Object?> get props => [error];
}

final class LogoutInProgress extends LogoutState {
  const LogoutInProgress();
}

final class LogoutDone extends LogoutState {
  const LogoutDone();
}
