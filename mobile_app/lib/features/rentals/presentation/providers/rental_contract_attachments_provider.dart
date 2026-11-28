import 'dart:async';
import 'dart:typed_data';

import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/auth/presentation/providers/authenticated_api_provider.dart';
import 'package:darra_app/features/rentals/data/rental_attachments_repository.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_attachment_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

// ---------------------------------------------------------------------------
// Infrastructure providers
// ---------------------------------------------------------------------------

final Provider<RentalAttachmentsRepository>
rentalAttachmentsRepositoryProvider = Provider<RentalAttachmentsRepository>((
  Ref ref,
) {
  return DioRentalAttachmentsRepository(
    ref.watch(authenticatedApiClientProvider),
  );
});

/// Raw file chosen through the platform picker.
class PickedContractImageFile {
  const PickedContractImageFile({required this.bytes, required this.name});

  final Uint8List bytes;
  final String name;
}

/// Platform image selection, abstracted so widget tests can fake it.
abstract interface class ContractImagePicker {
  Future<List<PickedContractImageFile>> pickFromGallery({required int limit});

  Future<PickedContractImageFile?> takePhoto();
}

class ImagePickerContractImagePicker implements ContractImagePicker {
  ImagePickerContractImagePicker([ImagePicker? picker])
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  // Re-encoding through image_picker keeps uploads small and converts most
  // HEIC camera photos to JPEG; remaining HEIC files get a clear message.
  static const double _maxDimension = 2560;
  static const int _quality = 85;

  @override
  Future<List<PickedContractImageFile>> pickFromGallery({
    required int limit,
  }) async {
    if (limit <= 0) {
      return const <PickedContractImageFile>[];
    }

    final List<XFile> files;

    if (limit == 1) {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: _maxDimension,
        maxHeight: _maxDimension,
        imageQuality: _quality,
      );
      files = file == null ? const <XFile>[] : <XFile>[file];
    } else {
      files = await _picker.pickMultiImage(
        maxWidth: _maxDimension,
        maxHeight: _maxDimension,
        imageQuality: _quality,
        limit: limit,
      );
    }

    return <PickedContractImageFile>[
      for (final XFile file in files.take(limit))
        PickedContractImageFile(
          bytes: await file.readAsBytes(),
          name: file.name,
        ),
    ];
  }

  @override
  Future<PickedContractImageFile?> takePhoto() async {
    final XFile? file = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: _maxDimension,
      maxHeight: _maxDimension,
      imageQuality: _quality,
    );

    if (file == null) {
      return null;
    }

    return PickedContractImageFile(
      bytes: await file.readAsBytes(),
      name: file.name,
    );
  }
}

final Provider<ContractImagePicker> contractImagePickerProvider =
    Provider<ContractImagePicker>((Ref ref) {
      return ImagePickerContractImagePicker();
    });

typedef RentalAttachmentImageKey = ({String contractId, String attachmentId});

/// Authorized image bytes. Attachments are immutable per ID, so results are
/// cached briefly after the last listener leaves. The cache is dropped on
/// logout (see `resetUserScopedState`).
final rentalAttachmentImageProvider = FutureProvider.autoDispose
    .family<Uint8List, RentalAttachmentImageKey>(
      (Ref ref, RentalAttachmentImageKey key) async {
        final link = ref.keepAlive();
        Timer? timer;

        ref.onCancel(() {
          timer = Timer(const Duration(minutes: 2), link.close);
        });
        ref.onResume(() => timer?.cancel());
        ref.onDispose(() => timer?.cancel());

        try {
          return await ref
              .read(rentalAttachmentsRepositoryProvider)
              .getAttachmentContent(key.contractId, key.attachmentId);
        } catch (_) {
          // Never keep failures cached; a retry must hit the network again.
          link.close();
          rethrow;
        }
      },
      // Failures surface immediately with an explicit Retry action instead of
      // silent background retries (which would also hide permission errors).
      retry: (int retryCount, Object error) => null,
    );

// ---------------------------------------------------------------------------
// Shared item model and upload routine
// ---------------------------------------------------------------------------

