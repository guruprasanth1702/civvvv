import 'package:civquiz/database/local_auth_database.dart';
import 'package:civquiz/model/user_account.dart';
import 'package:civquiz/service/auth_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('register stores salted hashed password and never plaintext', () async {
    final prefs = await SharedPreferences.getInstance();
    final database = LocalAuthDatabase(preferences: prefs);
    final auth = AuthService(database: database, hashIterations: 500);

    final result = await auth.register(
      displayName: 'Asha Rao',
      email: 'Asha@Example.com',
      password: 'strongPassword1',
    );

    expect(result.isSuccess, isTrue);
    expect(result.user?.displayName, 'Asha Rao');
    expect(result.user?.email, 'asha@example.com');
    expect(result.user?.passwordHash, isNot('strongPassword1'));
    expect(result.user?.passwordSalt, isNotEmpty);

    final stored = await database.findByEmail('asha@example.com');
    expect(stored, isNotNull);
    expect(stored!.passwordHash, isNot(contains('strongPassword1')));
  });

  test('register rejects duplicate emails and short passwords', () async {
    final auth = AuthService(hashIterations: 500);

    final shortPw = await auth.register(
      displayName: 'Vikram',
      email: 'vikram@example.com',
      password: '123',
    );
    expect(shortPw.isSuccess, isFalse);

    final first = await auth.register(
      displayName: 'Vikram',
      email: 'vikram@example.com',
      password: 'password123',
    );
    expect(first.isSuccess, isTrue);

    final duplicate = await auth.register(
      displayName: 'Vikram Two',
      email: 'VIKRAM@example.com',
      password: 'password456',
    );
    expect(duplicate.isSuccess, isFalse);
  });

  test('login succeeds with valid credentials and fails with wrong password',
      () async {
    final auth = AuthService(hashIterations: 500);
    await auth.register(
      displayName: 'Meera Nair',
      email: 'meera@example.com',
      password: 'secretValue',
    );
    await auth.signOut();
    expect(await auth.restoreSession(), isNull);

    final badLogin = await auth.login(
      email: 'meera@example.com',
      password: 'wrongValue',
    );
    expect(badLogin.isSuccess, isFalse);
    expect(await auth.restoreSession(), isNull);

    final goodLogin = await auth.login(
      email: 'meera@example.com',
      password: 'secretValue',
    );
    expect(goodLogin.isSuccess, isTrue);

    final restored = await auth.restoreSession();
    expect(restored?.email, 'meera@example.com');
  });

  test('guest login creates a temporary guest session that can sign out',
      () async {
    final auth = AuthService(hashIterations: 500);

    final guest = await auth.continueAsGuest();
    expect(guest.isGuest, isTrue);
    expect(guest.id, UserAccount.guestId);

    final restored = await auth.restoreSession();
    expect(restored?.isGuest, isTrue);

    await auth.signOut();
    expect(await auth.restoreSession(), isNull);
  });
}
