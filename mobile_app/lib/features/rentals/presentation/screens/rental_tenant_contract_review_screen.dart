import 'package:darra_app/features/rentals/presentation/widgets/rental_contract_attachments_widgets.dart';
import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_types.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_tenant_contract_review_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_tenant_contract_review_provider.dart';
import 'package:darra_app/features/rentals/presentation/widgets/rental_category_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class RentalTenantContractReviewScreen extends ConsumerStatefulWidget {
  const RentalTenantContractReviewScreen({required this.contractId, super.key});

  final String contractId;

  @override
  ConsumerState<RentalTenantContractReviewScreen> createState() {
    return _RentalTenantContractReviewScreenState();
  }
}

class _RentalTenantContractReviewScreenState
    extends ConsumerState<RentalTenantContractReviewScreen> {
  bool _showFullSchedule = false;

  /// Vehicle contracts: renter's driving-license acknowledgment, required
  /// before Approve is enabled (never for Return With Notes).
  bool _drivingLicenseConfirmed = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      ref
          .read(rentalTenantContractReviewProvider.notifier)
          .load(widget.contractId);
    });
  }

  @override
  void didUpdateWidget(covariant RentalTenantContractReviewScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.contractId == widget.contractId) {
      return;
    }

    _showFullSchedule = false;
    _drivingLicenseConfirmed = false;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      ref
          .read(rentalTenantContractReviewProvider.notifier)
          .load(widget.contractId, force: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final RentalTenantContractReviewState state = ref.watch(
      rentalTenantContractReviewProvider,
    );

    final RentalTenantContractReview? review = state.review;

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
          child: _buildBody(context, state: state, review: review),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required RentalTenantContractReviewState state,
    required RentalTenantContractReview? review,
  }) {
    if ((state.isIdle || state.isLoading) && review == null) {
      return const _ContractReviewLoadingView();
    }

    if (state.hasFailure && review == null) {
      return _ContractReviewFailureView(
        failure:
            state.failure ?? RentalTenantContractReviewFailure.unexpected(),
        onRetry: state.canRetry
            ? () {
                ref.read(rentalTenantContractReviewProvider.notifier).retry();
              }
            : null,
        onReturnHome: _goToRentalsHome,
      );
    }

    if (review == null) {
      return _ContractReviewFailureView(
        failure: RentalTenantContractReviewFailure.unexpected(),
        onRetry: () {
          ref
              .read(rentalTenantContractReviewProvider.notifier)
              .load(widget.contractId, force: true);
        },
        onReturnHome: _goToRentalsHome,
      );
    }

    return SingleChildScrollView(
      key: const Key('tenant-contract-review-scroll'),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _ReviewHeader(review: review),
              const SizedBox(height: 22),

              if (state.feedbackMessage != null) ...<Widget>[
                _FeedbackBanner(
                  message: state.feedbackMessage!,
                  status: review.status,
                ),
                const SizedBox(height: 16),
              ],

              if (state.hasFailure) ...<Widget>[
                _InlineFailureBanner(
                  failure:
                      state.failure ??
                      RentalTenantContractReviewFailure.unexpected(),
                  onRetry: state.canRetry
                      ? () {
                          ref
                              .read(rentalTenantContractReviewProvider.notifier)
                              .retry();
                        }
                      : null,
                ),
                const SizedBox(height: 16),
              ],

              if (state.isLoading) ...<Widget>[
                const LinearProgressIndicator(
                  key: Key('tenant-contract-review-refresh-progress'),
                ),
                const SizedBox(height: 16),
              ],

              _LandlordCard(landlord: review.landlord),
              const SizedBox(height: 18),

              _ContractInformationCard(review: review),
              const SizedBox(height: 18),

              _PropertyCard(property: review.property),
              const SizedBox(height: 18),

              _PaymentConfigurationCard(review: review),
              const SizedBox(height: 18),

              _ScheduleCard(
                review: review,
                showFullSchedule: _showFullSchedule,
                onToggleSchedule: review.hasMoreThanThreeScheduleItems
                    ? () {
                        setState(() {
                          _showFullSchedule = !_showFullSchedule;
                        });
                      }
                    : null,
              ),
              const SizedBox(height: 18),

              _TermsAndNotesCard(review: review),
              const SizedBox(height: 18),

              RentalContractAttachmentsGallery(
                contractId: review.contractId,
                attachments: review.attachments,
                footnote: review.isWaitingForTenantReview
                    ? '${context.l10n.contractAttachmentsViewingNotApproval} '
                          '${context.l10n.contractAttachmentsSupportingOnly}'
                    : context.l10n.contractAttachmentsSupportingOnly,
              ),
              const SizedBox(height: 18),

              _RevisionHistoryCard(history: review.revisionHistory),
              const SizedBox(height: 18),

              const _TrainingNotice(),
              const SizedBox(height: 26),

              if (review.isWaitingForTenantReview)
                _PendingReviewActions(
                  state: state,
                  requiresDrivingLicense:
                      review.requiresDrivingLicenseConfirmation,
                  drivingLicenseConfirmed: _drivingLicenseConfirmed,
                  onDrivingLicenseChanged: (bool value) {
                    setState(() {
                      _drivingLicenseConfirmed = value;
                    });
                  },
                  onApprove: () {
                    _confirmApprove(review);
                  },
                  onReturnWithNotes: () {
                    _openReturnWithNotes(review);
                  },
                )
              else
                _ProcessedReviewActions(
                  review: review,
                  state: state,
                  onOpenContract: review.isApproved && !state.isBusy
                      ? () {
                          _openContract(review.contractId);
                        }
                      : null,
                  onReturnHome: state.isBusy ? null : _goToRentalsHome,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmApprove(RentalTenantContractReview review) async {
    if (!review.canApprove) {
      return;
    }

    if (review.requiresDrivingLicenseConfirmation &&
        !_drivingLicenseConfirmed) {
      return;
    }

    final bool approved =
        await showDialog<bool>(
          context: context,
          builder: (BuildContext dialogContext) {
            return AlertDialog(
              key: const Key('tenant-contract-review-approve-dialog'),
              title: Text(context.l10n.approveContract),
              content: Text(context.l10n.approveContractQuestion),
              actions: <Widget>[
                TextButton(
                  key: const Key('tenant-contract-review-approve-cancel'),
                  onPressed: () {
                    Navigator.of(dialogContext).pop(false);
                  },
                  child: Text(context.l10n.cancelUpper),
                ),
                FilledButton(
                  key: const Key('tenant-contract-review-approve-confirm'),
                  onPressed: () {
                    Navigator.of(dialogContext).pop(true);
                  },
                  child: Text(context.l10n.approveUpper),
                ),
              ],
            );
          },
        ) ??
        false;

    if (!approved || !mounted) {
      return;
    }

    final RentalTenantContractReviewApproveResult? result = await ref
        .read(rentalTenantContractReviewProvider.notifier)
        .approve(drivingLicenseConfirmed: _drivingLicenseConfirmed);

    if (result == null || !mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(context.l10n.contractApprovedSuccessfully)),
      );

    _openContract(result.contractId);
  }

  Future<void> _openReturnWithNotes(RentalTenantContractReview review) async {
    if (!review.canReturnWithNotes) {
      return;
    }

    final String? notes = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext sheetContext) {
        return const _ReturnWithNotesSheet();
      },
    );

    if (notes == null || !mounted) {
      return;
    }

    final RentalTenantContractReviewReturnResult? result = await ref
        .read(rentalTenantContractReviewProvider.notifier)
        .returnWithNotes(notes: notes);

    if (result == null || !mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(context.l10n.contractReturnedToLandlord)),
      );

    _goToRentalsHome();
  }

  void _openContract(String contractId) {
    final String normalizedContractId = contractId.trim();

    if (normalizedContractId.isEmpty) {
      return;
    }

    ref.read(rentalTenantContractReviewProvider.notifier).reset();

    context.go(AppRoutes.rentalDetails(normalizedContractId));
  }

  void _goToRentalsHome() {
    ref.read(rentalTenantContractReviewProvider.notifier).reset();

    context.go(AppRoutes.rentals);
  }
}

