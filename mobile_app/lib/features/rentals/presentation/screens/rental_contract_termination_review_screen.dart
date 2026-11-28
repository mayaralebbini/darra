import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_termination_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_termination_review_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_termination_review_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class RentalContractTerminationReviewScreen extends ConsumerStatefulWidget {
  const RentalContractTerminationReviewScreen({
    super.key,
    required this.contractId,
    required this.requestId,
  });

  final String contractId;
  final String requestId;

  @override
  ConsumerState<RentalContractTerminationReviewScreen> createState() {
    return _RentalContractTerminationReviewScreenState();
  }
}

class _RentalContractTerminationReviewScreenState
    extends ConsumerState<RentalContractTerminationReviewScreen> {
  RentalTerminationReviewKey get _reviewKey {
    return (contractId: widget.contractId, requestId: widget.requestId);
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<RentalTerminationReviewData> reviewState = ref.watch(
      rentalTerminationReviewProvider(_reviewKey),
    );

    final RentalTerminationReviewDecisionState decisionState = ref.watch(
      rentalTerminationReviewDecisionControllerProvider,
    );

    final RentalTerminationReviewData? loadedData = reviewState.asData?.value;

    final bool showDecisionActions =
        loadedData?.canDecide == true && decisionState.failure == null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: context.l10n.back,
          onPressed: decisionState.isSubmitting ? null : _goBackSafely,
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(context.l10n.reviewContractTermination),
      ),
      body: SafeArea(
        child: reviewState.when(
          data: (RentalTerminationReviewData data) {
            return _buildLoadedContent(
              data,
              decisionState,
              hasBottomActions: showDecisionActions,
            );
          },
          loading: () {
            return const Center(child: CircularProgressIndicator());
          },
          error: (Object error, StackTrace stackTrace) {
            final RentalTerminationReviewFailure failure =
                error is RentalTerminationReviewFailure
                ? error
                : RentalTerminationReviewFailure.unknown();

            return _TerminationReviewLoadFailureView(
              failure: failure,
              onRetry: failure.shouldHideProtectedData ? null : _refreshReview,
              onBack: _goToContractDetails,
            );
          },
        ),
      ),
      bottomNavigationBar: showDecisionActions
          ? _DecisionActionBar(
              state: decisionState,
              onReject: () {
                final RentalTerminationReviewData? data =
                    reviewState.asData?.value;

                if (data != null) {
                  _openRejectDialog(data);
                }
              },
              onApprove: () {
                final RentalTerminationReviewData? data =
                    reviewState.asData?.value;

                if (data != null) {
                  _confirmApprove(data);
                }
              },
            )
          : null,
    );
  }

  Widget _buildLoadedContent(
    RentalTerminationReviewData data,
    RentalTerminationReviewDecisionState decisionState, {
    required bool hasBottomActions,
  }) {
    final RentalTerminationReviewFailure? decisionFailure =
        decisionState.failure;

    return ListView(
      padding: EdgeInsets.fromLTRB(20, 16, 20, hasBottomActions ? 110 : 32),
      children: <Widget>[
        const _TrainingNotice(),
        const SizedBox(height: 20),
        _ContractSummaryCard(data: data),
        const SizedBox(height: 16),
        _TerminationRequestCard(data: data),
        const SizedBox(height: 16),
        _WhatHappensNextCard(data: data),
        if (decisionFailure != null) ...<Widget>[
          const SizedBox(height: 20),
          _DecisionFailureCard(
            failure: decisionFailure,
            onRefresh: _refreshAfterDecisionFailure,
            onBack: _goToContractDetails,
          ),
        ],
        if (data.isReadOnly) ...<Widget>[
          const SizedBox(height: 20),
          _ReadOnlyDecisionCard(data: data),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: decisionState.isSubmitting ? null : _goToContractDetails,
            child: Text(context.l10n.backToContractDetails),
          ),
        ],
      ],
    );
  }

  Future<void> _confirmApprove(RentalTerminationReviewData data) async {
    if (!data.canApprove) {
      return;
    }

    final bool confirmed =
        await showDialog<bool>(
          context: context,
          builder: (BuildContext dialogContext) {
            return AlertDialog(
              title: Text(context.l10n.approveTerminationQuestion),
              content: Text(context.l10n.approveTerminationMessage),
              actions: <Widget>[
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(false);
                  },
                  child: Text(context.l10n.cancel),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(true);
                  },
                  child: Text(context.l10n.approveTermination),
                ),
              ],
            );
          },
        ) ??
        false;

    if (!confirmed || !mounted) {
      return;
    }

    final RentalTerminationApprovalResult? result = await ref
        .read(rentalTerminationReviewDecisionControllerProvider.notifier)
        .approve(contractId: widget.contractId, requestId: widget.requestId);

    if (!mounted) {
      return;
    }

    if (result != null) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(content: Text(context.l10n.terminationApprovedMessage)),
        );

      _goToContractDetails();
    }
  }

  Future<void> _openRejectDialog(RentalTerminationReviewData data) async {
    if (!data.canReject) {
      return;
    }

    String rejectionNote = '';

    final _RejectionDialogResult? dialogResult =
        await showDialog<_RejectionDialogResult>(
          context: context,
          builder: (BuildContext dialogContext) {
            return AlertDialog(
              title: Text(context.l10n.rejectTerminationQuestion),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(context.l10n.rejectTerminationMessage),
                    const SizedBox(height: 18),
                    TextField(
                      minLines: 3,
                      maxLines: 6,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: (String value) {
                        rejectionNote = value;
                      },
                      decoration: InputDecoration(
                        labelText: context.l10n.rejectionNoteOptional,
                        hintText: context.l10n.rejectionNoteHint,
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                  },
                  child: Text(context.l10n.cancel),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.of(
                      dialogContext,
                    ).pop(_RejectionDialogResult(note: rejectionNote));
                  },
                  child: Text(context.l10n.rejectRequest),
                ),
              ],
            );
          },
        );

    if (!mounted || dialogResult == null) {
      return;
    }

    final RentalTerminationRejectionResult? result = await ref
        .read(rentalTerminationReviewDecisionControllerProvider.notifier)
        .reject(
          contractId: widget.contractId,
          requestId: widget.requestId,
          note: dialogResult.note,
        );

    if (!mounted) {
      return;
    }

    if (result != null) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(content: Text(context.l10n.terminationRejectedMessage)),
        );

      _goToContractDetails();
    }
  }

  void _refreshReview() {
    ref.invalidate(rentalTerminationReviewProvider(_reviewKey));
  }

  void _refreshAfterDecisionFailure() {
    ref
        .read(rentalTerminationReviewDecisionControllerProvider.notifier)
        .clearFailure();

    ref.invalidate(rentalTerminationReviewProvider(_reviewKey));
  }

  void _goBackSafely() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      return;
    }

    _goToContractDetails();
  }

  void _goToContractDetails() {
    context.go('/rentals/${widget.contractId}');
  }
}

