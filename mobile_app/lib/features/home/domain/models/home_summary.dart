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
}
