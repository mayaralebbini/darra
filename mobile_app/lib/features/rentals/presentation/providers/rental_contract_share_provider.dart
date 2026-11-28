import 'package:darra_app/core/localization/l10n.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

typedef RentalContractClipboardExecutor = Future<void> Function(String text);

typedef RentalContractNativeShareExecutor =
    Future<void> Function(RentalContractSharePayload payload);

final rentalContractClipboardExecutorProvider =
    Provider<RentalContractClipboardExecutor>((ref) {
      return _copyToClipboard;
    });

final rentalContractNativeShareExecutorProvider =
    Provider<RentalContractNativeShareExecutor>((ref) {
      return _shareWithPlatform;
    });

final rentalContractShareProvider =
    NotifierProvider<RentalContractShareNotifier, RentalContractShareState>(
      RentalContractShareNotifier.new,
    );

enum RentalContractShareAction { copyCode, copyLink, share }

class RentalContractSharePayload {
  const RentalContractSharePayload({
    required this.title,
    required this.subject,
    required this.text,
    this.sharePositionOrigin,
  });

  final String title;
  final String subject;
  final String text;
  final Rect? sharePositionOrigin;
}

class RentalContractShareState {
  const RentalContractShareState({
    this.activeAction,
    this.lastCompletedAction,
    this.errorMessage,
  });

  final RentalContractShareAction? activeAction;
  final RentalContractShareAction? lastCompletedAction;
  final String? errorMessage;

  bool get isBusy {
    return activeAction != null;
  }

  bool get isCopyingCode {
    return activeAction == RentalContractShareAction.copyCode;
  }

  bool get isCopyingLink {
    return activeAction == RentalContractShareAction.copyLink;
  }

  bool get isSharing {
    return activeAction == RentalContractShareAction.share;
  }

  bool get codeWasCopied {
    return lastCompletedAction == RentalContractShareAction.copyCode;
  }

  bool get linkWasCopied {
    return lastCompletedAction == RentalContractShareAction.copyLink;
  }

  bool get wasShared {
    return lastCompletedAction == RentalContractShareAction.share;
  }

  bool get hasError {
    return errorMessage != null && errorMessage!.trim().isNotEmpty;
  }
}

class RentalContractShareNotifier extends Notifier<RentalContractShareState> {
  @override
  RentalContractShareState build() {
    return const RentalContractShareState();
  }

  Future<bool> copyContractCode(String contractCode) async {
    final String normalizedCode = contractCode.trim();

    if (normalizedCode.isEmpty) {
      state = RentalContractShareState(
        errorMessage: L10n.current.contractCodeUnavailable,
      );

      return false;
    }

    return _copy(
      text: normalizedCode,
      action: RentalContractShareAction.copyCode,
      failureMessage: L10n.current.contractCodeCouldNotCopy,
    );
  }

  Future<bool> copyApplicationLink(String applicationLink) async {
    final String normalizedLink = applicationLink.trim();

    if (normalizedLink.isEmpty) {
      state = RentalContractShareState(
        errorMessage: L10n.current.applicationLinkUnavailable,
      );

      return false;
    }

    return _copy(
      text: normalizedLink,
      action: RentalContractShareAction.copyLink,
      failureMessage: L10n.current.applicationLinkCouldNotCopy,
    );
  }

  Future<bool> shareContract(RentalContractSharePayload payload) async {
    if (state.isBusy) {
      return false;
    }

    if (payload.text.trim().isEmpty) {
      state = RentalContractShareState(
        errorMessage: L10n.current.contractSharingInfoUnavailable,
      );

      return false;
    }

    state = const RentalContractShareState(
      activeAction: RentalContractShareAction.share,
    );

    try {
      final RentalContractNativeShareExecutor executor = ref.read(
        rentalContractNativeShareExecutorProvider,
      );

      await executor(payload);

      state = const RentalContractShareState(
        lastCompletedAction: RentalContractShareAction.share,
      );

      return true;
    } catch (_) {
      state = RentalContractShareState(
        errorMessage: L10n.current.contractCouldNotBeShared,
      );

      return false;
    }
  }

  Future<bool> _copy({
    required String text,
    required RentalContractShareAction action,
    required String failureMessage,
  }) async {
    if (state.isBusy) {
      return false;
    }

    state = RentalContractShareState(activeAction: action);

    try {
      final RentalContractClipboardExecutor executor = ref.read(
        rentalContractClipboardExecutorProvider,
      );

      await executor(text);

      state = RentalContractShareState(lastCompletedAction: action);

      return true;
    } catch (_) {
      state = RentalContractShareState(errorMessage: failureMessage);

      return false;
    }
  }

  void clearFeedback() {
    if (state.isBusy) {
      return;
    }

    state = const RentalContractShareState();
  }

  void reset() {
    state = const RentalContractShareState();
  }
}

Future<void> _copyToClipboard(String text) async {
  await Clipboard.setData(ClipboardData(text: text));
}

Future<void> _shareWithPlatform(RentalContractSharePayload payload) async {
  await SharePlus.instance.share(
    ShareParams(
      title: payload.title,
      subject: payload.subject,
      text: payload.text,
      sharePositionOrigin: payload.sharePositionOrigin,
    ),
  );
}
