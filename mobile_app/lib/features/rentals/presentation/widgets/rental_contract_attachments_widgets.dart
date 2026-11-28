import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_attachment_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_attachments_provider.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_contract_attachment_viewer_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const double _thumbWidth = 84;
const double _thumbHeight = 112;

// ---------------------------------------------------------------------------
// Read-only gallery (tenant review, contract details)
// ---------------------------------------------------------------------------

/// "Attached Contract Images" section: ordered thumbnails that open the
/// full-screen viewer. Optional landlord management actions are shown only
/// when [onAdd] / [onRemove] are provided (draft contracts).
class RentalContractAttachmentsGallery extends StatelessWidget {
  const RentalContractAttachmentsGallery({
    required this.contractId,
    required this.attachments,
    this.footnote,
    this.onAdd,
    this.onRemove,
    this.busy = false,
    this.uploadStatus,
    super.key,
  });

  final String contractId;
  final List<RentalContractAttachment> attachments;
  final String? footnote;
  final VoidCallback? onAdd;
  final ValueChanged<RentalContractAttachment>? onRemove;
  final bool busy;
  final Widget? uploadStatus;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final AppLocalizations l10n = context.l10n;

    return Container(
      key: const Key('rental_contract_attachments_gallery'),
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.045),
            blurRadius: 13,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.contractAttachmentsAttachedTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Icon(
                Icons.photo_library_outlined,
                color: colors.primary.withValues(alpha: 0.65),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            attachments.isEmpty
                ? l10n.contractAttachmentsEmpty
                : l10n.contractAttachmentsPageCount(
                    attachments.length,
                    RentalContractAttachmentRules.maxCount,
                  ),
            key: const Key('rental_contract_attachments_count'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          if (attachments.isNotEmpty) ...<Widget>[
            const SizedBox(height: 14),
            SizedBox(
              height: _thumbHeight + 22,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: attachments.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (BuildContext context, int index) {
                  final RentalContractAttachment page = attachments[index];

                  return _Thumbnail(
                    key: Key('rental_contract_attachment_${page.attachmentId}'),
                    label: l10n.contractAttachmentsPage(index + 1),
                    image: RentalAttachmentImage(
                      imageKey: (
                        contractId: contractId,
                        attachmentId: page.attachmentId,
                      ),
                    ),
                    onTap: () => _openViewer(context, index),
                    onRemove: onRemove == null || busy
                        ? null
                        : () => onRemove!(page),
                  );
                },
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.contractAttachmentsTapToView,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
          if (uploadStatus != null) ...<Widget>[
            const SizedBox(height: 12),
            uploadStatus!,
          ],
          if (onAdd != null &&
              attachments.length <
                  RentalContractAttachmentRules.maxCount) ...<Widget>[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('rental_contract_attachments_add'),
              onPressed: busy ? null : onAdd,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: Text(l10n.contractAttachmentsAddImages),
            ),
          ],
          if (footnote != null) ...<Widget>[
            const SizedBox(height: 10),
            Text(
              footnote!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _openViewer(BuildContext context, int index) {
    RentalContractAttachmentViewerScreen.open(
      context,
      initialIndex: index,
      pages: <ContractAttachmentViewerPage>[
        for (final RentalContractAttachment page in attachments)
          ContractAttachmentViewerPage.remote((
            contractId: contractId,
            attachmentId: page.attachmentId,
          )),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Upload status for a just-created contract
// ---------------------------------------------------------------------------

class RentalContractAttachmentUploadStatusCard extends ConsumerWidget {
  const RentalContractAttachmentUploadStatusCard({
    required this.contractId,
    this.onCompleted,
    super.key,
  });

  final String contractId;
  final VoidCallback? onCompleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final RentalContractAttachmentUploadBatch? batch = ref.watch(
      rentalContractAttachmentUploadsProvider.select(
        (Map<String, RentalContractAttachmentUploadBatch> batches) =>
            batches[contractId],
      ),
    );

    if (batch == null || batch.items.isEmpty) {
      return const SizedBox.shrink();
    }

    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final AppLocalizations l10n = context.l10n;

    final String message;
    final Color tone;

    if (batch.isRunning) {
      message = l10n.contractAttachmentsUploading(
        batch.uploadedCount,
        batch.items.length,
      );
      tone = colors.primary;
    } else if (batch.isComplete) {
      message = l10n.contractAttachmentsUploadComplete;
      tone = colors.primary;
    } else {
      message = l10n.contractAttachmentsUploadSomeFailed;
      tone = colors.error;
    }

    final List<String> errors = batch.items
        .map((ContractImageItem item) => item.errorMessage)
        .whereType<String>()
        .toSet()
        .toList(growable: false);

    return Container(
      key: const Key('rental_contract_attachments_upload_status'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tone.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            message,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: tone,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              key: const Key('rental_contract_attachments_upload_progress'),
              value: batch.progress,
              minHeight: 6,
            ),
          ),
          for (final String error in errors) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              error,
              style: theme.textTheme.bodySmall?.copyWith(color: colors.error),
            ),
          ],
          if (!batch.isRunning && batch.hasFailures) ...<Widget>[
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.tonalIcon(
                key: const Key('rental_contract_attachments_retry_failed'),
                onPressed: () async {
                  final bool done = await ref
                      .read(rentalContractAttachmentUploadsProvider.notifier)
                      .retry(contractId);

                  if (done) {
                    onCompleted?.call();
                  }
                },
                icon: const Icon(Icons.refresh_rounded),
                label: Text(l10n.contractAttachmentsRetryFailed),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Create / Edit form editor ("Contract Attachments")
// ---------------------------------------------------------------------------

class RentalContractAttachmentsEditor extends ConsumerWidget {
  const RentalContractAttachmentsEditor({
    this.contractId,
    this.readOnly = false,
    super.key,
  });

  /// Contract whose remote pages are shown (edit mode); null for create.
  final String? contractId;

  /// Review screen summary: no add/remove/reorder, viewing only.
  final bool readOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final RentalContractAttachmentsDraftState state = ref.watch(
      rentalContractAttachmentsDraftProvider,
    );

    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final AppLocalizations l10n = context.l10n;
    final List<ContractImageItem> items = state.items;
    final bool full = state.remainingSlots <= 0;
    final bool locked = readOnly || state.isUploading;

    return Column(
      key: const Key('rental_contract_attachments_editor'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          l10n.contractAttachmentsSubtitle(
            RentalContractAttachmentRules.maxCount,
          ),
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          items.isEmpty
              ? l10n.contractAttachmentsEmpty
              : l10n.contractAttachmentsPageCount(
                  items.length,
                  RentalContractAttachmentRules.maxCount,
                ),
          key: const Key('rental_contract_attachments_count'),
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        for (int index = 0; index < items.length; index += 1) ...<Widget>[
          const SizedBox(height: 10),
          _EditorRow(
            key: Key('rental_contract_attachment_row_$index'),
            item: items[index],
            index: index,
            count: items.length,
            contractId: contractId,
            readOnly: locked,
            onView: () => _openViewer(context, items, index),
            onMove: (int delta) {
              ref
                  .read(rentalContractAttachmentsDraftProvider.notifier)
                  .move(items[index].localId, delta);
            },
            onRemove: () {
              ref
                  .read(rentalContractAttachmentsDraftProvider.notifier)
                  .remove(items[index].localId);
            },
            onReplace: () => _replace(context, ref, items[index].localId),
          ),
        ],
        if (!readOnly) ...<Widget>[
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('rental_contract_attachments_gallery_button'),
                  onPressed: full || locked
                      ? null
                      : () => _pickFromGallery(context, ref, state),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(l10n.contractAttachmentsGallery),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('rental_contract_attachments_camera_button'),
                  onPressed: full || locked
                      ? null
                      : () => _takePhoto(context, ref),
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: Text(l10n.contractAttachmentsCamera),
                ),
              ),
            ],
          ),
          if (full) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              l10n.contractAttachmentsLimitReached,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ],
        const SizedBox(height: 10),
        Text(
          l10n.contractAttachmentsSupportingOnly,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  Future<void> _pickFromGallery(
    BuildContext context,
    WidgetRef ref,
    RentalContractAttachmentsDraftState state,
  ) async {
    final List<PickedContractImageFile> files = await _guardPicker(
      context,
      () => ref
          .read(contractImagePickerProvider)
          .pickFromGallery(limit: state.remainingSlots),
      const <PickedContractImageFile>[],
    );

    if (files.isEmpty || !context.mounted) {
      return;
    }

    _showProblems(
      context,
      ref
          .read(rentalContractAttachmentsDraftProvider.notifier)
          .addPicked(files),
    );
  }

  Future<void> _takePhoto(BuildContext context, WidgetRef ref) async {
    final PickedContractImageFile? file = await _guardPicker(
      context,
      () => ref.read(contractImagePickerProvider).takePhoto(),
      null,
    );

    if (file == null || !context.mounted) {
      return;
    }

    _showProblems(
      context,
      ref.read(rentalContractAttachmentsDraftProvider.notifier).addPicked(
        <PickedContractImageFile>[file],
      ),
    );
  }

  Future<void> _replace(
    BuildContext context,
    WidgetRef ref,
    String localId,
  ) async {
    final AppLocalizations l10n = context.l10n;

    final bool? useCamera = await showModalBottomSheet<bool>(
      context: context,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                key: const Key('rental_contract_attachment_replace_gallery'),
                leading: const Icon(Icons.photo_library_outlined),
                title: Text(l10n.contractAttachmentsGallery),
                onTap: () => Navigator.of(sheetContext).pop(false),
              ),
              ListTile(
                key: const Key('rental_contract_attachment_replace_camera'),
                leading: const Icon(Icons.photo_camera_outlined),
                title: Text(l10n.contractAttachmentsCamera),
                onTap: () => Navigator.of(sheetContext).pop(true),
              ),
            ],
          ),
        );
      },
    );

    if (useCamera == null || !context.mounted) {
      return;
    }

    final ContractImagePicker picker = ref.read(contractImagePickerProvider);

    final PickedContractImageFile? file = await _guardPicker(context, () async {
      if (useCamera) {
        return picker.takePhoto();
      }

      final List<PickedContractImageFile> files = await picker.pickFromGallery(
        limit: 1,
      );

      return files.isEmpty ? null : files.first;
    }, null);

    if (file == null || !context.mounted) {
      return;
    }

    final String? problem = ref
        .read(rentalContractAttachmentsDraftProvider.notifier)
        .replace(localId, file);

    _showProblems(context, <String>[?problem]);
  }

  Future<T> _guardPicker<T>(
    BuildContext context,
    Future<T> Function() action,
    T fallback,
  ) async {
    try {
      return await action();
    } catch (_) {
      // Permission denied or picker unavailable.
      if (context.mounted) {
        _showProblems(context, <String>[
          context.l10n.contractAttachmentsUploadFailed,
        ]);
      }

      return fallback;
    }
  }

  void _showProblems(BuildContext context, List<String> problems) {
    if (problems.isEmpty) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(problems.join('\n'))));
  }

  void _openViewer(
    BuildContext context,
    List<ContractImageItem> items,
    int index,
  ) {
    RentalContractAttachmentViewerScreen.open(
      context,
      initialIndex: index,
      pages: <ContractAttachmentViewerPage>[
        for (final ContractImageItem item in items)
          if (item.local != null)
            ContractAttachmentViewerPage.local(item.local!.bytes)
          else
            ContractAttachmentViewerPage.remote((
              contractId: contractId ?? '',
              attachmentId: item.attachmentId!,
            )),
      ],
    );
  }
}

class _EditorRow extends StatelessWidget {
  const _EditorRow({
    required this.item,
    required this.index,
    required this.count,
    required this.contractId,
    required this.readOnly,
    required this.onView,
    required this.onMove,
    required this.onRemove,
    required this.onReplace,
    super.key,
  });

  final ContractImageItem item;
  final int index;
  final int count;
  final String? contractId;
  final bool readOnly;
  final VoidCallback onView;
  final ValueChanged<int> onMove;
  final VoidCallback onRemove;
  final VoidCallback onReplace;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final AppLocalizations l10n = context.l10n;

    final Widget image = item.local != null
        ? Image.memory(
            item.local!.bytes,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) =>
                const Center(child: Icon(Icons.broken_image_outlined)),
          )
        : RentalAttachmentImage(
            imageKey: (
              contractId: contractId ?? '',
              attachmentId: item.attachmentId!,
            ),
          );

    final String? status = switch (item.status) {
      ContractImageUploadStatus.failed => item.errorMessage,
      ContractImageUploadStatus.uploading => null,
      _ when item.isNew && !item.isUploaded => l10n.contractAttachmentsNewPage,
      _ => null,
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _Thumbnail(
          label: l10n.contractAttachmentsPage(index + 1),
          image: image,
          onTap: onView,
          progress: item.status == ContractImageUploadStatus.uploading
              ? item.progress
              : null,
          failed: item.status == ContractImageUploadStatus.failed,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.contractAttachmentsPage(index + 1),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (status != null) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  status,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: item.status == ContractImageUploadStatus.failed
                        ? colors.error
                        : colors.primary,
                  ),
                ),
              ],
              if (!readOnly)
                Wrap(
                  spacing: 0,
                  children: <Widget>[
                    IconButton(
                      key: Key('rental_contract_attachment_up_$index'),
                      tooltip: l10n.contractAttachmentsMoveEarlier,
                      onPressed: index > 0 ? () => onMove(-1) : null,
                      icon: const Icon(Icons.arrow_upward_rounded),
                    ),
                    IconButton(
                      key: Key('rental_contract_attachment_down_$index'),
                      tooltip: l10n.contractAttachmentsMoveLater,
                      onPressed: index < count - 1 ? () => onMove(1) : null,
                      icon: const Icon(Icons.arrow_downward_rounded),
                    ),
                    IconButton(
                      key: Key('rental_contract_attachment_replace_$index'),
                      tooltip: l10n.contractAttachmentsReplace,
                      onPressed: onReplace,
                      icon: const Icon(Icons.find_replace_rounded),
                    ),
                    IconButton(
                      key: Key('rental_contract_attachment_remove_$index'),
                      tooltip: l10n.contractAttachmentsRemove,
                      onPressed: onRemove,
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: colors.error,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({
    required this.label,
    required this.image,
    required this.onTap,
    this.onRemove,
    this.progress,
    this.failed = false,
    super.key,
  });

  final String label;
  final Widget image;
  final VoidCallback onTap;
  final VoidCallback? onRemove;
  final double? progress;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return SizedBox(
      width: _thumbWidth,
      child: Column(
        children: <Widget>[
          Stack(
            children: <Widget>[
              Semantics(
                button: true,
                label: label,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: _thumbWidth,
                    height: _thumbHeight,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: failed
                            ? colors.error
                            : colors.outlineVariant.withValues(alpha: 0.6),
                        width: failed ? 1.5 : 1,
                      ),
                    ),
                    child: image,
                  ),
                ),
              ),
              if (progress != null)
                Positioned.fill(
                  child: ColoredBox(
                    color: Colors.black38,
                    child: Center(
                      child: CircularProgressIndicator(
                        value: progress! > 0 ? progress : null,
                        color: Colors.white,
                        strokeWidth: 3,
                      ),
                    ),
                  ),
                ),
              if (onRemove != null)
                PositionedDirectional(
                  top: 2,
                  end: 2,
                  child: Material(
                    color: colors.surface.withValues(alpha: 0.9),
                    shape: const CircleBorder(),
                    child: IconButton(
                      visualDensity: VisualDensity.compact,
                      iconSize: 18,
                      tooltip: context.l10n.contractAttachmentsRemove,
                      onPressed: onRemove,
                      icon: Icon(Icons.close_rounded, color: colors.error),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}
