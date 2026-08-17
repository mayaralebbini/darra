import 'package:flutter_riverpod/flutter_riverpod.dart';

class NotificationUnreadCountController extends Notifier<int> {
  bool _hasInitialSnapshot = false;

  @override
  int build() {
    _hasInitialSnapshot = false;
    return 0;
  }

  void synchronize(int unreadCount) {
    if (_hasInitialSnapshot) {
      return;
    }

    state = _normalize(unreadCount);
    _hasInitialSnapshot = true;
  }

  void markOneRead() {
    _hasInitialSnapshot = true;

    if (state <= 0) {
      return;
    }

    state -= 1;
  }

  void markAllRead() {
    _hasInitialSnapshot = true;
    state = 0;
  }

  void setAuthoritativeCount(int unreadCount) {
    _hasInitialSnapshot = true;
    state = _normalize(unreadCount);
  }

  void reset() {
    _hasInitialSnapshot = false;
    state = 0;
  }

  int _normalize(int value) {
    if (value < 0) {
      return 0;
    }

    return value;
  }
}

final NotifierProvider<NotificationUnreadCountController, int>
notificationUnreadCountProvider =
    NotifierProvider<NotificationUnreadCountController, int>(
      NotificationUnreadCountController.new,
    );
