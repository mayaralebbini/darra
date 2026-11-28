import 'dart:typed_data';

/// Contract-page photographs attached to a rental contract revision.
///
/// The backend is authoritative for validation; the client-side rules here
/// only give the landlord immediate feedback before uploading.
abstract final class RentalContractAttachmentRules {
  static const int maxCount = 5;
  static const int maxFileSizeBytes = 5 * 1024 * 1024;

  static const List<String> allowedMimeTypes = <String>[
    'image/jpeg',
    'image/png',
    'image/webp',
  ];
}

enum RentalAttachmentEditMode {
  draftRevision,
  nextRevisionStaging,
  lockedForReview,
  readOnly;

  static RentalAttachmentEditMode parse(Object? value) {
    return switch (value) {
      'DRAFT_REVISION' => RentalAttachmentEditMode.draftRevision,
      'NEXT_REVISION_STAGING' => RentalAttachmentEditMode.nextRevisionStaging,
      'LOCKED_FOR_REVIEW' => RentalAttachmentEditMode.lockedForReview,
      _ => RentalAttachmentEditMode.readOnly,
    };
  }

  bool get canEdit =>
      this == RentalAttachmentEditMode.draftRevision ||
      this == RentalAttachmentEditMode.nextRevisionStaging;
}

/// Server metadata for one attached page. Storage details are never exposed.
class RentalContractAttachment {
  const RentalContractAttachment({
    required this.attachmentId,
    required this.revisionNumber,
    required this.pageNumber,
    required this.originalFilename,
    required this.mimeType,
    required this.sizeBytes,
    required this.width,
    required this.height,
    required this.uploadedAt,
  });

  final String attachmentId;

  /// Null for a landlord-only staged page of the next revision.
  final int? revisionNumber;
  final int pageNumber;
  final String originalFilename;
  final String mimeType;
  final int sizeBytes;
  final int width;
  final int height;
  final DateTime uploadedAt;

  static RentalContractAttachment fromJson(Map<String, dynamic> json) {
    final Object? id = json['attachmentId'];
    final Object? page = json['pageNumber'];
    final Object? uploadedAt = json['uploadedAt'];

    if (id is! String || id.trim().isEmpty || page is! int || page < 1) {
      throw const FormatException('Invalid rental contract attachment.');
    }

    final DateTime? parsedUploadedAt = uploadedAt is String
        ? DateTime.tryParse(uploadedAt)
        : null;

    if (parsedUploadedAt == null) {
      throw const FormatException('Invalid rental attachment timestamp.');
    }

    final Object? revision = json['revisionNumber'];

    return RentalContractAttachment(
      attachmentId: id,
      revisionNumber: revision is int ? revision : null,
      pageNumber: page,
      originalFilename: json['originalFilename'] is String
          ? json['originalFilename'] as String
          : '',
      mimeType: json['mimeType'] is String ? json['mimeType'] as String : '',
      sizeBytes: json['sizeBytes'] is int ? json['sizeBytes'] as int : 0,
      width: json['width'] is int ? json['width'] as int : 0,
      height: json['height'] is int ? json['height'] as int : 0,
      uploadedAt: parsedUploadedAt,
    );
  }

  /// Tolerant list decoder: an absent field (older backend) means no pages.
  static List<RentalContractAttachment> listFromJson(Object? value) {
    if (value == null) {
      return const <RentalContractAttachment>[];
    }

    if (value is! List) {
      throw const FormatException('Invalid rental contract attachments.');
    }

    final List<RentalContractAttachment> pages = value
        .map((Object? item) {
          if (item is! Map) {
            throw const FormatException('Invalid rental contract attachment.');
          }

          return fromJson(Map<String, dynamic>.from(item));
        })
        .toList(growable: false);

    return List<RentalContractAttachment>.unmodifiable(
      <RentalContractAttachment>[...pages]
        ..sort((a, b) => a.pageNumber.compareTo(b.pageNumber)),
    );
  }
}

