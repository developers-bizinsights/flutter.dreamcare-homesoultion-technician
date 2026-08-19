enum ApiErrorType {
  network,
  timeout,
  unauthorized,
  server,
  cancel,
  unknown,
  validation
}
class ApiException implements Exception {
  final String message;
  final ApiErrorType type;
  final int? statusCode;
  final dynamic data;

  ApiException({
    required this.message,
    required this.type,
    this.statusCode,
    this.data,
  });

  String get readableMessage {
    if (data is List && data.isNotEmpty) {
      return data.first['msg']?.toString() ?? message;
    }
    return message;
  }

  @override
  String toString() => readableMessage;
}