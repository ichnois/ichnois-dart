/// Official Dart SDK for Ichnois crash reporting and telemetry monitoring.
library;

export 'sentry.dart';

import 'sentry.dart';

/// Pure Ichnois top-level entry point
typedef Ichnois = Sentry;

/// Options for configuring the Ichnois SDK
typedef IchnoisOptions = SentryOptions;

/// Identifier for captured events
typedef IchnoisId = SentryId;

/// Severity level for events and breadcrumbs
typedef IchnoisLevel = SentryLevel;

/// User context attached to events
typedef IchnoisUser = SentryUser;

/// Binary or text attachment
typedef IchnoisAttachment = SentryAttachment;

/// User feedback associated with an event
typedef IchnoisFeedback = SentryFeedback;

/// HTTP client wrapper for automatic request tracing and breadcrumbs
typedef IchnoisHttpClient = SentryHttpClient;

/// Envelope container for telemetry items
typedef IchnoisEnvelope = SentryEnvelope;

/// Header for an envelope
typedef IchnoisEnvelopeHeader = SentryEnvelopeHeader;

/// Single item within an envelope
typedef IchnoisEnvelopeItem = SentryEnvelopeItem;

/// Distributed trace lifecycle management
typedef IchnoisTraceLifecycle = SentryTraceLifecycle;

/// Structured event payload
typedef IchnoisEvent = SentryEvent;

/// Structured exception representation
typedef IchnoisException = SentryException;

/// Message payload
typedef IchnoisMessage = SentryMessage;

/// Breadcrumb recording state/events leading to errors
typedef IchnoisBreadcrumb = Breadcrumb;

/// Active contextual scope
typedef IchnoisScope = Scope;

/// Integration hook
typedef IchnoisIntegration = Integration;

/// Span tracing representation
typedef IchnoisSpan = ISentrySpan;

/// Transaction root span
typedef IchnoisTransaction = SentryTransaction;
