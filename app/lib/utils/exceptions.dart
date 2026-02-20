/// Custom exceptions for the Faith Compass application
class RateLimitExceededException implements Exception {
  final String message;

  RateLimitExceededException({this.message = 'Rate limit exceeded'});

  @override
  String toString() => 'RateLimitExceededException: $message';
}

class ApiRequesException implements Exception {
  final String message;
  final int statusCode;

  ApiRequesException({
    this.message = 'Rate limit exceeded',
    required this.statusCode,
  });

  @override
  String toString() => 'ApiRequesException: $message, status: $statusCode';
}
