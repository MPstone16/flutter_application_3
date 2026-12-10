import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Registro en consola para diagnóstico del desarrollador.
abstract final class AppLogger {
  static void error(String message, {Object? error, StackTrace? stackTrace}) {
    debugPrint('[FutbolHoy][ERROR] $message');
    if (error != null) debugPrint('[FutbolHoy][ERROR] causa: $error');
    developer.log(
      message,
      name: 'FutbolHoy',
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
  }

  static void info(String message) {
    debugPrint('[FutbolHoy] $message');
  }
}
