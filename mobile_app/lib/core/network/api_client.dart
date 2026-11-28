import 'dart:convert';
import 'dart:typed_data';

import 'package:darra_app/core/localization/l10n.dart';
import 'package:dio/dio.dart';

import 'api_envelope.dart';
import 'api_failure.dart';

class ApiClient {
  const ApiClient(this._dio);

  final Dio _dio;

  Future<ApiSuccessEnvelope<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    required ApiDataDecoder<T> decodeData,
  }) {
    return request<T>(
      path,
      method: 'GET',
      queryParameters: queryParameters,
      headers: headers,
      decodeData: decodeData,
    );
  }

  Future<ApiSuccessEnvelope<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    required ApiDataDecoder<T> decodeData,
    ProgressCallback? onSendProgress,
  }) {
    return request<T>(
      path,
      method: 'POST',
      data: data,
      queryParameters: queryParameters,
      headers: headers,
      decodeData: decodeData,
      onSendProgress: onSendProgress,
    );
  }

  /// Downloads a binary resource (for example a protected contract image)
  /// through the authenticated client. Error bodies are still decoded as the
  /// standard JSON error envelope.
  Future<Uint8List> getBytes(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final Response<List<int>> response = await _dio.get<List<int>>(
        path,
        queryParameters: queryParameters,
        options: Options(responseType: ResponseType.bytes),
      );

      final List<int>? bytes = response.data;

      if (bytes == null || bytes.isEmpty) {
        throw ApiFailure.invalidResponse();
      }

      return Uint8List.fromList(bytes);
    } on DioException catch (exception) {
      throw ApiFailure.fromDioException(_decodeBinaryErrorBody(exception));
    } on ApiFailure {
      rethrow;
    } catch (_) {
      throw ApiFailure(
        type: ApiFailureType.unknown,
        code: 'REQUEST_FAILED',
        message: L10n.current.errorRequestNotCompletedRetry,
      );
    }
  }

  DioException _decodeBinaryErrorBody(DioException exception) {
    final Response<dynamic>? response = exception.response;
    final Object? data = response?.data;

    if (response == null || data is! List<int>) {
      return exception;
    }

    try {
      final Object? decoded = jsonDecode(utf8.decode(data));

      return exception.copyWith(
        response: Response<dynamic>(
          requestOptions: response.requestOptions,
          statusCode: response.statusCode,
          statusMessage: response.statusMessage,
          headers: response.headers,
          data: decoded,
        ),
      );
    } catch (_) {
      return exception;
    }
  }

  Future<ApiSuccessEnvelope<T>> patch<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    required ApiDataDecoder<T> decodeData,
  }) {
    return request<T>(
      path,
      method: 'PATCH',
      data: data,
      queryParameters: queryParameters,
      headers: headers,
      decodeData: decodeData,
    );
  }

  Future<ApiSuccessEnvelope<T>> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    required ApiDataDecoder<T> decodeData,
  }) {
    return request<T>(
      path,
      method: 'PUT',
      data: data,
      queryParameters: queryParameters,
      headers: headers,
      decodeData: decodeData,
    );
  }

  Future<ApiSuccessEnvelope<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    required ApiDataDecoder<T> decodeData,
  }) {
    return request<T>(
      path,
      method: 'DELETE',
      data: data,
      queryParameters: queryParameters,
      headers: headers,
      decodeData: decodeData,
    );
  }

  Future<ApiSuccessEnvelope<T>> request<T>(
    String path, {
    required String method,
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    required ApiDataDecoder<T> decodeData,
    ProgressCallback? onSendProgress,
  }) async {
    try {
      final Response<Object?> response = await _dio.request<Object?>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(method: method, headers: headers),
        onSendProgress: onSendProgress,
      );

      return ApiSuccessEnvelope<T>.fromJson(
        response.data,
        decodeData: decodeData,
      );
    } on DioException catch (exception) {
      throw ApiFailure.fromDioException(exception);
    } on FormatException {
      throw ApiFailure.invalidResponse();
    } on ApiFailure {
      rethrow;
    } catch (_) {
      throw ApiFailure(
        type: ApiFailureType.unknown,
        code: 'REQUEST_FAILED',
        message: L10n.current.errorRequestNotCompletedRetry,
      );
    }
  }
}
