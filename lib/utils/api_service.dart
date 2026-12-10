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

/// Common Dio API client matching Rbs_marketing_backend ApiResponse envelope & JWT refresh flow.
class ApiService {
  ApiService({String? baseUrl})
    : _dio = Dio(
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
          if (_accessToken != null && _accessToken!.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $_accessToken';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final status = error.response?.statusCode;
          final alreadyRetried = error.requestOptions.extra['_retried'] == true;
          if (status == 401 &&
              !alreadyRetried &&
              _refreshToken != null &&
              _refreshToken!.isNotEmpty &&
              error.requestOptions.path != ApiConstants.authRefresh) {
            final refreshed = await _tryRefreshToken();
            if (refreshed) {
              final opts = error.requestOptions;
              opts.extra['_retried'] = true;
              opts.headers['Authorization'] = 'Bearer $_accessToken';
              try {
                final retryRes = await _dio.fetch<dynamic>(opts);
                handler.resolve(retryRes);
                return;
              } catch (_) {}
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

  Future<bool> _tryRefreshToken() async {
    try {
      final res = await _dio.post<dynamic>(
        ApiConstants.authRefresh,
        data: {'refreshToken': _refreshToken},
      );
      final data = unwrapResponse(res);
      if (data is Map<String, dynamic>) {
        _accessToken = data['accessToken']?.toString();
        _refreshToken = data['refreshToken']?.toString() ?? _refreshToken;
        return _accessToken != null && _accessToken!.isNotEmpty;
      }
    } catch (_) {}
    return false;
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
      final formData = FormData.fromMap({
        ...?fields,
        fileField: MultipartFile.fromBytes(bytes, filename: filename),
      });
      final res = await _dio.post<dynamic>(
        path,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      return unwrapResponse(res);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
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
