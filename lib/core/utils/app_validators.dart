import 'package:haya_care/l10n/app_localizations.dart';

class AppValidators {
  AppValidators._();

  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _phoneRegex = RegExp(r'^[+\d][\d\s\-]{7,15}$');

  static String? required(String? v, S s) {
    if (v == null || v.trim().isEmpty) return s.fieldRequiredError;
    return null;
  }

  static String? fullName(String? v, S s) {
    if (v == null || v.trim().length < 2) return s.fieldRequiredError;
    return null;
  }

  static String? email(String? v, S s) {
    if (v == null || v.trim().isEmpty) return s.fieldRequiredError;
    if (!_emailRegex.hasMatch(v.trim())) return s.invalidEmailError;
    return null;
  }

  static String? phone(String? v, S s) {
    if (v == null || v.trim().isEmpty) return s.fieldRequiredError;
    if (!_phoneRegex.hasMatch(v.trim())) return s.invalidPhoneError;
    return null;
  }

  static String? password(String? v, S s) {
    if (v == null || v.isEmpty) return s.fieldRequiredError;
    if (v.length < 6) return s.passwordTooShortError;
    return null;
  }

  static String? confirmPassword(String? v, String original, S s) {
    if (v == null || v.isEmpty) return s.fieldRequiredError;
    if (v != original) return s.passwordsDoNotMatchError;
    return null;
  }

  static String? intRange(String? v, S s, {required int min, required int max}) {
    if (v == null || v.trim().isEmpty) return s.fieldRequiredError;
    final parsed = int.tryParse(v.trim());
    if (parsed == null) return s.invalidNumberError;
    if (parsed < min || parsed > max) return s.invalidRangeError;
    return null;
  }

  static String? optionalIntRange(String? v, S s, {required int min, required int max}) {
    if (v == null || v.trim().isEmpty) return null;
    final parsed = int.tryParse(v.trim());
    if (parsed == null) return s.invalidNumberError;
    if (parsed < min || parsed > max) return s.invalidRangeError;
    return null;
  }
}
