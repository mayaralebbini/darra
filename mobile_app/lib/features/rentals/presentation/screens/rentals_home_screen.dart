import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_code_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_code_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_draft_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_home_provider.dart';
import 'package:darra_app/features/rentals/presentation/widgets/rental_attention_card.dart';
import 'package:darra_app/features/rentals/presentation/widgets/rental_category_widgets.dart';
import 'package:darra_app/features/rentals/presentation/widgets/rental_contract_card.dart';
import 'package:darra_app/features/rentals/presentation/widgets/rental_contract_code_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class RentalsHomeScreen extends ConsumerStatefulWidget {
  const RentalsHomeScreen({super.key});

  @override
  ConsumerState<RentalsHomeScreen> createState() => _RentalsHomeScreenState();
}

class _RentalsHomeScreenState extends ConsumerState<RentalsHomeScreen> {
  RentalHomeFilter _selectedFilter = RentalHomeFilter.all;

  /// Local category filter (null = All).
  RentalCategory? _selectedCategory;

  /// RNT-01 Add Contract: choose what is being rented, then open RNT-02
  /// with that category preselected.
  Future<void> _startAddContract() async {
    final RentalCategory? category = await showRentalCategoryPicker(context);

    if (category == null || !mounted) {
      return;
    }

    ref
        .read(rentalContractDraftProvider.notifier)
        .startNewCreateDraft(category: category);

    await context.push(AppRoutes.rentalsCreate);
  }

  Future<void> _refresh() async {
    ref.invalidate(rentalHomeProvider);

    await ref.read(rentalHomeProvider.future);
  }

  Future<void> _submitContractCode(String code) async {
    await ref.read(rentalContractCodeProvider.notifier).submit(code);
  }