class _DecisionActionBar extends StatelessWidget {
  const _DecisionActionBar({
    required this.state,
    required this.onReject,
    required this.onApprove,
  });

  final RentalTerminationReviewDecisionState state;
  final VoidCallback onReject;
  final VoidCallback onApprove;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Theme.of(
                context,
              ).colorScheme.shadow.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton(
                onPressed: state.isSubmitting ? null : onReject,
                child: state.isRejecting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(context.l10n.rejectRequest),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: FilledButton.icon(
                onPressed: state.isSubmitting ? null : onApprove,
                icon: state.isApproving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check_circle_outline),
                label: Text(
                  state.isApproving
                      ? context.l10n.approvingEllipsis
                      : context.l10n.approveTermination,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrainingNotice extends StatelessWidget {
  const _TrainingNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            Icons.school_outlined,
            color: Theme.of(context).colorScheme.onSecondaryContainer,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              context.l10n.terminationReviewTrainingNotice,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContractSummaryCard extends StatelessWidget {
  const _ContractSummaryCard({required this.data});

  final RentalTerminationReviewData data;

  @override
  Widget build(BuildContext context) {
    final String? otherPartyName = data.otherPartyName;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(Icons.description_outlined),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.l10n.contractSummary,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _SummaryRow(
              label: context.l10n.contract,
              value: data.contract.contractName,
            ),
            const Divider(height: 24),
            _SummaryRow(
              label: context.l10n.contractId,
              value: data.contract.displayId,
            ),
            const Divider(height: 24),
            _SummaryRow(
              label: context.l10n.yourRole,
              value: _roleLabel(data.contract.role),
            ),
            const Divider(height: 24),
            _SummaryRow(
              label: context.l10n.status,
              value: data.contract.status.label,
            ),
            if (otherPartyName != null &&
                otherPartyName.trim().isNotEmpty) ...<Widget>[
              const Divider(height: 24),
              _SummaryRow(
                label: context.l10n.otherPartyTitle,
                value: otherPartyName.trim(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TerminationRequestCard extends StatelessWidget {
  const _TerminationRequestCard({required this.data});

  final RentalTerminationReviewData data;

  @override
  Widget build(BuildContext context) {
    final RentalTerminationReviewRequest request = data.request;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(Icons.handshake_outlined),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.l10n.terminationRequestTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                _StatusChip(status: request.status),
              ],
            ),
            const SizedBox(height: 18),
            _SummaryRow(
              label: context.l10n.requestedBy,
              value: request.requester.fullName,
            ),
            const Divider(height: 24),
            _SummaryRow(
              label: context.l10n.requesterRole,
              value: _roleLabel(request.requester.role),
            ),
            const Divider(height: 24),
            _SummaryRow(
              label: context.l10n.requestedAt,
              value: _formatDateTime(request.requestedAt),
            ),
            const SizedBox(height: 22),
            Text(
              context.l10n.reason,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                request.reason.trim(),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            if (request.decision != null) ...<Widget>[
              const SizedBox(height: 22),
              const Divider(),
              const SizedBox(height: 10),
              _DecisionDetails(decision: request.decision!),
            ],
          ],
        ),
      ),
    );
  }
}

class _DecisionDetails extends StatelessWidget {
  const _DecisionDetails({required this.decision});

  final RentalTerminationReviewDecision decision;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          context.l10n.decision,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 14),
        _SummaryRow(label: context.l10n.result, value: decision.status.label),
        const Divider(height: 24),
        _SummaryRow(
          label: context.l10n.decidedAt,
          value: _formatDateTime(decision.decidedAt),
        ),
        if (decision.hasEffectiveAt) ...<Widget>[
          const Divider(height: 24),
          _SummaryRow(
            label: context.l10n.effectiveAt,
            value: _formatDateTime(decision.effectiveAt!),
          ),
        ],
        if (decision.hasNote) ...<Widget>[
          const SizedBox(height: 18),
          Text(
            context.l10n.decisionNote,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(decision.note!.trim()),
          ),
        ],
      ],
    );
  }
}

