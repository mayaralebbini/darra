import 'package:darra_app/features/rentals/presentation/widgets/rental_contract_attachments_widgets.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_attachments_provider.dart';
import 'dart:async';
import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_draft.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_review_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_submission_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_draft_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_submission_provider.dart';
import 'package:darra_app/features/rentals/presentation/widgets/rental_category_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class RentalContractReviewScreen extends ConsumerStatefulWidget {
  const RentalContractReviewScreen({this.contractId, super.key});

  /// Null = initial Create review.
  ///
  /// Non-null = Returned-With-Notes resubmission review.
  final String? contractId;

  bool get isEditMode {
    return contractId != null && contractId!.trim().isNotEmpty;
  }

  @override
  ConsumerState<RentalContractReviewScreen> createState() {
    return _RentalContractReviewScreenState();
  }
}

class _RentalContractReviewScreenState
    extends ConsumerState<RentalContractReviewScreen> {
  bool _showFullSchedule = false;

  @override
  Widget build(BuildContext context) {
    final RentalContractDraftState draftState = ref.watch(
      rentalContractDraftProvider,
    );

    final RentalContractSubmissionState submissionState = ref.watch(
      rentalContractSubmissionProvider,
    );

    final bool attachmentsUploading = ref.watch(
      rentalContractAttachmentsDraftProvider.select(
        (RentalContractAttachmentsDraftState state) => state.isUploading,
      ),
    );

    final RentalContractDraft? draft = draftState.draft;

    if (draft == null) {
      return _MissingDraftView(
        isEditMode: widget.isEditMode,
        contractId: widget.contractId,
        isSubmitting: submissionState.isSubmitting,
        onBack: _returnToEditor,
      );
    }

    final RentalContractReviewSnapshot snapshot =
        RentalContractReviewSnapshot.fromDraft(draft);

    final bool routeMatchesDraft = _routeMatchesDraft(draft);

    if (!routeMatchesDraft) {
      return _InvalidReviewContextView(
        isEditMode: widget.isEditMode,
        isSubmitting: submissionState.isSubmitting,
        onBack: _returnToEditor,
      );
    }

    return PopScope(
      canPop: !submissionState.isSubmitting,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: SafeArea(
          top: false,
          child: Stack(
            children: <Widget>[
              CustomScrollView(
                slivers: <Widget>[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 132),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate(<Widget>[
                        _ReviewHeader(snapshot: snapshot),
                        const SizedBox(height: 20),

                        if (snapshot.hasTenantReturnContext) ...<Widget>[
                          _TenantReturnCard(
                            contextData: draft.latestTenantReturn!,
                          ),
                          const SizedBox(height: 16),
                        ],

                        if (!snapshot.canSubmit) ...<Widget>[
                          _ValidationWarningCard(
                            message:
                                snapshot.firstValidationError ??
                                context
                                    .l10n
                                    .reviewContractDetailsBeforeContinuing,
                          ),
                          const SizedBox(height: 16),
                        ],

                        _ContractInfoCard(snapshot: snapshot),
                        const SizedBox(height: 16),

                        _ContractTextCard(
                          title: context.l10n.contractDescription,
                          icon: Icons.subject_rounded,
                          value: draft.description,
                          emptyText: context.l10n.noDescriptionProvided,
                        ),
                        const SizedBox(height: 16),

                        _ContractTextCard(
                          title: context.l10n.terms,
                          icon: Icons.gavel_rounded,
                          value: draft.terms,
                          emptyText: context.l10n.noAdditionalTerms,
                        ),
                        const SizedBox(height: 16),

                        _ContractTextCard(
                          title: context.l10n.landlordNotes,
                          icon: Icons.sticky_note_2_outlined,
                          value: draft.notes,
                          emptyText: context.l10n.noLandlordNotes,
                        ),
                        const SizedBox(height: 16),

                        _PropertyCard(draft: draft),
                        const SizedBox(height: 16),

                        _PaymentConfigurationCard(snapshot: snapshot),
                        const SizedBox(height: 16),

                        _SchedulePreviewCard(
                          snapshot: snapshot,
                          showFullSchedule: _showFullSchedule,
                          onToggleSchedule: () {
                            setState(() {
                              _showFullSchedule = !_showFullSchedule;
                            });
                          },
                        ),
                        const SizedBox(height: 16),

                        _ReviewCard(
                          title: context.l10n.contractAttachmentsTitle,
                          icon: Icons.photo_library_outlined,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              RentalContractAttachmentsEditor(
                                contractId: draft.isEditMode
                                    ? draft.contractId
                                    : null,
                                readOnly: true,
                              ),
                              if (snapshot.isResubmitMode) ...<Widget>[
                                const SizedBox(height: 8),
                                Text(
                                  context
                                      .l10n
                                      .contractAttachmentsRevisionNotice,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ],
                          ),
                        ),

                        if (submissionState.hasFailure) ...<Widget>[
                          const SizedBox(height: 16),
                          _SubmissionFailureCard(
                            failure: submissionState.failure!,
                            canRetry: submissionState.canRetry,
                            requiresRefresh:
                                submissionState.requiresAuthoritativeRefresh,
                            onRetry: () {
                              _submit(draft);
                            },
                            onRefresh: () {
                              _reloadAuthoritativeEditData(draft);
                            },
                          ),
                        ],

                        const SizedBox(height: 18),

                        _TrainingNotice(isResubmit: snapshot.isResubmitMode),
                      ]),
                    ),
                  ),
                ],
              ),

              Align(
                alignment: Alignment.bottomCenter,
                child: _BottomActions(
                  actionLabel: snapshot.mode.actionLabel,
                  isSubmitting:
                      submissionState.isSubmitting || attachmentsUploading,
                  canSubmit: snapshot.canSubmit,
                  onEdit: _returnToEditor,
                  onSubmit: () {
                    _submit(draft);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _routeMatchesDraft(RentalContractDraft draft) {
    if (widget.isEditMode) {
      if (!draft.isEditMode) {
        return false;
      }

      final String routeContractId = widget.contractId!.trim();
      final String draftContractId = draft.contractId?.trim() ?? '';

      return routeContractId == draftContractId;
    }

    return draft.isCreateMode;
  }

  Future<void> _submit(RentalContractDraft draft) async {
    final RentalContractSubmissionState currentState = ref.read(
      rentalContractSubmissionProvider,
    );

    if (currentState.isSubmitting) {
      return;
    }

    final RentalContractReviewSnapshot snapshot =
        RentalContractReviewSnapshot.fromDraft(draft);

    if (!snapshot.canSubmit) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            snapshot.firstValidationError ??
                context.l10n.reviewContractDetailsBeforeContinuing,
          ),
        ),
      );
      return;
    }

    if (snapshot.isCreateMode) {
      final result = await ref
          .read(rentalContractSubmissionProvider.notifier)
          .create(draft);

      if (!mounted || result == null) {
        return;
      }

      // The contract now exists. Its optional images upload afterwards; a
      // failed upload is retried against this same contract and never
      // creates another contract or Contract Code.
      final List<ContractImageItem> images = ref
          .read(rentalContractAttachmentsDraftProvider.notifier)
          .takeItemsForNewContract();

      if (images.isNotEmpty) {
        unawaited(
          ref
              .read(rentalContractAttachmentUploadsProvider.notifier)
              .start(result.contractId, images),
        );
      }

      // The create success result remains inside the submission provider
      // for RNT-04 to consume. The local editable draft is no longer needed.
      ref.read(rentalContractDraftProvider.notifier).clear();

      context.go(AppRoutes.rentalsCreateSuccess);
      return;
    }

    // Returned With Notes: stage new images first, then resubmit the exact
    // ordered page set as part of the new revision.
    final String draftContractId = draft.contractId!.trim();
    final RentalContractAttachmentsDraftNotifier attachments = ref.read(
      rentalContractAttachmentsDraftProvider.notifier,
    );

    final bool uploaded = await attachments.uploadPending(draftContractId);

    if (!mounted) {
      return;
    }

    final List<String>? attachmentIds = ref
        .read(rentalContractAttachmentsDraftProvider)
        .orderedAttachmentIds;

    if (!uploaded || attachmentIds == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.contractAttachmentsUploadBeforeSendFailed),
        ),
      );
      return;
    }

    final result = await ref
        .read(rentalContractSubmissionProvider.notifier)
        .resubmit(draft, attachmentIds: attachmentIds);

    if (!mounted || result == null) {
      return;
    }

    final String contractId = result.contractId;

    ref.read(rentalContractDraftProvider.notifier).clear();

    context.go(AppRoutes.rentalDetails(contractId));
  }

  void _returnToEditor() {
    final RentalContractSubmissionState submissionState = ref.read(
      rentalContractSubmissionProvider,
    );

    if (submissionState.isSubmitting) {
      return;
    }

    ref.read(rentalContractSubmissionProvider.notifier).clearFeedback();

    if (context.canPop()) {
      context.pop();
      return;
    }

    if (widget.isEditMode) {
      context.go(AppRoutes.rentalEdit(widget.contractId!.trim()));
      return;
    }

    context.go(AppRoutes.rentalsCreate);
  }

  void _reloadAuthoritativeEditData(RentalContractDraft draft) {
    final RentalContractSubmissionState submissionState = ref.read(
      rentalContractSubmissionProvider,
    );

    if (submissionState.isSubmitting) {
      return;
    }

    final String contractId =
        draft.contractId?.trim() ?? widget.contractId?.trim() ?? '';

    if (contractId.isEmpty) {
      return;
    }

    ref.read(rentalContractSubmissionProvider.notifier).reset();
    ref.read(rentalContractDraftProvider.notifier).clear();

    context.go(AppRoutes.rentalEdit(contractId));
  }
}

