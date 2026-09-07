import 'package:dio/dio.dart';
import 'package:biz_homecare_technician/core/network/secureStorage/token_response.dart';
import 'package:biz_homecare_technician/core/network/secureStorage/token_storage.dart';
import '../../utils/session_manager.dart';
import '../navigation_service/navigation_service.dart';
import 'api_exception.dart';
import 'api_result.dart';

class AuthInterceptor extends Interceptor {
  final Dio _dio;

  /// Guards against concurrent refresh races.
  bool _isRefreshing = false;

  /// Requests that arrived while a refresh was already in-flight.
  /// Drained (retried or rejected) once the refresh settles.
  final List<_PendingRequest> _pendingRequests = [];

  AuthInterceptor(this._dio);

  // ─── Public / unauthenticated endpoints ───────────────────────────────────
  // These never receive an Authorization header and are never intercepted
  // for token refresh.

  static const _publicPaths = {
    'authentication/v1/api_login',
    'authentication/v1/api_verifyOTP',
    'clientauthentication/v1/api_generateaccesstoken',
  };

  bool _isPublic(String path) => _publicPaths.any(path.contains);

  // ─── onRequest ────────────────────────────────────────────────────────────

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (_isPublic(options.path)) {
      return handler.next(options);
    }

    final token = await TokenStorage.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  // ─── onError ──────────────────────────────────────────────────────────────

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final statusCode = err.response?.statusCode;
    final path      = err.requestOptions.path;

    // 1. Refresh endpoint itself failed → session is dead, logout immediately.
      if (path.contains('clientauthentication/v1/api_generateaccesstoken')) {
      await _logout();
      return handler.next(err);
    }

    // 2. Login endpoint errors → surface a clean message, never refresh.
    if (path.contains('authentication/v1/api_login')) {
      return handler.next(
        err.copyWith(
          message: statusCode == 404
              ? 'Account not found'
              : 'Invalid credentials',
        ),
      );
    }

    // 3. Only 401 / 403 should trigger a refresh.
    //    Everything else (404, 500, network errors …) is passed straight
    //    through — including responses that arrive while _isRefreshing is
    //    true.  This is the fix for the 404→null-error loop.
    if (statusCode != 401 && statusCode != 403) {
      return handler.next(err);
    }

    // 4. A refresh is already running — park this request and wait.
    if (_isRefreshing) {
      _pendingRequests.add(_PendingRequest(err.requestOptions, handler));
      return;
    }

    // 5. Start a fresh refresh cycle.
    await _refreshAndRetry(err.requestOptions, handler);
  }

  // ─── Refresh & retry ──────────────────────────────────────────────────────

  Future<void> _refreshAndRetry(
      RequestOptions         options,
      ErrorInterceptorHandler handler,
      ) async {
    _isRefreshing = true;

    try {
      // Always use the ORIGINAL login refresh token — never the access token.
      final loginRefreshToken = await TokenStorage.getRefreshToken();

      if (loginRefreshToken == null) {
        await _logout();
        handler.next(DioException(requestOptions: options));
        _resolvePending(success: false);
        return;
      }

      final result = await _doRefresh(loginRefreshToken);

      switch (result) {
        case ApiSuccess(:final data):
        // Persist only the new access token.
        // The login refresh token stays unchanged in secure storage.
          await TokenStorage.updateAccessToken(data.data);

          // Retry the original failed request with the new access token.
          final retryResponse = await _dio.fetch(
            options.copyWith(
              headers: {
                ...options.headers,
                'Authorization': 'Bearer ${data.data}',
              },
            ),
          );
          handler.resolve(retryResponse);

          // Replay any queued requests with the same new token.
          _resolvePending(success: true, newToken: data.data);

        case ApiFailure():
          await _logout();
          handler.next(DioException(requestOptions: options));
          _resolvePending(success: false);
      }
    } catch (_) {
      await _logout();
      handler.next(DioException(requestOptions: options));
      _resolvePending(success: false);
    } finally {
      // Always reset the flag so the next 401 starts a fresh cycle.
      _isRefreshing = false;
    }
  }

  // ─── Drain pending queue ───────────────────────────────────────────────────

  void _resolvePending({required bool success, String? newToken}) {
    // Snapshot + clear before iterating to avoid re-entrant mutations.
    final snapshot = List<_PendingRequest>.from(_pendingRequests);
    _pendingRequests.clear();

    for (final pending in snapshot) {
      if (success && newToken != null) {
        _dio
            .fetch(
          pending.options.copyWith(
            headers: {
              ...pending.options.headers,
              'Authorization': 'Bearer $newToken',
            },
          ),
        )
            .then(
          pending.handler.resolve,
          onError: (_) => pending.handler.next(
            DioException(requestOptions: pending.options),
          ),
        );
      } else {
        pending.handler.next(DioException(requestOptions: pending.options));
      }
    }
  }

  // ─── Call the refresh endpoint ─────────────────────────────────────────────
  // Uses the original login refresh token every time.

  Future<ApiResult<RefreshTokenResponse>> _doRefresh(
      String loginRefreshToken,
      ) async {
    try {
      final response = await _dio.post(
        'clientauthentication/v1/api_generateaccesstoken',
        data: {'refresh_token': loginRefreshToken},
        // Explicitly clear Authorization so the interceptor's onRequest
        // doesn't add a (possibly expired) access token to this call.
        options: Options(headers: {'Authorization': ''}),
      );
      return ApiSuccess(RefreshTokenResponse.fromJson(response.data));
    } on DioException catch (e) {
      return ApiFailure(
        ApiException(
          message: e.response?.data?['message'] ?? 'Session expired',
          type:    ApiErrorType.unauthorized,
          statusCode: e.response?.statusCode,
        ),
      );
    }
  }

  // ─── Logout ────────────────────────────────────────────────────────────────

  Future<void> _logout() async {
    await TokenStorage.clear();
    SessionManager().isLogin = false;
    NavigationService.logoutUser();
  }
}

// ─── Internal model ───────────────────────────────────────────────────────────

class _PendingRequest {
  const _PendingRequest(this.options, this.handler);
  final RequestOptions         options;
  final ErrorInterceptorHandler handler;
}