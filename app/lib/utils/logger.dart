import 'package:faith_compass/utils/device.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart';
import 'package:logger/logger.dart';
import 'package:package_info_plus/package_info_plus.dart';

// ignore: avoid_classes_with_only_static_members
class AppLogger {
  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 2,
      errorMethodCount: 8,
      lineLength: 120,
      colors: true,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
  );

  static void trace(String message) => _logger.t(message);

  static void debug(String message) => _logger.d(message);

  static void info(String message) => _logger.i(message);

  static void warning(String message) => _logger.w(message);

  static void error(String message, [dynamic error, StackTrace? stackTrace]) =>
      _logger.e(message, error: error, stackTrace: stackTrace);

  static void fatal(
    String message, [
    dynamic error,
    StackTrace? stackTrace,
  ]) async {
    _logger.f(message, error: error, stackTrace: stackTrace);
    await reportErrorToSupportServer(
      errorMessage: '$message $error',
      errorTrace: stackTrace != null ? [stackTrace.toString()] : [],
    );
  }
}

/// Reports an error to the support server.
///
/// Sends error details including app info, device info, and error trace.
Future<void> reportErrorToSupportServer({
  required String errorMessage,
  required List<String> errorTrace,
  String? deviceDescription,
}) async {
  try {
    final apiKey = dotenv.env['SUPPORT_API_KEY'];
    if (apiKey == null) {
      return;
    }

    final packageInfo = await PackageInfo.fromPlatform();
    final deviceId = await getUniqueDeviceId();

    final url = Uri.parse('https://support.roex.pro/v1/error-report');
    final body = {
      'app': {'name': packageInfo.appName, 'version': packageInfo.version},
      'device': {
        'id': deviceId,
        if (deviceDescription != null) 'description': deviceDescription,
      },
      'error': {'message': errorMessage, 'trace': errorTrace},
    };

    final response = await Client().post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: body,
    );

    if (response.statusCode == 200) {
      AppLogger.info('Error reported successfully to support server');
    } else {
      AppLogger.warning(
        'Failed to report error to support server: ${response.statusCode}',
      );
    }
  } catch (e, s) {
    AppLogger.error('Error reporting to support server: $e', e, s);
    // Don't rethrow - error reporting failures should not crash the app
  }
}
