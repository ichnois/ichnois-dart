import 'package:ichnois/ichnois.dart';
import 'package:test/test.dart';

void main() {
  group('Ichnois Live Backend Ingestion Test', () {
    test('initializes and successfully sends exception and message to live Ichnois backend', () async {
      final dsn = 'https://live_test_key@ichnois-h2jw.onrender.com/api/dart-sdk-test';

      await Ichnois.init((options) {
        options.dsn = dsn;
        options.environment = 'test';
        options.release = 'ichnois-dart@1.0.0';
        options.debug = true;
        options.tracesSampleRate = 1.0;
      });

      expect(Ichnois.isEnabled, isTrue);

      // Record breadcrumbs
      Ichnois.addBreadcrumb(
        IchnoisBreadcrumb(
          message: 'Executing Dart E2E test',
          category: 'test',
          level: IchnoisLevel.info,
          timestamp: DateTime.now().toUtc(),
        ),
      );

      // Capture message
      final msgId = await Ichnois.captureMessage(
        'Dart SDK live ingestion verification message',
        level: IchnoisLevel.info,
      );
      expect(msgId, isNot(equals(IchnoisId.empty())));
      print('Captured message event ID: $msgId');

      // Capture exception
      try {
        throw StateError('Dart SDK deliberate live verification exception');
      } catch (exception, stackTrace) {
        final errId = await Ichnois.captureException(
          exception,
          stackTrace: stackTrace,
        );
        expect(errId, isNot(equals(IchnoisId.empty())));
        print('Captured exception event ID: $errId');
      }

      // Close and flush envelopes
      await Ichnois.close();
      print('Ichnois SDK closed and flushed successfully.');
    });
  });
}
