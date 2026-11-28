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
  }) {
    return request<T>(
      path,
      method: 'POST',
      data: data,
      queryParameters: queryParameters,
      headers: headers,
      decodeData: decodeData,
    );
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
  }) async {
    try {
      final Response<Object?> response = await _dio.request<Object?>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(method: method, headers: headers),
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
