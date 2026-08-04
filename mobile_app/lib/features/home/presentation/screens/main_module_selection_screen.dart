import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/home/domain/models/home_summary.dart';
import 'package:darra_app/features/home/presentation/providers/home_summary_provider.dart';
import 'package:darra_app/features/home/presentation/widgets/module_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class MainModuleSelectionScreen extends ConsumerWidget {
  const MainModuleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<HomeSummary> summaryAsync = ref.watch(homeSummaryProvider);

    final HomeSummary summary = summaryAsync.when(
      data: (HomeSummary value) => value,
      loading: () => const HomeSummary(
        displayName: 'Demo User',
        activeJam3eteCycles: 0,
        rentalPaymentsDueSoon: 0,
        unreadNotifications: 0,
      ),
      error: (_, _) => const HomeSummary(
        displayName: 'Demo User',
        activeJam3eteCycles: 0,
        rentalPaymentsDueSoon: 0,
        unreadNotifications: 0,
      ),
    );

    final String jam3eteStatus = summaryAsync.isLoading
        ? 'Loading summary'
        : summaryAsync.hasError
        ? 'Summary unavailable'
        : _activeCyclesLabel(summary.activeJam3eteCycles);

    final String rentalsStatus = summaryAsync.isLoading
        ? 'Loading summary'
        : summaryAsync.hasError
        ? 'Summary unavailable'
        : _paymentsDueLabel(summary.rentalPaymentsDueSoon);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(homeSummaryProvider);
        await ref.read(homeSummaryProvider.future);
      },
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 54,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _GreetingSection(displayName: summary.displayName),
                  if (summaryAsync.hasError) ...<Widget>[
                    const SizedBox(height: 18),
                    _SummaryErrorBanner(
                      onRetry: () {
                        ref.invalidate(homeSummaryProvider);
                      },
                    ),
                  ],
                  const SizedBox(height: 26),
                  _buildModuleLayout(
                    context: context,
                    useHorizontalLayout: constraints.maxWidth >= 720,
                    jam3eteStatus: jam3eteStatus,
                    rentalsStatus: rentalsStatus,
                  ),
                  const SizedBox(height: 34),
                  const _TrainingNotice(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildModuleLayout({
    required BuildContext context,
    required bool useHorizontalLayout,
    required String jam3eteStatus,
    required String rentalsStatus,
  }) {
    final Widget jam3eteCard = ModuleCard(
      key: const Key('home_jam3ete_card'),
      title: 'Jam3ete',
      description:
          'Manage savings groups, contributions, '
          'members, and receiving cycles.',
      statusText: jam3eteStatus,
      icon: Icons.group_work_outlined,
      statusIcon: Icons.groups_2_outlined,
      accentColor: const Color(0xFF000666),
      onTap: () {
        context.push(AppRoutes.jam3ete);
      },
    );

    final Widget rentalsCard = ModuleCard(
      key: const Key('home_rentals_card'),
      title: 'Rentals',
      description:
          'Manage contracts, rental schedules, '
          'payments, and property commitments.',
      statusText: rentalsStatus,
      icon: Icons.real_estate_agent_outlined,
      statusIcon: Icons.schedule_outlined,
      accentColor: const Color(0xFF7E5700),
      onTap: () {
        context.push(AppRoutes.rentals);
      },
    );

    if (useHorizontalLayout) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(child: jam3eteCard),
          const SizedBox(width: 18),
          Expanded(child: rentalsCard),
        ],
      );
    }

    return Column(
      children: <Widget>[jam3eteCard, const SizedBox(height: 18), rentalsCard],
    );
  }

  String _activeCyclesLabel(int count) {
    if (count == 1) {
      return '1 Active Cycle';
    }

    return '$count Active Cycles';
  }

  String _paymentsDueLabel(int count) {
    if (count == 0) {
      return 'No Payments Due Soon';
    }

    if (count == 1) {
      return '1 Payment Due Soon';
    }

    return '$count Payments Due Soon';
  }
}

class _GreetingSection extends StatelessWidget {
  const _GreetingSection({required this.displayName});

  final String displayName;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Text(
              'Welcome',
              style: theme.textTheme.titleMedium?.copyWith(
                color: const Color(0xFF7E5700),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Color(0xFFFEB300),
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Text(
          '${_greetingForCurrentTime()}, $displayName',
          style: theme.textTheme.headlineSmall?.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          'What would you like to manage today?',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  String _greetingForCurrentTime() {
    final int hour = DateTime.now().hour;

    if (hour < 12) {
      return 'Good morning';
    }

    if (hour < 18) {
      return 'Good afternoon';
    }

    return 'Good evening';
  }
}

class _SummaryErrorBanner extends StatelessWidget {
  const _SummaryErrorBanner({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            Icons.cloud_off_outlined,
            color: Theme.of(context).colorScheme.onErrorContainer,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Summary information is unavailable. '
              'You can still open either module.',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onErrorContainer,
              ),
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

class _TrainingNotice extends StatelessWidget {
  const _TrainingNotice();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Divider(color: Theme.of(context).colorScheme.outlineVariant),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              Icons.science_outlined,
              size: 18,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'Training mode — all activity is simulated.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
