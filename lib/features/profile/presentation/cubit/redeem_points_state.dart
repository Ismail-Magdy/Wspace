import "package:equatable/equatable.dart";
import "package:wspace/features/profile/domain/entities/redemption_tier.dart";
import "package:wspace/features/profile/domain/entities/voucher.dart";

sealed class RedeemPointsState extends Equatable {
  const RedeemPointsState();
}

final class RedeemPointsLoading extends RedeemPointsState {
  const RedeemPointsLoading();

  @override
  List<Object?> get props => [];
}

final class RedeemPointsFailure extends RedeemPointsState {
  const RedeemPointsFailure(this.message, {this.isOffline = false});

  final String message;
  final bool isOffline;

  @override
  List<Object?> get props => [message, isOffline];
}

final class RedeemPointsReady extends RedeemPointsState {
  const RedeemPointsReady({
    required this.balance,
    this.selected,
    this.isRedeeming = false,
    this.error,
    this.errorId = 0,
  });

  final int balance;
  final RedemptionTier? selected;
  final bool isRedeeming;

  /// Shown Once In A Snack Bar.
  final String? error;
  final int errorId;

  bool get canConfirm =>
      !isRedeeming && (selected?.isAffordableWith(balance) ?? false);

  @override
  List<Object?> get props => [balance, selected, isRedeeming, error, errorId];
}

final class RedeemPointsDone extends RedeemPointsState {
  const RedeemPointsDone(this.voucher);

  final Voucher voucher;

  @override
  List<Object?> get props => [voucher];
}
