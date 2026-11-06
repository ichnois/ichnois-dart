# Ichnois Dart SDK — Complete Architecture & Integration Guide

This guide provides technical specifications, architecture overview, configuration parameters, and publishing automation procedures for the **Ichnois Dart SDK** (`ichnois`).

---

## 1. Architectural Highlights

### 1.1 Pure Ichnois Namespace & Interoperability
The package exposes pure Dart aliases in `package:ichnois/ichnois.dart`:
```dart
typedef Ichnois = Sentry;
typedef IchnoisOptions = SentryOptions;
typedef IchnoisId = SentryId;
typedef IchnoisLevel = SentryLevel;
typedef IchnoisUser = SentryUser;
typedef IchnoisBreadcrumb = Breadcrumb;
typedef IchnoisScope = Scope;
typedef IchnoisTransaction = SentryTransaction;
typedef IchnoisSpan = ISentrySpan;
typedef IchnoisHttpClient = SentryHttpClient;
```
Developers can use `Ichnois` exclusively, or seamlessly interoperate with existing Sentry libraries.

### 1.2 DSN Path Normalization (Zero Duplicate `/api/api`)
Original Sentry SDK implementations assumed simple numeric project paths (e.g. `/12345`), leading to erroneous endpoints like `https://host/api/api/my-service/envelope/` when a path with `/api` is provided.

The Ichnois Dart SDK inspects prefix segments in `packages/dart/lib/src/protocol/dsn.dart`:
```dart
String apiPath;
if (pathSegments.length > 1) {
  final prefixSegments = pathSegments.sublist(0, pathSegments.length - 1);
  if (prefixSegments.last == 'api') {
    apiPath = prefixSegments.join('/');
  } else {
    apiPath = (prefixSegments + ['api']).join('/');
  }
} else {
  apiPath = 'api';
}
return Uri.parse(
  '${uriCopy.scheme}://${uriCopy.host}$port/$apiPath/$projectId/envelope/',
);
```
Both `https://key@host/api/my-service` and `https://key@host/my-service` resolve cleanly to `https://host/api/my-service/envelope/`.

### 1.3 Dual Wire Authentication Headers
In `packages/dart/lib/src/transport/http_transport_request_handler.dart`, outgoing envelopes emit:
- `X-Ichnois-Auth`: `Ichnois ichnois_version=7, ichnois_client=ichnois.dart/1.0.0, ichnois_key=...`
- `X-Sentry-Auth`: `Sentry sentry_version=7, sentry_client=ichnois.dart/1.0.0, sentry_key=...`

This ensures full bidirectional compatibility across the Ichnois ingestion pipeline, reverse proxies, and legacy gateways.

---

## 2. Configuration & Usage

### 2.1 Basic Initialization
```dart
import 'package:ichnois/ichnois.dart';

void main() async {
  await Ichnois.init((options) {
    options.dsn = 'https://YOUR_KEY@ichnois-h2jw.onrender.com/api/YOUR_SERVICE';
    options.environment = 'production';
    options.release = 'service@1.0.0';
    options.tracesSampleRate = 1.0;
  });
}
```

### 2.2 Error Capturing
```dart
try {
  processPayload();
} catch (error, stackTrace) {
  final eventId = await Ichnois.captureException(
    error,
    stackTrace: stackTrace,
    withScope: (scope) {
      scope.setTag('component', 'data-pipeline');
      scope.setUser(IchnoisUser(id: 'usr_42', email: 'user@example.com'));
    },
  );
}
```

### 2.3 Breadcrumbs & Messages
```dart
Ichnois.addBreadcrumb(
  IchnoisBreadcrumb(
    category: 'auth',
    message: 'User logged in',
    level: IchnoisLevel.info,
  ),
);

await Ichnois.captureMessage(
  'Queue depth exceeds threshold',
  level: IchnoisLevel.warning,
);
```

### 2.4 Tracing & Spans
```dart
final transaction = Ichnois.startTransaction('sync-data', 'task');
try {
  final span = transaction.startChild('db-query', description: 'SELECT * FROM users');
  await queryDatabase();
  span.finish(status: SpanStatus.ok);
} finally {
  await transaction.finish(status: SpanStatus.ok);
}
```

---

## 3. Environment Variables & Dart Defines

| Key | Dart Define | Description |
| :--- | :--- | :--- |
| `ICHNOIS_DSN` | `--define=ICHNOIS_DSN=...` | Primary DSN endpoint |
| `ICHNOIS_ENVIRONMENT` | `--define=ICHNOIS_ENVIRONMENT=...` | Active environment |
| `ICHNOIS_RELEASE` | `--define=ICHNOIS_RELEASE=...` | Release version |
| `ICHNOIS_DIST` | `--define=ICHNOIS_DIST=...` | Build distribution |

If `ICHNOIS_*` is not set, the SDK falls back to standard `SENTRY_*` variables.

---

## 4. Publishing to pub.dev & GitHub Automation

### 4.1 Automated GitHub Action for pub.dev
Create `.github/workflows/publish.yml`:

```yaml
name: Publish to pub.dev

on:
  push:
    tags:
      - 'v[0-9]+.[0-9]+.[0-9]+'

jobs:
  publish:
    runs-on: ubuntu-latest
    permissions:
      id-token: write # Required for OIDC pub.dev authentication
    steps:
      - uses: actions/checkout@v4
      - uses: dart-lang/setup-dart@v1
        with:
          sdk: stable
      - name: Publish Dart Package
        working-directory: packages/dart
        run: dart pub publish --force
```

### 4.2 Automated Indexing & Consumption
Once published, consumers add:
```yaml
dependencies:
  ichnois: ^1.0.0
```
Or consume directly from Git:
```yaml
dependencies:
  ichnois:
    git:
      url: https://github.com/ichnois/ichnois-dart.git
      path: packages/dart
      ref: v1.0.0
```
