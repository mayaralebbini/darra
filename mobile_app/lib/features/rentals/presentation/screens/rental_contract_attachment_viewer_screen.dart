import 'dart:typed_data';

import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_attachments_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One page shown in the viewer: a protected server image or local bytes
/// that have not been uploaded yet.
class ContractAttachmentViewerPage {
  const ContractAttachmentViewerPage.remote(RentalAttachmentImageKey key)
    : remoteKey = key,
      bytes = null;

  const ContractAttachmentViewerPage.local(Uint8List this.bytes)
    : remoteKey = null;

  final RentalAttachmentImageKey? remoteKey;
  final Uint8List? bytes;
}

/// Full-screen, zoomable contract page viewer.
///
/// It is pushed as a modal route on top of the current screen, so closing it
/// returns to the exact same contract review state.
class RentalContractAttachmentViewerScreen extends StatefulWidget {
  const RentalContractAttachmentViewerScreen({
    required this.pages,
    this.initialIndex = 0,
    super.key,
  });

  final List<ContractAttachmentViewerPage> pages;
  final int initialIndex;

  static Future<void> open(
    BuildContext context, {
    required List<ContractAttachmentViewerPage> pages,
    int initialIndex = 0,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (BuildContext context) {
          return RentalContractAttachmentViewerScreen(
            pages: pages,
            initialIndex: initialIndex,
          );
        },
      ),
    );
  }

  @override
  State<RentalContractAttachmentViewerScreen> createState() =>
      _RentalContractAttachmentViewerScreenState();
}

class _RentalContractAttachmentViewerScreenState
    extends State<RentalContractAttachmentViewerScreen> {
  late final PageController _controller;
  late int _index;
  bool _zoomed = false;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, widget.pages.length - 1);
    _controller = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    if (index < 0 || index >= widget.pages.length) {
      return;
    }

    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final int total = widget.pages.length;

    return Scaffold(
      key: const Key('rental_attachment_viewer'),
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        leading: IconButton(
          key: const Key('rental_attachment_viewer_close'),
          tooltip: l10n.contractAttachmentsClose,
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          l10n.contractAttachmentsViewerPosition(_index + 1, total),
          key: const Key('rental_attachment_viewer_position'),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: PageView.builder(
                key: const Key('rental_attachment_viewer_pages'),
                controller: _controller,
                // Panning a zoomed page must not swipe to another page.
                physics: _zoomed
                    ? const NeverScrollableScrollPhysics()
                    : const PageScrollPhysics(),
                itemCount: total,
                onPageChanged: (int index) {
                  setState(() {
                    _index = index;
                    _zoomed = false;
                  });
                },
                itemBuilder: (BuildContext context, int index) {
                  return _ZoomablePage(
                    key: ValueKey<int>(index),
                    page: widget.pages[index],
                    onZoomChanged: (bool zoomed) {
                      if (zoomed != _zoomed) {
                        setState(() => _zoomed = zoomed);
                      }
                    },
                  );
                },
              ),
            ),
            if (total > 1)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    IconButton(
                      key: const Key('rental_attachment_viewer_previous'),
                      tooltip: l10n.contractAttachmentsPrevious,
                      color: Colors.white,
                      disabledColor: Colors.white24,
                      icon: const Icon(Icons.navigate_before_rounded, size: 32),
                      onPressed: _index > 0 ? () => _goTo(_index - 1) : null,
                    ),
                    const SizedBox(width: 24),
                    IconButton(
                      key: const Key('rental_attachment_viewer_next'),
                      tooltip: l10n.contractAttachmentsNext,
                      color: Colors.white,
                      disabledColor: Colors.white24,
                      icon: const Icon(Icons.navigate_next_rounded, size: 32),
                      onPressed: _index < total - 1
                          ? () => _goTo(_index + 1)
                          : null,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ZoomablePage extends StatefulWidget {
  const _ZoomablePage({
    required this.page,
    required this.onZoomChanged,
    super.key,
  });

  final ContractAttachmentViewerPage page;
  final ValueChanged<bool> onZoomChanged;

  @override
  State<_ZoomablePage> createState() => _ZoomablePageState();
}

class _ZoomablePageState extends State<_ZoomablePage> {
  final TransformationController _transform = TransformationController();

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _toggleZoom() {
    final bool zoomed = _transform.value.getMaxScaleOnAxis() > 1.01;

    _transform.value = zoomed
        ? Matrix4.identity()
        : Matrix4.diagonal3Values(2.5, 2.5, 1);

    widget.onZoomChanged(!zoomed);
  }

  @override
  Widget build(BuildContext context) {
    final Widget image = widget.page.bytes != null
        ? Image.memory(
            widget.page.bytes!,
            fit: BoxFit.contain,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => const _ViewerError(),
          )
        : RentalAttachmentImage(
            imageKey: widget.page.remoteKey!,
            fit: BoxFit.contain,
            darkBackground: true,
          );

    return GestureDetector(
      onDoubleTap: _toggleZoom,
      child: InteractiveViewer(
        key: const Key('rental_attachment_viewer_zoom'),
        transformationController: _transform,
        minScale: 1,
        maxScale: 5,
        onInteractionEnd: (_) {
          widget.onZoomChanged(_transform.value.getMaxScaleOnAxis() > 1.01);
        },
        child: Center(child: image),
      ),
    );
  }
}

class _ViewerError extends StatelessWidget {
  const _ViewerError();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        context.l10n.contractAttachmentsLoadFailed,
        style: const TextStyle(color: Colors.white70),
      ),
    );
  }
}