class _WhatHappensNextCard extends StatelessWidget {
  const _WhatHappensNextCard({required this.data});

  final RentalTerminationReviewData data;

  @override
  Widget build(BuildContext context) {
    String message;
    IconData icon;

    if (data.request.isApproved) {
      icon = Icons.check_circle_outline;
      message = context.l10n.terminationApprovedHistorical;
    } else if (data.request.isRejected) {
      icon = Icons.cancel_outlined;
      message = context.l10n.terminationRejectedNotTerminated;
    } else if (data.isCurrentUserRequester) {
      icon = Icons.hourglass_top_outlined;
      message = context.l10n.youSubmittedRequestNote;
    } else if (data.canDecide) {
      icon = Icons.info_outline;
      message = context.l10n.approveOrRejectNote;
    } else {
      icon = Icons.lock_outline;
      message = context.l10n.terminationCannotChange;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    context.l10n.whatHappensNext,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    message,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReadOnlyDecisionCard extends StatelessWidget {
  const _ReadOnlyDecisionCard({required this.data});

  final RentalTerminationReviewData data;

  @override
  Widget build(BuildContext context) {
    late final IconData icon;
    late final String title;
    late final String message;

    if (data.request.isApproved) {
      icon = Icons.check_circle_outline;
      title = context.l10n.terminationApprovedTitle;
      message = context.l10n.alreadyApprovedNoDecision;
    } else if (data.request.isRejected) {
      icon = Icons.cancel_outlined;
      title = context.l10n.terminationRejectedTitle;
      message = context.l10n.alreadyRejectedNoDecision;
    } else if (data.isCurrentUserRequester) {
      icon = Icons.hourglass_top_outlined;
      title = context.l10n.awaitingOtherParty;
      message = context.l10n.youRequestedTermination;
    } else {
      icon = Icons.lock_outline;
      title = context.l10n.reviewUnavailable;
      message = context.l10n.cannotApproveRejectState;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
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

class _DecisionFailureCard extends StatelessWidget {
  const _DecisionFailureCard({
    required this.failure,
    required this.onRefresh,
    required this.onBack,
  });

  final RentalTerminationReviewFailure failure;
  final VoidCallback onRefresh;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  Icons.error_outline,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    failure.message,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              context.l10n.refreshBeforeDecision,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                FilledButton.tonalIcon(
                  onPressed: onRefresh,
                  icon: const Icon(Icons.refresh),
                  label: Text(context.l10n.refreshStatus),
                ),
                OutlinedButton(
                  onPressed: onBack,
                  child: Text(context.l10n.backToContract),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TerminationReviewLoadFailureView extends StatelessWidget {
  const _TerminationReviewLoadFailureView({
    required this.failure,
    required this.onRetry,
    required this.onBack,
  });

  final RentalTerminationReviewFailure failure;
  final VoidCallback? onRetry;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                failure.shouldHideProtectedData
                    ? Icons.lock_outline
                    : Icons.error_outline,
                size: 54,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 18),
              Text(
                failure.shouldHideProtectedData
                    ? context.l10n.terminationRequestUnavailable
                    : context.l10n.couldNotLoadTerminationRequest,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Text(
                failure.message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              if (onRetry != null) ...<Widget>[
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: Text(context.l10n.tryAgain),
                ),
                const SizedBox(height: 10),
              ],
              OutlinedButton(
                onPressed: onBack,
                child: Text(context.l10n.backToContract),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final RentalTerminationRequestStatus status;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    final Color backgroundColor = switch (status) {
      RentalTerminationRequestStatus.pending => colorScheme.secondaryContainer,
      RentalTerminationRequestStatus.approved => colorScheme.primaryContainer,
      RentalTerminationRequestStatus.rejected => colorScheme.errorContainer,
    };

    final Color foregroundColor = switch (status) {
      RentalTerminationRequestStatus.pending =>
        colorScheme.onSecondaryContainer,
      RentalTerminationRequestStatus.approved => colorScheme.onPrimaryContainer,
      RentalTerminationRequestStatus.rejected => colorScheme.onErrorContainer,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: foregroundColor,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _RejectionDialogResult {
  const _RejectionDialogResult({required this.note});

  final String note;
}

String _roleLabel(RentalContractRole role) {
  return switch (role) {
    RentalContractRole.landlord => L10n.current.roleLandlord,
    RentalContractRole.tenant => L10n.current.roleTenant,
  };
}

String _formatDateTime(DateTime value) {
  final DateTime localValue = value.toLocal();

  final String year = localValue.year.toString().padLeft(4, '0');
  final String month = localValue.month.toString().padLeft(2, '0');
  final String day = localValue.day.toString().padLeft(2, '0');

  final int rawHour = localValue.hour;
  final int displayHour = rawHour == 0
      ? 12
      : rawHour > 12
      ? rawHour - 12
      : rawHour;

  final String minute = localValue.minute.toString().padLeft(2, '0');
  final String period = rawHour >= 12
      ? L10n.current.timePm
      : L10n.current.timeAm;

  return '$year-$month-$day  $displayHour:$minute $period';
}
