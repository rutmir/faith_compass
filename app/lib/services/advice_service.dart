import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import '../models/question.dart';
import '../models/response.dart';
import '../utils/exceptions.dart';
import '../utils/logger.dart';
import 'preference_service.dart';

class AdviceService {
  final http.Client _client;

  AdviceService({http.Client? client}) : _client = client ?? http.Client();

  static const String _baseUrl = 'https://api.roex.pro';
  static const String _adviceEndpoint = '/api/v1/bible/advice';
  // static const String _bibleEndpoint = '/api/v1/bible/bible';
  // static const String _theologyEndpoint = '/api/v1/bible/theology';
  String get _apiKey => dotenv.env['ADVICE_API_KEY']!;

  /// Get the app version using package_info_plus
  Future<String> _getAppVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      return packageInfo.version;
    } catch (e, s) {
      AppLogger.error('Error getting app version: $e', e, s);
      return 'unknown';
    }
  }

  /// Check if a request is allowed based on rate limiting (1 request per 5 minutes)
  Future<bool> _isRequestAllowed() async {
    final lastRequestTimestamp = PreferenceService()
        .getLastQuestionRequestTimestamp();

    // If no previous request, allow the request
    if (lastRequestTimestamp == null) {
      return true;
    }

    // Calculate time elapsed since last request
    final currentTime = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final timeElapsed = currentTime - lastRequestTimestamp;

    // 5 minutes = 300 seconds
    return timeElapsed >= 300;
  }

  /// Generate biblical advice based on a user's question
  Future<Response?> generateAdvice(Question question) async {
    // Check if request is allowed based on rate limiting
    final isAllowed = await _isRequestAllowed();
    if (!isAllowed) {
      throw RateLimitExceededException();
    }

    try {
      final url = Uri.parse('$_baseUrl$_adviceEndpoint');
      final appVersion = await _getAppVersion();
      final deviceId = await PreferenceService().getDeviceId();
      final body = jsonEncode({
        'id': question.id,
        'question': question.content,
        'language': question.language,
      });

      AppLogger.info('Generating advice with device ID: $deviceId');

      final response = await _client.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'x-api-key': _apiKey,
          'x-app-version': appVersion,
          'x-device-id': deviceId,
        },
        body: body,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final adviceCount = data['adviceCount'] as int?;
        AppLogger.info('Advice count: $adviceCount');

        // Update the last request timestamp after successful request
        final currentTime = DateTime.now().millisecondsSinceEpoch ~/ 1000;
        await PreferenceService().setLastQuestionRequestTimestamp(currentTime);

        return Response.fromMap(data['data']);
      } else {
        throw ApiRequesException(statusCode: response.statusCode);
      }
    } catch (e, s) {
      AppLogger.error('Error generating advice: $e', e, s);
      rethrow;
    }
  }

  /// Get Bible text for a specific verse or passage
  // Future<Map<String, dynamic>?> getBibleText({
  //   required String book,
  //   required int chapter,
  //   int? verse,
  //   String? translation,
  // }) async {
  //   try {
  //     final params = {
  //       'book': book,
  //       'chapter': chapter.toString(),
  //       if (verse != null) 'verse': verse.toString(),
  //       if (translation != null) 'translation': translation,
  //     };
  //
  //     final url = Uri.parse(
  //       '$_baseUrl$_bibleEndpoint',
  //     ).replace(queryParameters: params);
  //
  //     final appVersion = await _getAppVersion();
  //
  //     final response = await http.get(
  //       url,
  //       headers: {'x-api-key': _apiKey, 'x-app-version': appVersion},
  //     );
  //
  //     if (response.statusCode == 200) {
  //       return jsonDecode(response.body);
  //     } else {
  //       debugPrint('Failed to get Bible text: ${response.statusCode}');
  //       return null;
  //     }
  //   } catch (e) {
  //     debugPrint('Error getting Bible text: $e');
  //     return null;
  //   }
  // }

  /// Get text from a theological work
  // Future<Map<String, dynamic>?> getTheologicalText({
  //   required String work,
  //   required String author,
  //   String? section,
  //   String? language,
  // }) async {
  //   try {
  //     final params = {
  //       'work': work,
  //       'author': author,
  //       if (section != null) 'section': section,
  //       if (language != null) 'language': language,
  //     };
  //
  //     final url = Uri.parse(
  //       '$_baseUrl$_theologyEndpoint',
  //     ).replace(queryParameters: params);
  //
  //     final appVersion = await _getAppVersion();
  //
  //     final response = await http.get(
  //       url,
  //       headers: {'x-api-key': _apiKey, 'x-app-version': appVersion},
  //     );
  //
  //     if (response.statusCode == 200) {
  //       return jsonDecode(response.body);
  //     } else {
  //       debugPrint('Failed to get theological text: ${response.statusCode}');
  //       return null;
  //     }
  //   } catch (e) {
  //     debugPrint('Error getting theological text: $e');
  //     return null;
  //   }
  // }
}
