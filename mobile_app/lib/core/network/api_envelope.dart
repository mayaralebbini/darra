typedef ApiDataDecoder<T> = T Function(Object? data);

class ApiSuccessEnvelope<T> {
  const ApiSuccessEnvelope({
    required this.code,
    required this.message,
    required this.data,
  });

  final String code;
  final String message;
  final T data;

  factory ApiSuccessEnvelope.fromJson(
    Object? json, {
    required ApiDataDecoder<T> decodeData,
  }) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException(
        'The API success response must be a JSON object.',
      );
    }

    if (json['success'] != true) {
      throw const FormatException(
        'The API response is not a successful response.',
      );
    }

    final Object? rawCode = json['code'];
    final Object? rawMessage = json['message'];

    if (rawCode is! String || rawCode.trim().isEmpty) {
      throw const FormatException(
        'The API success response has an invalid code.',
      );
    }

    if (rawMessage is! String || rawMessage.trim().isEmpty) {
      throw const FormatException(
        'The API success response has an invalid message.',
      );
    }

    if (!json.containsKey('data')) {
      throw const FormatException('The API success response is missing data.');
    }

    return ApiSuccessEnvelope<T>(
      code: rawCode.trim(),
      message: rawMessage.trim(),
      data: decodeData(json['data']),
    );
  }
}
