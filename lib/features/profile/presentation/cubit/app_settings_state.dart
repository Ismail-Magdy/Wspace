import "package:equatable/equatable.dart";
import "package:wspace/features/profile/domain/entities/app_settings.dart";

sealed class AppSettingsState extends Equatable {
  const AppSettingsState();

  @override
  List<Object?> get props => [];
}

final class AppSettingsLoading extends AppSettingsState {
  const AppSettingsLoading();
}

final class AppSettingsLoaded extends AppSettingsState {
  const AppSettingsLoaded(this.settings);

  final AppSettings settings;

  @override
  List<Object?> get props => [settings];
}

final class AppSettingsFailure extends AppSettingsState {
  const AppSettingsFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
