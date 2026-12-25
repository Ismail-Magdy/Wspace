/// Hides Most Of A Value On Screen, As In The Personal Info Rows.
abstract class ProfileLabels {
  static const String _mask = "*****";
  static const int _emailVisible = 3;
  static const int _phoneStartVisible = 3;
  static const int _phoneEndVisible = 2;

  /// "ahmed@gmail.com" Becomes "ahm*****@gmail.com".
  static String maskEmail(String email) {
    final at = email.indexOf("@");
    if (at <= 0) {
      return email;
    }
    final local = email.substring(0, at);
    final shown = local.length > _emailVisible
        ? local.substring(0, _emailVisible)
        : local.substring(0, 1);
    return "$shown$_mask${email.substring(at)}";
  }

  /// "01012345678" Becomes "010*****78".
  static String maskPhone(String phone) {
    if (phone.length <= _phoneStartVisible + _phoneEndVisible) {
      return phone;
    }
    return "${phone.substring(0, _phoneStartVisible)}$_mask"
        "${phone.substring(phone.length - _phoneEndVisible)}";
  }

  static String points(int points) => "$points نقطة";
}