class _ReviewHeader extends StatelessWidget {
  const _ReviewHeader({required this.snapshot});

  final RentalContractReviewSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          snapshot.isResubmitMode
              ? context.l10n.finalChangeReviewUpper
              : context.l10n.finalReviewUpper,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: colors.primary,
            fontWeight: FontWeight.w800,
            letterSpacing: L10n.tracking(0.8),
          ),
        ),
        const SizedBox(height: 7),
        Text(
          snapshot.mode.supportingText,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
            height: 1.45,
          ),
        ),
        if (snapshot.isResubmitMode &&
            snapshot.reviewedRevisionNumber != null) ...<Widget>[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: colors.secondaryContainer,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'REVISION ${snapshot.reviewedRevisionNumber}',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: colors.onSecondaryContainer,
                fontWeight: FontWeight.w800,
                letterSpacing: L10n.tracking(0.5),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _TenantReturnCard extends StatelessWidget {
  const _TenantReturnCard({required this.contextData});

  final RentalTenantReturnContext contextData;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.secondaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.secondary.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(
                Icons.rate_review_outlined,
                color: colors.onSecondaryContainer,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.l10n.changesRequestedByTenant,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: colors.onSecondaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            contextData.notes.trim(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: colors.onSecondaryContainer,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            context.l10n.returnedOnRevision(
              _formatDateTime(contextData.returnedAt),
              contextData.revisionNumber,
            ),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: colors.onSecondaryContainer.withValues(alpha: 0.8),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ValidationWarningCard extends StatelessWidget {
  const _ValidationWarningCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.error_outline_rounded, color: colors.onErrorContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colors.onErrorContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContractInfoCard extends StatelessWidget {
  const _ContractInfoCard({required this.snapshot});

  final RentalContractReviewSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final RentalContractDraft draft = snapshot.draft;

    return _ReviewCard(
      title: context.l10n.contractInfo,
      icon: Icons.description_outlined,
      child: Column(
        children: <Widget>[
          _TwoColumnInfo(
            left: _InfoValue(
              label: context.l10n.contractNameUpper,
              value: draft.contractName.trim(),
            ),
            right: _InfoValue(
              label: context.l10n.frequencyUpper,
              value: _paymentFrequencyLabel(draft.paymentFrequency),
            ),
          ),
          const SizedBox(height: 18),
          _TwoColumnInfo(
            left: _InfoValue(
              label: context.l10n.monthlyRentUpper,
              value: _formatJod(draft.monthlyRent ?? 0),
              emphasize: true,
            ),
            right: _InfoValue(
              label: context.l10n.durationUpper,
              value: snapshot.durationLabel,
            ),
          ),
          const SizedBox(height: 18),
          const Divider(height: 1),
          const SizedBox(height: 15),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              context.l10n.validityPeriodUpper,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w800,
                letterSpacing: L10n.tracking(0.65),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              const Icon(Icons.calendar_today_outlined, size: 17),
              const SizedBox(width: 8),
              Text(
                _formatDate(draft.startDate),
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Icon(Icons.arrow_forward_rounded, size: 18),
              ),
              Expanded(
                child: Text(
                  _formatDate(draft.endDate),
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PropertyCard extends StatelessWidget {
  const _PropertyCard({required this.draft});

  final RentalContractDraft draft;

  @override
  Widget build(BuildContext context) {
    final RentalCategory category = draft.category;
    final bool residential = category == RentalCategory.residential;
    final RentalAssetInfo asset = RentalAssetInfo(
      category: category,
      subtype: draft.subtype,
      attributes: draft.attributes,
    );
    final List<MapEntry<String, String>> attributeRows =
        <MapEntry<String, String>>[
          if (category == RentalCategory.commercial &&
              draft.approximateAreaSqM != null)
            MapEntry<String, String>(
              context.l10n.approximateArea,
              '${_formatArea(draft.approximateAreaSqM)} ${context.l10n.sqM}',
            ),
          ...asset.displayRows(RentalAttributeSection.details),
          ...asset.displayRows(RentalAttributeSection.terms),
        ];

    return _ReviewCard(
      title: residential
          ? context.l10n.property
          : rentalAssetInformationTitle(category),
      icon: residential
          ? Icons.apartment_rounded
          : rentalCategoryIcon(category),
      child: Column(
        children: <Widget>[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: RentalCategoryChip(category: category),
          ),
          const SizedBox(height: 16),
          _SingleInfo(
            label: switch (category) {
              RentalCategory.vehicle => context.l10n.vehicleName.toUpperCase(),
              RentalCategory.machinery =>
                context.l10n.equipmentName.toUpperCase(),
              _ => context.l10n.propertyNameUpper,
            },
            value: draft.propertyName,
          ),
          const SizedBox(height: 16),
          if (residential)
            _TwoColumnInfo(
              left: _InfoValue(
                label: context.l10n.typeUpper,
                value: draft.subtype?.label ?? _propertyTypeLabel(null),
              ),
              right: _InfoValue(
                label: context.l10n.furnishedUpper,
                value: draft.furnished ? context.l10n.yes : context.l10n.no,
              ),
            )
          else
            _SingleInfo(
              label: context.l10n.typeUpper,
              value: draft.subtype?.label ?? _propertyTypeLabel(null),
            ),
          const SizedBox(height: 16),
          _TwoColumnInfo(
            left: _InfoValue(
              label: context.l10n.governorateUpper,
              value: localizedGovernorate(draft.governorate),
            ),
            right: _InfoValue(
              label: context.l10n.cityAreaUpper,
              value: draft.cityArea,
            ),
          ),
          const SizedBox(height: 16),
          _SingleInfo(
            label: residential || category == RentalCategory.commercial
                ? context.l10n.detailedAddressUpper
                : rentalAddressLabel(category).toUpperCase(),
            value: draft.detailedAddress,
          ),
          if (RentalCategoryRegistry.usesBuildingAddress(category)) ...<Widget>[
            const SizedBox(height: 16),
            _ThreeColumnInfo(
              first: _InfoValue(
                label: context.l10n.buildingUpper,
                value: _optionalText(draft.buildingNumber),
              ),
              second: _InfoValue(
                label: context.l10n.floorUpper,
                value: _optionalText(draft.floorNumber),
              ),
              third: _InfoValue(
                label: context.l10n.unitUpper,
                value: _optionalText(draft.unitNumber),
              ),
            ),
          ],
          if (residential) ...<Widget>[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: _PropertyMetric(
                      icon: Icons.bed_outlined,
                      value: '${draft.rooms ?? 0}',
                      label: context.l10n.rooms,
                    ),
                  ),
                  Expanded(
                    child: _PropertyMetric(
                      icon: Icons.bathtub_outlined,
                      value: '${draft.bathrooms ?? 0}',
                      label: context.l10n.bathrooms,
                    ),
                  ),
                  Expanded(
                    child: _PropertyMetric(
                      icon: Icons.straighten_rounded,
                      value: _formatArea(draft.approximateAreaSqM),
                      label: context.l10n.sqM,
                    ),
                  ),
                ],
              ),
            ),
          ],
          for (
            int index = 0;
            index < attributeRows.length;
            index += 2
          ) ...<Widget>[
            const SizedBox(height: 16),
            if (index + 1 < attributeRows.length)
              _TwoColumnInfo(
                left: _InfoValue(
                  label: attributeRows[index].key.toUpperCase(),
                  value: attributeRows[index].value,
                ),
                right: _InfoValue(
                  label: attributeRows[index + 1].key.toUpperCase(),
                  value: attributeRows[index + 1].value,
                ),
              )
            else
              _SingleInfo(
                label: attributeRows[index].key.toUpperCase(),
                value: attributeRows[index].value,
              ),
          ],
          if (draft.propertyDescription.trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: 16),
            _SingleInfo(
              label: context.l10n.propertyDescriptionUpper,
              value: draft.propertyDescription,
            ),
          ],
        ],
      ),
    );
  }
}

class _PaymentConfigurationCard extends StatelessWidget {
  const _PaymentConfigurationCard({required this.snapshot});

  final RentalContractReviewSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final RentalContractDraft draft = snapshot.draft;
    final RentalPaymentPreview payment = snapshot.paymentPreview;

    return _ReviewCard(
      title: context.l10n.paymentConfiguration,
      icon: Icons.payments_outlined,
      child: Column(
        children: <Widget>[
          if (!draft.isMonthly) ...<Widget>[
            _PaymentRow(
              label: context.l10n.pricingUnitLabel,
              value: draft.pricingUnit.label,
            ),
            const SizedBox(height: 13),
          ],
          _PaymentRow(
            label: draft.pricingUnit.priceLabel,
            value: _formatJod(draft.monthlyRent ?? 0),
          ),
          const SizedBox(height: 13),
          _PaymentRow(
            label: context.l10n.paymentFrequency,
            value: draft.isMonthly
                ? _paymentFrequencyLabel(draft.paymentFrequency)
                : rentalBillingLabel(
                    draft.pricingUnit,
                    draft.requiresShortTermBilling
                        ? draft.billingEveryUnits
                        : null,
                  ),
          ),
          const SizedBox(height: 13),
          if (payment.isShortTerm) ...<Widget>[
            _PaymentRow(
              label: context.l10n.contractLength,
              value: snapshot.durationLabel,
            ),
            const SizedBox(height: 13),
            _PaymentRow(
              label: context.l10n.totalContractValue,
              value: _formatJod(payment.totalAmount ?? 0),
              emphasize: true,
            ),
            const SizedBox(height: 13),
            _PaymentRow(
              label: context.l10n.numberOfPayments,
              value: '${payment.installmentCount ?? 0}',
            ),
            const SizedBox(height: 13),
          ],
          _PaymentRow(
            label: payment.isShortTerm
                ? context.l10n.regularPayment
                : context.l10n.scheduledPayment,
            value: _formatJod(payment.scheduledPaymentAmount),
            emphasize: !payment.isShortTerm,
          ),
          if (draft.effectiveSecurityDepositAmount > 0) ...<Widget>[
            const SizedBox(height: 13),
            _PaymentRow(
              label: context.l10n.securityDeposit,
              value: _formatJod(draft.effectiveSecurityDepositAmount),
            ),
          ],
          const SizedBox(height: 13),
          const Divider(height: 1),
          const SizedBox(height: 13),
          _PaymentRow(
            label: context.l10n.upfrontReceived,
            value: draft.upfrontReceived ? context.l10n.yes : context.l10n.no,
          ),
          const SizedBox(height: 13),
          _PaymentRow(
            label: context.l10n.upfrontAmount,
            value: _formatJod(payment.upfrontAmount),
          ),
          const SizedBox(height: 13),
          if (payment.isShortTerm)
            _PaymentRow(
              label: context.l10n.paymentsCoveredByUpfront,
              value: '${payment.installmentsCovered ?? 0}',
            )
          else ...<Widget>[
            _PaymentRow(
              label: context.l10n.fullMonthsCovered,
              value: '${payment.fullMonthsCovered}',
            ),
            const SizedBox(height: 13),
            _PaymentRow(
              label: context.l10n.remainder,
              value: _formatJod(payment.remainderAmount),
            ),
          ],
          const SizedBox(height: 13),
          _PaymentRow(
            label: context.l10n.firstDeductionPreview,
            value: snapshot.firstDeductionDatePreview == null
                ? context.l10n.backendConfirmationRequired
                : _formatDate(snapshot.firstDeductionDatePreview),
          ),
          if (payment.hasRemainder) ...<Widget>[
            const SizedBox(height: 16),
            _InlineWarning(text: context.l10n.upfrontRemainderScheduleNote),
          ],
        ],
      ),
    );
  }
}

class _SchedulePreviewCard extends StatelessWidget {
  const _SchedulePreviewCard({
    required this.snapshot,
    required this.showFullSchedule,
    required this.onToggleSchedule,
  });

  final RentalContractReviewSnapshot snapshot;
  final bool showFullSchedule;
  final VoidCallback onToggleSchedule;

  @override
  Widget build(BuildContext context) {
    final RentalSchedulePreview preview = snapshot.schedulePreview;

    final List<RentalSchedulePreviewItem> visibleItems = showFullSchedule
        ? preview.items
        : preview.firstThreeItems;

    return _ReviewCard(
      title: context.l10n.schedulePreview,
      icon: Icons.calendar_month_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (preview.hasWarning) ...<Widget>[
            _InlineWarning(text: preview.state.message),
            if (preview.hasItems) const SizedBox(height: 16),
          ] else ...<Widget>[
            _PreviewNotice(text: preview.state.message),
            const SizedBox(height: 16),
          ],

          if (!preview.hasItems)
            _EmptyScheduleState(state: preview.state)
          else ...<Widget>[
            const _ScheduleHeader(),
            const Divider(height: 1),
            for (final RentalSchedulePreviewItem item in visibleItems)
              _ScheduleRow(
                item: item,
                pricingUnit: snapshot.draft.pricingUnit,
                contractStart: snapshot.draft.startDate,
              ),

            if (preview.hasMoreThanThreeItems) ...<Widget>[
              const SizedBox(height: 4),
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: onToggleSchedule,
                  icon: Icon(
                    showFullSchedule
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                  ),
                  label: Text(
                    showFullSchedule
                        ? context.l10n.showFirst3PaymentsUpper
                        : context.l10n.viewFullScheduleUpper(
                            preview.totalPayments,
                          ),
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _ScheduleHeader extends StatelessWidget {
  const _ScheduleHeader();

  @override
  Widget build(BuildContext context) {
    final TextStyle? style = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
      fontWeight: FontWeight.w800,
      letterSpacing: L10n.tracking(0.55),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: <Widget>[
          Expanded(flex: 4, child: Text(context.l10n.dateUpper, style: style)),
          Expanded(
            flex: 3,
            child: Text(context.l10n.amountUpper, style: style),
          ),
          Expanded(
            flex: 3,
            child: Text(
              context.l10n.statusUpper,
              textAlign: TextAlign.end,
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}

class _ScheduleRow extends StatelessWidget {
  const _ScheduleRow({
    required this.item,
    this.pricingUnit = RentalPricingUnit.month,
    this.contractStart,
  });

  final RentalSchedulePreviewItem item;
  final RentalPricingUnit pricingUnit;
  final DateTime? contractStart;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: colors.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (pricingUnit != RentalPricingUnit.month &&
                    contractStart != null)
                  Text(
                    rentalPeriodLabel(
                      unit: pricingUnit,
                      contractStart: contractStart!,
                      periodStart: item.periodStart,
                      periodEnd: item.periodEnd,
                      sequence: item.sequence,
                    ),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                Text(
                  _formatDate(item.scheduledDate),
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              _formatJod(item.amount),
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(
            flex: 3,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: colors.primaryContainer.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  item.displayStatus,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 10,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyScheduleState extends StatelessWidget {
  const _EmptyScheduleState({required this.state});

  final RentalSchedulePreviewState state;

  @override
  Widget build(BuildContext context) {
    String title;

    switch (state) {
      case RentalSchedulePreviewState.upfrontCoversEntireContract:
        title = context.l10n.noScheduledDeductionsPreview;
      case RentalSchedulePreviewState.unavailableUpfrontRemainder:
        title = context.l10n.schedulePreviewRequiresBackend;
      case RentalSchedulePreviewState.unavailableInvalidDraft:
        title = context.l10n.schedulePreviewUnavailable;
      case RentalSchedulePreviewState.requiresBackendConfirmation:
        title = context.l10n.completeScheduleRequiresBackend;
      case RentalSchedulePreviewState.available:
        title = context.l10n.noPaymentRowsPreview;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: <Widget>[
          Icon(
            Icons.event_note_outlined,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 9),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _ContractTextCard extends StatelessWidget {
  const _ContractTextCard({
    required this.title,
    required this.icon,
    required this.value,
    required this.emptyText,
  });

  final String title;
  final IconData icon;
  final String value;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    final String resolvedValue = value.trim().isEmpty
        ? emptyText
        : value.trim();

    return _ReviewCard(
      title: title,
      icon: icon,
      child: Text(
        resolvedValue,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: value.trim().isEmpty
              ? Theme.of(context).colorScheme.onSurfaceVariant
              : Theme.of(context).colorScheme.onSurface,
          height: 1.5,
        ),
      ),
    );
  }
}

class _SubmissionFailureCard extends StatelessWidget {
  const _SubmissionFailureCard({
    required this.failure,
    required this.canRetry,
    required this.requiresRefresh,
    required this.onRetry,
    required this.onRefresh,
  });

  final RentalContractSubmissionFailure failure;
  final bool canRetry;
  final bool requiresRefresh;
  final VoidCallback onRetry;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(
                requiresRefresh
                    ? Icons.sync_problem_rounded
                    : Icons.error_outline_rounded,
                color: colors.onErrorContainer,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  requiresRefresh
                      ? context.l10n.contractDataChanged
                      : context.l10n.submissionFailed,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: colors.onErrorContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            failure.message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: colors.onErrorContainer,
              height: 1.45,
            ),
          ),
          if (failure.stableCode != null) ...<Widget>[
            const SizedBox(height: 7),
            Text(
              failure.stableCode!,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: colors.onErrorContainer.withValues(alpha: 0.72),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          if (requiresRefresh || canRetry) ...<Widget>[
            const SizedBox(height: 10),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                onPressed: requiresRefresh ? onRefresh : onRetry,
                icon: Icon(
                  requiresRefresh
                      ? Icons.refresh_rounded
                      : Icons.replay_rounded,
                ),
                label: Text(
                  requiresRefresh
                      ? context.l10n.reloadContractUpper
                      : context.l10n.tryAgainUpper,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TrainingNotice extends StatelessWidget {
  const _TrainingNotice({required this.isResubmit});

  final bool isResubmit;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(
          Icons.info_outline_rounded,
          size: 19,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            isResubmit
                ? context.l10n.resubmissionTrainingNote
                : context.l10n.submissionTrainingNote,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
        ),
      ],
    );
  }
}

class _BottomActions extends StatelessWidget {
  const _BottomActions({
    required this.actionLabel,
    required this.isSubmitting,
    required this.canSubmit,
    required this.onEdit,
    required this.onSubmit,
  });

  final String actionLabel;
  final bool isSubmitting;
  final bool canSubmit;
  final VoidCallback onEdit;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Material(
      elevation: 8,
      color: colors.surface.withValues(alpha: 0.97),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 13, 20, 13),
          child: Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton(
                  onPressed: isSubmitting ? null : onEdit,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                  child: Text(context.l10n.editDetailsUpper),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: isSubmitting || !canSubmit ? null : onSubmit,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 160),
                    child: isSubmitting
                        ? Row(
                            key: ValueKey<String>('submitting'),
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                ),
                              ),
                              SizedBox(width: 10),
                              Text(context.l10n.submittingUpper),
                            ],
                          )
                        : Row(
                            key: const ValueKey<String>('idle'),
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Flexible(
                                child: Text(
                                  actionLabel,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                actionLabel ==
                                        context.l10n.saveAndGenerateCodeUpper
                                    ? Icons.qr_code_2_rounded
                                    : Icons.send_rounded,
                                size: 19,
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MissingDraftView extends StatelessWidget {
  const _MissingDraftView({
    required this.isEditMode,
    required this.contractId,
    required this.isSubmitting,
    required this.onBack,
  });

  final bool isEditMode;
  final String? contractId;
  final bool isSubmitting;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.description_outlined,
                size: 48,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 16),
              Text(
                context.l10n.contractReviewNotAvailable,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                isEditMode
                    ? context.l10n.reloadEditableContract
                    : context.l10n.completeContractDetailsFirst,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: isSubmitting ? null : onBack,
                child: Text(
                  isEditMode
                      ? context.l10n.returnToContractUpper
                      : context.l10n.createContractUpper,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InvalidReviewContextView extends StatelessWidget {
  const _InvalidReviewContextView({
    required this.isEditMode,
    required this.isSubmitting,
    required this.onBack,
  });

  final bool isEditMode;
  final bool isSubmitting;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.warning_amber_rounded,
                size: 48,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                context.l10n.reviewContextChanged,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.draftMismatchRoute,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: isSubmitting ? null : onBack,
                child: Text(
                  isEditMode
                      ? context.l10n.returnToEditorUpper
                      : context.l10n.returnToContractUpper,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.045),
            blurRadius: 13,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Icon(icon, color: colors.primary.withValues(alpha: 0.65)),
            ],
          ),
          const SizedBox(height: 17),
          child,
        ],
      ),
    );
  }
}

class _TwoColumnInfo extends StatelessWidget {
  const _TwoColumnInfo({required this.left, required this.right});

  final _InfoValue left;
  final _InfoValue right;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(child: _InfoBlock(info: left)),
        const SizedBox(width: 16),
        Expanded(child: _InfoBlock(info: right)),
      ],
    );
  }
}

class _ThreeColumnInfo extends StatelessWidget {
  const _ThreeColumnInfo({
    required this.first,
    required this.second,
    required this.third,
  });

  final _InfoValue first;
  final _InfoValue second;
  final _InfoValue third;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(child: _InfoBlock(info: first)),
        const SizedBox(width: 8),
        Expanded(child: _InfoBlock(info: second)),
        const SizedBox(width: 8),
        Expanded(child: _InfoBlock(info: third)),
      ],
    );
  }
}

class _SingleInfo extends StatelessWidget {
  const _SingleInfo({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return _InfoBlock(
      info: _InfoValue(label: label, value: value),
    );
  }
}

class _InfoValue {
  const _InfoValue({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;
}

class _InfoBlock extends StatelessWidget {
  const _InfoBlock({required this.info});

  final _InfoValue info;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          info.label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w800,
            letterSpacing: L10n.tracking(0.6),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          info.value.trim().isEmpty
              ? context.l10n.notProvided
              : info.value.trim(),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: info.emphasize ? colors.primary : colors.onSurface,
            fontWeight: info.emphasize ? FontWeight.w800 : FontWeight.w600,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}

class _PropertyMetric extends StatelessWidget {
  const _PropertyMetric({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Icon(
          icon,
          size: 20,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
        ),
        const SizedBox(width: 16),
        Text(
          value,
          textAlign: TextAlign.end,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: emphasize ? colors.primary : colors.onSurface,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _InlineWarning extends StatelessWidget {
  const _InlineWarning({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.secondaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            Icons.warning_amber_rounded,
            size: 19,
            color: colors.onSecondaryContainer,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSecondaryContainer,
                height: 1.4,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewNotice extends StatelessWidget {
  const _PreviewNotice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.info_outline_rounded, size: 18, color: colors.primary),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _paymentFrequencyLabel(RentalPaymentFrequency? frequency) {
  if (frequency == null) {
    return L10n.current.notSelected;
  }

  return switch (frequency) {
    RentalPaymentFrequency.monthly => L10n.current.frequencyMonthly,
    RentalPaymentFrequency.everyThreeMonths =>
      L10n.current.frequencyEvery3MonthsTitle,
    RentalPaymentFrequency.everySixMonths =>
      L10n.current.frequencyEvery6MonthsTitle,
    RentalPaymentFrequency.annually => L10n.current.frequencyEveryYear,
  };
}

String _propertyTypeLabel(RentalPropertyType? type) {
  if (type == null) {
    return L10n.current.notSelected;
  }

  return switch (type) {
    RentalPropertyType.apartment => L10n.current.propertyApartment,
    RentalPropertyType.studio => L10n.current.propertyStudio,
    RentalPropertyType.house => L10n.current.propertyHouse,
    RentalPropertyType.villa => L10n.current.propertyVilla,
    RentalPropertyType.other => L10n.current.propertyOther,
  };
}

String _formatJod(double value) {
  return L10n.current.amountJod(value.toStringAsFixed(2));
}

String _formatArea(double? value) {
  if (value == null) {
    return '0';
  }

  if (value == value.roundToDouble()) {
    return value.toInt().toString();
  }

  return value.toStringAsFixed(1);
}

String _optionalText(String value) {
  final String normalized = value.trim();
  return normalized.isEmpty ? '—' : normalized;
}

String _formatDate(DateTime? date) {
  if (date == null) {
    return L10n.current.notAvailable;
  }

  final List<String> months = L10n.monthShortNames;

  return L10n.current.dateMonthDayYear(
    months[date.month - 1],
    date.day.toString().padLeft(2, '0'),
    date.year,
  );
}

String _formatDateTime(DateTime date) {
  return _formatDate(date);
}
