import 'package:flutter/foundation.dart';

class AppLogger {
  AppLogger._();

  static void debug(String message, [Object? error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      // ignore: avoid_print
      print('[Khatmilku] $message');
      if (error != null) {
        // ignore: avoid_print
        print('[Khatmilku][error] $error');
      }
      if (stackTrace != null) {
        // ignore: avoid_print
        print(stackTrace);
      }
    }
  }

  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    debug('ERROR: $message', error, stackTrace);
  }
}
