import 'package:flutter_test/flutter_test.dart';

import 'package:clothes_shop_maintenance/core/utils/formatters.dart';
import 'package:clothes_shop_maintenance/core/utils/password_hasher.dart';
import 'package:clothes_shop_maintenance/core/utils/validators.dart';

void main() {
  group('Formatters', () {
    test('currency adds thousands separators', () {
      expect(Formatters.currency(1850), '৳ 1,850');
      expect(Formatters.currency(1000000), '৳ 1,000,000');
      expect(Formatters.currency(0), '৳ 0');
    });

    test('shortDate and dateTime', () {
      final DateTime date = DateTime(2026, 12, 4, 15, 5);
      expect(Formatters.shortDate(date), '4 Dec 2026');
      expect(Formatters.dateTime(date), '4 Dec 2026, 3:05 PM');
      expect(Formatters.dateTime(DateTime(2026, 1, 2, 0, 9)), '2 Jan 2026, 12:09 AM');
    });

    test('weekdayShort', () {
      expect(Formatters.weekdayShort(DateTime(2026, 12, 7)), 'Mon');
    });

    test('timeAgo', () {
      final DateTime now = DateTime.now();
      expect(Formatters.timeAgo(now), 'Just now');
      expect(
        Formatters.timeAgo(now.subtract(const Duration(minutes: 10))),
        '10 min ago',
      );
      expect(
        Formatters.timeAgo(now.subtract(const Duration(hours: 3))),
        '3 hr ago',
      );
      expect(
        Formatters.timeAgo(now.subtract(const Duration(days: 1, hours: 1))),
        'Yesterday',
      );
    });

    test('greeting', () {
      expect(Formatters.greeting(DateTime(2026, 1, 1, 8)), 'Good morning');
      expect(Formatters.greeting(DateTime(2026, 1, 1, 14)), 'Good afternoon');
      expect(Formatters.greeting(DateTime(2026, 1, 1, 20)), 'Good evening');
    });
  });

  group('Validators', () {
    test('email', () {
      expect(Validators.email('a@b.com'), isNull);
      expect(Validators.email('abc'), isNotNull);
      expect(Validators.email(''), isNotNull);
      expect(Validators.email(null), isNotNull);
    });

    test('password length', () {
      expect(Validators.password('123456'), isNull);
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password(''), isNotNull);
    });

    test('price and numbers', () {
      expect(Validators.price('1850'), isNull);
      expect(Validators.price('18.50'), isNull);
      expect(Validators.price('0'), isNotNull);
      expect(Validators.price('abc'), isNotNull);
      expect(Validators.wholeNumber('0'), isNull);
      expect(Validators.wholeNumber('-1'), isNotNull);
      expect(Validators.wholeNumber('2.5'), isNotNull);
      expect(Validators.positiveWholeNumber('0'), isNotNull);
      expect(Validators.positiveWholeNumber('3'), isNull);
    });

    test('optional amount', () {
      expect(Validators.optionalAmount(''), isNull);
      expect(Validators.optionalAmount('500'), isNull);
      expect(Validators.optionalAmount('-5'), isNotNull);
    });

    test('confirm password', () {
      expect(Validators.confirmPassword('123456', '123456'), isNull);
      expect(Validators.confirmPassword('123456', '654321'), isNotNull);
      expect(Validators.confirmPassword('', '123456'), isNotNull);
    });

    test('required field', () {
      expect(Validators.requiredField('  ', 'a name'), 'Please enter a name');
      expect(Validators.requiredField('Minar', 'a name'), isNull);
    });
  });

  group('PasswordHasher', () {
    test('verifies the right password and rejects a wrong one', () {
      final String salt = PasswordHasher.generateSalt();
      final String hash = PasswordHasher.hash('secret123', salt);
      expect(PasswordHasher.verify('secret123', salt, hash), isTrue);
      expect(PasswordHasher.verify('wrong', salt, hash), isFalse);
      expect(hash.contains('secret123'), isFalse);
    });

    test('same password with different salts gives different hashes', () {
      final String hashA = PasswordHasher.hash('same', 'salt-a');
      final String hashB = PasswordHasher.hash('same', 'salt-b');
      expect(hashA, isNot(hashB));
    });

    test('salts are random', () {
      expect(PasswordHasher.generateSalt(), isNot(PasswordHasher.generateSalt()));
    });
  });
}
