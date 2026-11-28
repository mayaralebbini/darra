import 'package:darra_app/core/localization/l10n.dart';
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

typedef Jam3eteClipboardExecutor = Future<void> Function(String text);

typedef Jam3eteNativeShareExecutor =
    Future<ShareResult> Function(Jam3eteSharePayload payload);

class Jam3eteSharePayload {
  const Jam3eteSharePayload({
    required this.text,
    required this.subject,
    required this.title,
    this.sharePositionOrigin,
  });

  final String text;
  final String subject;
  final String title;
  final Rect? sharePositionOrigin;
}

final jam3eteClipboardExecutorProvider = Provider<Jam3eteClipboardExecutor>((
  Ref ref,
) {
  return _copyTextToClipboard;
});

final jam3eteNativeShareExecutorProvider = Provider<Jam3eteNativeShareExecutor>(
  (Ref ref) {
    return _shareTextUsingPlatformSheet;
  },
);

final jam3eteShareProvider =
    NotifierProvider<Jam3eteShareNotifier, Jam3eteShareState>(
      Jam3eteShareNotifier.new,
    );

class Jam3eteShareState {
  const Jam3eteShareState({
    required this.isCopying,
    required this.isCopied,
    required this.isSharing,
    this.errorMessage,
  });

  const Jam3eteShareState.initial()
    : isCopying = false,
      isCopied = false,
      isSharing = false,
      errorMessage = null;

  final bool isCopying;
  final bool isCopied;
  final bool isSharing;
  final String? errorMessage;

  bool get hasError {
    return errorMessage != null && errorMessage!.trim().isNotEmpty;
  }

  bool get isBusy {
    return isCopying || isSharing;
  }

  Jam3eteShareState copyWith({
    bool? isCopying,
    bool? isCopied,
    bool? isSharing,
    Object? errorMessage = _unsetValue,
  }) {
    return Jam3eteShareState(
      isCopying: isCopying ?? this.isCopying,
      isCopied: isCopied ?? this.isCopied,
      isSharing: isSharing ?? this.isSharing,
      errorMessage: identical(errorMessage, _unsetValue)
          ? this.errorMessage
          : errorMessage as String?,
    );
  }
}

class Jam3eteShareNotifier extends Notifier<Jam3eteShareState> {
  Timer? _copiedFeedbackTimer;

  @override
  Jam3eteShareState build() {
    ref.onDispose(() {
      _copiedFeedbackTimer?.cancel();
    });

    return const Jam3eteShareState.initial();
  }

  Future<bool> copyJoinCode(String joinCode) async {
    if (state.isCopying) {
      return false;
    }

    final String normalizedCode = joinCode.trim();

    if (normalizedCode.isEmpty) {
      state = state.copyWith(
        isCopying: false,
        isCopied: false,
        errorMessage: L10n.current.joinCodeNotAvailable,
      );

      return false;
    }

    state = state.copyWith(
      isCopying: true,
      isCopied: false,
      errorMessage: null,
    );

    try {
      final Jam3eteClipboardExecutor executor = ref.read(
        jam3eteClipboardExecutorProvider,
      );

      await executor(normalizedCode);

      state = state.copyWith(
        isCopying: false,
        isCopied: true,
        errorMessage: null,
      );

      _scheduleCopiedFeedbackReset();

      return true;
    } catch (_) {
      state = state.copyWith(
        isCopying: false,
        isCopied: false,
        errorMessage: L10n.current.joinCodeCopyFailed,
      );

      return false;
    }
  }

  Future<bool> shareInvitation(Jam3eteSharePayload payload) async {
    if (state.isSharing) {
      return false;
    }

    if (payload.text.trim().isEmpty) {
      state = state.copyWith(
        isSharing: false,
        errorMessage: L10n.current.invitationInfoNotAvailable,
      );

      return false;
    }

    state = state.copyWith(isSharing: true, errorMessage: null);

    try {
      final Jam3eteNativeShareExecutor executor = ref.read(
        jam3eteNativeShareExecutorProvider,
      );

      await executor(payload);

      state = state.copyWith(isSharing: false, errorMessage: null);

      return true;
    } catch (_) {
      state = state.copyWith(
        isSharing: false,
        errorMessage: L10n.current.invitationShareFailed,
      );

      return false;
    }
  }

  void clearError() {
    if (!state.hasError) {
      return;
    }

    state = state.copyWith(errorMessage: null);
  }

  void clearCopiedFeedback() {
    _copiedFeedbackTimer?.cancel();

    if (!state.isCopied) {
      return;
    }

    state = state.copyWith(isCopied: false);
  }

  void reset() {
    _copiedFeedbackTimer?.cancel();
    state = const Jam3eteShareState.initial();
  }

  void _scheduleCopiedFeedbackReset() {
    _copiedFeedbackTimer?.cancel();

    _copiedFeedbackTimer = Timer(const Duration(seconds: 2), () {
      if (!state.isCopied) {
        return;
      }

      state = state.copyWith(isCopied: false);
    });
  }
}

Future<void> _copyTextToClipboard(String text) async {
  await Clipboard.setData(ClipboardData(text: text));
}

Future<ShareResult> _shareTextUsingPlatformSheet(Jam3eteSharePayload payload) {
  return SharePlus.instance.share(
    ShareParams(
      text: payload.text,
      subject: payload.subject,
      title: payload.title,
      sharePositionOrigin: payload.sharePositionOrigin,
    ),
  );
}

const Object _unsetValue = Object();
