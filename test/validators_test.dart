import 'package:clinic_translator/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators.email', () {
    test('accepts real addresses', () {
      expect(Validators.email('nurse@clinic.rw'), isNull);
      expect(Validators.email('  lisa.uwase@gmail.com '), isNull);
    });
    test('rejects invalid addresses', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('nurse@clinic'), isNotNull);
      expect(Validators.email('not an email'), isNotNull);
    });
  });

  group('Validators.password', () {
    test('needs 8 characters with letters and numbers', () {
      expect(Validators.password('short1'), isNotNull);
      expect(Validators.password('longpassword'), isNotNull);
      expect(Validators.password('12345678'), isNotNull);
      expect(Validators.password('clinic2026'), isNull);
    });
    test('confirm password must match', () {
      expect(Validators.confirmPassword('clinic2026', 'clinic2026'), isNull);
      expect(Validators.confirmPassword('clinic2025', 'clinic2026'), 'Passwords do not match.');
    });
  });

  test('full name rules', () {
    expect(Validators.fullName('UWASE Lisa Ornella'), isNull);
    expect(Validators.fullName(''), isNotNull);
    expect(Validators.fullName('A'), isNotNull);
    expect(Validators.fullName('Lisa 2'), isNotNull);
  });

  test('message must not be empty or too long', () {
    expect(Validators.message('   '), isNotNull);
    expect(Validators.message('Where does it hurt?'), isNull);
    expect(Validators.message('a' * 1001), isNotNull);
  });
}