enum ContractImageUploadStatus { pending, uploading, uploaded, failed }

/// One page in an editable attachment list: either already stored on the
/// server ([remote]) or picked on the device and waiting to upload.
class ContractImageItem {
  const ContractImageItem({
    required this.localId,
    required this.status,
    this.remote,
    this.local,
    this.idempotencyKey,
    this.progress = 0,
    this.errorMessage,
    this.isNew = false,
  });

  factory ContractImageItem.fromRemote(RentalContractAttachment attachment) {
    return ContractImageItem(
      localId: 'remote-${attachment.attachmentId}',
      status: ContractImageUploadStatus.uploaded,
      remote: attachment,
      progress: 1,
    );
  }

  final String localId;
  final ContractImageUploadStatus status;
  final RentalContractAttachment? remote;
  final PickedContractImage? local;

  /// Stable per picked image so retries never create duplicates.
  final String? idempotencyKey;
  final double progress;
  final String? errorMessage;

  /// True for pages added in the current editing session.
  final bool isNew;

  String? get attachmentId => remote?.attachmentId;

  bool get isUploaded => remote != null;

  bool get needsUpload =>
      remote == null &&
      local != null &&
      (status == ContractImageUploadStatus.pending ||
          status == ContractImageUploadStatus.failed);

  ContractImageItem copyWith({
    ContractImageUploadStatus? status,
    RentalContractAttachment? remote,
    double? progress,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ContractImageItem(
      localId: localId,
      status: status ?? this.status,
      remote: remote ?? this.remote,
      local: local,
      idempotencyKey: idempotencyKey,
      progress: progress ?? this.progress,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isNew: isNew,
    );
  }
}

int _sequence = 0;

String _nextLocalId() {
  _sequence += 1;
  return 'local-${DateTime.now().microsecondsSinceEpoch}-$_sequence';
}

String _nextIdempotencyKey() {
  _sequence += 1;
  return 'rental-attachment-${DateTime.now().microsecondsSinceEpoch}-$_sequence';
}

ContractImageItem _itemFromPicked(PickedContractImage image) {
  return ContractImageItem(
    localId: _nextLocalId(),
    status: ContractImageUploadStatus.pending,
    local: image,
    idempotencyKey: _nextIdempotencyKey(),
    isNew: true,
  );
}

/// Validates picked files for a contract that already exists and returns
/// upload-ready items plus localized problems for rejected files.
({List<ContractImageItem> items, List<String> problems})
prepareContractImageItems(
  List<PickedContractImageFile> files, {
  required int remainingSlots,
}) {
  final List<ContractImageItem> items = <ContractImageItem>[];
  final Set<String> problems = <String>{};

  for (final PickedContractImageFile file in files) {
    if (items.length >= remainingSlots) {
      problems.add(L10n.current.contractAttachmentsLimitReached);
      break;
    }

    final PickedContractImageCheck check = checkPickedContractImage(
      file.bytes,
      file.name,
    );

    if (check.image == null) {
      problems.add(contractAttachmentProblemMessage(check.problem!));
    } else {
      items.add(_itemFromPicked(check.image!));
    }
  }

  return (items: items, problems: problems.toList(growable: false));
}

String contractAttachmentProblemMessage(PickedContractImageProblem problem) {
  final AppLocalizations l10n = L10n.current;

  return switch (problem) {
    PickedContractImageProblem.tooLarge => l10n.contractAttachmentsTooLarge,
    PickedContractImageProblem.heic => l10n.contractAttachmentsHeic,
    PickedContractImageProblem.unsupported ||
    PickedContractImageProblem.empty => l10n.contractAttachmentsUnsupported,
  };
}

/// Maps backend attachment error codes to localized messages.
String contractAttachmentErrorMessage(Object error) {
  final AppLocalizations l10n = L10n.current;

  if (error is! ApiFailure) {
    return l10n.contractAttachmentsUploadFailed;
  }

  return switch (error.code) {
    'RENTAL_ATTACHMENT_TOO_LARGE' => l10n.contractAttachmentsTooLarge,
    'RENTAL_ATTACHMENT_UNSUPPORTED_TYPE' ||
    'RENTAL_ATTACHMENT_INVALID_IMAGE' => l10n.contractAttachmentsUnsupported,
    'RENTAL_ATTACHMENT_HEIC_UNSUPPORTED' => l10n.contractAttachmentsHeic,
    'RENTAL_ATTACHMENT_LIMIT_REACHED' => l10n.contractAttachmentsLimitReached,
    'RENTAL_ATTACHMENT_DUPLICATE' => l10n.contractAttachmentsDuplicate,
    'RENTAL_ATTACHMENT_FORBIDDEN' => l10n.contractAttachmentsNoPermission,
    'RENTAL_ATTACHMENTS_READ_ONLY' => l10n.contractAttachmentsReadOnly,
    'RENTAL_ATTACHMENTS_LOCKED_FOR_REVIEW' =>
      l10n.contractAttachmentsLockedForReview,
    'RENTAL_REVISION_CONFLICT' ||
    'RENTAL_ATTACHMENT_SET_CONFLICT' => l10n.contractAttachmentsNewerRevision,
    _ =>
      error.type == ApiFailureType.forbidden
          ? l10n.contractAttachmentsNoPermission
          : l10n.contractAttachmentsUploadFailed,
  };
}

/// Uploads [items] that still need it, one at a time, reporting progress
/// through [onUpdate]. Returns true when every page is on the server.
Future<bool> _uploadSequentially({
  required RentalAttachmentsRepository repository,
  required String contractId,
  required List<ContractImageItem> Function() readItems,
  required void Function(ContractImageItem item) onUpdate,
}) async {
  for (final ContractImageItem item in readItems()) {
    if (!item.needsUpload) {
      continue;
    }

    onUpdate(
      item.copyWith(
        status: ContractImageUploadStatus.uploading,
        progress: 0,
        clearError: true,
      ),
    );

    try {
      final RentalContractAttachment uploaded = await repository
          .uploadAttachment(
            contractId,
            image: item.local!,
            idempotencyKey: item.idempotencyKey!,
            onProgress: (double progress) {
              onUpdate(
                item.copyWith(
                  status: ContractImageUploadStatus.uploading,
                  progress: progress,
                  clearError: true,
                ),
              );
            },
          );

      onUpdate(
        item.copyWith(
          status: ContractImageUploadStatus.uploaded,
          remote: uploaded,
          progress: 1,
          clearError: true,
        ),
      );
    } catch (error) {
      onUpdate(
        item.copyWith(
          status: ContractImageUploadStatus.failed,
          errorMessage: contractAttachmentErrorMessage(error),
        ),
      );
    }
  }

  return readItems().every((ContractImageItem item) => item.isUploaded);
}

// ---------------------------------------------------------------------------
// Create / Edit form draft (RNT-02 "Contract Attachments")
// ---------------------------------------------------------------------------

class RentalContractAttachmentsDraftState {
  const RentalContractAttachmentsDraftState({
    required this.contextKey,
    required this.items,
    this.isUploading = false,
  });

