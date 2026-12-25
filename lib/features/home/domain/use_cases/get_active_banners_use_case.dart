import "package:equatable/equatable.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/home/domain/entities/promo_banner.dart";
import "package:wspace/features/home/domain/repositories/home_repository.dart";

class GetActiveBannersParams extends Equatable {
  const GetActiveBannersParams({this.forceRefresh = false});

  final bool forceRefresh;

  @override
  List<Object?> get props => [forceRefresh];
}

class GetActiveBannersUseCase
    implements UseCase<List<PromoBanner>, GetActiveBannersParams> {
  GetActiveBannersUseCase(this._repository);

  final HomeRepository _repository;

  @override
  Future<AppResult<List<PromoBanner>>> call(GetActiveBannersParams params) {
    return _repository.getActiveBanners(forceRefresh: params.forceRefresh);
  }
}