class _ReviewHeader extends StatelessWidget {
  const _ReviewHeader({required this.review});

  final RentalTenantContractReview review;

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
            Icons.fact_check_outlined,
            size: 36,
            color: colors.onPrimaryContainer,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          context.l10n.contractReview,
          key: const Key('tenant-contract-review-heading'),
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _supportingText(review),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            _StatusPill(
              key: const Key('tenant-contract-review-status'),
              label: _reviewStatusLabel(review),
              icon: _reviewStatusIcon(review),
              isProcessed: review.isProcessedReview,
            ),
            _StatusPill(
              key: const Key('tenant-contract-review-revision'),
              label: context.l10n.revisionNumberLabel(review.revisionNumber),
              icon: Icons.history_rounded,
              isProcessed: false,
            ),
          ],
        ),
      ],
    );
  }

  String _supportingText(RentalTenantContractReview review) {
    if (review.isApproved) {
      return L10n.current.tenantApprovedRevisionNote;
    }

    if (review.isReturnedWithNotes) {
      return L10n.current.tenantReturnedRevisionNote;
    }

    return L10n.current.reviewCompleteContractDecision;
  }

  String _reviewStatusLabel(RentalTenantContractReview review) {
    if (review.isWaitingForTenantReview) {
      return L10n.current.pendingTenantReview;
    }

    return review.status.label;
  }

  IconData _reviewStatusIcon(RentalTenantContractReview review) {
    if (review.isApproved) {
      return Icons.check_circle_outline_rounded;
    }

    if (review.isReturnedWithNotes) {
      return Icons.assignment_return_outlined;
    }

    return Icons.schedule_rounded;
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.icon,
    required this.isProcessed,
    super.key,
  });

  final String label;
  final IconData icon;
  final bool isProcessed;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: isProcessed
            ? colors.secondaryContainer
            : colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            icon,
            size: 16,
            color: isProcessed
                ? colors.onSecondaryContainer
                : colors.onSurfaceVariant,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: isProcessed
                  ? colors.onSecondaryContainer
                  : colors.onSurfaceVariant,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _LandlordCard extends StatelessWidget {
  const _LandlordCard({required this.landlord});

  final RentalTenantContractReviewLandlord landlord;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      key: const Key('tenant-contract-review-landlord-card'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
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
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  context.l10n.landlordUpper,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w800,
                    letterSpacing: L10n.tracking(0.6),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  landlord.fullName,
                  key: const Key('tenant-contract-review-landlord-name'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContractInformationCard extends StatelessWidget {
  const _ContractInformationCard({required this.review});

  final RentalTenantContractReview review;

  @override
  Widget build(BuildContext context) {
    return _ReviewSectionCard(
      key: const Key('tenant-contract-review-contract-information'),
      icon: Icons.description_outlined,
      title: context.l10n.contractInformation,
      children: <Widget>[
        _InfoRow(
          label: context.l10n.contractNameLabel,
          value: review.contractName,
        ),
        const _SectionDivider(),
        _InfoRow(label: context.l10n.contractId, value: review.displayId),
        const _SectionDivider(),
        _InfoRow(
          label: context.l10n.revision,
          value: context.l10n.revisionNumberLabel(review.revisionNumber),
        ),
        const _SectionDivider(),
        _InfoRow(
          label: context.l10n.startDate,
          value: _formatDate(review.startDate),
        ),
        const _SectionDivider(),
        _InfoRow(
          label: context.l10n.endDate,
          value: _formatDate(review.endDate),
        ),
        const _SectionDivider(),
        _InfoRow(
          label: review.pricingUnit.priceLabel,
          value: _formatJod(review.monthlyRent),
          emphasize: true,
        ),
        const _SectionDivider(),
        _InfoRow(
          label: context.l10n.paymentFrequency,
          value: _billingLabel(review),
        ),
        const _SectionDivider(),
        _InfoRow(
          label: context.l10n.scheduledPayment,
          value: _formatJod(review.scheduledPaymentAmount),
          emphasize: true,
        ),
        if (review.hasDescription) ...<Widget>[
          const _SectionDivider(),
          _LongTextValue(
            label: context.l10n.descriptionUpper,
            value: review.description,
          ),
        ],
      ],
    );
  }
}

class _PropertyCard extends StatelessWidget {
  const _PropertyCard({required this.property});

  final RentalTenantContractReviewProperty property;

  @override
  Widget build(BuildContext context) {
    final RentalAssetInfo asset = property.asset;
    final RentalCategory category = asset.category;
    final bool residential = category == RentalCategory.residential;

    return _ReviewSectionCard(
      key: const Key('tenant-contract-review-property'),
      icon: rentalCategoryIcon(category),
      title: residential
          ? context.l10n.property
          : rentalAssetInformationTitle(category),
      children: <Widget>[
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: RentalCategoryChip(category: category),
        ),
        const _SectionDivider(),
        _InfoRow(
          label: switch (category) {
            RentalCategory.vehicle => context.l10n.vehicleName,
            RentalCategory.machinery => context.l10n.equipmentName,
            _ => context.l10n.propertyName,
          },
          value: property.name,
        ),
        const _SectionDivider(),
        _InfoRow(
          label: residential
              ? context.l10n.propertyType
              : context.l10n.assetType,
          value: asset.subtype?.label ?? property.type?.label ?? '—',
        ),
        const _SectionDivider(),
        _InfoRow(
          label: context.l10n.governorate,
          value: localizedGovernorate(property.governorate),
        ),
        const _SectionDivider(),
        _InfoRow(label: context.l10n.cityArea, value: property.cityArea),
        const _SectionDivider(),
        _LongTextValue(
          label: residential || category == RentalCategory.commercial
              ? context.l10n.detailedAddressUpper
              : rentalAddressLabel(category).toUpperCase(),
          value: property.detailedAddress,
        ),
        if (property.hasBuildingNumber) ...<Widget>[
          const _SectionDivider(),
          _InfoRow(
            label: context.l10n.buildingNumber,
            value: property.buildingNumber,
          ),
        ],
        if (property.hasFloorNumber) ...<Widget>[
          const _SectionDivider(),
          _InfoRow(
            label: context.l10n.floorNumber,
            value: property.floorNumber,
          ),
        ],
        if (property.hasUnitNumber) ...<Widget>[
          const _SectionDivider(),
          _InfoRow(label: context.l10n.unitNumber, value: property.unitNumber),
        ],
        const _SectionDivider(),
        _PropertyMetrics(property: property),
        if (residential) ...<Widget>[
          const _SectionDivider(),
          _InfoRow(
            label: context.l10n.furnished,
            value: property.furnished ? context.l10n.yes : context.l10n.no,
          ),
        ],
        for (final MapEntry<String, String> row in <MapEntry<String, String>>[
          ...asset.displayRows(RentalAttributeSection.details),
          ...asset.displayRows(RentalAttributeSection.terms),
        ]) ...<Widget>[
          const _SectionDivider(),
          _InfoRow(label: row.key, value: row.value),
        ],
        if (property.hasDescription) ...<Widget>[
          const _SectionDivider(),
          _LongTextValue(
            label: context.l10n.propertyDescriptionUpper,
            value: property.description,
          ),
        ],
      ],
    );
  }
}

class _PropertyMetrics extends StatelessWidget {
  const _PropertyMetrics({required this.property});

  final RentalTenantContractReviewProperty property;

  @override
  Widget build(BuildContext context) {
    final List<RentalAssetMetric> metrics = rentalAssetMetrics(
      asset: property.asset,
      rooms: property.rooms,
      bathrooms: property.bathrooms,
      approximateAreaSqM: property.approximateAreaSqM,
    );

    return Row(
      children: <Widget>[
        for (int index = 0; index < metrics.length; index++) ...<Widget>[
          if (index > 0) const SizedBox(width: 10),
          Expanded(
            child: _MetricBox(
              icon: metrics[index].icon,
              label: metrics[index].label,
              value: metrics[index].value,
            ),
          ),
        ],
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
  const _PaymentConfigurationCard({required this.review});

  final RentalTenantContractReview review;

  @override
  Widget build(BuildContext context) {
    final RentalTenantContractReviewUpfront upfront = review.upfront;

    return _ReviewSectionCard(
      key: const Key('tenant-contract-review-payment-configuration'),
      icon: Icons.account_balance_wallet_outlined,
      title: context.l10n.paymentConfiguration,
      children: <Widget>[
        if (review.pricingUnit != RentalPricingUnit.month) ...<Widget>[
          _InfoRow(
            label: context.l10n.pricingUnitLabel,
            value: review.pricingUnit.label,
          ),
          const _SectionDivider(),
        ],
        _InfoRow(
          label: review.pricingUnit.priceLabel,
          value: _formatJod(review.monthlyRent),
        ),
        const _SectionDivider(),
        _InfoRow(
          label: context.l10n.paymentFrequency,
          value: _billingLabel(review),
        ),
        const _SectionDivider(),
        _InfoRow(
          label: context.l10n.scheduledPayment,
          value: _formatJod(review.scheduledPaymentAmount),
          emphasize: true,
        ),
        const _SectionDivider(),
        _InfoRow(
          label: context.l10n.upfrontPayment,
          value: upfront.received
              ? context.l10n.received
              : context.l10n.notReceived,
        ),
        const _SectionDivider(),
        _InfoRow(
          label: context.l10n.upfrontAmount,
          value: _formatJod(upfront.amount),
        ),
        if (review.pricingUnit == RentalPricingUnit.month) ...<Widget>[
          const _SectionDivider(),
          _InfoRow(
            label: context.l10n.fullMonthsCovered,
            value: upfront.fullMonthsCovered.toString(),
          ),
          const _SectionDivider(),
          _InfoRow(
            label: context.l10n.remainderAmount,
            value: _formatJod(upfront.remainderAmount),
          ),
        ],
        if ((review.pricing?.securityDepositAmount ?? 0) > 0) ...<Widget>[
          const _SectionDivider(),
          _InfoRow(
            label: context.l10n.securityDeposit,
            value: _formatJod(review.pricing!.securityDepositAmount),
          ),
        ],
        if (upfront.hasFirstDeductionDate) ...<Widget>[
          const _SectionDivider(),
          _InfoRow(
            label: context.l10n.firstDeductionDate,
            value: _formatDate(upfront.firstDeductionDate!),
          ),
        ],
        if (upfront.hasRemainder) ...<Widget>[
          const SizedBox(height: 14),
          _InformationNotice(
            message: context.l10n.backendControlsRemainderScreen,
          ),
        ],
      ],
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({
    required this.review,
    required this.showFullSchedule,
    required this.onToggleSchedule,
  });

  final RentalTenantContractReview review;
  final bool showFullSchedule;
  final VoidCallback? onToggleSchedule;

  @override
  Widget build(BuildContext context) {
    final List<RentalTenantContractReviewScheduleItem> visibleItems =
        showFullSchedule ? review.schedule : review.firstThreeScheduleItems;

    return _ReviewSectionCard(
      key: const Key('tenant-contract-review-schedule'),
      icon: Icons.calendar_month_outlined,
      title: context.l10n.paymentSchedule,
      children: <Widget>[
        if (!review.hasSchedule)
          _EmptySectionMessage(message: context.l10n.noScheduledRowsRevision)
        else ...<Widget>[
          const _ScheduleTableHeader(),
          const SizedBox(height: 8),
          for (int index = 0; index < visibleItems.length; index++) ...<Widget>[
            _ScheduleRow(
              item: visibleItems[index],
              pricingUnit: review.pricingUnit,
              contractStart: review.startDate,
            ),
            if (index != visibleItems.length - 1) const Divider(height: 18),
          ],
          if (onToggleSchedule != null) ...<Widget>[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                key: const Key('tenant-contract-review-toggle-schedule'),
                onPressed: onToggleSchedule,
                icon: Icon(
                  showFullSchedule
                      ? Icons.expand_less_rounded
                      : Icons.expand_more_rounded,
                ),
                label: Text(
                  showFullSchedule
                      ? context.l10n.showLessUpper
                      : context.l10n.viewFullScheduleCountUpper(
                          review.schedule.length,
                        ),
                ),
              ),
            ),
          ],
        ],
        const SizedBox(height: 12),
        _InformationNotice(message: context.l10n.backendScheduleForRevision),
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
      letterSpacing: L10n.tracking(0.4),
    );

    return Row(
      children: <Widget>[
        SizedBox(width: 38, child: Text('#', style: style)),
        Expanded(flex: 3, child: Text(context.l10n.periodUpper, style: style)),
        Expanded(
          flex: 2,
          child: Text(
            context.l10n.amountUpper,
            textAlign: TextAlign.end,
            style: style,
          ),
        ),
      ],
    );
  }
}

class _ScheduleRow extends StatelessWidget {
  const _ScheduleRow({
    required this.item,
    this.pricingUnit = RentalPricingUnit.month,
    this.contractStart,
  });

  final RentalTenantContractReviewScheduleItem item;
  final RentalPricingUnit pricingUnit;
  final DateTime? contractStart;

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
              if (pricingUnit != RentalPricingUnit.month &&
                  contractStart != null) ...<Widget>[
                Text(
                  rentalPeriodLabel(
                    unit: pricingUnit,
                    contractStart: contractStart!,
                    periodStart: item.periodStart,
                    periodEnd: item.periodEnd,
                    sequence: item.sequence,
                  ),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
              ],
              Text(
                '${_formatDate(item.periodStart)} – '
                '${_formatDate(item.periodEnd)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.l10n.scheduledOn(_formatDate(item.scheduledDate)),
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
  const _TermsAndNotesCard({required this.review});

  final RentalTenantContractReview review;

  @override
  Widget build(BuildContext context) {
    return _ReviewSectionCard(
      key: const Key('tenant-contract-review-terms-notes'),
      icon: Icons.notes_outlined,
      title: context.l10n.termsAndNotes,
      children: <Widget>[
        if (review.hasTerms)
          _LongTextValue(label: context.l10n.termsUpper, value: review.terms)
        else
          _LongTextValue(
            label: context.l10n.termsUpper,
            value: context.l10n.noContractTerms,
          ),
        const _SectionDivider(),
        if (review.hasLandlordNotes)
          _LongTextValue(
            label: context.l10n.landlordNotesUpper,
            value: review.notes,
          )
        else
          _LongTextValue(
            label: context.l10n.landlordNotesUpper,
            value: context.l10n.noLandlordNotesProvided,
          ),
      ],
    );
  }
}

class _RevisionHistoryCard extends StatelessWidget {
  const _RevisionHistoryCard({required this.history});

  final List<RentalTenantContractRevisionHistoryItem> history;

  @override
  Widget build(BuildContext context) {
    return _ReviewSectionCard(
      key: const Key('tenant-contract-review-revision-history'),
      icon: Icons.history_rounded,
      title: context.l10n.revisionHistory,
      children: <Widget>[
        if (history.isEmpty)
          _EmptySectionMessage(message: context.l10n.noPriorDecisions)
        else
          for (int index = 0; index < history.length; index++) ...<Widget>[
            _RevisionHistoryItem(item: history[index]),
            if (index != history.length - 1) const Divider(height: 24),
          ],
      ],
    );
  }
}

class _RevisionHistoryItem extends StatelessWidget {
  const _RevisionHistoryItem({required this.item});

  final RentalTenantContractRevisionHistoryItem item;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                context.l10n.revisionNumberLabel(item.revisionNumber),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: item.wasApproved
                    ? colors.primaryContainer
                    : colors.secondaryContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                item.tenantDecision.label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: item.wasApproved
                      ? colors.onPrimaryContainer
                      : colors.onSecondaryContainer,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          context.l10n.submittedOn(_formatDateTime(item.submittedAt)),
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        if (item.decidedAt != null) ...<Widget>[
          const SizedBox(height: 4),
          Text(
            context.l10n.decidedOn(_formatDateTime(item.decidedAt!)),
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
        if (item.hasTenantNotes) ...<Widget>[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              item.tenantNotes!,
              style: theme.textTheme.bodySmall?.copyWith(height: 1.45),
            ),
          ),
        ],
      ],
    );
  }
}

class _ReviewSectionCard extends StatelessWidget {
  const _ReviewSectionCard({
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
          Row(
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: colors.onPrimaryContainer),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ...children,
        ],
      ),
    );
  }
}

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
            letterSpacing: L10n.tracking(0.5),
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

class _PendingReviewActions extends StatelessWidget {
  const _PendingReviewActions({
    required this.state,
    required this.onApprove,
    required this.onReturnWithNotes,
    this.requiresDrivingLicense = false,
    this.drivingLicenseConfirmed = false,
    this.onDrivingLicenseChanged,
  });

  final RentalTenantContractReviewState state;
  final VoidCallback onApprove;
  final VoidCallback onReturnWithNotes;
  final bool requiresDrivingLicense;
  final bool drivingLicenseConfirmed;
  final ValueChanged<bool>? onDrivingLicenseChanged;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final bool canApprove =
        state.canApprove &&
        (!requiresDrivingLicense || drivingLicenseConfirmed);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (requiresDrivingLicense) ...<Widget>[
          InkWell(
            key: const Key('tenant-contract-review-driving-license'),
            borderRadius: BorderRadius.circular(12),
            onTap: state.isBusy || onDrivingLicenseChanged == null
                ? null
                : () => onDrivingLicenseChanged!(!drivingLicenseConfirmed),
            child: Row(
              children: <Widget>[
                Checkbox(
                  key: const Key(
                    'tenant-contract-review-driving-license-checkbox',
                  ),
                  value: drivingLicenseConfirmed,
                  onChanged: state.isBusy || onDrivingLicenseChanged == null
                      ? null
                      : (bool? value) =>
                            onDrivingLicenseChanged!(value ?? false),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    context.l10n.drivingLicenseConfirmation,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (!drivingLicenseConfirmed) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              context.l10n.drivingLicenseConfirmationRequired,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 14),
        ],
        FilledButton.icon(
          key: const Key('tenant-contract-review-approve-button'),
          onPressed: canApprove ? onApprove : null,
          icon: state.isApproving
              ? SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: colors.onPrimary,
                  ),
                )
              : const Icon(Icons.check_circle_outline_rounded),
          label: Text(
            state.isApproving
                ? context.l10n.approvingUpper
                : context.l10n.approveContractUpper,
          ),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          key: const Key('tenant-contract-review-return-button'),
          onPressed: state.canReturnWithNotes ? onReturnWithNotes : null,
          icon: state.isReturning
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2.2),
                )
              : const Icon(Icons.assignment_return_outlined),
          label: Text(
            state.isReturning
                ? context.l10n.returningUpper
                : context.l10n.returnWithNotesUpper,
          ),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(56),
            foregroundColor: colors.error,
            side: BorderSide(color: colors.error.withValues(alpha: 0.45)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}

class _ProcessedReviewActions extends StatelessWidget {
  const _ProcessedReviewActions({
    required this.review,
    required this.state,
    required this.onOpenContract,
    required this.onReturnHome,
  });

  final RentalTenantContractReview review;
  final RentalTenantContractReviewState state;
  final VoidCallback? onOpenContract;
  final VoidCallback? onReturnHome;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final bool approved = review.isApproved;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          key: const Key('tenant-contract-review-read-only-status'),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: approved
                ? colors.primaryContainer
                : colors.secondaryContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(
                approved
                    ? Icons.check_circle_outline_rounded
                    : Icons.assignment_return_outlined,
                color: approved
                    ? colors.onPrimaryContainer
                    : colors.onSecondaryContainer,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  approved
                      ? context.l10n.approvedReviewCompleted
                      : context.l10n.returnedWaitingLandlord,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: approved
                        ? colors.onPrimaryContainer
                        : colors.onSecondaryContainer,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (approved) ...<Widget>[
          OutlinedButton.icon(
            key: const Key('tenant-contract-review-open-contract-button'),
            onPressed: onOpenContract,
            icon: const Icon(Icons.description_outlined),
            label: Text(context.l10n.openContractUpper),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
          ),
          const SizedBox(height: 10),
        ],
        FilledButton.icon(
          key: const Key('tenant-contract-review-return-home-button'),
          onPressed: onReturnHome,
          iconAlignment: IconAlignment.end,
          icon: const Icon(Icons.arrow_forward_rounded),
          label: Text(context.l10n.backToRentalsUpper),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
        ),
        if (state.isLoading) ...<Widget>[
          const SizedBox(height: 12),
          const LinearProgressIndicator(),
        ],
      ],
    );
  }
}

class _ReturnWithNotesSheet extends StatefulWidget {
  const _ReturnWithNotesSheet();

  @override
  State<_ReturnWithNotesSheet> createState() {
    return _ReturnWithNotesSheetState();
  }
}

class _ReturnWithNotesSheetState extends State<_ReturnWithNotesSheet> {
  late final TextEditingController _notesController;
  bool _canSubmit = false;

  @override
  void initState() {
    super.initState();

    _notesController = TextEditingController();
    _notesController.addListener(_handleTextChanged);
  }

  @override
  void dispose() {
    _notesController
      ..removeListener(_handleTextChanged)
      ..dispose();

    super.dispose();
  }

  void _handleTextChanged() {
    final bool nextCanSubmit = _notesController.text.trim().isNotEmpty;

    if (nextCanSubmit == _canSubmit) {
      return;
    }

    setState(() {
      _canSubmit = nextCanSubmit;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final double keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 10, 20, 20 + keyboardInset),
      child: SingleChildScrollView(
        child: Column(
          key: const Key('tenant-contract-review-return-sheet'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.outlineVariant,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text(
              context.l10n.returnWithNotes,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.returnWithNotesIntro,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              key: const Key('tenant-contract-review-return-notes'),
              controller: _notesController,
              minLines: 4,
              maxLines: 6,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: context.l10n.whatShouldLandlordChange,
                hintText: context.l10n.describeCorrectionNeeded,
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              key: const Key('tenant-contract-review-return-confirm'),
              onPressed: _canSubmit
                  ? () {
                      Navigator.of(context).pop(_notesController.text.trim());
                    }
                  : null,
              icon: const Icon(Icons.assignment_return_outlined),
              label: Text(context.l10n.returnContractUpper),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              key: const Key('tenant-contract-review-return-cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(context.l10n.cancelUpper),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeedbackBanner extends StatelessWidget {
  const _FeedbackBanner({required this.message, required this.status});

  final String message;
  final RentalContractStatus status;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final bool returned = status == RentalContractStatus.returnedWithNotes;

    final bool approved = status == RentalContractStatus.approved;

    return Container(
      key: const Key('tenant-contract-review-feedback'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: returned
            ? colors.secondaryContainer
            : approved
            ? colors.primaryContainer
            : colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            returned
                ? Icons.assignment_return_outlined
                : approved
                ? Icons.check_circle_outline_rounded
                : Icons.info_outline_rounded,
            color: returned
                ? colors.onSecondaryContainer
                : approved
                ? colors.onPrimaryContainer
                : colors.onSurfaceVariant,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: returned
                    ? colors.onSecondaryContainer
                    : approved
                    ? colors.onPrimaryContainer
                    : colors.onSurfaceVariant,
                fontWeight: FontWeight.w700,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineFailureBanner extends StatelessWidget {
  const _InlineFailureBanner({required this.failure, required this.onRetry});

  final RentalTenantContractReviewFailure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      key: const Key('tenant-contract-review-inline-error'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(14),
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
                height: 1.4,
              ),
            ),
          ),
          if (onRetry != null) ...<Widget>[
            const SizedBox(width: 8),
            TextButton(
              key: const Key('tenant-contract-review-inline-retry'),
              onPressed: onRetry,
              child: Text(context.l10n.retryUpper),
            ),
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
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      key: const Key('tenant-contract-review-training-notice'),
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
              context.l10n.tenantReviewTrainingNotice,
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

class _ContractReviewLoadingView extends StatelessWidget {
  const _ContractReviewLoadingView();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      key: const Key('tenant-contract-review-loading'),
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
                width: 310,
                height: 14,
                color: colors.surfaceContainerHigh,
              ),
              const SizedBox(height: 30),
              _SkeletonCard(height: 90, color: colors.surfaceContainerLow),
              const SizedBox(height: 18),
              _SkeletonCard(height: 310, color: colors.surfaceContainerLow),
              const SizedBox(height: 18),
              _SkeletonCard(height: 360, color: colors.surfaceContainerLow),
              const SizedBox(height: 18),
              _SkeletonCard(height: 260, color: colors.surfaceContainerLow),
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

class _ContractReviewFailureView extends StatelessWidget {
  const _ContractReviewFailureView({
    required this.failure,
    required this.onRetry,
    required this.onReturnHome,
  });

  final RentalTenantContractReviewFailure failure;
  final VoidCallback? onRetry;
  final VoidCallback onReturnHome;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final _FailurePresentation presentation = _failurePresentation(failure);

    return Center(
      child: SingleChildScrollView(
        key: const Key('tenant-contract-review-failure'),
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
                key: const Key('tenant-contract-review-failure-message'),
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
                    key: const Key('tenant-contract-review-retry-button'),
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(context.l10n.retryUpper),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  key: const Key('tenant-contract-review-failure-home-button'),
                  onPressed: onReturnHome,
                  icon: const Icon(Icons.home_outlined),
                  label: Text(context.l10n.backToRentalsUpper),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  _FailurePresentation _failurePresentation(
    RentalTenantContractReviewFailure failure,
  ) {
    return switch (failure.type) {
      RentalTenantContractReviewFailureType.authenticationRequired =>
        _FailurePresentation(
          title: L10n.current.sessionRequired,
          icon: Icons.lock_clock_outlined,
          isError: true,
        ),
      RentalTenantContractReviewFailureType.permissionDenied =>
        _FailurePresentation(
          title: L10n.current.accessNotAvailable,
          icon: Icons.lock_outline_rounded,
          isError: true,
        ),
      RentalTenantContractReviewFailureType.notFound => _FailurePresentation(
        title: L10n.current.contractNotFound,
        icon: Icons.search_off_rounded,
        isError: false,
      ),
      RentalTenantContractReviewFailureType.revisionConflict =>
        _FailurePresentation(
          title: L10n.current.newerRevisionAvailableTitle,
          icon: Icons.history_toggle_off_rounded,
          isError: false,
        ),
      RentalTenantContractReviewFailureType.alreadyProcessed ||
      RentalTenantContractReviewFailureType.stateConflict =>
        _FailurePresentation(
          title: L10n.current.contractReviewUpdated,
          icon: Icons.sync_problem_outlined,
          isError: false,
        ),
      RentalTenantContractReviewFailureType.inconsistentResponse =>
        _FailurePresentation(
          title: L10n.current.unableToDisplayContract,
          icon: Icons.warning_amber_rounded,
          isError: true,
        ),
      _ => _FailurePresentation(
        title: L10n.current.unableToLoadContract,
        icon: Icons.error_outline_rounded,
        isError: true,
      ),
    };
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

String _formatJod(double value) {
  return L10n.current.jodAmount(value.toStringAsFixed(2));
}

/// MONTH: the monthly frequency label; DAY / WEEK: unit-aware billing.
String _billingLabel(RentalTenantContractReview review) {
  final RentalPaymentFrequency? frequency = review.paymentFrequency;

  if (frequency != null) {
    return frequency.label;
  }

  return rentalBillingLabel(
    review.pricingUnit,
    review.pricing?.billingEveryUnits,
  );
}

String _formatDate(DateTime value) {
  final DateTime localValue = value.toLocal();

  final List<String> months = L10n.monthShortNames;

  return L10n.current.dateMonthDayYear(
    months[localValue.month - 1],
    localValue.day,
    localValue.year,
  );
}

String _formatDateTime(DateTime value) {
  final DateTime localValue = value.toLocal();

  final int hour12 = localValue.hour % 12 == 0 ? 12 : localValue.hour % 12;

  final String minute = localValue.minute.toString().padLeft(2, '0');

  final String period = localValue.hour >= 12
      ? L10n.current.timePm
      : L10n.current.timeAm;

  return L10n.current.dateWithTime(
    _formatDate(localValue),
    '$hour12:$minute $period',
  );
}

String _statusLabel(String value) {
  final String normalized = value.trim();

  if (normalized.isEmpty) {
    return L10n.current.unknown;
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
