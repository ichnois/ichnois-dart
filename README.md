# Ichnois SDK for Dart & Flutter

[![GitHub Actions Status](https://github.com/ichnois/ichnois-dart/actions/workflows/build.yml/badge.svg)](https://github.com/ichnois/ichnois-dart/actions)
[![pub package](https://img.shields.io/pub/v/ichnois.svg)](https://pub.dev/packages/ichnois)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Official Dart SDK for **[Ichnois](https://ichnois-h2jw.onrender.com)**. Real-time error reporting, diagnostics, and telemetry monitoring for Dart and Flutter applications.

---

## Workspace Packages

| Package | Path | Description |
| :--- | :--- | :--- |
| **`ichnois`** | `packages/dart` | Core pure Dart SDK for CLI, backend, web, and server runtimes |
| **`sentry_flutter`** | `packages/flutter` | Flutter integration with native platform crash reporting |
| **`sentry_dio`** | `packages/dio` | Dio HTTP client integration |
| **`sentry_logging`**| `packages/logging` | Dart logging package integration |

---

## Quickstart

```dart
import 'package:ichnois/ichnois.dart';

Future<void> main() async {
  await Ichnois.init((options) {
    options.dsn = 'https://YOUR_KEY@ichnois-h2jw.onrender.com/api/YOUR_PROJECT';
    options.environment = 'production';
    options.tracesSampleRate = 1.0;
  });

  try {
    throw StateError('Unexpected runtime error');
  } catch (error, stackTrace) {
    await Ichnois.captureException(error, stackTrace: stackTrace);
  } finally {
    await Ichnois.close();
  }
}
```

---

## Universal Ichnois Standard Compliance

1. **DSN Resolution**: Correctly handles `/api/{project_id}` without duplicate `/api/api` path bugs.
2. **Dual Auth Headers**: Transmits both `X-Ichnois-Auth` and `X-Sentry-Auth`.
3. **Configuration**: Supports `ICHNOIS_DSN`, `ICHNOIS_ENVIRONMENT`, `ICHNOIS_RELEASE`, and `ICHNOIS_DIST` (fallback to `SENTRY_*`).
4. **Pure Aliasing**: Exposes clean `Ichnois` namespace with full backward compatibility.

For detailed setup, configuration, and publishing instructions, see [`DOCUMENTATION.md`](DOCUMENTATION.md).
