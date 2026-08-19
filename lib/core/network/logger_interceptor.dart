import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class LoggerInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    debugPrint("➡️ REQUEST: ${options.method} ${options.uri}");
    debugPrint("Headers: ${options.headers}");
    debugPrint("Body: ${options.data}");
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    debugPrint("✅ RESPONSE [${response.statusCode}]: ${response.requestOptions.uri}");
    debugPrint("Response Body: ${JsonEncoder.withIndent('  ').convert(response.data)}",wrapWidth: 1024);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    debugPrint("❌ ERROR: ${err.message}");
    debugPrint("Error Response: ${err.response?.data}");
    handler.next(err);
  }
}
