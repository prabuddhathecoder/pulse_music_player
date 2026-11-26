/// Base exception for all network and iTunes API errors.
sealed class AppApiException implements Exception {
  const AppApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class NetworkException extends AppApiException {
  const NetworkException([
    super.message = 'No internet connection. Check your network and try again.',
  ]);
}

class TimeoutApiException extends AppApiException {
  const TimeoutApiException([
    super.message = 'Request timed out. Please try again.',
  ]);
}

class RateLimitException extends AppApiException {
  const RateLimitException([
    super.message =
        'iTunes search rate limit reached (HTTP 403). Please wait a moment and retry.',
  ]) : super(statusCode: 403);
}

class ServerApiException extends AppApiException {
  const ServerApiException(super.message, {super.statusCode});
}

class ParsingException extends AppApiException {
  const ParsingException([
    super.message = 'Unable to read response from iTunes.',
  ]);
}

class RequestCancelledException extends AppApiException {
  const RequestCancelledException([super.message = 'Request cancelled.']);
}
