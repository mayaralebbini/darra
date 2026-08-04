abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String terms = '/terms';

  static const String modules = '/home';
  static const String wallet = '/wallet';
  static const String alerts = '/alerts';
  static const String profile = '/profile';

  static const String associations = '/associations';

  // Temporary compatibility alias for previously implemented code.
  static const String jam3ete = associations;

  static const String rentals = '/home/rentals';

  static const String associationsPublic =
      '/associations/public';

  static const String associationsJoinCode =
      '/associations/join-code';

  static const String associationsCreate =
      '/associations/create';

  static const String associationsInvitations =
      '/associations/invitations';

  static String associationDetails(String associationId) {
    return '/associations/$associationId';
  }

  static String associationManage(String associationId) {
    return '/associations/$associationId/manage';
  }

  static String associationJoinRequest(String requestId) {
    return '/associations/join-requests/$requestId';
  }
}