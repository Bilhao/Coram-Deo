import 'package:coramdeo/utils/base_provider.dart';
import 'package:coramdeo/utils/constants.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestProvider extends BaseProvider {
  void triggerNotify() => notifyListeners();
}

void main() {
  group('BaseProvider disposal safety', () {
    test('ignores notifications and state updates after dispose', () {
      final provider = _TestProvider();
      var notifications = 0;
      provider.addListener(() => notifications++);

      expect(provider.isDisposed, isFalse);

      provider.setLoading(true);
      expect(notifications, 1);

      provider.dispose();
      expect(provider.isDisposed, isTrue);

      // Must not throw or invoke listeners after dispose.
      expect(() => provider.setLoading(false), returnsNormally);
      expect(() => provider.setError('erro tardio'), returnsNormally);
      expect(() => provider.clearError(), returnsNormally);
      expect(() => provider.triggerNotify(), returnsNormally);
      expect(notifications, 1);
    });
  });

  group('AppConstants network settings', () {
    test('centralizes userAgent and defines sensible timeouts', () {
      expect(AppConstants.userAgent, startsWith('CoramDeo/'));
      expect(AppConstants.userAgent, contains('(Android)'));
      expect(
        AppConstants.downloadTimeout,
        greaterThan(AppConstants.httpTimeout),
      );
    });
  });
}