class RentalContractAttachmentList {
  const RentalContractAttachmentList({
    required this.contractId,
    required this.revisionNumber,
    required this.editMode,
    required this.attachments,
    required this.stagedAttachments,
  });

  final String contractId;
  final int revisionNumber;
  final RentalAttachmentEditMode editMode;
  final List<RentalContractAttachment> attachments;
  final List<RentalContractAttachment> stagedAttachments;

  static RentalContractAttachmentList fromJson(Map<String, dynamic> json) {
    final Object? contractId = json['contractId'];
    final Object? revisionNumber = json['revisionNumber'];

    if (contractId is! String || revisionNumber is! int) {
      throw const FormatException('Invalid rental attachment list.');
    }

    return RentalContractAttachmentList(
      contractId: contractId,
      revisionNumber: revisionNumber,
      editMode: RentalAttachmentEditMode.parse(json['editMode']),
      attachments: RentalContractAttachment.listFromJson(json['attachments']),
      stagedAttachments: RentalContractAttachment.listFromJson(
        json['stagedAttachments'],
      ),
    );
  }
}

enum PickedContractImageProblem { tooLarge, unsupported, heic, empty }

/// A photo chosen on the device but not necessarily uploaded yet.
class PickedContractImage {
  const PickedContractImage({
    required this.bytes,
    required this.filename,
    required this.mimeType,
  });

  final Uint8List bytes;
  final String filename;
  final String mimeType;

  int get sizeBytes => bytes.length;
}

typedef PickedContractImageCheck = ({
  PickedContractImage? image,
  PickedContractImageProblem? problem,
});

/// Detects the real image type from the file signature (not the extension)
/// so unsupported or HEIC photos are explained before any upload.
PickedContractImageCheck checkPickedContractImage(
  Uint8List bytes,
  String filename,
) {
  if (bytes.isEmpty) {
    return (image: null, problem: PickedContractImageProblem.empty);
  }

  final String? mimeType = detectContractImageMimeType(bytes);

  if (mimeType == null) {
    final bool heic =
        _isHeif(bytes) ||
        RegExp(r'\.(heic|heif)$', caseSensitive: false).hasMatch(filename);

    return (
      image: null,
      problem: heic
          ? PickedContractImageProblem.heic
          : PickedContractImageProblem.unsupported,
    );
  }

  if (bytes.length > RentalContractAttachmentRules.maxFileSizeBytes) {
    return (image: null, problem: PickedContractImageProblem.tooLarge);
  }

  final String safeName = filename.split(RegExp(r'[\\/]')).last.trim();

  return (
    image: PickedContractImage(
      bytes: bytes,
      filename: safeName.isEmpty ? 'contract-page' : safeName,
      mimeType: mimeType,
    ),
    problem: null,
  );
}

String? detectContractImageMimeType(Uint8List bytes) {
  if (bytes.length >= 3 &&
      bytes[0] == 0xff &&
      bytes[1] == 0xd8 &&
      bytes[2] == 0xff) {
    return 'image/jpeg';
  }

  if (bytes.length >= 8 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4e &&
      bytes[3] == 0x47 &&
      bytes[4] == 0x0d &&
      bytes[5] == 0x0a &&
      bytes[6] == 0x1a &&
      bytes[7] == 0x0a) {
    return 'image/png';
  }

  if (bytes.length >= 12 &&
      String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' &&
      String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP') {
    return 'image/webp';
  }

  return null;
}

bool _isHeif(Uint8List bytes) {
  if (bytes.length < 12 ||
      String.fromCharCodes(bytes.sublist(4, 8)) != 'ftyp') {
    return false;
  }

  const Set<String> brands = <String>{
    'heic',
    'heix',
    'hevc',
    'hevx',
    'heim',
    'heis',
    'mif1',
    'msf1',
  };

  return brands.contains(String.fromCharCodes(bytes.sublist(8, 12)));
}
