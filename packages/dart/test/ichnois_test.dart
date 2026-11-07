import 'package:ichnois/ichnois.dart';
import 'package:ichnois/src/protocol/dsn.dart';
import 'package:ichnois/src/transport/http_transport_request_handler.dart';
import 'package:ichnois/src/environment/_io_environment_variables.dart';
import 'package:ichnois/src/environment/keys.dart';
import 'package:test/test.dart';

void main() {
  group('Ichnois DSN URL Resolution', () {
    test('standard Ichnois DSN with /api prefix resolves without duplicate /api/api', () {
      final dsn = Dsn.parse('https://key@ichnois-h2jw.onrender.com/api/my-service');
      expect(
        dsn.postUri.toString(),
        'https://ichnois-h2jw.onrender.com/api/my-service/envelope/',
      );
    });

    test('DSN without /api prefix still appends /api/{project_id}/envelope/', () {
      final dsn = Dsn.parse('https://key@ichnois-h2jw.onrender.com/my-service');
      expect(
        dsn.postUri.toString(),
        'https://ichnois-h2jw.onrender.com/api/my-service/envelope/',
      );
    });

    test('DSN with subpaths and /api prefix formats cleanly', () {
      final dsn = Dsn.parse('https://key@custom-domain.com/prefix/api/my-service');
      expect(
        dsn.postUri.toString(),
        'https://custom-domain.com/prefix/api/my-service/envelope/',
      );
    });

    test('DSN with non-default port is preserved', () {
      final dsn = Dsn.parse('https://key@custom-domain.com:8443/api/my-service');
      expect(
        dsn.postUri.toString(),
        'https://custom-domain.com:8443/api/my-service/envelope/',
      );
    });
  });

  group('Ichnois Auth Headers', () {
    test('outgoing requests attach both X-Ichnois-Auth and X-Sentry-Auth headers', () async {
      final options = IchnoisOptions(
        dsn: 'https://testpublickey:testsecretkey@ichnois-h2jw.onrender.com/api/test-project',
      );
      final dsn = options.parsedDsn;
      final handler = HttpTransportRequestHandler(options, dsn.postUri);

      final envelope = IchnoisEnvelope(
        IchnoisEnvelopeHeader(null, null),
        [],
      );

      final req = await handler.createRequest(envelope);

      // Verify X-Ichnois-Auth header
      expect(req.headers.containsKey('X-Ichnois-Auth'), isTrue);
      final ichnoisAuth = req.headers['X-Ichnois-Auth']!;
      expect(ichnoisAuth, contains('Ichnois ichnois_version=7'));
      expect(ichnoisAuth, contains('ichnois_key=testpublickey'));
      expect(ichnoisAuth, contains('ichnois_secret=testsecretkey'));

      // Verify X-Sentry-Auth compatibility header
      expect(req.headers.containsKey('X-Sentry-Auth'), isTrue);
      final sentryAuth = req.headers['X-Sentry-Auth']!;
      expect(sentryAuth, contains('Sentry sentry_version=7'));
      expect(sentryAuth, contains('sentry_key=testpublickey'));
      expect(sentryAuth, contains('sentry_secret=testsecretkey'));
    });
  });

  group('Ichnois Environment Variables Keys', () {
    test('keys define correct ICHNOIS_* constants', () {
      expect(ichnoisDsn, 'ICHNOIS_DSN');
      expect(ichnoisEnvironment, 'ICHNOIS_ENVIRONMENT');
      expect(ichnoisRelease, 'ICHNOIS_RELEASE');
      expect(ichnoisDist, 'ICHNOIS_DIST');
    });

    test('IoEnvironmentVariables defaults to instance', () {
      final env = IoEnvironmentVariables();
      expect(env, isNotNull);
    });
  });

  group('Ichnois API & Typedef Aliases', () {
    test('Ichnois class provides standard SDK methods', () {
      expect(Ichnois.isEnabled, isFalse);
      expect(Ichnois.currentHub, isNotNull);
    });

    test('Ichnois options configure properly', () {
      final options = IchnoisOptions(
        dsn: 'https://key@ichnois-h2jw.onrender.com/api/my-service',
      );
      expect(options.dsn, 'https://key@ichnois-h2jw.onrender.com/api/my-service');
      expect(options.sentryClientName, contains('ichnois.dart'));
    });
  });
}
