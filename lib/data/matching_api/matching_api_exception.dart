sealed class MatchingApiException implements Exception {
  const MatchingApiException(this.message, {this.statusCode, this.cause});

  final String message;
  final int? statusCode;
  final Object? cause;

  String get userMessage;

  @override
  String toString() =>
      'MatchingApiException($message, statusCode: $statusCode)';
}

class MatchingApiTimeoutException extends MatchingApiException {
  const MatchingApiTimeoutException({super.cause})
    : super('Matching request timed out');

  @override
  String get userMessage =>
      'Finding donors is taking too long. Please try again.';
}

class MatchingApiNetworkException extends MatchingApiException {
  const MatchingApiNetworkException({super.cause})
    : super('Network error while matching donors');

  @override
  String get userMessage =>
      'Could not connect to the matching service. Check your connection and try again.';
}

class MatchingApiBadResponseException extends MatchingApiException {
  const MatchingApiBadResponseException(
    super.message, {
    super.cause,
    super.statusCode,
  });

  @override
  String get userMessage =>
      'Received an unexpected response from the matching service.';
}

class MatchingApiHttpException extends MatchingApiException {
  const MatchingApiHttpException({
    required int statusCode,
    String? serverMessage,
  }) : super(
         serverMessage ?? 'Matching request failed with status $statusCode',
         statusCode: statusCode,
       );

  @override
  String get userMessage {
    final code = statusCode;
    if (code != null && code >= 500) {
      return 'Matching service is unavailable right now. Please try again.';
    }
    return 'Could not load matching donors. Please try again.';
  }
}