  void _clearContractCodeFeedback() {
    ref.read(rentalContractCodeProvider.notifier).clearFeedback();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<RentalHomeData> homeState = ref.watch(rentalHomeProvider);

    final RentalContractCodeSubmissionState contractCodeState = ref.watch(
      rentalContractCodeProvider,
    );

    return RefreshIndicator(
      onRefresh: _refresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _HeroSection(
              onAddContract:
                  homeState.asData?.value.permissions.canCreateContract == true
                  ? _startAddContract
                  : null,
            ),
            const SizedBox(height: 26),
            homeState.when(
              loading: () => const _LoadingContent(),
              error: (Object error, StackTrace stackTrace) {
                return _ErrorContent(
                  error: error,
                  onRetry: () {
                    ref.invalidate(rentalHomeProvider);
                  },
                );
              },
              data: (RentalHomeData data) {
                return _buildLoadedContent(
                  data: data,
                  contractCodeState: contractCodeState,
                );
              },
            ),
            const SizedBox(height: 24),
            const _TrainingNotice(),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadedContent({
    required RentalHomeData data,
    required RentalContractCodeSubmissionState contractCodeState,
  }) {
    final RentalCategory? categoryFilter = data.hasMultipleCategories
        ? _selectedCategory
        : null;

    final List<RentalContractSummary> filteredContracts = data
        .contractsFor(_selectedFilter)
        .where(
          (RentalContractSummary contract) =>
              categoryFilter == null || contract.category == categoryFilter,
        )
        .toList(growable: false);

    final Map<String, RentalContractSummary> contractsById =
        <String, RentalContractSummary>{
          for (final RentalContractSummary contract in data.contracts)
            contract.contractId: contract,
        };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        RentalContractCodeCard(
          canSubmitContractCode: data.permissions.canSubmitContractCode,
          submissionState: contractCodeState,
          onSubmit: _submitContractCode,
          onInputChanged: _clearContractCodeFeedback,
        ),
        const SizedBox(height: 26),
        _SummaryCounts(
          totalContracts: data.summary.totalContracts,
          needsAttentionCount: data.summary.needsAttentionCount,
        ),
        if (data.needsAttention.isNotEmpty) ...<Widget>[
          const SizedBox(height: 28),
          _SectionHeader(
            title: context.l10n.needsAttention,
            subtitle:
                '${data.needsAttention.length} '
                '${data.needsAttention.length == 1 ? 'item' : 'items'}',
          ),
          const SizedBox(height: 14),
          ...data.needsAttention.map((RentalNeedsAttentionItem item) {
            final RentalContractSummary? contract =
                contractsById[item.contractId];

            if (contract == null) {
              return const SizedBox.shrink();
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: RentalAttentionCard(
                item: item,
                contract: contract,
                onReview: _attentionAction(item),
              ),
            );
          }),
        ],
        if (data.hasMultipleCategories) ...<Widget>[
          const SizedBox(height: 28),
          SingleChildScrollView(
            key: const Key('rental_category_filters'),
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <RentalCategory?>[null, ...data.categories].map((
                RentalCategory? category,
              ) {
                return Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    key: ValueKey<String>(
                      'rental_category_filter_${category?.apiValue ?? 'ALL'}',
                    ),
                    label: Text(category?.label ?? context.l10n.filterAll),
                    selected: categoryFilter == category,
                    onSelected: (_) {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ],
        const SizedBox(height: 28),
        _SectionHeader(
          title: context.l10n.myRentals,
          subtitle:
              '${data.summary.totalContracts} '
              '${data.summary.totalContracts == 1 ? 'contract' : 'contracts'}',
        ),
        const SizedBox(height: 14),
        SegmentedButton<RentalHomeFilter>(
          showSelectedIcon: false,
          segments: RentalHomeFilter.values
              .map(
                (RentalHomeFilter filter) => ButtonSegment<RentalHomeFilter>(
                  value: filter,
                  label: Text(filter.label),
                ),
              )
              .toList(growable: false),
          selected: <RentalHomeFilter>{_selectedFilter},
          onSelectionChanged: (Set<RentalHomeFilter> selection) {
            setState(() {
              _selectedFilter = selection.first;
            });
          },
        ),
        const SizedBox(height: 18),
        if (filteredContracts.isEmpty)
          _EmptyContractsState(
            filter: _selectedFilter,
            canCreateContract: data.permissions.canCreateContract,
            onCreateContract: data.permissions.canCreateContract
                ? _startAddContract
                : null,
          )
        else
          ...filteredContracts.map(
            (RentalContractSummary contract) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: RentalContractCard(
                contract: contract,
                onTap: contract.permissions.canOpen
                    ? () {
                        context.push(
                          AppRoutes.rentalDetails(contract.contractId),
                        );
                      }
                    : null,
              ),
            ),
          ),
      ],
    );
  }

  VoidCallback? _attentionAction(RentalNeedsAttentionItem item) {
    return switch (item.type) {
      RentalNeedsAttentionType.tenantVerification => _tenantVerificationAction(
        item,
      ),

      RentalNeedsAttentionType.tenantContractReview => () {
        context.push(AppRoutes.rentalTenantReview(item.contractId));
      },

      RentalNeedsAttentionType.returnedWithNotes => () {
        context.push(AppRoutes.rentalEdit(item.contractId));
      },
      // Payment Details belongs to the shared Wallet / Payments scope.
      // Do not invent a Rentals-specific route here.
      RentalNeedsAttentionType.paymentIssue => null,

      RentalNeedsAttentionType.terminationRequest => _terminationReviewAction(
        item,
      ),
    };
  }

  VoidCallback? _tenantVerificationAction(RentalNeedsAttentionItem item) {
    final String? requestId = item.requestId;

    if (requestId == null || requestId.trim().isEmpty) {
      return null;
    }

    return () {
      context.push(AppRoutes.rentalVerificationRequest(requestId));
    };
  }

  VoidCallback? _terminationReviewAction(RentalNeedsAttentionItem item) {
    final String? requestId = item.requestId;

    if (requestId == null || requestId.trim().isEmpty) {
      return null;
    }

    return () {
      context.push(
        AppRoutes.rentalTerminationReview(item.contractId, requestId),
      );
    };
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({required this.onAddContract});

  final VoidCallback? onAddContract;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0x0D000666), Color(0x1A000666)],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      context.l10n.rentalManagementUpper,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w800,
                        letterSpacing: L10n.tracking(0.7),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.l10n.manageYourRentals,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Text(
                      context.l10n.rentalsHomeIntro,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: colors.surfaceContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.apartment_outlined,
                  color: colors.primary,
                  size: 30,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: onAddContract,
              icon: const Icon(Icons.add_rounded),
              label: Text(
                context.l10n.addNewContractUpper,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  letterSpacing: L10n.tracking(0.35),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCounts extends StatelessWidget {
  const _SummaryCounts({
    required this.totalContracts,
    required this.needsAttentionCount,
  });

  final int totalContracts;
  final int needsAttentionCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _CountCard(
            icon: Icons.description_outlined,
            label: context.l10n.contracts,
            count: totalContracts,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _CountCard(
            icon: Icons.notifications_active_outlined,
            label: context.l10n.needsAttention,
            count: needsAttentionCount,
          ),
        ),
      ],
    );
  }
}

class _CountCard extends StatelessWidget {
  const _CountCard({
    required this.icon,
    required this.label,
    required this.count,
  });

  final IconData icon;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: <Widget>[
          Icon(icon, color: colors.primary, size: 22),
          const SizedBox(height: 7),
          Text(
            '$count',
            style: theme.textTheme.titleLarge?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          subtitle,
          style: theme.textTheme.labelMedium?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _EmptyContractsState extends StatelessWidget {
  const _EmptyContractsState({
    required this.filter,
    required this.canCreateContract,
    required this.onCreateContract,
  });

  final RentalHomeFilter filter;
  final bool canCreateContract;
  final VoidCallback? onCreateContract;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final String message = switch (filter) {
      RentalHomeFilter.all => context.l10n.noRentalContractsYet,
      RentalHomeFilter.landlord => context.l10n.noRentalsAsLandlord,
      RentalHomeFilter.tenant => context.l10n.noRentalsAsTenant,
    };

    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: <Widget>[
          Icon(
            Icons.home_work_outlined,
            size: 42,
            color: colors.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          if (filter == RentalHomeFilter.all &&
              canCreateContract &&
              onCreateContract != null) ...<Widget>[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onCreateContract,
              icon: const Icon(Icons.add_rounded),
              label: Text(context.l10n.createContract),
            ),
          ],
        ],
      ),
    );
  }
}

class _LoadingContent extends StatelessWidget {
  const _LoadingContent();

  @override
  Widget build(BuildContext context) {
    final Color placeholderColor = Theme.of(
      context,
    ).colorScheme.surfaceContainerHigh;

    return Column(
      children: <Widget>[
        Container(
          height: 250,
          decoration: BoxDecoration(
            color: placeholderColor,
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: <Widget>[
            Expanded(
              child: Container(
                height: 105,
                decoration: BoxDecoration(
                  color: placeholderColor,
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                height: 105,
                decoration: BoxDecoration(
                  color: placeholderColor,
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          height: 210,
          decoration: BoxDecoration(
            color: placeholderColor,
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ],
    );
  }
}

class _ErrorContent extends StatelessWidget {
  const _ErrorContent({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final String message = error is RentalHomeFailure
        ? (error as RentalHomeFailure).message
        : context.l10n.couldNotLoadRentalInfo;

    final bool canRetry =
        error is! RentalHomeFailure || (error as RentalHomeFailure).isRetryable;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: <Widget>[
          Icon(
            Icons.cloud_off_outlined,
            color: colors.onErrorContainer,
            size: 42,
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onErrorContainer,
              height: 1.4,
            ),
          ),
          if (canRetry) ...<Widget>[
            const SizedBox(height: 14),
            TextButton(onPressed: onRetry, child: Text(context.l10n.retry)),
          ],
        ],
      ),
    );
  }
}

class _TrainingNotice extends StatelessWidget {
  const _TrainingNotice();

  @override
  Widget build(BuildContext context) {
    return Text(
      context.l10n.rentalsTrainingNotice,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}
