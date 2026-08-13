import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_details_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_types.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_details_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class RentalContractDetailsScreen extends ConsumerStatefulWidget {
  const RentalContractDetailsScreen({required this.contractId, super.key});

  final String contractId;

  @override
  ConsumerState<RentalContractDetailsScreen> createState() {
    return _RentalContractDetailsScreenState();
  }
}

class _RentalContractDetailsScreenState
    extends ConsumerState<RentalContractDetailsScreen> {
  bool _showFullSchedule = false;

  @override
  void didUpdateWidget(covariant RentalContractDetailsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.contractId == widget.contractId) {
      return;
    }

    _showFullSchedule = false;
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<RentalContractDetails> contractState = ref.watch(
      rentalContractDetailsProvider(widget.contractId),
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) {
          _goToRentalsHome();
        }
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: SafeArea(
          top: false,
          child: contractState.when(
            loading: () {
              return const _ContractDetailsLoadingView();
            },
            error: (Object error, StackTrace stackTrace) {
              final RentalContractDetailsFailure failure =
                  _asContractDetailsFailure(error);

              return _ContractDetailsFailureView(
                failure: failure,
                onRetry: failure.canRetry ? _retryAll : null,
                onReturnHome: _goToRentalsHome,
              );
            },
            data: (RentalContractDetails details) {
              final AsyncValue<RentalContractDetailsPayments> paymentsState =
                  ref.watch(
                    rentalContractDetailsPaymentsProvider(widget.contractId),
                  );

              final AsyncValue<RentalContractDetailsHistory> historyState = ref
                  .watch(
                    rentalContractDetailsHistoryProvider(widget.contractId),
                  );

              final RentalContractDetailsFailure? protectedFailure =
                  _protectedSupplementalFailure(paymentsState) ??
                  _protectedSupplementalFailure(historyState);

              if (protectedFailure != null) {
                return _ContractDetailsFailureView(
                  failure: protectedFailure,
                  onRetry: protectedFailure.canRetry ? _retryAll : null,
                  onReturnHome: _goToRentalsHome,
                );
              }

              return _buildContent(
                context,
                details: details,
                paymentsState: paymentsState,
                historyState: historyState,
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context, {
    required RentalContractDetails details,
    required AsyncValue<RentalContractDetailsPayments> paymentsState,
    required AsyncValue<RentalContractDetailsHistory> historyState,
  }) {
    return RefreshIndicator(
      onRefresh: () async {
        _retryAll();

        await ref.read(rentalContractDetailsProvider(widget.contractId).future);
      },
      child: SingleChildScrollView(
        key: const Key('rental-contract-details-scroll'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 36),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _ContractDetailsHeader(details: details),
                const SizedBox(height: 18),

                _LifecycleNotice(details: details),
                const SizedBox(height: 18),

                _PartiesCard(details: details),
                const SizedBox(height: 18),

                _ContractAndPropertyCard(details: details),
                const SizedBox(height: 18),

                _PaymentConfigurationCard(details: details),
                const SizedBox(height: 18),

                _LatestPaymentsCard(
                  state: paymentsState,
                  onRetry: _retryPayments,
                ),
                const SizedBox(height: 18),

                _FullScheduleCard(
                  details: details,
                  showFullSchedule: _showFullSchedule,
                  onToggleSchedule:
                      details.payment?.hasMoreThanThreeScheduleItems == true
                      ? () {
                          setState(() {
                            _showFullSchedule = !_showFullSchedule;
                          });
                        }
                      : null,
                ),
                const SizedBox(height: 18),

                _TermsAndNotesCard(details: details),
                const SizedBox(height: 18),

                _ContractHistoryCard(
                  state: historyState,
                  onRetry: _retryHistory,
                ),
                const SizedBox(height: 18),

                _TerminationCard(
                  details: details,
                  onEditContract: details.permissions.canEdit
                      ? () {
                          _openEditContract(details.contractId);
                        }
                      : null,
                  onRequestTermination: details.canOpenTerminationRequest
                      ? () {
                          _openTerminationRequest(details.contractId);
                        }
                      : null,
                  onReviewTermination: details.canOpenTerminationReview
                      ? () {
                          final String? requestId =
                              details.termination?.requestId;

                          if (requestId == null) {
                            return;
                          }

                          _openTerminationReview(
                            contractId: details.contractId,
                            requestId: requestId,
                          );
                        }
                      : null,
                ),
                const SizedBox(height: 18),

                const _TrainingNotice(),
                const SizedBox(height: 26),

                OutlinedButton.icon(
                  key: const Key('rental-contract-details-home-button'),
                  onPressed: _goToRentalsHome,
                  icon: const Icon(Icons.home_outlined),
                  label: const Text('BACK TO RENTALS'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _retryAll() {
    ref.invalidate(rentalContractDetailsProvider(widget.contractId));
    ref.invalidate(rentalContractDetailsPaymentsProvider(widget.contractId));
    ref.invalidate(rentalContractDetailsHistoryProvider(widget.contractId));
  }

  void _retryPayments() {
    ref.invalidate(rentalContractDetailsPaymentsProvider(widget.contractId));
  }

  void _retryHistory() {
    ref.invalidate(rentalContractDetailsHistoryProvider(widget.contractId));
  }

  void _goToRentalsHome() {
    context.go(AppRoutes.rentals);
  }

  void _openEditContract(String contractId) {
    final String normalizedContractId = contractId.trim();

    if (normalizedContractId.isEmpty) {
      return;
    }

    context.go('${AppRoutes.rentalDetails(normalizedContractId)}/edit');
  }

  void _openTerminationRequest(String contractId) {
    final String normalizedContractId = contractId.trim();

    if (normalizedContractId.isEmpty) {
      return;
    }

    context.go(
      '${AppRoutes.rentalDetails(normalizedContractId)}/termination/request',
    );
  }

  void _openTerminationReview({
    required String contractId,
    required String requestId,
  }) {
    final String normalizedContractId = contractId.trim();
    final String normalizedRequestId = requestId.trim();

    if (normalizedContractId.isEmpty || normalizedRequestId.isEmpty) {
      return;
    }

    final String encodedRequestId = Uri.encodeComponent(normalizedRequestId);

    context.go(
      '${AppRoutes.rentalDetails(normalizedContractId)}'
      '/termination/$encodedRequestId/review',
    );
  }
}

class _ContractDetailsHeader extends StatelessWidget {
  const _ContractDetailsHeader({required this.details});

  final RentalContractDetails details;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Column(
      children: <Widget>[
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.description_outlined,
            size: 36,
            color: colors.onPrimaryContainer,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Contract Details',
          key: const Key('rental-contract-details-heading'),
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          details.contractName,
          key: const Key('rental-contract-details-contract-name'),
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          details.displayId,
          key: const Key('rental-contract-details-display-id'),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            _StatusPill(
              key: const Key('rental-contract-details-status'),
              icon: _contractStatusIcon(details.status),
              label: details.status.label,
              emphasis: _statusEmphasis(details.status),
            ),
            _StatusPill(
              key: const Key('rental-contract-details-role'),
              icon: details.role == RentalContractRole.landlord
                  ? Icons.key_outlined
                  : Icons.person_outline_rounded,
              label: details.role.label,
              emphasis: _PillEmphasis.neutral,
            ),
            _StatusPill(
              key: const Key('rental-contract-details-revision'),
              icon: Icons.history_rounded,
              label: 'Revision ${details.revisionNumber}',
              emphasis: _PillEmphasis.neutral,
            ),
          ],
        ),
      ],
    );
  }
}

class _LifecycleNotice extends StatelessWidget {
  const _LifecycleNotice({required this.details});

  final RentalContractDetails details;

  @override
  Widget build(BuildContext context) {
    final _LifecyclePresentation presentation = _lifecyclePresentation(details);

    return _InformationBanner(
      key: const Key('rental-contract-details-lifecycle-notice'),
      icon: presentation.icon,
      message: presentation.message,
      tone: presentation.tone,
    );
  }
}

class _PartiesCard extends StatelessWidget {
  const _PartiesCard({required this.details});

  final RentalContractDetails details;

  @override
  Widget build(BuildContext context) {
    return _DetailsSectionCard(
      key: const Key('rental-contract-details-parties'),
      icon: Icons.people_outline_rounded,
      title: 'Parties',
      children: <Widget>[
        _PartyRow(
          label: 'LANDLORD',
          party: details.landlord,
          isCurrentRole: details.role == RentalContractRole.landlord,
        ),
        const _SectionDivider(),
        if (details.tenant != null)
          _PartyRow(
            label: 'TENANT',
            party: details.tenant!,
            isCurrentRole: details.role == RentalContractRole.tenant,
          )
        else
          const _EmptySectionMessage(
            message: 'No tenant is linked to this contract yet.',
          ),
      ],
    );
  }
}

class _PartyRow extends StatelessWidget {
  const _PartyRow({
    required this.label,
    required this.party,
    required this.isCurrentRole,
  });

  final String label;
  final RentalContractDetailsParty party;
  final bool isCurrentRole;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Row(
      children: <Widget>[
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.person_outline_rounded,
            color: colors.onPrimaryContainer,
          ),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                  if (isCurrentRole) ...<Widget>[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: colors.secondaryContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'YOUR ROLE',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSecondaryContainer,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(
                party.fullName,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ContractAndPropertyCard extends StatelessWidget {
  const _ContractAndPropertyCard({required this.details});

  final RentalContractDetails details;

  @override
  Widget build(BuildContext context) {
    final RentalContractDetailsProperty property = details.property;

    return _ExpandableDetailsCard(
      key: const Key('rental-contract-details-contract-property'),
      icon: Icons.home_work_outlined,
      title: 'Contract & Property',
      initiallyExpanded: true,
      children: <Widget>[
        _InfoRow(label: 'Start Date', value: _formatDate(details.startDate)),
        const _SectionDivider(),
        _InfoRow(label: 'End Date', value: _formatDate(details.endDate)),
        const _SectionDivider(),
        _InfoRow(label: 'Property Name', value: property.name),
        const _SectionDivider(),
        _InfoRow(label: 'Property Type', value: property.type.label),
        const _SectionDivider(),
        _InfoRow(label: 'Location', value: property.locationLabel),
        const _SectionDivider(),
        _LongTextValue(
          label: 'DETAILED ADDRESS',
          value: property.detailedAddress,
        ),
        if (property.hasBuildingNumber) ...<Widget>[
          const _SectionDivider(),
          _InfoRow(label: 'Building Number', value: property.buildingNumber!),
        ],
        if (property.hasFloorNumber) ...<Widget>[
          const _SectionDivider(),
          _InfoRow(label: 'Floor Number', value: property.floorNumber!),
        ],
        if (property.hasUnitNumber) ...<Widget>[
          const _SectionDivider(),
          _InfoRow(label: 'Unit Number', value: property.unitNumber!),
        ],
        const _SectionDivider(),
        _PropertyMetrics(property: property),
        const _SectionDivider(),
        _InfoRow(label: 'Furnished', value: property.furnished ? 'Yes' : 'No'),
        if (property.hasDescription) ...<Widget>[
          const _SectionDivider(),
          _LongTextValue(
            label: 'PROPERTY DESCRIPTION',
            value: property.description!,
          ),
        ],
        if (details.hasDescription) ...<Widget>[
          const _SectionDivider(),
          _LongTextValue(
            label: 'CONTRACT DESCRIPTION',
            value: details.description!,
          ),
        ],
      ],
    );
  }
}

class _PropertyMetrics extends StatelessWidget {
  const _PropertyMetrics({required this.property});

  final RentalContractDetailsProperty property;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _MetricBox(
            icon: Icons.bed_outlined,
            label: 'ROOMS',
            value: property.rooms.toString(),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MetricBox(
            icon: Icons.bathtub_outlined,
            label: 'BATHROOMS',
            value: property.bathrooms.toString(),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MetricBox(
            icon: Icons.square_foot_rounded,
            label: 'AREA',
            value: _formatArea(property.approximateAreaSqM),
          ),
        ),
      ],
    );
  }
}

class _MetricBox extends StatelessWidget {
  const _MetricBox({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: <Widget>[
          Icon(icon, size: 20, color: colors.primary),
          const SizedBox(height: 7),
          Text(
            value,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentConfigurationCard extends StatelessWidget {
  const _PaymentConfigurationCard({required this.details});

  final RentalContractDetails details;

  @override
  Widget build(BuildContext context) {
    final RentalContractDetailsPaymentConfiguration? payment = details.payment;

    return _ExpandableDetailsCard(
      key: const Key('rental-contract-details-payment-configuration'),
      icon: Icons.account_balance_wallet_outlined,
      title: 'Payment Configuration',
      initiallyExpanded: true,
      children: <Widget>[
        if (payment == null) ...<Widget>[
          const _EmptySectionMessage(
            message:
                'Persisted payment configuration is not available for the '
                'current contract lifecycle state.',
          ),
          const SizedBox(height: 12),
          const _InformationNotice(
            message:
                'DARRA does not create an authoritative payment schedule '
                'locally before the backend returns one.',
          ),
        ] else ...<Widget>[
          _InfoRow(
            label: 'Monthly Rent',
            value: _formatJod(payment.monthlyRent),
            emphasize: true,
          ),
          const _SectionDivider(),
          _InfoRow(
            label: 'Payment Frequency',
            value: payment.paymentFrequency.label,
          ),
          const _SectionDivider(),
          _InfoRow(
            label: 'Scheduled Payment',
            value: _formatJod(payment.scheduledPaymentAmount),
            emphasize: true,
          ),
          const _SectionDivider(),
          _InfoRow(
            label: 'Upfront Payment',
            value: payment.upfront.received ? 'Received' : 'Not received',
          ),
          const _SectionDivider(),
          _InfoRow(
            label: 'Upfront Amount',
            value: _formatJod(payment.upfront.amount),
          ),
          const _SectionDivider(),
          _InfoRow(
            label: 'Full Months Covered',
            value: payment.upfront.fullMonthsCovered.toString(),
          ),
          const _SectionDivider(),
          _InfoRow(
            label: 'Remainder Amount',
            value: _formatJod(payment.upfront.remainderAmount),
          ),
          if (payment.upfront.hasFirstDeductionDate) ...<Widget>[
            const _SectionDivider(),
            _InfoRow(
              label: 'First Deduction Date',
              value: _formatDate(payment.upfront.firstDeductionDate!),
            ),
          ],
          if (payment.upfront.hasRemainder) ...<Widget>[
            const SizedBox(height: 14),
            const _InformationNotice(
              message:
                  'The backend controls how an upfront remainder affects '
                  'future deductions. DARRA does not invent a remainder rule.',
            ),
          ],
        ],
      ],
    );
  }
}

class _LatestPaymentsCard extends StatelessWidget {
  const _LatestPaymentsCard({required this.state, required this.onRetry});

  final AsyncValue<RentalContractDetailsPayments> state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return _ExpandableDetailsCard(
      key: const Key('rental-contract-details-latest-payments'),
      icon: Icons.history_rounded,
      title: 'Latest 6 Payments',
      initiallyExpanded: true,
      children: <Widget>[
        state.when(
          loading: () {
            return const _SectionLoading(
              message: 'Loading latest payment records...',
            );
          },
          error: (Object error, StackTrace stackTrace) {
            final RentalContractDetailsFailure failure =
                _asContractDetailsFailure(error);

            return _SectionFailure(
              key: const Key('rental-contract-details-payments-error'),
              failure: failure,
              onRetry: failure.canRetry ? onRetry : null,
            );
          },
          data: (RentalContractDetailsPayments payments) {
            if (payments.isEmpty) {
              return const _EmptySectionMessage(
                message: 'No payment records are available yet.',
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (
                  int index = 0;
                  index < payments.payments.length;
                  index += 1
                ) ...<Widget>[
                  _PaymentRecordRow(record: payments.payments[index]),
                  if (index != payments.payments.length - 1)
                    const Divider(height: 22),
                ],
                const SizedBox(height: 12),
                const _InformationNotice(
                  message:
                      'These are the latest six simulated payment records, '
                      'not the latest six calendar months.',
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _PaymentRecordRow extends StatelessWidget {
  const _PaymentRecordRow({required this.record});

  final RentalContractDetailsPaymentRecord record;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final _PaymentStatusPresentation presentation = _paymentStatusPresentation(
      record.status,
    );

    return Container(
      key: Key('rental-contract-details-payment-row-${record.paymentId}'),
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Icon(
              presentation.icon,
              size: 21,
              color: presentation.foreground(colors),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Payment ${record.paymentNumber}',
                  key: Key(
                    'rental-contract-details-payment-number-${record.paymentId}',
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Covered ${_formatDate(record.periodStart)} – '
                  '${_formatDate(record.periodEnd)}',
                  key: Key(
                    'rental-contract-details-payment-period-${record.paymentId}',
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Due ${_formatDate(record.scheduledDate)}',
                  key: Key(
                    'rental-contract-details-payment-due-${record.paymentId}',
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                if (record.paidAt != null) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    'Paid ${_formatDateTime(record.paidAt!)}',
                    key: Key(
                      'rental-contract-details-payment-paid-at-${record.paymentId}',
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                _CompactStatusBadge(
                  icon: presentation.icon,
                  label: record.status.label.toUpperCase(),
                  background: presentation.background(colors),
                  foreground: presentation.foreground(colors),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            _formatJod(record.amount),
            key: Key(
              'rental-contract-details-payment-amount-${record.paymentId}',
            ),
            textAlign: TextAlign.end,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _FullScheduleCard extends StatelessWidget {
  const _FullScheduleCard({
    required this.details,
    required this.showFullSchedule,
    required this.onToggleSchedule,
  });

  final RentalContractDetails details;
  final bool showFullSchedule;
  final VoidCallback? onToggleSchedule;

  @override
  Widget build(BuildContext context) {
    final RentalContractDetailsPaymentConfiguration? payment = details.payment;

    final List<RentalContractDetailsScheduleItem> visibleItems = payment == null
        ? const <RentalContractDetailsScheduleItem>[]
        : showFullSchedule
        ? payment.schedule
        : payment.firstThreeScheduleItems;

    return _ExpandableDetailsCard(
      key: const Key('rental-contract-details-full-schedule'),
      icon: Icons.calendar_month_outlined,
      title: 'Full Payment Schedule',
      initiallyExpanded: false,
      children: <Widget>[
        if (payment == null || !payment.hasSchedule) ...<Widget>[
          const _EmptySectionMessage(
            message:
                'No authoritative persisted payment schedule is available '
                'for this contract.',
          ),
        ] else ...<Widget>[
          const _ScheduleTableHeader(),
          const SizedBox(height: 8),
          for (int index = 0; index < visibleItems.length; index++) ...<Widget>[
            _ScheduleRow(item: visibleItems[index]),
            if (index != visibleItems.length - 1) const Divider(height: 18),
          ],
          if (onToggleSchedule != null) ...<Widget>[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                key: const Key('rental-contract-details-toggle-schedule'),
                onPressed: onToggleSchedule,
                icon: Icon(
                  showFullSchedule
                      ? Icons.expand_less_rounded
                      : Icons.expand_more_rounded,
                ),
                label: Text(
                  showFullSchedule
                      ? 'SHOW LESS'
                      : 'VIEW FULL SCHEDULE (${payment.schedule.length})',
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          const _InformationNotice(
            message:
                'The schedule shown here is backend-authoritative simulated '
                'data. DARRA does not recalculate persisted schedule rows.',
          ),
        ],
      ],
    );
  }
}

class _ScheduleTableHeader extends StatelessWidget {
  const _ScheduleTableHeader();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final TextStyle? style = theme.textTheme.labelSmall?.copyWith(
      color: colors.onSurfaceVariant,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.4,
    );

    return Row(
      children: <Widget>[
        SizedBox(width: 38, child: Text('#', style: style)),
        Expanded(flex: 3, child: Text('PERIOD', style: style)),
        Expanded(
          flex: 2,
          child: Text('AMOUNT', textAlign: TextAlign.end, style: style),
        ),
      ],
    );
  }
}

class _ScheduleRow extends StatelessWidget {
  const _ScheduleRow({required this.item});

  final RentalContractDetailsScheduleItem item;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 38,
          child: Text(
            item.sequence.toString(),
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '${_formatDate(item.periodStart)} – '
                '${_formatDate(item.periodEnd)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Scheduled ${_formatDate(item.scheduledDate)}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                _statusLabel(item.status),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: Text(
            _formatJod(item.amount),
            textAlign: TextAlign.end,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}

class _TermsAndNotesCard extends StatelessWidget {
  const _TermsAndNotesCard({required this.details});

  final RentalContractDetails details;

  @override
  Widget build(BuildContext context) {
    return _DetailsSectionCard(
      key: const Key('rental-contract-details-terms-notes'),
      icon: Icons.notes_outlined,
      title: 'Terms & Notes',
      children: <Widget>[
        _LongTextValue(
          label: 'TERMS',
          value: details.hasTerms
              ? details.terms!
              : 'No contract terms were provided.',
        ),
        const _SectionDivider(),
        _LongTextValue(
          label: 'LANDLORD NOTES',
          value: details.hasLandlordNotes
              ? details.notes!
              : 'No landlord notes were provided.',
        ),
      ],
    );
  }
}

class _ContractHistoryCard extends StatelessWidget {
  const _ContractHistoryCard({required this.state, required this.onRetry});

  final AsyncValue<RentalContractDetailsHistory> state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return _ExpandableDetailsCard(
      key: const Key('rental-contract-details-history'),
      icon: Icons.timeline_outlined,
      title: 'Review & Contract History',
      initiallyExpanded: false,
      children: <Widget>[
        state.when(
          loading: () {
            return const _SectionLoading(
              message: 'Loading contract history...',
            );
          },
          error: (Object error, StackTrace stackTrace) {
            final RentalContractDetailsFailure failure =
                _asContractDetailsFailure(error);

            return _SectionFailure(
              key: const Key('rental-contract-details-history-error'),
              failure: failure,
              onRetry: failure.canRetry ? onRetry : null,
            );
          },
          data: (RentalContractDetailsHistory history) {
            if (history.isEmpty) {
              return const _EmptySectionMessage(
                message: 'No contract history is available yet.',
              );
            }

            return Column(
              children: <Widget>[
                for (
                  int index = 0;
                  index < history.items.length;
                  index++
                ) ...<Widget>[
                  _HistoryItem(item: history.items[index]),
                  if (index != history.items.length - 1)
                    const Divider(height: 24),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _HistoryItem extends StatelessWidget {
  const _HistoryItem({required this.item});

  final RentalContractDetailsHistoryItem item;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Icon(_historyIcon(item.kind), size: 20, color: colors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      item.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  if (item.hasRevisionNumber)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'R${item.revisionNumber}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                item.description,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                _formatDateTime(item.occurredAt),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TerminationCard extends StatelessWidget {
  const _TerminationCard({
    required this.details,
    required this.onEditContract,
    required this.onRequestTermination,
    required this.onReviewTermination,
  });

  final RentalContractDetails details;
  final VoidCallback? onEditContract;
  final VoidCallback? onRequestTermination;
  final VoidCallback? onReviewTermination;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return _DetailsSectionCard(
      key: const Key('rental-contract-details-actions'),
      icon: Icons.rule_outlined,
      title: 'Contract Actions',
      children: <Widget>[
        if (details.isHistoricalReadOnly) ...<Widget>[
          const _InformationBanner(
            icon: Icons.lock_outline_rounded,
            message:
                'This contract is preserved as a historical read-only record. '
                'No contract-changing action is available.',
            tone: _BannerTone.neutral,
          ),
        ] else if (details.hasPendingTermination) ...<Widget>[
          _PendingTerminationSummary(details: details),
        ] else ...<Widget>[
          const _InformationNotice(
            message:
                'Available actions are controlled by the backend for your '
                'current role and the current contract lifecycle state.',
          ),
        ],

        if (onEditContract != null) ...<Widget>[
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('rental-contract-details-edit-button'),
              onPressed: onEditContract,
              icon: const Icon(Icons.edit_outlined),
              label: const Text('EDIT CONTRACT'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
          ),
        ],

        if (onReviewTermination != null) ...<Widget>[
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: const Key(
                'rental-contract-details-review-termination-button',
              ),
              onPressed: onReviewTermination,
              icon: const Icon(Icons.rule_outlined),
              label: const Text('REVIEW TERMINATION REQUEST'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
              ),
            ),
          ),
        ],

        if (onRequestTermination != null) ...<Widget>[
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key(
                'rental-contract-details-request-termination-button',
              ),
              onPressed: onRequestTermination,
              icon: const Icon(Icons.cancel_outlined),
              label: const Text('REQUEST TERMINATION'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
                foregroundColor: colors.error,
                side: BorderSide(color: colors.error.withValues(alpha: 0.55)),
              ),
            ),
          ),
        ],

        if (onEditContract == null &&
            onReviewTermination == null &&
            onRequestTermination == null &&
            !details.isHistoricalReadOnly &&
            !details.hasPendingTermination) ...<Widget>[
          const SizedBox(height: 12),
          const _EmptySectionMessage(
            message:
                'No contract action is currently available for your role '
                'and contract status.',
          ),
        ],
      ],
    );
  }
}

class _PendingTerminationSummary extends StatelessWidget {
  const _PendingTerminationSummary({required this.details});

  final RentalContractDetails details;

  @override
  Widget build(BuildContext context) {
    final RentalContractDetailsTerminationSummary termination =
        details.termination!;

    final bool requester = details.isCurrentUserTerminationRequester;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _InformationBanner(
          key: const Key('rental-contract-details-termination-pending'),
          icon: requester
              ? Icons.schedule_rounded
              : Icons.notification_important_outlined,
          message: requester
              ? 'Your termination request is pending the other party’s '
                    'decision. The contract is not terminated yet.'
              : 'A termination request from the other party is pending your '
                    'decision. The contract is not terminated yet.',
          tone: _BannerTone.warning,
        ),
        const SizedBox(height: 12),
        _InfoRow(
          label: 'Request Status',
          value: _statusLabel(termination.status),
        ),
        const _SectionDivider(),
        _InfoRow(
          label: 'Requested At',
          value: _formatDateTime(termination.requestedAt),
        ),
      ],
    );
  }
}

class _TrainingNotice extends StatelessWidget {
  const _TrainingNotice();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      key: const Key('rental-contract-details-training-notice'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.science_outlined, size: 21, color: colors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Training mode: this contract, property, payment schedule, '
              'payments, balances, and financial activity use simulated data '
              'only. No real money is processed, and in-app acceptance is not '
              'represented as a legal electronic signature.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailsSectionCard extends StatelessWidget {
  const _DetailsSectionCard({
    required this.icon,
    required this.title,
    required this.children,
    super.key,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.72),
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.035),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _SectionHeading(icon: icon, title: title),
          const SizedBox(height: 18),
          ...children,
        ],
      ),
    );
  }
}

class _ExpandableDetailsCard extends StatelessWidget {
  const _ExpandableDetailsCard({
    required this.icon,
    required this.title,
    required this.initiallyExpanded,
    required this.children,
    super.key,
  });

  final IconData icon;
  final String title;
  final bool initiallyExpanded;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Material(
      color: colors.surfaceContainerLowest,
      elevation: 1,
      shadowColor: colors.shadow.withValues(alpha: 0.12),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.72)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          maintainState: true,
          tilePadding: const EdgeInsets.fromLTRB(18, 8, 12, 8),
          childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
          leading: _SectionIcon(icon: icon),
          title: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
          children: <Widget>[
            Align(
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        _SectionIcon(icon: icon),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
        ),
      ],
    );
  }
}

class _SectionIcon extends StatelessWidget {
  const _SectionIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Icon(icon, color: colors.onPrimaryContainer),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.icon,
    required this.label,
    required this.emphasis,
    super.key,
  });

  final IconData icon;
  final String label;
  final _PillEmphasis emphasis;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final Color background = switch (emphasis) {
      _PillEmphasis.positive => colors.primaryContainer,
      _PillEmphasis.warning => colors.secondaryContainer,
      _PillEmphasis.error => colors.errorContainer,
      _PillEmphasis.neutral => colors.surfaceContainerHigh,
    };

    final Color foreground = switch (emphasis) {
      _PillEmphasis.positive => colors.onPrimaryContainer,
      _PillEmphasis.warning => colors.onSecondaryContainer,
      _PillEmphasis.error => colors.onErrorContainer,
      _PillEmphasis.neutral => colors.onSurfaceVariant,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

enum _PillEmphasis { positive, warning, error, neutral }

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 18),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: emphasize ? colors.primary : colors.onSurface,
              fontWeight: emphasize ? FontWeight.w900 : FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _LongTextValue extends StatelessWidget {
  const _LongTextValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 7),
        Text(value, style: theme.textTheme.bodyMedium?.copyWith(height: 1.5)),
      ],
    );
  }
}

class _SectionDivider extends StatelessWidget {
  const _SectionDivider();

  @override
  Widget build(BuildContext context) {
    return const Divider(height: 24);
  }
}

class _EmptySectionMessage extends StatelessWidget {
  const _EmptySectionMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Text(
      message,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: colors.onSurfaceVariant,
        height: 1.5,
      ),
    );
  }
}

class _InformationNotice extends StatelessWidget {
  const _InformationNotice({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: colors.secondaryContainer.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            Icons.info_outline_rounded,
            size: 20,
            color: colors.onSecondaryContainer,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSecondaryContainer,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _BannerTone { neutral, positive, warning, error }

class _InformationBanner extends StatelessWidget {
  const _InformationBanner({
    required this.icon,
    required this.message,
    required this.tone,
    super.key,
  });

  final IconData icon;
  final String message;
  final _BannerTone tone;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final Color background = switch (tone) {
      _BannerTone.positive => colors.primaryContainer,
      _BannerTone.warning => colors.secondaryContainer,
      _BannerTone.error => colors.errorContainer,
      _BannerTone.neutral => colors.surfaceContainerHigh,
    };

    final Color foreground = switch (tone) {
      _BannerTone.positive => colors.onPrimaryContainer,
      _BannerTone.warning => colors.onSecondaryContainer,
      _BannerTone.error => colors.onErrorContainer,
      _BannerTone.neutral => colors.onSurfaceVariant,
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 21, color: foreground),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactStatusBadge extends StatelessWidget {
  const _CompactStatusBadge({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: foreground),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLoading extends StatelessWidget {
  const _SectionLoading({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const LinearProgressIndicator(),
        const SizedBox(height: 10),
        Text(
          message,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _SectionFailure extends StatelessWidget {
  const _SectionFailure({
    required this.failure,
    required this.onRetry,
    super.key,
  });

  final RentalContractDetailsFailure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.error_outline_rounded, color: colors.onErrorContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              failure.message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onErrorContainer,
                height: 1.45,
              ),
            ),
          ),
          if (onRetry != null) ...<Widget>[
            const SizedBox(width: 8),
            TextButton(onPressed: onRetry, child: const Text('RETRY')),
          ],
        ],
      ),
    );
  }
}

class _ContractDetailsLoadingView extends StatelessWidget {
  const _ContractDetailsLoadingView();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      key: const Key('rental-contract-details-loading'),
      padding: const EdgeInsets.fromLTRB(20, 34, 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            children: <Widget>[
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHigh,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(height: 22),
              _SkeletonBlock(
                width: 220,
                height: 24,
                color: colors.surfaceContainerHigh,
              ),
              const SizedBox(height: 10),
              _SkeletonBlock(
                width: 120,
                height: 14,
                color: colors.surfaceContainerHigh,
              ),
              const SizedBox(height: 28),
              _SkeletonCard(height: 92, color: colors.surfaceContainerLow),
              const SizedBox(height: 18),
              _SkeletonCard(height: 140, color: colors.surfaceContainerLow),
              const SizedBox(height: 18),
              _SkeletonCard(height: 320, color: colors.surfaceContainerLow),
              const SizedBox(height: 18),
              _SkeletonCard(height: 240, color: colors.surfaceContainerLow),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({
    required this.width,
    required this.height,
    required this.color,
  });

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard({required this.height, required this.color});

  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
    );
  }
}

class _ContractDetailsFailureView extends StatelessWidget {
  const _ContractDetailsFailureView({
    required this.failure,
    required this.onRetry,
    required this.onReturnHome,
  });

  final RentalContractDetailsFailure failure;
  final VoidCallback? onRetry;
  final VoidCallback onReturnHome;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final _FailurePresentation presentation = _failurePresentation(failure);

    return Center(
      child: SingleChildScrollView(
        key: const Key('rental-contract-details-failure'),
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            children: <Widget>[
              Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  color: presentation.isError
                      ? colors.errorContainer
                      : colors.surfaceContainerHigh,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  presentation.icon,
                  size: 38,
                  color: presentation.isError
                      ? colors.onErrorContainer
                      : colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 22),
              Text(
                presentation.title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                failure.message,
                key: const Key('rental-contract-details-failure-message'),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 26),
              if (onRetry != null) ...<Widget>[
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const Key('rental-contract-details-retry-button'),
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('RETRY'),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  key: const Key('rental-contract-details-failure-home-button'),
                  onPressed: onReturnHome,
                  icon: const Icon(Icons.home_outlined),
                  label: const Text('BACK TO RENTALS'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FailurePresentation {
  const _FailurePresentation({
    required this.title,
    required this.icon,
    required this.isError,
  });

  final String title;
  final IconData icon;
  final bool isError;
}

class _LifecyclePresentation {
  const _LifecyclePresentation({
    required this.icon,
    required this.message,
    required this.tone,
  });

  final IconData icon;
  final String message;
  final _BannerTone tone;
}

class _PaymentStatusPresentation {
  const _PaymentStatusPresentation({required this.icon, required this.tone});

  final IconData icon;
  final _BannerTone tone;

  Color background(ColorScheme colors) {
    return switch (tone) {
      _BannerTone.positive => colors.primaryContainer,
      _BannerTone.warning => colors.secondaryContainer,
      _BannerTone.error => colors.errorContainer,
      _BannerTone.neutral => colors.surfaceContainerHigh,
    };
  }

  Color foreground(ColorScheme colors) {
    return switch (tone) {
      _BannerTone.positive => colors.onPrimaryContainer,
      _BannerTone.warning => colors.onSecondaryContainer,
      _BannerTone.error => colors.onErrorContainer,
      _BannerTone.neutral => colors.onSurfaceVariant,
    };
  }
}

RentalContractDetailsFailure _asContractDetailsFailure(Object error) {
  if (error is RentalContractDetailsFailure) {
    return error;
  }

  return RentalContractDetailsFailure.unexpected();
}

RentalContractDetailsFailure? _protectedSupplementalFailure<T>(
  AsyncValue<T> state,
) {
  final Object? error = state.error;

  if (error is RentalContractDetailsFailure && error.shouldHideProtectedData) {
    return error;
  }

  return null;
}

_FailurePresentation _failurePresentation(
  RentalContractDetailsFailure failure,
) {
  return switch (failure.type) {
    RentalContractDetailsFailureType.authenticationRequired =>
      const _FailurePresentation(
        title: 'Session Required',
        icon: Icons.lock_clock_outlined,
        isError: true,
      ),
    RentalContractDetailsFailureType.permissionDenied =>
      const _FailurePresentation(
        title: 'Access Not Available',
        icon: Icons.lock_outline_rounded,
        isError: true,
      ),
    RentalContractDetailsFailureType.notFound => const _FailurePresentation(
      title: 'Contract Not Found',
      icon: Icons.search_off_rounded,
      isError: false,
    ),
    RentalContractDetailsFailureType.inconsistentResponse =>
      const _FailurePresentation(
        title: 'Unable to Display Contract',
        icon: Icons.warning_amber_rounded,
        isError: true,
      ),
    _ => const _FailurePresentation(
      title: 'Unable to Load Contract',
      icon: Icons.error_outline_rounded,
      isError: true,
    ),
  };
}

_LifecyclePresentation _lifecyclePresentation(RentalContractDetails details) {
  return switch (details.status) {
    RentalContractStatus.draft => const _LifecyclePresentation(
      icon: Icons.edit_note_rounded,
      message:
          'This contract is still a draft. Available actions remain '
          'backend-authoritative.',
      tone: _BannerTone.neutral,
    ),
    RentalContractStatus.waitingForTenantVerification =>
      const _LifecyclePresentation(
        icon: Icons.person_search_outlined,
        message:
            'The contract is waiting for landlord verification of the '
            'intended tenant account.',
        tone: _BannerTone.warning,
      ),
    RentalContractStatus.tenantVerificationRejected =>
      const _LifecyclePresentation(
        icon: Icons.person_off_outlined,
        message:
            'The tenant-link verification request was rejected. The backend '
            'controls any next available action.',
        tone: _BannerTone.warning,
      ),
    RentalContractStatus.waitingForTenantReview => const _LifecyclePresentation(
      icon: Icons.fact_check_outlined,
      message:
          'The linked tenant can review the current authoritative revision.',
      tone: _BannerTone.warning,
    ),
    RentalContractStatus.returnedWithNotes => const _LifecyclePresentation(
      icon: Icons.assignment_return_outlined,
      message:
          'The tenant returned this revision with notes. The landlord may '
          'edit only when the backend grants edit permission.',
      tone: _BannerTone.warning,
    ),
    RentalContractStatus.approved => const _LifecyclePresentation(
      icon: Icons.check_circle_outline_rounded,
      message:
          'The tenant approved this revision. APPROVED remains distinct from '
          'ACTIVE until the backend returns a newer lifecycle state.',
      tone: _BannerTone.positive,
    ),
    RentalContractStatus.readyToStart => const _LifecyclePresentation(
      icon: Icons.event_available_outlined,
      message:
          'The backend currently reports this contract as ready to start. '
          'Flutter does not activate it locally.',
      tone: _BannerTone.positive,
    ),
    RentalContractStatus.active => const _LifecyclePresentation(
      icon: Icons.play_circle_outline_rounded,
      message:
          'The backend currently reports this contract as active. All payment '
          'and termination behavior remains backend-authoritative.',
      tone: _BannerTone.positive,
    ),
    RentalContractStatus.expired => const _LifecyclePresentation(
      icon: Icons.history_toggle_off_rounded,
      message:
          'This expired contract is preserved as a historical read-only '
          'record.',
      tone: _BannerTone.neutral,
    ),
    RentalContractStatus.terminationRequested => const _LifecyclePresentation(
      icon: Icons.schedule_rounded,
      message:
          'A mutual termination request is pending. The contract is not '
          'terminated merely because a request exists.',
      tone: _BannerTone.warning,
    ),
    RentalContractStatus.terminationRejected => const _LifecyclePresentation(
      icon: Icons.undo_rounded,
      message:
          'The previous termination request was rejected. The backend '
          'controls the current contract lifecycle and available actions.',
      tone: _BannerTone.neutral,
    ),
    RentalContractStatus.terminated => const _LifecyclePresentation(
      icon: Icons.lock_outline_rounded,
      message:
          'This contract was terminated through the mutual termination '
          'workflow and is preserved as a historical read-only record.',
      tone: _BannerTone.neutral,
    ),
    RentalContractStatus.cancelled => const _LifecyclePresentation(
      icon: Icons.cancel_outlined,
      message:
          'The backend reports this contract as cancelled. No cancellation '
          'behavior is inferred by Flutter.',
      tone: _BannerTone.neutral,
    ),
  };
}

_PillEmphasis _statusEmphasis(RentalContractStatus status) {
  return switch (status) {
    RentalContractStatus.approved ||
    RentalContractStatus.readyToStart ||
    RentalContractStatus.active => _PillEmphasis.positive,

    RentalContractStatus.waitingForTenantVerification ||
    RentalContractStatus.waitingForTenantReview ||
    RentalContractStatus.returnedWithNotes ||
    RentalContractStatus.terminationRequested => _PillEmphasis.warning,

    RentalContractStatus.tenantVerificationRejected ||
    RentalContractStatus.cancelled => _PillEmphasis.error,

    RentalContractStatus.draft ||
    RentalContractStatus.expired ||
    RentalContractStatus.terminationRejected ||
    RentalContractStatus.terminated => _PillEmphasis.neutral,
  };
}

IconData _contractStatusIcon(RentalContractStatus status) {
  return switch (status) {
    RentalContractStatus.draft => Icons.edit_note_rounded,
    RentalContractStatus.waitingForTenantVerification =>
      Icons.person_search_outlined,
    RentalContractStatus.tenantVerificationRejected =>
      Icons.person_off_outlined,
    RentalContractStatus.waitingForTenantReview => Icons.fact_check_outlined,
    RentalContractStatus.returnedWithNotes => Icons.assignment_return_outlined,
    RentalContractStatus.approved => Icons.check_circle_outline_rounded,
    RentalContractStatus.readyToStart => Icons.event_available_outlined,
    RentalContractStatus.active => Icons.play_circle_outline_rounded,
    RentalContractStatus.expired => Icons.history_toggle_off_rounded,
    RentalContractStatus.terminationRequested => Icons.schedule_rounded,
    RentalContractStatus.terminationRejected => Icons.undo_rounded,
    RentalContractStatus.terminated => Icons.lock_outline_rounded,
    RentalContractStatus.cancelled => Icons.cancel_outlined,
  };
}

_PaymentStatusPresentation _paymentStatusPresentation(
  RentalContractDetailsPaymentStatus status,
) {
  return switch (status) {
    RentalContractDetailsPaymentStatus.paid => const _PaymentStatusPresentation(
      icon: Icons.check_circle_outline_rounded,
      tone: _BannerTone.positive,
    ),
    RentalContractDetailsPaymentStatus.scheduled =>
      const _PaymentStatusPresentation(
        icon: Icons.schedule_rounded,
        tone: _BannerTone.neutral,
      ),
    RentalContractDetailsPaymentStatus.due => const _PaymentStatusPresentation(
      icon: Icons.event_available_outlined,
      tone: _BannerTone.warning,
    ),
    RentalContractDetailsPaymentStatus.processing ||
    RentalContractDetailsPaymentStatus.retrying =>
      const _PaymentStatusPresentation(
        icon: Icons.sync_rounded,
        tone: _BannerTone.warning,
      ),
    RentalContractDetailsPaymentStatus.failed ||
    RentalContractDetailsPaymentStatus.overdue =>
      const _PaymentStatusPresentation(
        icon: Icons.error_outline_rounded,
        tone: _BannerTone.error,
      ),
  };
}

IconData _historyIcon(RentalContractDetailsHistoryKind kind) {
  return switch (kind) {
    RentalContractDetailsHistoryKind.contractCreated => Icons.note_add_outlined,
    RentalContractDetailsHistoryKind.tenantLink =>
      Icons.person_add_alt_1_outlined,
    RentalContractDetailsHistoryKind.tenantReview => Icons.fact_check_outlined,
    RentalContractDetailsHistoryKind.revision => Icons.history_rounded,
    RentalContractDetailsHistoryKind.statusChange => Icons.swap_horiz_rounded,
    RentalContractDetailsHistoryKind.termination => Icons.rule_outlined,
    RentalContractDetailsHistoryKind.paymentStatus => Icons.payments_outlined,
    RentalContractDetailsHistoryKind.other => Icons.info_outline_rounded,
  };
}

String _formatJod(double value) {
  return 'JOD ${value.toStringAsFixed(2)}';
}

String _formatArea(double value) {
  final String formatted = value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);

  return '$formatted m²';
}

String _formatDate(DateTime value) {
  final DateTime localValue = value.toLocal();

  const List<String> months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  return '${months[localValue.month - 1]} '
      '${localValue.day}, ${localValue.year}';
}

String _formatDateTime(DateTime value) {
  final DateTime localValue = value.toLocal();

  final int hour12 = localValue.hour % 12 == 0 ? 12 : localValue.hour % 12;

  final String minute = localValue.minute.toString().padLeft(2, '0');
  final String period = localValue.hour >= 12 ? 'PM' : 'AM';

  return '${_formatDate(localValue)} • '
      '$hour12:$minute $period';
}

String _statusLabel(String value) {
  final String normalized = value.trim();

  if (normalized.isEmpty) {
    return 'Unknown';
  }

  return normalized
      .split('_')
      .where((String part) => part.isNotEmpty)
      .map((String part) {
        final String lower = part.toLowerCase();

        return '${lower[0].toUpperCase()}${lower.substring(1)}';
      })
      .join(' ');
}
