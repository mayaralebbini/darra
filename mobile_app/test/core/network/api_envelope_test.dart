import 'package:darra_app/core/network/api_envelope.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApiSuccessEnvelope', () {
    test('parses the DARRA success envelope', () {
      final ApiSuccessEnvelope<String> envelope =
          ApiSuccessEnvelope<String>.fromJson(
            <String, dynamic>{
              'success': true,
              'code': 'TEST_SUCCESS',
              'message': 'Operation completed.',
              'data': <String, dynamic>{'value': 'ready'},
            },
            decodeData: (Object? data) {
              final Map<String, dynamic> json = data! as Map<String, dynamic>;

              return json['value']! as String;
            },
          );

      expect(envelope.code, 'TEST_SUCCESS');
      expect(envelope.message, 'Operation completed.');
      expect(envelope.data, 'ready');
    });

    test('supports a null data payload when the decoder permits it', () {
      final ApiSuccessEnvelope<Object?> envelope =
          ApiSuccessEnvelope<Object?>.fromJson(<String, dynamic>{
            'success': true,
            'code': 'EMPTY_SUCCESS',
            'message': 'Operation completed.',
            'data': null,
          }, decodeData: (Object? data) => data);

      expect(envelope.data, isNull);
    });

    test('rejects a response that is not marked successful', () {
      expect(
        () => ApiSuccessEnvelope<Object?>.fromJson(<String, dynamic>{
          'success': false,
          'code': 'FAILED',
          'message': 'Failed.',
          'data': null,
        }, decodeData: (Object? data) => data),
        throwsFormatException,
      );
    });

    test('rejects a success response without data', () {
      expect(
        () => ApiSuccessEnvelope<Object?>.fromJson(<String, dynamic>{
          'success': true,
          'code': 'INVALID_SUCCESS',
          'message': 'Invalid.',
        }, decodeData: (Object? data) => data),
        throwsFormatException,
      );
    });
  });
}
