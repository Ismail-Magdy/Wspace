import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/helpers/constants/app_regex.dart";
import "package:wspace/core/helpers/constants/egypt_locations.dart";
import "package:wspace/features/profile/domain/entities/profile_update.dart";
import "package:wspace/features/profile/domain/repositories/profile_repository.dart";

/// Checks The Edited Fields, Then Saves Them. The Same Checks Show Under
/// The Fields Through [validateName] And [validatePhone].
class UpdateProfileUseCase implements UseCase<void, ProfileUpdate> {
  UpdateProfileUseCase(this._repository);

  final ProfileRepository _repository;

  static String? validateName(String? value) {
    final name = value?.trim() ?? "";
    if (name.isEmpty) {
      return "اكتب اسمك";
    }
    if (name.length > AppConstants.maxNameLength) {
      return "الاسم طويل، اختصره شوية";
    }
    return null;
  }

  static String? validatePhone(String? value) {
    final phone = value?.trim() ?? "";
    if (phone.isEmpty) {
      return "اكتب رقم موبايلك";
    }
    if (!AppRegex.isPhoneNumberValid(phone)) {
      return "اكتب رقم موبايل مصري صحيح زي 01xxxxxxxxx";
    }
    return null;
  }

  static String? validateGovernorate(String value) =>
      EgyptLocations.governoratesAndCities.containsKey(value)
      ? null
      : "اختار محافظتك";

  @override
  Future<AppResult<void>> call(ProfileUpdate update) async {
    final cleaned = ProfileUpdate(
      name: update.name.trim(),
      phone: update.phone.trim(),
      governorate: update.governorate,
    );
    final error =
        validateName(cleaned.name) ??
        validatePhone(cleaned.phone) ??
        validateGovernorate(cleaned.governorate);
    if (error != null) {
      return AppFailure(ValidationFailure(error));
    }
    return _repository.updateProfile(cleaned);
  }
}
