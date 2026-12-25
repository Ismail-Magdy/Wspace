import "package:wspace/core/helpers/constants/app_regex.dart";
import "package:wspace/core/helpers/constants/egypt_locations.dart";

/// What A Profile Needs Before Its Owner Can Book. Accounts Made With
/// Google Often Start Without A Phone Or A Governorate.
abstract class ProfileRequirements {
  static bool isComplete({
    required String name,
    required String phone,
    required String governorate,
  }) {
    return name.trim().isNotEmpty &&
        AppRegex.isPhoneNumberValid(phone.trim()) &&
        EgyptLocations.governoratesAndCities.containsKey(governorate);
  }
}
