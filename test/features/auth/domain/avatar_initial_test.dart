import 'package:careermatebd/features/auth/domain/avatar_initial.dart';
import 'package:careermatebd/features/auth/domain/entities/auth_user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the initial comes from the name, not the email; Home and Profile '
      'share it', () {
    const user = AuthUser(
      uid: 'u1',
      email: 'zed@example.com',
      displayName: '  amina Khan ',
    );
    expect(avatarInitialOf(user), 'A');
  });

  test('falls back to the email, then to G for a guest or no user', () {
    expect(
      avatarInitialOf(const AuthUser(uid: 'u1', email: 'bob@example.com')),
      'B',
    );
    expect(
      avatarInitialOf(const AuthUser(uid: 'g', email: '', isAnonymous: true)),
      'G',
    );
    expect(avatarInitialOf(null), 'G');
  });

  test('keeps a whole letter from a non-Latin name', () {
    expect(
      avatarInitialOf(const AuthUser(uid: 'u', email: '', displayName: 'খোকন')),
      'খ',
    );
  });
}
