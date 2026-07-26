class ApiException implements Exception {
  final String message;
  final int statusCode;
  final String? code;

  ApiException({
    required this.message,
    required this.statusCode,
    this.code,
  });

  @override
  String toString() => 'ApiException($statusCode): $message';

  factory ApiException.fromResponse(int statusCode, Map<String, dynamic> body) {
    final error = body['error'] ?? {};
    return ApiException(
      message: error['message'] ?? 'Unknown error',
      statusCode: statusCode,
      code: error['code'],
    );
  }

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isValidation => statusCode == 422;
  bool get isRateLimited => statusCode == 429;
  bool get isServerError => statusCode >= 500;
}
