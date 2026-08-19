import 'package:dio/dio.dart';
import '../../utils/constants.dart';
import 'api_exception.dart';
import 'api_result.dart';
import 'auth_interceptor.dart';
import 'logger_interceptor.dart';
import 'network_info.dart';

/// Single Dio instance for the entire app.
/// Register this as a singleton in your DI container (get_it, riverpod, etc.)
/// so interceptors are never added more than once.
///
/// Example with get_it:
///   getIt.registerLazySingleton<ApiClient>(() => ApiClient());
class ApiClient {
  late final Dio _dio;

  ApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseURL,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout:    const Duration(seconds: 15),
      ),
    );

    // Order matters:
    //   1. Logger  — logs the raw outgoing request before any auth header is added
    //   2. Auth    — attaches Bearer token and handles 401/403 refresh
    _dio.interceptors
      ..add(LoggerInterceptor())
      ..add(AuthInterceptor(_dio));
    // No guard needed — this constructor runs exactly once per singleton.
  }

  // ─── Generic request ──────────────────────────────────────────────────────

  Future<ApiResult<T>> request<T>({
    required String path,
    required String method,
    Map<String, dynamic>? queryParameters,
    dynamic data,
    CancelToken? cancelToken,
    Options? options,
    required T Function(dynamic json) fromJson,
  }) async {
    if (!await NetworkInfo.isConnected()) {
      return ApiFailure(
        ApiException(
          message: 'No internet connection',
          type: ApiErrorType.network,
        ),
      );
    }

    try {
      final response = await _dio.request<dynamic>(
        path,
        data:            data,
        queryParameters: queryParameters,
        options:         (options ?? Options()).copyWith(method: method),
        cancelToken:     cancelToken,
      );
      return ApiSuccess(fromJson(response.data));
    } on DioException catch (e) {
      return ApiFailure(_mapDioError(e));
    } catch (e) {
      return ApiFailure(
        ApiException(message: e.toString(), type: ApiErrorType.unknown),
      );
    }
  }

  // ─── Convenience wrappers ─────────────────────────────────────────────────

  Future<ApiResult<T>> get<T>(
      String path, {
        Map<String, dynamic>? queryParameters,
        CancelToken? cancelToken,
        required T Function(dynamic) fromJson,
      }) =>
      request(
        path:            path,
        method:          'GET',
        queryParameters: queryParameters,
        cancelToken:     cancelToken,
        fromJson:        fromJson,
      );

  Future<ApiResult<T>> post<T>(
      String path, {
        dynamic data,
        CancelToken? cancelToken,
        Options? options,
        required T Function(dynamic) fromJson,
      }) =>
      request(
        path:        path,
        method:      'POST',
        data:        data,
        cancelToken: cancelToken,
        options:     options,
        fromJson:    fromJson,
      );

  // ─── Error mapping ────────────────────────────────────────────────────────

  ApiException _mapDioError(DioException e) {
    // Bare DioException with no response and no error object = the interceptor
    // called handler.next(DioException(...)) after a failed refresh → session ended.
    if (e.response == null &&
        e.type  == DioExceptionType.unknown &&
        e.error == null) {
      return ApiException(
        message: 'Session ended. Please log in again.',
        type:    ApiErrorType.unauthorized,
      );
    }

    if (e.response != null) {
      final status  = e.response!.statusCode;
      final body    = e.response!.data;
      final message = body is Map ? body['message'] as String? : null;

      if (status == 401 || status == 403) {
        return ApiException(
          message:    message ?? 'Session expired',
          type:       ApiErrorType.unauthorized,
          statusCode: status,
        );
      }

      return ApiException(
        message:    message ?? 'Server error ($status)',
        type:       ApiErrorType.server,
        statusCode: status,
      );
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException(message: 'Request timed out',       type: ApiErrorType.timeout);
      case DioExceptionType.connectionError:
        return ApiException(message: 'No internet connection',  type: ApiErrorType.network);
      default:
        return ApiException(
          message: e.message ?? 'An unexpected error occurred',
          type:    ApiErrorType.unknown,
        );
    }
  }
}