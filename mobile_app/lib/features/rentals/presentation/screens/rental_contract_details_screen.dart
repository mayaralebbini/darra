import 'package:darra_app/features/rentals/presentation/widgets/rental_contract_attachments_widgets.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_attachments_provider.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_attachment_models.dart';
import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_details_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_types.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_details_provider.dart';
import 'package:darra_app/features/rentals/presentation/widgets/rental_category_widgets.dart';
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

  bool _attachmentBusy = false;

  static const Set<RentalContractStatus> _draftAttachmentStatuses =
      <RentalContractStatus>{
        RentalContractStatus.draft,
        RentalContractStatus.waitingForTenantVerification,
        RentalContractStatus.tenantVerificationRejected,
      };

  @override
  Widget build(BuildContext context) {
    final AsyncValue<RentalContractDetails> contractState = ref.watch(
      rentalContractDetailsProvider(widget.contractId),
    );

    // Refresh the authoritative page list when background uploads finish.
    ref.listen<bool?>(
      rentalContractAttachmentUploadsProvider.select(
        (Map<String, RentalContractAttachmentUploadBatch> batches) =>
            batches[widget.contractId]?.isRunning,
      ),
      (bool? previous, bool? next) {
        if (previous == true && next == false) {
          ref.invalidate(rentalContractDetailsProvider(widget.contractId));
        }
      },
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

                _buildAttachments(context, details),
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
                  label: Text(context.l10n.backToRentalsUpper),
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

  Widget _buildAttachments(
    BuildContext context,
    RentalContractDetails details,
  ) {
    // The backend enforces these rules; the UI only hides unavailable actions.
    final bool canManage =
        details.role == RentalContractRole.landlord &&
        _draftAttachmentStatuses.contains(details.status);

    final bool uploading =
        ref.watch(
          rentalContractAttachmentUploadsProvider.select(
            (Map<String, RentalContractAttachmentUploadBatch> batches) =>
                batches[details.contractId]?.isRunning,
          ),
        ) ==
        true;

    return RentalContractAttachmentsGallery(
      contractId: details.contractId,
      attachments: details.attachments,
      busy: _attachmentBusy || uploading,
      footnote: context.l10n.contractAttachmentsSupportingOnly,
      uploadStatus: canManage
          ? RentalContractAttachmentUploadStatusCard(
              contractId: details.contractId,
            )
          : null,
      onAdd: canManage
          ? () => _addAttachments(details.contractId, details.attachments)
          : null,
      onRemove: canManage
          ? (RentalContractAttachment page) =>
                _removeAttachment(details.contractId, page)
          : null,
    );
  }

  Future<void> _addAttachments(
    String contractId,
    List<RentalContractAttachment> existing,
  ) async {
    final AppLocalizations l10n = context.l10n;
    final int remaining =
        RentalContractAttachmentRules.maxCount - existing.length;

    final bool? useCamera = await showModalBottomSheet<bool>(
      context: context,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                key: const Key('rental_details_attachment_gallery'),
                leading: const Icon(Icons.photo_library_outlined),
                title: Text(l10n.contractAttachmentsGallery),
                onTap: () => Navigator.of(sheetContext).pop(false),
              ),
              ListTile(
                key: const Key('rental_details_attachment_camera'),
                leading: const Icon(Icons.photo_camera_outlined),
                title: Text(l10n.contractAttachmentsCamera),
                onTap: () => Navigator.of(sheetContext).pop(true),
              ),
            ],
          ),
        );
      },
    );

    if (useCamera == null || !mounted) {
      return;
    }

    final ContractImagePicker picker = ref.read(contractImagePickerProvider);
    List<PickedContractImageFile> files;

    try {
      if (useCamera) {
        final PickedContractImageFile? photo = await picker.takePhoto();
        files = photo == null
            ? const <PickedContractImageFile>[]
            : <PickedContractImageFile>[photo];
      } else {
        files = await picker.pickFromGallery(limit: remaining);
      }
    } catch (_) {
      files = const <PickedContractImageFile>[];
      _showAttachmentMessage(l10n.contractAttachmentsUploadFailed);
    }

    if (files.isEmpty || !mounted) {
      return;
    }

    final prepared = prepareContractImageItems(
      files,
      remainingSlots: remaining,
    );

    if (prepared.problems.isNotEmpty) {
      _showAttachmentMessage(prepared.problems.join('\n'));
    }

    if (prepared.items.isEmpty) {
      return;
    }

    final bool done = await ref
        .read(rentalContractAttachmentUploadsProvider.notifier)
        .start(contractId, prepared.items);

    if (mounted && done) {
      _showAttachmentMessage(l10n.contractAttachmentsUploadSuccess);
    }
  }

  Future<void> _removeAttachment(
    String contractId,
    RentalContractAttachment page,
  ) async {
    setState(() => _attachmentBusy = true);

    try {
      await ref
          .read(rentalAttachmentsRepositoryProvider)
          .deleteAttachment(contractId, page.attachmentId);
    } catch (error) {
      _showAttachmentMessage(contractAttachmentErrorMessage(error));
    } finally {
      if (mounted) {
        setState(() => _attachmentBusy = false);
        ref.invalidate(rentalContractDetailsProvider(contractId));
      }
    }
  }

  void _showAttachmentMessage(String message) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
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
          context.l10n.contractDetails,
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
            RentalCategoryChip(category: details.property.asset.category),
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
              label: context.l10n.revisionNumberLabel(details.revisionNumber),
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
      title: context.l10n.parties,
      children: <Widget>[
        _PartyRow(
          label: context.l10n.landlordUpper,
          party: details.landlord,
          isCurrentRole: details.role == RentalContractRole.landlord,
        ),
        const _SectionDivider(),
        if (details.tenant != null)
          _PartyRow(
            label: context.l10n.tenantUpper,
            party: details.tenant!,
            isCurrentRole: details.role == RentalContractRole.tenant,
          )
        else
          _EmptySectionMessage(message: context.l10n.noTenantLinked),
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
                      letterSpacing: L10n.tracking(0.5),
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
                        context.l10n.yourRoleUpper,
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
    final RentalAssetInfo asset = property.asset;
    final RentalCategory category = asset.category;
    final List<MapEntry<String, String>> attributeRows =
        <MapEntry<String, String>>[
          ...asset.displayRows(RentalAttributeSection.details),
          ...asset.displayRows(RentalAttributeSection.terms),
        ];

    return _ExpandableDetailsCard(
      key: const Key('rental-contract-details-contract-property'),
      icon: rentalCategoryIcon(category),
      title: context.l10n.contractAndProperty,
      initiallyExpanded: true,
      children: <Widget>[
        _InfoRow(
          label: context.l10n.startDate,
          value: _formatDate(details.startDate),
        ),
        const _SectionDivider(),
        _InfoRow(
          label: context.l10n.endDate,
          value: _formatDate(details.endDate),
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
          label: category == RentalCategory.residential
              ? context.l10n.propertyType
              : context.l10n.assetType,
          value: asset.subtype?.label ?? property.type?.label ?? '—',
        ),
        const _SectionDivider(),
        _InfoRow(label: context.l10n.location, value: property.locationLabel),
        const _SectionDivider(),
        _LongTextValue(
          label:
              category == RentalCategory.residential ||
                  category == RentalCategory.commercial
              ? context.l10n.detailedAddressUpper
              : rentalAddressLabel(category).toUpperCase(),
          value: property.detailedAddress,
        ),
        if (property.hasBuildingNumber) ...<Widget>[
          const _SectionDivider(),
          _InfoRow(
            label: context.l10n.buildingNumber,
            value: property.buildingNumber!,
          ),
        ],
        if (property.hasFloorNumber) ...<Widget>[
          const _SectionDivider(),
          _InfoRow(
            label: context.l10n.floorNumber,
            value: property.floorNumber!,
          ),
        ],
        if (property.hasUnitNumber) ...<Widget>[
          const _SectionDivider(),
          _InfoRow(label: context.l10n.unitNumber, value: property.unitNumber!),
        ],
        const _SectionDivider(),
        _PropertyMetrics(property: property),
        if (RentalCategoryRegistry.usesResidentialLayout(category)) ...<Widget>[
          const _SectionDivider(),
          _InfoRow(
            label: context.l10n.furnished,
            value: property.furnished ? context.l10n.yes : context.l10n.no,
          ),
        ],
        for (final MapEntry<String, String> row in attributeRows) ...<Widget>[
          const _SectionDivider(),
          _InfoRow(label: row.key, value: row.value),
        ],
        if (property.hasDescription) ...<Widget>[
          const _SectionDivider(),
          _LongTextValue(
            label: context.l10n.propertyDescriptionUpper,
            value: property.description!,
          ),
        ],
        if (details.hasDescription) ...<Widget>[
          const _SectionDivider(),
          _LongTextValue(
            label: context.l10n.contractDescriptionUpper,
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
  const _PaymentConfigurationCard({required this.details});

  final RentalContractDetails details;

  @override
  Widget build(BuildContext context) {
    final RentalContractDetailsPaymentConfiguration? payment = details.payment;

    return _ExpandableDetailsCard(
      key: const Key('rental-contract-details-payment-configuration'),
      icon: Icons.account_balance_wallet_outlined,
      title: context.l10n.paymentConfiguration,
      initiallyExpanded: true,
      children: <Widget>[
        if (payment == null) ...<Widget>[
          _EmptySectionMessage(message: context.l10n.paymentConfigNotAvailable),
          const SizedBox(height: 12),
          _InformationNotice(message: context.l10n.noLocalScheduleNote),
        ] else ...<Widget>[
          if (payment.pricingUnit != RentalPricingUnit.month) ...<Widget>[
            _InfoRow(
              label: context.l10n.pricingUnitLabel,
              value: payment.pricingUnit.label,
            ),
            const _SectionDivider(),
          ],
          _InfoRow(
            label: payment.pricingUnit.priceLabel,
            value: _formatJod(payment.monthlyRent),
            emphasize: true,
          ),
          const _SectionDivider(),
          _InfoRow(
            label: context.l10n.paymentFrequency,
            value:
                payment.paymentFrequency?.label ??
                rentalBillingLabel(
                  payment.pricingUnit,
                  payment.pricing?.billingEveryUnits,
                ),
          ),
          const _SectionDivider(),
          _InfoRow(
            label: context.l10n.scheduledPayment,
            value: _formatJod(payment.scheduledPaymentAmount),
            emphasize: true,
          ),
          const _SectionDivider(),
          _InfoRow(
            label: context.l10n.upfrontPayment,
            value: payment.upfront.received
                ? context.l10n.received
                : context.l10n.notReceived,
          ),
          const _SectionDivider(),
          _InfoRow(
            label: context.l10n.upfrontAmount,
            value: _formatJod(payment.upfront.amount),
          ),
          if (payment.pricingUnit == RentalPricingUnit.month) ...<Widget>[
            const _SectionDivider(),
            _InfoRow(
              label: context.l10n.fullMonthsCovered,
              value: payment.upfront.fullMonthsCovered.toString(),
            ),
            const _SectionDivider(),
            _InfoRow(
              label: context.l10n.remainderAmount,
              value: _formatJod(payment.upfront.remainderAmount),
            ),
          ],
          if (payment.securityDepositAmount > 0) ...<Widget>[
            const _SectionDivider(),
            _InfoRow(
              label: context.l10n.securityDeposit,
              value: _formatJod(payment.securityDepositAmount),
            ),
          ],
          if (payment.upfront.hasFirstDeductionDate) ...<Widget>[
            const _SectionDivider(),
            _InfoRow(
              label: context.l10n.firstDeductionDate,
              value: _formatDate(payment.upfront.firstDeductionDate!),
            ),
          ],
          if (payment.upfront.hasRemainder) ...<Widget>[
            const SizedBox(height: 14),
            _InformationNotice(message: context.l10n.backendControlsRemainder),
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
      title: context.l10n.latest6Payments,
      initiallyExpanded: true,
      children: <Widget>[
        state.when(
          loading: () {
            return _SectionLoading(message: context.l10n.loadingPaymentRecords);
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
              return _EmptySectionMessage(
                message: context.l10n.noPaymentRecords,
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
                _InformationNotice(message: context.l10n.latestSixRecordsNote),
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
                  context.l10n.paymentNumberLabel(record.paymentNumber),
                  key: Key(
                    'rental-contract-details-payment-number-${record.paymentId}',
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  context.l10n.coveredPeriodRange(
                    _formatDate(record.periodStart),
                    _formatDate(record.periodEnd),
                  ),
                  key: Key(
                    'rental-contract-details-payment-period-${record.paymentId}',
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.dueOn(_formatDate(record.scheduledDate)),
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
                    context.l10n.paidOn(_formatDateTime(record.paidAt!)),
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
      title: context.l10n.fullPaymentSchedule,
      initiallyExpanded: false,
      children: <Widget>[
        if (payment == null || !payment.hasSchedule) ...<Widget>[
          _EmptySectionMessage(message: context.l10n.noPersistedSchedule),
        ] else ...<Widget>[
          const _ScheduleTableHeader(),
          const SizedBox(height: 8),
          for (int index = 0; index < visibleItems.length; index++) ...<Widget>[
            _ScheduleRow(
              item: visibleItems[index],
              pricingUnit: payment.pricingUnit,
              contractStart: details.startDate,
            ),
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
                      ? context.l10n.showLessUpper
                      : context.l10n.viewFullScheduleCountUpper(
                          payment.schedule.length,
                        ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          _InformationNotice(
            message: context.l10n.backendAuthoritativeScheduleNote,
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

  final RentalContractDetailsScheduleItem item;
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
  const _TermsAndNotesCard({required this.details});

  final RentalContractDetails details;

  @override
  Widget build(BuildContext context) {
    return _DetailsSectionCard(
      key: const Key('rental-contract-details-terms-notes'),
      icon: Icons.notes_outlined,
      title: context.l10n.termsAndNotes,
      children: <Widget>[
        _LongTextValue(
          label: context.l10n.termsUpper,
          value: details.hasTerms
              ? details.terms!
              : context.l10n.noContractTerms,
        ),
        const _SectionDivider(),
        _LongTextValue(
          label: context.l10n.landlordNotesUpper,
          value: details.hasLandlordNotes
              ? details.notes!
              : context.l10n.noLandlordNotesProvided,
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
      title: context.l10n.reviewAndContractHistory,
      initiallyExpanded: false,
      children: <Widget>[
        state.when(
          loading: () {
            return _SectionLoading(
              message: context.l10n.loadingContractHistory,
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
              return _EmptySectionMessage(
                message: context.l10n.noContractHistory,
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
      title: context.l10n.contractActions,
      children: <Widget>[
        if (details.isHistoricalReadOnly) ...<Widget>[
          _InformationBanner(
            icon: Icons.lock_outline_rounded,
            message: context.l10n.historicalReadOnlyRecord,
            tone: _BannerTone.neutral,
          ),
        ] else if (details.hasPendingTermination) ...<Widget>[
          _PendingTerminationSummary(details: details),
        ] else ...<Widget>[
          _InformationNotice(message: context.l10n.actionsControlledByBackend),
        ],

        if (onEditContract != null) ...<Widget>[
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('rental-contract-details-edit-button'),
              onPressed: onEditContract,
              icon: const Icon(Icons.edit_outlined),
              label: Text(context.l10n.editContractUpper),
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
              label: Text(context.l10n.reviewTerminationRequestUpper),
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
              label: Text(context.l10n.requestTerminationUpper),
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
          _EmptySectionMessage(message: context.l10n.noContractActionAvailable),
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
              ? context.l10n.yourTerminationPending
              : context.l10n.otherPartyTerminationPending,
          tone: _BannerTone.warning,
        ),
        const SizedBox(height: 12),
        _InfoRow(
          label: context.l10n.requestStatus,
          value: _statusLabel(termination.status),
        ),
        const _SectionDivider(),
        _InfoRow(
          label: context.l10n.requestedAt,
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
              context.l10n.contractDetailsTrainingNotice,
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
          tilePadding: const EdgeInsetsDirectional.fromSTEB(18, 8, 12, 8),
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
              alignment: AlignmentDirectional.centerStart,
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
            TextButton(
              onPressed: onRetry,
              child: Text(context.l10n.retryUpper),
            ),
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
                    label: Text(context.l10n.retryUpper),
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
                  label: Text(context.l10n.backToRentalsUpper),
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
      _FailurePresentation(
        title: L10n.current.sessionRequired,
        icon: Icons.lock_clock_outlined,
        isError: true,
      ),
    RentalContractDetailsFailureType.permissionDenied => _FailurePresentation(
      title: L10n.current.accessNotAvailable,
      icon: Icons.lock_outline_rounded,
      isError: true,
    ),
    RentalContractDetailsFailureType.notFound => _FailurePresentation(
      title: L10n.current.contractNotFound,
      icon: Icons.search_off_rounded,
      isError: false,
    ),
    RentalContractDetailsFailureType.inconsistentResponse =>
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

_LifecyclePresentation _lifecyclePresentation(RentalContractDetails details) {
  return switch (details.status) {
    RentalContractStatus.draft => _LifecyclePresentation(
      icon: Icons.edit_note_rounded,
      message: L10n.current.lifecycleDraft,
      tone: _BannerTone.neutral,
    ),
    RentalContractStatus.waitingForTenantVerification => _LifecyclePresentation(
      icon: Icons.person_search_outlined,
      message: L10n.current.lifecycleWaitingVerification,
      tone: _BannerTone.warning,
    ),
    RentalContractStatus.tenantVerificationRejected => _LifecyclePresentation(
      icon: Icons.person_off_outlined,
      message: L10n.current.lifecycleVerificationRejected,
      tone: _BannerTone.warning,
    ),
    RentalContractStatus.waitingForTenantReview => _LifecyclePresentation(
      icon: Icons.fact_check_outlined,
      message: L10n.current.lifecycleWaitingReview,
      tone: _BannerTone.warning,
    ),
    RentalContractStatus.returnedWithNotes => _LifecyclePresentation(
      icon: Icons.assignment_return_outlined,
      message: L10n.current.lifecycleReturnedWithNotes,
      tone: _BannerTone.warning,
    ),
    RentalContractStatus.approved => _LifecyclePresentation(
      icon: Icons.check_circle_outline_rounded,
      message: L10n.current.lifecycleApproved,
      tone: _BannerTone.positive,
    ),
    RentalContractStatus.readyToStart => _LifecyclePresentation(
      icon: Icons.event_available_outlined,
      message: L10n.current.lifecycleReadyToStart,
      tone: _BannerTone.positive,
    ),
    RentalContractStatus.active => _LifecyclePresentation(
      icon: Icons.play_circle_outline_rounded,
      message: L10n.current.lifecycleActive,
      tone: _BannerTone.positive,
    ),
    RentalContractStatus.expired => _LifecyclePresentation(
      icon: Icons.history_toggle_off_rounded,
      message: L10n.current.lifecycleExpired,
      tone: _BannerTone.neutral,
    ),
    RentalContractStatus.terminationRequested => _LifecyclePresentation(
      icon: Icons.schedule_rounded,
      message: L10n.current.lifecycleTerminationRequested,
      tone: _BannerTone.warning,
    ),
    RentalContractStatus.terminationRejected => _LifecyclePresentation(
      icon: Icons.undo_rounded,
      message: L10n.current.lifecycleTerminationRejected,
      tone: _BannerTone.neutral,
    ),
    RentalContractStatus.terminated => _LifecyclePresentation(
      icon: Icons.lock_outline_rounded,
      message: L10n.current.lifecycleTerminated,
      tone: _BannerTone.neutral,
    ),
    RentalContractStatus.cancelled => _LifecyclePresentation(
      icon: Icons.cancel_outlined,
      message: L10n.current.lifecycleCancelled,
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
  return L10n.current.jodAmount(value.toStringAsFixed(2));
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
