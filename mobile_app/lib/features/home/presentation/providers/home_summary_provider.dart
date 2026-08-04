
import 'package:darra_app/features/home/domain/models/home_summary.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final FutureProvider<HomeSummary> homeSummaryProvider =
    FutureProvider<HomeSummary>((Ref ref) async {
  // Temporary simulated data.
  // Replace with HomeRepository.getSummary() after API integration.
  await Future<void>.delayed(
    const Duration(milliseconds: 250),
  );

  return const HomeSummary(
    displayName: 'Demo User',
    activeJam3eteCycles: 2,
    rentalPaymentsDueSoon: 1,
    unreadNotifications: 3,
  );
});