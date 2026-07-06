import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_vault/core/utils/validators.dart';

void main() {
  group('Validators.email', () {
    test('rejects empty', () {
      expect(Validators.email('').fold((l) => l, (_) => 'ok'), 'Email is required');
    });
    test('rejects malformed', () {
      final cases = ['foo', 'foo@', '@bar.com', 'foo bar@example.com'];
      for (final c in cases) {
        expect(Validators.email(c).isLeft(), true, reason: '$c should be invalid');
      }
    });
    test('accepts valid', () {
      final cases = ['a@b.co', 'user.name+tag@example.co.uk', 'A.B@Sub.Domain.Org'];
      for (final c in cases) {
        expect(Validators.email(c).getOrElse(() => ''), c.trim());
      }
    });
    test('trims whitespace', () {
      expect(Validators.email('  a@b.co  ').getOrElse(() => ''), 'a@b.co');
    });
  });

  group('Validators.password', () {
    test('rejects empty', () {
      expect(Validators.password('').isLeft(), true);
    });
    test('rejects < 8 chars', () {
      expect(Validators.password('a1b2c3').isLeft(), true);
    });
    test('rejects no digit', () {
      expect(Validators.password('abcdefgh').isLeft(), true);
    });
    test('rejects no letter', () {
      expect(Validators.password('12345678').isLeft(), true);
    });
    test('accepts valid', () {
      expect(Validators.password('abcd1234').getOrElse(() => ''), 'abcd1234');
    });
  });

  group('Validators.displayName', () {
    test('rejects empty', () {
      expect(Validators.displayName('   ').isLeft(), true);
    });
    test('rejects > 50 chars', () {
      expect(Validators.displayName('a' * 51).isLeft(), true);
    });
    test('accepts valid + trims', () {
      expect(Validators.displayName('  Alice  ').getOrElse(() => ''), 'Alice');
    });
  });
}
