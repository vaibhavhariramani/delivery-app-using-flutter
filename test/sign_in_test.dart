import 'package:flutter_test/flutter_test.dart';
import 'package:local_bazaar_delivery/services/auth_service.dart';

/// Riders see these messages on the sign-in and sign-up screens; they must
/// never leak a raw Firebase error for the common cases.
void main() {
  group('signInErrorMessage', () {
    test('does not reveal whether the email exists', () {
      const String expected = 'Incorrect email or password.';
      expect(signInErrorMessage('user-not-found'), expected);
      expect(signInErrorMessage('wrong-password'), expected);
      expect(signInErrorMessage('invalid-credential'), expected);
    });

    test('explains disabled accounts, bad emails, throttling and no network', () {
      expect(signInErrorMessage('user-disabled'), contains('disabled'));
      expect(signInErrorMessage('invalid-email'), contains('valid email'));
      expect(signInErrorMessage('too-many-requests'), contains('Too many attempts'));
      expect(signInErrorMessage('network-request-failed'), contains('internet'));
    });

    test('falls back to a generic message that keeps the code for support', () {
      expect(signInErrorMessage('operation-not-allowed'), contains('operation-not-allowed'));
    });
  });

  group('signUpErrorMessage', () {
    test('covers the common sign-up failures', () {
      expect(signUpErrorMessage('email-already-in-use'), contains('already exists'));
      expect(signUpErrorMessage('weak-password'), contains('stronger password'));
      expect(signUpErrorMessage('invalid-email'), contains('valid email'));
      expect(signUpErrorMessage('something-else'), contains('something-else'));
    });
  });
}
