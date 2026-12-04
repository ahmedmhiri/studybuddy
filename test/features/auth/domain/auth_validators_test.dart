import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/auth/domain/validators/auth_validators.dart';

void main() {
  group('name', () {
    test('rejects fewer than 2 and more than 40 characters', () {
      expect(AuthValidators.name('A'), isNotNull);
      expect(AuthValidators.name(' A '), isNotNull);
      expect(AuthValidators.name('A' * 41), isNotNull);
    });
    test('accepts 2 to 40 characters', () {
      expect(AuthValidators.name('Al'), isNull);
      expect(AuthValidators.name('A' * 40), isNull);
    });
  });

  group('email', () {
    test('rejects malformed emails', () {
      expect(AuthValidators.email(''), isNotNull);
      expect(AuthValidators.email('a@b'), isNotNull);
      expect(AuthValidators.email('a b@c.com'), isNotNull);
    });
    test('accepts and normalizes valid emails', () {
      expect(AuthValidators.email('  Ahmed@Mail.COM '), isNull);
      expect(
        AuthValidators.normalizeEmail('  Ahmed@Mail.COM '),
        'ahmed@mail.com',
      );
    });
  });

  group('password', () {
    test('requires at least 8 characters', () {
      expect(AuthValidators.password('1234567'), isNotNull);
      expect(AuthValidators.password('12345678'), isNull);
    });
    test('confirmation must match', () {
      expect(AuthValidators.confirmPassword('abcdefgh', 'abcdefgx'), isNotNull);
      expect(AuthValidators.confirmPassword('abcdefgh', 'abcdefgh'), isNull);
    });
  });
}
