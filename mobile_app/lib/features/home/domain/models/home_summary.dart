class HomeSummary {
  const HomeSummary({
    required this.displayName,
    required this.activeJam3eteCycles,
    required this.rentalPaymentsDueSoon,
    required this.unreadNotifications,
  });

  final String displayName;
  final int activeJam3eteCycles;
  final int rentalPaymentsDueSoon;
  final int unreadNotifications;

  String get normalizedDisplayName => displayName.trim();

  bool get isConsistent {
    return normalizedDisplayName.isNotEmpty &&
        activeJam3eteCycles >= 0 &&
        rentalPaymentsDueSoon >= 0 &&
        unreadNotifications >= 0;
  }
}
