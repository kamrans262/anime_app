import 'package:anime_app/features/auth/domain/account_validation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'registration matches Laravel length and UTF-8 password constraints',
    () {
      expect(AccountValidation.password('short', creating: true), isNotNull);
      expect(AccountValidation.password('a' * 12, creating: true), isNull);
      expect(AccountValidation.password('a' * 73, creating: true), isNotNull);
      expect(AccountValidation.password('é' * 37, creating: true), isNotNull);
      expect(AccountValidation.password('short'), isNull);
      expect(
        AccountValidation.confirmation('different', 'password'),
        isNotNull,
      );
      expect(AccountValidation.email('member@example.com'), isNull);
      expect(AccountValidation.email('not an email'), isNotNull);
      expect(AccountValidation.name(' '), isNotNull);
    },
  );
}
