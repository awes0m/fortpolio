import 'package:flutter_test/flutter_test.dart';
import 'package:flog/providers/admin_auth_provider.dart';

void main() {
  group('AdminAuthNotifier Tests', () {
    test('Initial state is unauthenticated', () {
      final notifier = AdminAuthNotifier();
      expect(notifier.state.isAuthenticated, isFalse);
      expect(notifier.state.errorMessage, isNull);
    });

    test('Valid passcode logs in successfully', () {
      final notifier = AdminAuthNotifier();
      final success = notifier.login('cyber2026');
      expect(success, isTrue);
      expect(notifier.state.isAuthenticated, isTrue);
      expect(notifier.state.errorMessage, isNull);
      expect(notifier.state.sessionStartTime, isNotNull);
    });

    test('Root passcode also works as alternate admin key', () {
      final notifier = AdminAuthNotifier();
      final success = notifier.login('root');
      expect(success, isTrue);
      expect(notifier.state.isAuthenticated, isTrue);
    });

    test('Invalid passcode fails and sets error message', () {
      final notifier = AdminAuthNotifier();
      final success = notifier.login('wrong_password');
      expect(success, isFalse);
      expect(notifier.state.isAuthenticated, isFalse);
      expect(notifier.state.errorMessage, contains('Invalid Passcode'));
    });

    test('Logout clears session state', () {
      final notifier = AdminAuthNotifier();
      notifier.login('cyber2026');
      expect(notifier.state.isAuthenticated, isTrue);

      notifier.logout();
      expect(notifier.state.isAuthenticated, isFalse);
      expect(notifier.state.sessionStartTime, isNull);
    });

    test('Updating passcode requires matching old passcode and min length', () {
      final notifier = AdminAuthNotifier();
      final failed = notifier.updatePasscode('wrong', 'newpass123');
      expect(failed, isFalse);

      final success = notifier.updatePasscode('cyber2026', 'new_cyber_key_99');
      expect(success, isTrue);
      expect(notifier.state.passcode, equals('new_cyber_key_99'));
    });
  });
}
