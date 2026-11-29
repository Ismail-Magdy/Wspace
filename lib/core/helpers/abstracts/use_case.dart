import "package:equatable/equatable.dart";
import "package:wspace/core/firebase/app_result.dart";

abstract class UseCase<T, P> {
  Future<AppResult<T>> call(P params);
}

abstract class StreamUseCase<T, P> {
  Stream<AppResult<T>> call(P params);
}

class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}
