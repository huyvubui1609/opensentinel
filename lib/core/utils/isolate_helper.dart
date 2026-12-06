import 'dart:async';
import 'package:flutter/foundation.dart';

/// Helper for offloading heavy computations (RTP stats parsing, frame differencing, MP4 processing)
/// to dedicated background isolates (NFR-03).
class IsolateHelper {
  const IsolateHelper._();

  /// Runs [callback] with [message] on a dedicated background isolate using [compute].
  static Future<R> runCompute<Q, R>(
    ComputeCallback<Q, R> callback,
    Q message, {
    String? debugLabel,
  }) {
    return compute(callback, message, debugLabel: debugLabel);
  }
}
