import "dart:typed_data";

import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/profile/domain/repositories/profile_repository.dart";

class UpdateProfilePhotoUseCase implements UseCase<String, Uint8List> {
  UpdateProfilePhotoUseCase(this._repository);

  final ProfileRepository _repository;

  @override
  Future<AppResult<String>> call(Uint8List bytes) =>
      _repository.updatePhoto(bytes);
}
