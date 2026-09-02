import 'package:darra_app/features/home/data/home_repository.dart';
import 'package:darra_app/features/home/domain/models/home_summary.dart';
import 'package:darra_app/features/home/presentation/providers/home_repository_provider.dart';
import 'package:darra_app/features/home/presentation/providers/home_summary_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('home summary provider loads through repository boundary', () async {
    final _FakeHomeRepository repository = _FakeHomeRepository();

    final ProviderContainer container = ProviderContainer(
      overrides: [homeRepositoryProvider.overrideWithValue(repository)],
    );

    addTearDown(container.dispose);

    final HomeSummary summary = await container.read(
      homeSummaryProvider.future,
    );

    expect(repository.calls, 1);

    expect(summary.displayName, 'Authoritative User');
    expect(summary.activeJam3eteCycles, 4);
    expect(summary.rentalPaymentsDueSoon, 2);
    expect(summary.unreadNotifications, 5);
  });
}

class _FakeHomeRepository implements HomeRepository {
  int calls = 0;

  @override
  Future<HomeSummary> getSummary() async {
    calls += 1;

    return const HomeSummary(
      displayName: 'Authoritative User',
      activeJam3eteCycles: 4,
      rentalPaymentsDueSoon: 2,
      unreadNotifications: 5,
    );
  }
}
