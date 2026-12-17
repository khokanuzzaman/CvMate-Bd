import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/features/auth/domain/entities/auth_user.dart';

/// The letter in the round avatar on Home and on Profile, so both show the
/// same one: the first letter of the name; the email only when there is no
/// name; "G" (Guest) when signed out or a guest. Takes the first whole
/// character (code point), so an emoji or a Bengali letter is not cut in
/// half.
String avatarInitialOf(AuthUser? user) {
  final name = user?.displayName?.trim() ?? '';
  final email = user?.email.trim() ?? '';
  final source = name.isNotEmpty
      ? name
      : (email.isNotEmpty ? email : AppStrings.profileGuest);
  return String.fromCharCode(source.runes.first).toUpperCase();
}
