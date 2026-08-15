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
          tooltip: 'Back',
          onPressed: decisionState.isSubmitting ? null : _goBackSafely,
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Review Contract Termination'),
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
            child: const Text('Back to Contract Details'),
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
              title: const Text('Approve termination?'),
              content: const Text(
                'Approving this request will end the simulated rental '
                'contract. Historical contract, payment, and activity '
                'records will remain available.',
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(false);
                  },
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(true);
                  },
                  child: const Text('Approve Termination'),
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
          const SnackBar(
            content: Text(
              'Termination approved. The simulated rental contract '
              'is now terminated.',
            ),
          ),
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
              title: const Text('Reject termination request?'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'The simulated rental contract will remain in effect. '
                      'You may optionally add a note for the request history.',
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      minLines: 3,
                      maxLines: 6,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: (String value) {
                        rejectionNote = value;
                      },
                      decoration: const InputDecoration(
                        labelText: 'Rejection Note (Optional)',
                        hintText: 'Add a short explanation if you want to.',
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
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.of(
                      dialogContext,
                    ).pop(_RejectionDialogResult(note: rejectionNote));
                  },
                  child: const Text('Reject Request'),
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
          const SnackBar(
            content: Text(
              'Termination request rejected. The simulated rental '
              'contract remains in effect.',
            ),
          ),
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
                    : const Text('Reject Request'),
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
                  state.isApproving ? 'Approving...' : 'Approve Termination',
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
              'Training environment: this termination workflow is '
              'simulated. No legal termination or real-world financial '
              'transaction is performed.',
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
                    'Contract Summary',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _SummaryRow(label: 'Contract', value: data.contract.contractName),
            const Divider(height: 24),
            _SummaryRow(label: 'Contract ID', value: data.contract.displayId),
            const Divider(height: 24),
            _SummaryRow(
              label: 'Your Role',
              value: _roleLabel(data.contract.role),
            ),
            const Divider(height: 24),
            _SummaryRow(label: 'Status', value: data.contract.status.label),
            if (otherPartyName != null &&
                otherPartyName.trim().isNotEmpty) ...<Widget>[
              const Divider(height: 24),
              _SummaryRow(label: 'Other Party', value: otherPartyName.trim()),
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
                    'Termination Request',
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
              label: 'Requested By',
              value: request.requester.fullName,
            ),
            const Divider(height: 24),
            _SummaryRow(
              label: 'Requester Role',
              value: _roleLabel(request.requester.role),
            ),
            const Divider(height: 24),
            _SummaryRow(
              label: 'Requested At',
              value: _formatDateTime(request.requestedAt),
            ),
            const SizedBox(height: 22),
            Text(
              'Reason',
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
          'Decision',
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 14),
        _SummaryRow(label: 'Result', value: decision.status.label),
        const Divider(height: 24),
        _SummaryRow(
          label: 'Decided At',
          value: _formatDateTime(decision.decidedAt),
        ),
        if (decision.hasEffectiveAt) ...<Widget>[
          const Divider(height: 24),
          _SummaryRow(
            label: 'Effective At',
            value: _formatDateTime(decision.effectiveAt!),
          ),
        ],
        if (decision.hasNote) ...<Widget>[
          const SizedBox(height: 18),
          Text(
            'Decision Note',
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
      message =
          'This termination request was approved. The simulated contract '
          'is preserved as a historical read-only record.';
    } else if (data.request.isRejected) {
      icon = Icons.cancel_outlined;
      message =
          'This termination request was rejected. The simulated rental '
          'relationship was not terminated by this request.';
    } else if (data.isCurrentUserRequester) {
      icon = Icons.hourglass_top_outlined;
      message =
          'You submitted this request. Only the other contract party can '
          'approve or reject it.';
    } else if (data.canDecide) {
      icon = Icons.info_outline;
      message =
          'Approve to end the simulated rental contract, or reject to keep '
          'the contract continuing. Historical records are preserved in '
          'either case.';
    } else {
      icon = Icons.lock_outline;
      message =
          'This termination request cannot be changed from the current '
          'account or contract state.';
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
                    'What happens next?',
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
      title = 'Termination Approved';
      message =
          'This request has already been approved. No further decision '
          'is available.';
    } else if (data.request.isRejected) {
      icon = Icons.cancel_outlined;
      title = 'Termination Rejected';
      message =
          'This request has already been rejected. No further decision '
          'is available.';
    } else if (data.isCurrentUserRequester) {
      icon = Icons.hourglass_top_outlined;
      title = 'Awaiting Other Party';
      message =
          'You requested this termination. The other contract party must '
          'review it before the request can be completed.';
    } else {
      icon = Icons.lock_outline;
      title = 'Review Unavailable';
      message =
          'You cannot approve or reject this request in its current state.';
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
              'Refresh the latest status before attempting another decision.',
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
                  label: const Text('Refresh Status'),
                ),
                OutlinedButton(
                  onPressed: onBack,
                  child: const Text('Back to Contract'),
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
                    ? 'Termination Request Unavailable'
                    : 'Could Not Load Termination Request',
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
                  label: const Text('Try Again'),
                ),
                const SizedBox(height: 10),
              ],
              OutlinedButton(
                onPressed: onBack,
                child: const Text('Back to Contract'),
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
    RentalContractRole.landlord => 'Landlord',
    RentalContractRole.tenant => 'Tenant',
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
  final String period = rawHour >= 12 ? 'PM' : 'AM';

  return '$year-$month-$day  $displayHour:$minute $period';
}
