import 'package:darra_app/features/rentals/domain/models/rental_contract_termination_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_termination_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class RentalContractTerminationRequestScreen extends ConsumerStatefulWidget {
  const RentalContractTerminationRequestScreen({
    super.key,
    required this.contractId,
  });

  final String contractId;

  @override
  ConsumerState<RentalContractTerminationRequestScreen> createState() {
    return _RentalContractTerminationRequestScreenState();
  }
}

class _RentalContractTerminationRequestScreenState
    extends ConsumerState<RentalContractTerminationRequestScreen> {
  final TextEditingController _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<RentalTerminationRequestContext> contextState = ref.watch(
      rentalTerminationRequestContextProvider(widget.contractId),
    );

    final RentalTerminationSubmissionState submissionState = ref.watch(
      rentalTerminationRequestControllerProvider,
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: submissionState.isSubmitting ? null : _leaveScreen,
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Request Contract Termination'),
      ),
      body: SafeArea(
        child: contextState.when(
          data: (RentalTerminationRequestContext contractContext) {
            return _buildLoadedContent(contractContext, submissionState);
          },
          loading: () {
            return const Center(child: CircularProgressIndicator());
          },
          error: (Object error, StackTrace stackTrace) {
            final RentalTerminationFailure failure =
                error is RentalTerminationFailure
                ? error
                : const RentalTerminationFailure.unknown();

            return _TerminationLoadFailureView(
              failure: failure,
              onRetry: failure.isProtected
                  ? null
                  : () {
                      ref.invalidate(
                        rentalTerminationRequestContextProvider(
                          widget.contractId,
                        ),
                      );
                    },
              onBack: _goToContractDetails,
            );
          },
        ),
      ),
    );
  }

  Widget _buildLoadedContent(
    RentalTerminationRequestContext contractContext,
    RentalTerminationSubmissionState submissionState,
  ) {
    if (!contractContext.isEligibleToRequest) {
      return _TerminationUnavailableView(
        hasPendingTermination: contractContext.hasPendingTermination,
        onBack: _goToContractDetails,
      );
    }

    final RentalTerminationFailure? submissionFailure = submissionState.failure;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: <Widget>[
        const _TrainingNotice(),
        const SizedBox(height: 20),
        _ContractSummaryCard(context: contractContext),
        const SizedBox(height: 24),
        Text(
          'Why do you want to end this rental?',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          'Enter a clear reason. The other party will review this request '
          'before the contract can be terminated.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _reasonController,
          enabled: !submissionState.isSubmitting,
          minLines: 5,
          maxLines: 8,
          textCapitalization: TextCapitalization.sentences,
          keyboardType: TextInputType.multiline,
          onChanged: (_) {
            if (submissionState.failure != null &&
                !submissionState.isSubmitting) {
              ref
                  .read(rentalTerminationRequestControllerProvider.notifier)
                  .reset();
            }

            setState(() {});
          },
          decoration: InputDecoration(
            labelText: 'Termination Reason',
            hintText:
                'Explain why you are requesting to end this rental contract.',
            alignLabelWithHint: true,
            border: const OutlineInputBorder(),
            errorText:
                submissionFailure?.type ==
                    RentalTerminationFailureType.invalidRequest
                ? submissionFailure?.message
                : null,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(
              Icons.info_outline,
              size: 18,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Submitting this form sends a termination request only. '
                'It does not end the contract immediately.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        if (submissionFailure != null &&
            submissionFailure.type !=
                RentalTerminationFailureType.invalidRequest) ...<Widget>[
          const SizedBox(height: 20),
          _SubmissionFailureCard(
            failure: submissionFailure,
            onRetry: submissionState.hasRetryableFailure
                ? _retrySubmission
                : null,
            onReturnToContract:
                submissionFailure.type ==
                        RentalTerminationFailureType.alreadyPending ||
                    submissionFailure.type ==
                        RentalTerminationFailureType.stateConflict
                ? _goToContractDetails
                : null,
          ),
        ],
        const SizedBox(height: 28),
        FilledButton.icon(
          onPressed:
              submissionState.isSubmitting ||
                  _reasonController.text.trim().isEmpty
              ? null
              : () => _confirmAndSubmit(contractContext),
          icon: submissionState.isSubmitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.send_outlined),
          label: Text(
            submissionState.isSubmitting
                ? 'Sending Request...'
                : 'Send Termination Request',
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: submissionState.isSubmitting ? null : _leaveScreen,
          child: const Text('Cancel'),
        ),
      ],
    );
  }

  Future<void> _confirmAndSubmit(
    RentalTerminationRequestContext contractContext,
  ) async {
    final String reason = _reasonController.text.trim();

    if (reason.isEmpty) {
      await ref
          .read(rentalTerminationRequestControllerProvider.notifier)
          .submit(contractId: widget.contractId, reason: reason);

      return;
    }

    final bool confirmed =
        await showDialog<bool>(
          context: context,
          builder: (BuildContext dialogContext) {
            return AlertDialog(
              title: const Text('Send termination request?'),
              content: Text(
                'This request will be sent to '
                '${_otherPartyLabel(contractContext)} for review. '
                'The contract will not be terminated unless the other '
                'party approves the request.',
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(false);
                  },
                  child: const Text('Keep Editing'),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(true);
                  },
                  child: const Text('Send Request'),
                ),
              ],
            );
          },
        ) ??
        false;

    if (!confirmed || !mounted) {
      return;
    }

    final RentalTerminationRequestResult? result = await ref
        .read(rentalTerminationRequestControllerProvider.notifier)
        .submit(contractId: widget.contractId, reason: reason);

    if (!mounted) {
      return;
    }

    if (result != null) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Termination request sent. The contract is not terminated '
              'until the other party approves it.',
            ),
          ),
        );

      _goToContractDetails();

      return;
    }

    final RentalTerminationFailure? failure = ref
        .read(rentalTerminationRequestControllerProvider)
        .failure;

    if (failure?.type == RentalTerminationFailureType.alreadyPending ||
        failure?.type == RentalTerminationFailureType.stateConflict) {
      ref.invalidate(
        rentalTerminationRequestContextProvider(widget.contractId),
      );
    }
  }

  Future<void> _retrySubmission() async {
    final RentalTerminationRequestResult? result = await ref
        .read(rentalTerminationRequestControllerProvider.notifier)
        .retry();

    if (!mounted) {
      return;
    }

    if (result != null) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Termination request sent. The contract is awaiting the '
              'other party\'s decision.',
            ),
          ),
        );

      _goToContractDetails();
    }
  }

  Future<void> _leaveScreen() async {
    if (_reasonController.text.trim().isEmpty) {
      _goBackSafely();
      return;
    }

    final bool discard =
        await showDialog<bool>(
          context: context,
          builder: (BuildContext dialogContext) {
            return AlertDialog(
              title: const Text('Discard this request?'),
              content: const Text(
                'Your termination reason has not been submitted.',
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(false);
                  },
                  child: const Text('Continue Editing'),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(true);
                  },
                  child: const Text('Discard'),
                ),
              ],
            );
          },
        ) ??
        false;

    if (!mounted || !discard) {
      return;
    }

    ref.read(rentalTerminationRequestControllerProvider.notifier).reset();

    _goBackSafely();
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

  String _otherPartyLabel(RentalTerminationRequestContext contractContext) {
    if (contractContext.hasOtherParty) {
      return contractContext.otherPartyName!.trim();
    }

    return 'the other party';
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
              'Training environment: this is a simulated rental workflow. '
              'No legal termination or real-world transaction is performed.',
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
  const _ContractSummaryCard({required this.context});

  final RentalTerminationRequestContext context;

  @override
  Widget build(BuildContext buildContext) {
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
                    style: Theme.of(buildContext).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _SummaryRow(label: 'Contract', value: context.contractName),
            const Divider(height: 24),
            _SummaryRow(label: 'Contract ID', value: context.displayId),
            const Divider(height: 24),
            _SummaryRow(label: 'Your Role', value: _roleLabel(context.role)),
            const Divider(height: 24),
            _SummaryRow(
              label: 'Status',
              value: _statusLabel(context.contractStatus),
            ),
            if (context.hasOtherParty) ...<Widget>[
              const Divider(height: 24),
              _SummaryRow(
                label: 'Other Party',
                value: context.otherPartyName!.trim(),
              ),
            ],
          ],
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
          width: 105,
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

class _SubmissionFailureCard extends StatelessWidget {
  const _SubmissionFailureCard({
    required this.failure,
    required this.onRetry,
    required this.onReturnToContract,
  });

  final RentalTerminationFailure failure;
  final VoidCallback? onRetry;
  final VoidCallback? onReturnToContract;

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
            if (onRetry != null || onReturnToContract != null) ...<Widget>[
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  if (onRetry != null)
                    FilledButton.tonal(
                      onPressed: onRetry,
                      child: const Text('Retry Request'),
                    ),
                  if (onReturnToContract != null)
                    OutlinedButton(
                      onPressed: onReturnToContract,
                      child: const Text('Back to Contract'),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TerminationUnavailableView extends StatelessWidget {
  const _TerminationUnavailableView({
    required this.hasPendingTermination,
    required this.onBack,
  });

  final bool hasPendingTermination;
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
                hasPendingTermination
                    ? Icons.hourglass_top_outlined
                    : Icons.block_outlined,
                size: 54,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 18),
              Text(
                hasPendingTermination
                    ? 'Termination Request Pending'
                    : 'Termination Request Unavailable',
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Text(
                hasPendingTermination
                    ? 'A termination request is already awaiting the '
                          'other party\'s decision.'
                    : 'You cannot request termination for this contract '
                          'in its current state.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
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

class _TerminationLoadFailureView extends StatelessWidget {
  const _TerminationLoadFailureView({
    required this.failure,
    required this.onRetry,
    required this.onBack,
  });

  final RentalTerminationFailure failure;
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
                failure.isProtected ? Icons.lock_outline : Icons.error_outline,
                size: 54,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 18),
              Text(
                failure.isProtected
                    ? 'Contract Unavailable'
                    : 'Could Not Load Contract',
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

String _roleLabel(RentalContractRole role) {
  return switch (role) {
    RentalContractRole.landlord => 'Landlord',
    RentalContractRole.tenant => 'Tenant',
  };
}

String _statusLabel(RentalContractStatus status) {
  return switch (status) {
    RentalContractStatus.draft => 'Draft',
    RentalContractStatus.waitingForTenantVerification =>
      'Waiting for Tenant Verification',
    RentalContractStatus.tenantVerificationRejected =>
      'Tenant Verification Rejected',
    RentalContractStatus.waitingForTenantReview => 'Waiting for Tenant Review',
    RentalContractStatus.returnedWithNotes => 'Returned With Notes',
    RentalContractStatus.approved => 'Approved',
    RentalContractStatus.readyToStart => 'Ready to Start',
    RentalContractStatus.active => 'Active',
    RentalContractStatus.expired => 'Expired',
    RentalContractStatus.terminationRequested => 'Termination Requested',
    RentalContractStatus.terminationRejected => 'Termination Rejected',
    RentalContractStatus.terminated => 'Terminated',
    RentalContractStatus.cancelled => 'Cancelled',
  };
}