  const RentalContractAttachmentsDraftState.empty()
    : contextKey = null,
      items = const <ContractImageItem>[],
      isUploading = false;

  /// `create` for a new contract or the contract ID being revised.
  final String? contextKey;
  final List<ContractImageItem> items;
  final bool isUploading;

  int get remainingSlots =>
      RentalContractAttachmentRules.maxCount - items.length;

  bool get hasFailures => items.any(
    (ContractImageItem item) => item.status == ContractImageUploadStatus.failed,
  );

  /// Ordered IDs of the final page set; null until every page is uploaded.
  List<String>? get orderedAttachmentIds {
    if (!items.every((ContractImageItem item) => item.isUploaded)) {
      return null;
    }

    return items
        .map((ContractImageItem item) => item.attachmentId!)
        .toList(growable: false);
  }

  RentalContractAttachmentsDraftState copyWith({
    List<ContractImageItem>? items,
    bool? isUploading,
  }) {
    return RentalContractAttachmentsDraftState(
      contextKey: contextKey,
      items: items ?? this.items,
      isUploading: isUploading ?? this.isUploading,
    );
  }
}

const String _createContextKey = 'create';

final rentalContractAttachmentsDraftProvider =
    NotifierProvider<
      RentalContractAttachmentsDraftNotifier,
      RentalContractAttachmentsDraftState
    >(RentalContractAttachmentsDraftNotifier.new);

class RentalContractAttachmentsDraftNotifier
    extends Notifier<RentalContractAttachmentsDraftState> {
  @override
  RentalContractAttachmentsDraftState build() {
    return const RentalContractAttachmentsDraftState.empty();
  }

  /// Keeps pages while moving between the create form and review screens.
  void ensureCreateSession() {
    if (state.contextKey == _createContextKey) {
      return;
    }

    state = const RentalContractAttachmentsDraftState(
      contextKey: _createContextKey,
      items: <ContractImageItem>[],
    );
  }

  /// Starts editing the pages of a returned contract: the pages of the
  /// returned revision followed by any previously staged uploads.
  void ensureEditSession(
    String contractId, {
    required List<RentalContractAttachment> revisionPages,
    required List<RentalContractAttachment> stagedPages,
  }) {
    if (state.contextKey == contractId) {
      return;
    }

    state = RentalContractAttachmentsDraftState(
      contextKey: contractId,
      items: <ContractImageItem>[
        ...revisionPages.map(ContractImageItem.fromRemote),
        ...stagedPages
            .take(
              (RentalContractAttachmentRules.maxCount - revisionPages.length)
                  .clamp(0, RentalContractAttachmentRules.maxCount),
            )
            .map(ContractImageItem.fromRemote),
      ],
    );
  }

  /// Validates and appends picked files. Returns localized problems that the
  /// caller should show to the user (empty when everything was accepted).
  List<String> addPicked(List<PickedContractImageFile> files) {
    final List<String> problems = <String>[];
    final List<ContractImageItem> items = <ContractImageItem>[...state.items];

    for (final PickedContractImageFile file in files) {
      if (items.length >= RentalContractAttachmentRules.maxCount) {
        problems.add(L10n.current.contractAttachmentsLimitReached);
        break;
      }

      final PickedContractImageCheck check = checkPickedContractImage(
        file.bytes,
        file.name,
      );

      if (check.image == null) {
        problems.add(contractAttachmentProblemMessage(check.problem!));
        continue;
      }

      items.add(_itemFromPicked(check.image!));
    }

    state = state.copyWith(items: items);

    return problems.toSet().toList(growable: false);
  }

  /// Replaces a page with a newly picked image at the same position.
  String? replace(String localId, PickedContractImageFile file) {
    final PickedContractImageCheck check = checkPickedContractImage(
      file.bytes,
      file.name,
    );

    if (check.image == null) {
      return contractAttachmentProblemMessage(check.problem!);
    }

    state = state.copyWith(
      items: <ContractImageItem>[
        for (final ContractImageItem item in state.items)
          item.localId == localId ? _itemFromPicked(check.image!) : item,
      ],
    );

    return null;
  }

  void remove(String localId) {
    if (state.isUploading) {
      return;
    }

    state = state.copyWith(
      items: state.items
          .where((ContractImageItem item) => item.localId != localId)
          .toList(growable: false),
    );
  }

  void move(String localId, int delta) {
    final List<ContractImageItem> items = <ContractImageItem>[...state.items];
    final int index = items.indexWhere(
      (ContractImageItem item) => item.localId == localId,
    );
    final int target = index + delta;

    if (index < 0 || target < 0 || target >= items.length) {
      return;
    }

    final ContractImageItem moved = items.removeAt(index);
    items.insert(target, moved);

    state = state.copyWith(items: items);
  }

  /// Uploads pages that are not on the server yet. Used before resubmitting
  /// a returned contract (pages are staged for the next revision).
  Future<bool> uploadPending(String contractId) async {
    if (state.isUploading) {
      return false;
    }

    state = state.copyWith(isUploading: true);

    try {
      return await _uploadSequentially(
        repository: ref.read(rentalAttachmentsRepositoryProvider),
        contractId: contractId,
        readItems: () => state.items,
        onUpdate: _replaceItem,
      );
    } finally {
      state = state.copyWith(isUploading: false);
    }
  }

  /// Picked pages for a brand-new contract, handed to the upload queue.
  List<ContractImageItem> takeItemsForNewContract() {
    final List<ContractImageItem> items = state.items;

    clear();

    return items;
  }

  void clear() {
    state = const RentalContractAttachmentsDraftState.empty();
  }

  void _replaceItem(ContractImageItem updated) {
    state = state.copyWith(
      items: <ContractImageItem>[
        for (final ContractImageItem item in state.items)
          item.localId == updated.localId ? updated : item,
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Post-create upload queue (contract already saved; uploads may be retried)
// ---------------------------------------------------------------------------

class RentalContractAttachmentUploadBatch {
  const RentalContractAttachmentUploadBatch({
    required this.items,
    required this.isRunning,
  });

  final List<ContractImageItem> items;
  final bool isRunning;

  int get uploadedCount =>
      items.where((ContractImageItem item) => item.isUploaded).length;

  bool get hasFailures => items.any(
    (ContractImageItem item) => item.status == ContractImageUploadStatus.failed,
  );

  bool get isComplete => uploadedCount == items.length;

  double get progress {
    if (items.isEmpty) {
      return 1;
    }

    final double total = items.fold<double>(
      0,
      (double sum, ContractImageItem item) =>
          sum + (item.isUploaded ? 1 : item.progress),
    );

    return total / items.length;
  }
}

final rentalContractAttachmentUploadsProvider =
    NotifierProvider<
      RentalContractAttachmentUploadsNotifier,
      Map<String, RentalContractAttachmentUploadBatch>
    >(RentalContractAttachmentUploadsNotifier.new);

class RentalContractAttachmentUploadsNotifier
    extends Notifier<Map<String, RentalContractAttachmentUploadBatch>> {
  @override
  Map<String, RentalContractAttachmentUploadBatch> build() {
    return const <String, RentalContractAttachmentUploadBatch>{};
  }

  /// Starts uploading pages for a contract that was just created. The
  /// contract itself is never re-created when an upload fails.
  Future<bool> start(String contractId, List<ContractImageItem> items) {
    if (items.isEmpty) {
      return Future<bool>.value(true);
    }

    _setBatch(
      contractId,
      RentalContractAttachmentUploadBatch(items: items, isRunning: false),
    );

    return retry(contractId);
  }

  Future<bool> retry(String contractId) async {
    final RentalContractAttachmentUploadBatch? batch = state[contractId];

    if (batch == null || batch.isRunning) {
      return false;
    }

    _setBatch(
      contractId,
      RentalContractAttachmentUploadBatch(items: batch.items, isRunning: true),
    );

    bool completed = false;

    try {
      completed = await _uploadSequentially(
        repository: ref.read(rentalAttachmentsRepositoryProvider),
        contractId: contractId,
        readItems: () =>
            state[contractId]?.items ?? const <ContractImageItem>[],
        onUpdate: (ContractImageItem updated) {
          final RentalContractAttachmentUploadBatch? current =
              state[contractId];

          if (current == null) {
            return;
          }

          _setBatch(
            contractId,
            RentalContractAttachmentUploadBatch(
              isRunning: true,
              items: <ContractImageItem>[
                for (final ContractImageItem item in current.items)
                  item.localId == updated.localId ? updated : item,
              ],
            ),
          );
        },
      );
    } finally {
      final RentalContractAttachmentUploadBatch? current = state[contractId];

      if (current != null) {
        _setBatch(
          contractId,
          RentalContractAttachmentUploadBatch(
            items: current.items,
            isRunning: false,
          ),
        );
      }
    }

    return completed;
  }

  void dismiss(String contractId) {
    final Map<String, RentalContractAttachmentUploadBatch> next =
        <String, RentalContractAttachmentUploadBatch>{...state}
          ..remove(contractId);

    state = next;
  }

  void _setBatch(String contractId, RentalContractAttachmentUploadBatch batch) {
    state = <String, RentalContractAttachmentUploadBatch>{
      ...state,
      contractId: batch,
    };
  }
}
