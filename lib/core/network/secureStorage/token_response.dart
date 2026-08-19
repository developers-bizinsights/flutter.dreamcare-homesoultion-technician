

class TokenResponse {
  final String accessToken;
  final String? refreshToken;

  const TokenResponse({
    required this.accessToken,
    this.refreshToken,
  });

  factory TokenResponse.fromJson(Map<String, dynamic> json) {
    return TokenResponse(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String?,
    );
  }
}

class RefreshTokenResponse {
  final int httpStatus;
  final String httpCode;
  final String message;
  final String data;

  const RefreshTokenResponse({
    required this.httpStatus,
    required this.httpCode,
    required this.message,
    required this.data,
  });

  factory RefreshTokenResponse.fromJson(Map<String, dynamic> json) {
    return RefreshTokenResponse(
      httpStatus: json['http_status'] as int,
      httpCode: json['http_code'] as String,
      message: json['message'] as String,
      data: json['data'] as String,
    );
  }
}