import "package:equatable/equatable.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/home/domain/entities/workspace.dart";
import "package:wspace/features/home/domain/repositories/home_repository.dart";

class GetWorkspacesParams extends Equatable {
  const GetWorkspacesParams({
    required this.governorate,
    this.forceRefresh = false,
  });

  final String governorate;
  final bool forceRefresh;

  @override
  List<Object?> get props => [governorate, forceRefresh];
}

class GetWorkspacesUseCase
    implements UseCase<List<Workspace>, GetWorkspacesParams> {
  GetWorkspacesUseCase(this._repository);

  final HomeRepository _repository;

  @override
  Future<AppResult<List<Workspace>>> call(GetWorkspacesParams params) {
    return _repository.getWorkspaces(
      params.governorate,
      forceRefresh: params.forceRefresh,
    );
  }
}