/// Loads a protected contract image through the authenticated API client
/// (never through a public URL) and shows loading, error and retry states.
class RentalAttachmentImage extends ConsumerWidget {
  const RentalAttachmentImage({
    required this.imageKey,
    this.fit = BoxFit.cover,
    this.darkBackground = false,
    super.key,
  });

  final RentalAttachmentImageKey imageKey;
  final BoxFit fit;
  final bool darkBackground;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<Uint8List> image = ref.watch(
      rentalAttachmentImageProvider(imageKey),
    );
    final Color foreground = darkBackground
        ? Colors.white70
        : Theme.of(context).colorScheme.onSurfaceVariant;

    return image.when(
      loading: () => Center(
        child: SizedBox.square(
          dimension: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2.2,
            color: darkBackground ? Colors.white : null,
          ),
        ),
      ),
      error: (Object error, StackTrace _) {
        final bool forbidden =
            error is ApiFailure && error.type == ApiFailureType.forbidden;

        void retry() {
          ref.invalidate(rentalAttachmentImageProvider(imageKey));
        }

        final String message = forbidden
            ? context.l10n.contractAttachmentsNoPermission
            : context.l10n.contractAttachmentsLoadFailed;

        return LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            // Thumbnails are too small for a separate button: the whole tile
            // becomes the retry target.
            final bool compact = constraints.maxHeight < 180;

            final Widget content = Padding(
              padding: const EdgeInsets.all(6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    forbidden
                        ? Icons.lock_outline_rounded
                        : (compact
                              ? Icons.refresh_rounded
                              : Icons.broken_image_outlined),
                    color: foreground,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    maxLines: compact ? 4 : null,
                    overflow: compact ? TextOverflow.ellipsis : null,
                    style: TextStyle(color: foreground, fontSize: 11),
                  ),
                  if (!forbidden && !compact)
                    TextButton(
                      key: Key(
                        'rental_attachment_retry_${imageKey.attachmentId}',
                      ),
                      onPressed: retry,
                      child: Text(context.l10n.contractAttachmentsRetry),
                    ),
                ],
              ),
            );

            if (forbidden || !compact) {
              return Center(child: content);
            }

            return Semantics(
              button: true,
              label: context.l10n.contractAttachmentsRetry,
              child: InkWell(
                key: Key('rental_attachment_retry_${imageKey.attachmentId}'),
                onTap: retry,
                child: Center(child: content),
              ),
            );
          },
        );
      },
      data: (Uint8List bytes) => Image.memory(
        bytes,
        fit: fit,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) =>
            Center(child: Icon(Icons.broken_image_outlined, color: foreground)),
      ),
    );
  }
}
