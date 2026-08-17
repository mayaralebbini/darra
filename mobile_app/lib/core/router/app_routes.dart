abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String terms = '/terms';

  static const String modules = '/home';

  static const String wallet = '/wallet';
  static const String walletTransactions = '/wallet/transactions';
  static const String walletCard = '/wallet/card';
  static const String walletTransactionDetailsPattern =
      '/wallet/transactions/:transactionId';

  static const String walletPaymentDetailsPattern =
      '/wallet/payments/:paymentId';
  static const String notifications = '/notifications';

  // Temporary compatibility alias for existing shell/navigation code.
  // New code must use AppRoutes.notifications.
  static const String alerts = notifications;

  static const String profile = '/profile';
  static const String profileEdit = '/profile/edit';
  static const String profileSettings = '/profile/settings';

  static String walletTransactionDetails(String transactionId) {
    return '/wallet/transactions/$transactionId';
  }

  static String walletPaymentDetails(String paymentId) {
    return '/wallet/payments/$paymentId';
  }

  static const String associations = '/associations';

  // Temporary compatibility alias for previously implemented code.
  static const String jam3ete = associations;

  static const String associationsPublic = '/associations/public';
  static const String associationsJoinCode = '/associations/join-code';
  static const String associationsCreate = '/associations/create';
  static const String associationsInvitations = '/associations/invitations';

  // Rentals module.
  static const String rentals = '/rentals';
  static const String rentalsCreate = '/rentals/create';
  static const String rentalsCreateReview = '/rentals/create/review';
  static const String rentalsCreateSuccess = '/rentals/create/success';

  static String associationDetails(String associationId) {
    return '/associations/$associationId';
  }

  static String associationManage(String associationId) {
    return '/associations/$associationId/manage';
  }

  static String associationMembers(String associationId) {
    return '/associations/$associationId/manage/members';
  }

  static String associationSchedule(String associationId, {String? memberId}) {
    final String path = '/associations/$associationId/manage/schedule';

    if (memberId == null || memberId.trim().isEmpty) {
      return path;
    }

    return '$path?memberId=${Uri.encodeQueryComponent(memberId)}';
  }

  static String associationManagementJoinRequests(String associationId) {
    return '/associations/$associationId/manage/join-requests';
  }

  static String associationInviteMembers(String associationId) {
    return '/associations/$associationId/manage/invite';
  }

  static String associationJoinRequest(String requestId) {
    return '/associations/join-requests/$requestId';
  }

  static String rentalVerificationRequest(String requestId) {
    return '/rentals/verification-requests/'
        '${Uri.encodeComponent(requestId)}';
  }

  static String rentalDetails(String contractId) {
    return '/rentals/${Uri.encodeComponent(contractId)}';
  }

  static String rentalEdit(String contractId) {
    return '/rentals/${Uri.encodeComponent(contractId)}/edit';
  }

  static String rentalEditReview(String contractId) {
    return '/rentals/${Uri.encodeComponent(contractId)}/edit/review';
  }

  static String rentalTenantReview(String contractId) {
    return '/rentals/${Uri.encodeComponent(contractId)}/tenant-review';
  }

  static String rentalTerminationRequest(String contractId) {
    return '/rentals/${Uri.encodeComponent(contractId)}/termination/request';
  }

  static String rentalTerminationReview(String contractId, String requestId) {
    return '/rentals/${Uri.encodeComponent(contractId)}/termination/'
        '${Uri.encodeComponent(requestId)}/review';
  }
}
