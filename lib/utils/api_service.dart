import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'api_constants.dart';

class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.errors = const [],
    this.isNetworkError = false,
  });

  final String message;
  final int? statusCode;
  final List<dynamic> errors;
  final bool isNetworkError;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class PaginatedResult<T> {
  const PaginatedResult({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
  });

  final List<T> items;
  final int total;
  final int page;
  final int limit;
}

enum _RefreshOutcome { refreshed, expired, failedNonAuth }

/// Common Dio API client matching Rbs_marketing_backend ApiResponse envelope & JWT refresh flow.
class ApiService {
  ApiService({String? baseUrl, Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: baseUrl ?? ApiConstants.baseUrl,
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 15),
              headers: const {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
              },
            ),
          ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final isAuthEndpoint =
              options.path == ApiConstants.authLogin ||
              options.path == ApiConstants.authRegister ||
              options.path == ApiConstants.authRefresh;
          if (!isAuthEndpoint &&
              _accessToken != null &&
              _accessToken!.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $_accessToken';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final status = error.response?.statusCode;
          final alreadyRetried = error.requestOptions.extra['_retried'] == true;
          final isAuthEndpoint =
              error.requestOptions.path == ApiConstants.authLogin ||
              error.requestOptions.path == ApiConstants.authRegister ||
              error.requestOptions.path == ApiConstants.authRefresh;

          if (status == 401 && !alreadyRetried && !isAuthEndpoint) {
            if (_refreshToken == null || _refreshToken!.isEmpty) {
              onAuthExpired?.call();
              handler.next(error);
              return;
            }
            final outcome = await _refreshTokenSafely();
            if (outcome == _RefreshOutcome.refreshed) {
              final opts = error.requestOptions;
              opts.extra['_retried'] = true;
              opts.headers['Authorization'] = 'Bearer $_accessToken';
              final rebuild = opts.extra['_rebuildData'];
              if (rebuild is FormData Function()) {
                opts.data = rebuild();
                opts.headers.remove(Headers.contentTypeHeader);
                opts.headers.remove('Content-Type');
                opts.headers.remove(Headers.contentLengthHeader);
              }
              try {
                final retryRes = await _dio.fetch<dynamic>(opts);
                handler.resolve(retryRes);
                return;
              } on DioException catch (retryErr) {
                if (retryErr.response?.statusCode == 401) {
                  onAuthExpired?.call();
                }
                handler.next(retryErr);
                return;
              } catch (_) {
                handler.next(error);
                return;
              }
            } else if (outcome == _RefreshOutcome.expired) {
              onAuthExpired?.call();
            }
          }
          handler.next(error);
        },
      ),
    );
    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          logPrint: (obj) => debugPrint('[API] $obj'),
        ),
      );
    }
  }

  final Dio _dio;
  String? _accessToken;
  String? _refreshToken;
  Future<_RefreshOutcome>? _refreshFuture;
  void Function(String accessToken, String? refreshToken)? onTokensUpdated;
  void Function()? onAuthExpired;

  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;

  void setTokens({String? accessToken, String? refreshToken}) {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
  }

  void clearTokens() {
    _accessToken = null;
    _refreshToken = null;
  }

  Future<_RefreshOutcome> _refreshTokenSafely() {
    return _refreshFuture ??= _tryRefreshToken().whenComplete(() {
      _refreshFuture = null;
    });
  }

  Future<_RefreshOutcome> _tryRefreshToken() async {
    try {
      final res = await _dio.post<dynamic>(
        ApiConstants.authRefresh,
        data: {'refreshToken': _refreshToken},
      );
      final data = unwrapResponse(res);
      if (data is Map<String, dynamic>) {
        _accessToken = data['accessToken']?.toString();
        _refreshToken = data['refreshToken']?.toString() ?? _refreshToken;
        final valid = _accessToken != null && _accessToken!.isNotEmpty;
        if (valid) {
          onTokensUpdated?.call(_accessToken!, _refreshToken);
          return _RefreshOutcome.refreshed;
        }
      }
      return _RefreshOutcome.expired;
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code == 401 || code == 403 || code == 400) {
        return _RefreshOutcome.expired;
      }
      return _RefreshOutcome.failedNonAuth;
    } catch (_) {
      return _RefreshOutcome.failedNonAuth;
    }
  }

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final res = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
      );
      return unwrapResponse(res);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<dynamic> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final res = await _dio.post<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
      );
      return unwrapResponse(res);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<dynamic> put(String path, {dynamic data}) async {
    try {
      final res = await _dio.put<dynamic>(path, data: data);
      return unwrapResponse(res);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<dynamic> delete(String path) async {
    try {
      final res = await _dio.delete<dynamic>(path);
      return unwrapResponse(res);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<dynamic> uploadMultipart(
    String path, {
    required String fileField,
    required Uint8List bytes,
    required String filename,
    Map<String, dynamic>? fields,
  }) async {
    try {
      final mediaType = _inferMediaType(filename);
      FormData buildFormData() => FormData.fromMap({
        ...?fields,
        fileField: MultipartFile.fromBytes(
          bytes,
          filename: filename,
          contentType: mediaType,
        ),
      });
      final res = await _dio.post<dynamic>(
        path,
        data: buildFormData(),
        options: Options(extra: {'_rebuildData': buildFormData}),
      );
      return unwrapResponse(res);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  DioMediaType? _inferMediaType(String filename) {
    final lower = filename.toLowerCase();
    if (lower.endsWith('.csv')) return DioMediaType('text', 'csv');
    if (lower.endsWith('.txt')) return DioMediaType('text', 'plain');
    if (lower.endsWith('.mp3') || lower.endsWith('.mpeg')) {
      return DioMediaType('audio', 'mpeg');
    }
    if (lower.endsWith('.wav')) return DioMediaType('audio', 'wav');
    if (lower.endsWith('.m4a') || lower.endsWith('.mp4')) {
      return DioMediaType('audio', 'mp4');
    }
    if (lower.endsWith('.ogg')) return DioMediaType('audio', 'ogg');
    if (lower.endsWith('.aac')) return DioMediaType('audio', 'aac');
    if (lower.endsWith('.webm')) return DioMediaType('audio', 'webm');
    return null;
  }

  dynamic unwrapResponse(Response<dynamic> response) {
    final body = response.data;
    if (body is Map<String, dynamic>) {
      if (body['success'] == false) {
        throw ApiException(
          message: body['message']?.toString() ?? 'Request failed',
          statusCode: body['statusCode'] as int? ?? response.statusCode,
          errors: (body['errors'] as List<dynamic>?) ?? const [],
        );
      }
      if (body.containsKey('data')) {
        return body['data'];
      }
    }
    return body;
  }

  ApiException _mapDioError(DioException e) {
    final body = e.response?.data;
    if (body is Map<String, dynamic> && body.containsKey('success')) {
      return ApiException(
        message: body['message']?.toString() ?? 'API error',
        statusCode: body['statusCode'] as int? ?? e.response?.statusCode,
        errors: (body['errors'] as List<dynamic>?) ?? const [],
        isNetworkError: false,
      );
    }
    return ApiException(
      message: e.message ?? 'Backend connection unavailable',
      statusCode: e.response?.statusCode,
      isNetworkError: true,
    );
  }
}
