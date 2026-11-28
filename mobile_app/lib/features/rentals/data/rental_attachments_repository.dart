import 'dart:typed_data';

import 'package:darra_app/core/network/api_client.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_attachment_models.dart';
import 'package:dio/dio.dart';

/// REST client for the protected rental contract image endpoints:
/// `/rentals/contracts/:contractId/attachments`.
abstract interface class RentalAttachmentsRepository {
  Future<RentalContractAttachmentList> listAttachments(
    String contractId, {
    int? revisionNumber,
  });

  Future<RentalContractAttachment> uploadAttachment(
    String contractId, {
    required PickedContractImage image,
    required String idempotencyKey,
    String? replaceAttachmentId,
    void Function(double progress)? onProgress,
  });

  Future<void> deleteAttachment(String contractId, String attachmentId);

  Future<void> reorderAttachments(
    String contractId,
    List<String> attachmentIds,
  );

  /// Image bytes, streamed through the backend after authorization.
  Future<Uint8List> getAttachmentContent(
    String contractId,
    String attachmentId,
  );
}

class DioRentalAttachmentsRepository implements RentalAttachmentsRepository {
  const DioRentalAttachmentsRepository(this._apiClient);

  final ApiClient _apiClient;

  String _base(String contractId) {
    final String id = contractId.trim();

    if (id.isEmpty) {
      throw const FormatException('A Rental Contract ID is required.');
    }

    return 'rentals/contracts/${Uri.encodeComponent(id)}/attachments';
  }

  @override
  Future<RentalContractAttachmentList> listAttachments(
    String contractId, {
    int? revisionNumber,
  }) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      _base(contractId),
      queryParameters: revisionNumber == null
          ? null
          : <String, dynamic>{'revisionNumber': '$revisionNumber'},
      decodeData: _requireObject,
    );

    if (response.code != 'RENTAL_ATTACHMENTS_LOADED') {
      throw const FormatException('Unexpected attachments response code.');
    }

    return RentalContractAttachmentList.fromJson(response.data);
  }

  @override
  Future<RentalContractAttachment> uploadAttachment(
    String contractId, {
    required PickedContractImage image,
    required String idempotencyKey,
    String? replaceAttachmentId,
    void Function(double progress)? onProgress,
  }) async {
    final String key = idempotencyKey.trim();

    if (key.isEmpty) {
      throw const FormatException('An Idempotency-Key is required.');
    }

    final List<String> mimeParts = image.mimeType.split('/');

    final FormData form = FormData.fromMap(<String, dynamic>{
      'replaceAttachmentId': ?replaceAttachmentId,
      'file': MultipartFile.fromBytes(
        image.bytes,
        filename: image.filename,
        contentType: DioMediaType(mimeParts.first, mimeParts.last),
      ),
    });

    final response = await _apiClient.post<Map<String, dynamic>>(
      _base(contractId),
      data: form,
      headers: <String, dynamic>{
        'Idempotency-Key': key,
        'Content-Type': 'multipart/form-data; boundary=${form.boundary}',
      },
      decodeData: _requireObject,
      onSendProgress: onProgress == null
          ? null
          : (int sent, int total) {
              if (total > 0) {
                onProgress((sent / total).clamp(0, 1).toDouble());
              }
            },
    );

    if (response.code != 'RENTAL_ATTACHMENT_UPLOADED') {
      throw const FormatException('Unexpected upload response code.');
    }

    return RentalContractAttachment.fromJson(response.data);
  }

  @override
  Future<void> deleteAttachment(String contractId, String attachmentId) async {
    final response = await _apiClient.delete<Object?>(
      '${_base(contractId)}/${Uri.encodeComponent(attachmentId.trim())}',
      decodeData: (Object? value) => value,
    );

    if (response.code != 'RENTAL_ATTACHMENT_REMOVED') {
      throw const FormatException('Unexpected delete response code.');
    }
  }

  @override
  Future<void> reorderAttachments(
    String contractId,
    List<String> attachmentIds,
  ) async {
    final response = await _apiClient.put<Object?>(
      '${_base(contractId)}/order',
      data: <String, dynamic>{'attachmentIds': attachmentIds},
      decodeData: (Object? value) => value,
    );

    if (response.code != 'RENTAL_ATTACHMENTS_REORDERED') {
      throw const FormatException('Unexpected reorder response code.');
    }
  }

  @override
  Future<Uint8List> getAttachmentContent(
    String contractId,
    String attachmentId,
  ) {
    return _apiClient.getBytes(
      '${_base(contractId)}/${Uri.encodeComponent(attachmentId.trim())}/content',
    );
  }
}

Map<String, dynamic> _requireObject(Object? value) {
  if (value is Map<String, dynamic>) {
    return value;
  }

  if (value is Map) {
    return Map<String, dynamic>.from(value);
  }

  throw const FormatException('Expected an object response.');
}
