import "package:equatable/equatable.dart";
import "package:wspace/features/profile/domain/entities/voucher.dart";

sealed class PointsState extends Equatable {
  const PointsState();
}

final class PointsLoading extends PointsState {
  const PointsLoading();

  @override
  List<Object?> get props => [];
}

final class PointsFailure extends PointsState {
  const PointsFailure(this.message, {this.isOffline = false});

  final String message;
  final bool isOffline;

  @override
  List<Object?> get props => [message, isOffline];
}

final class PointsLoaded extends PointsState {
  const PointsLoaded({required this.balance, required this.vouchers});

  final int balance;

  /// Null While The Codes Load; They Load Separately From The Balance.
  final List<Voucher>? vouchers;

  @override
  List<Object?> get props => [balance, vouchers];
}
