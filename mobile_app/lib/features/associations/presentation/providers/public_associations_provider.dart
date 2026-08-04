import 'package:darra_app/features/associations/domain/models/public_association_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final FutureProvider<List<PublicAssociationSummary>>
publicAssociationsProvider = FutureProvider<List<PublicAssociationSummary>>((
  ref,
) async {
  // Temporary simulated data.
  // Replace with AssociationRepository.getPublicAssociations()
  // after GET /api/associations?type=PUBLIC is implemented.
  await Future<void>.delayed(const Duration(milliseconds: 350));

  final DateTime now = DateTime.now();

  DateTime futureMonth(int monthsAhead) {
    return DateTime(now.year, now.month + monthsAhead, 1);
  }

  return <PublicAssociationSummary>[
    PublicAssociationSummary(
      id: 'public-association-001',
      name: 'Future Builders',
      ownerName: 'Lina Haddad',
      status: PublicAssociationStatus.openForJoining,
      monthlyContribution: 100,
      startDate: futureMonth(2),
      totalShares: 10,
      filledShares: 6,
      isPublic: true,
    ),
    PublicAssociationSummary(
      id: 'public-association-002',
      name: 'Family Savings Circle',
      ownerName: 'Omar Khalil',
      status: PublicAssociationStatus.openForJoining,
      monthlyContribution: 150,
      startDate: futureMonth(1),
      totalShares: 12,
      filledShares: 11,
      isPublic: true,
    ),
    PublicAssociationSummary(
      id: 'public-association-003',
      name: 'Young Professionals',
      ownerName: 'Sara Nasser',
      status: PublicAssociationStatus.ready,
      monthlyContribution: 200,
      startDate: futureMonth(3),
      totalShares: 8,
      filledShares: 8,
      isPublic: true,
    ),
    PublicAssociationSummary(
      id: 'public-association-004',
      name: 'Community Leaders',
      ownerName: 'Yousef Ahmad',
      status: PublicAssociationStatus.full,
      monthlyContribution: 250,
      startDate: futureMonth(4),
      totalShares: 6,
      filledShares: 6,
      isPublic: true,
    ),
    PublicAssociationSummary(
      id: 'public-association-005',
      name: 'Career Growth Circle',
      ownerName: 'Noor Saleh',
      status: PublicAssociationStatus.active,
      monthlyContribution: 300,
      startDate: DateTime(now.year, now.month - 1, 1),
      totalShares: 10,
      filledShares: 10,
      isPublic: true,
    ),
  ];
});
