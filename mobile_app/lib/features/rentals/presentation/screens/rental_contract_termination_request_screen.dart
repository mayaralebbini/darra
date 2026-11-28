import 'package:darra_app/core/localization/l10n.dart';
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
          tooltip: context.l10n.back,
          onPressed: submissionState.isSubmitting ? null : _leaveScreen,
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(context.l10n.requestContractTermination),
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
          context.l10n.whyEndRental,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          context.l10n.enterClearReason,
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
            labelText: context.l10n.terminationReason,
            hintText: context.l10n.explainTerminationReason,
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
                context.l10n.submittingSendsRequestOnly,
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
                ? context.l10n.sendingRequest
                : context.l10n.sendTerminationRequest,
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: submissionState.isSubmitting ? null : _leaveScreen,
          child: Text(context.l10n.cancel),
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
              title: Text(context.l10n.sendTerminationRequestQuestion),
              content: Text(
                context.l10n.terminationRequestReviewMessage(
                  _otherPartyLabel(contractContext),
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(false);
                  },
                  child: Text(context.l10n.keepEditing),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(true);
                  },
                  child: Text(context.l10n.sendRequest),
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
          SnackBar(
            content: Text(context.l10n.terminationRequestSentNotTerminated),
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
          SnackBar(content: Text(context.l10n.terminationRequestSentAwaiting)),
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
              title: Text(context.l10n.discardRequestQuestion),
              content: Text(context.l10n.terminationReasonNotSubmitted),
              actions: <Widget>[
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(false);
                  },
                  child: Text(context.l10n.continueEditing),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(true);
                  },
                  child: Text(context.l10n.discard),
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

    return context.l10n.theOtherParty;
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
              context.l10n.terminationRequestTrainingNotice,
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
                    L10n.current.contractSummary,
                    style: Theme.of(buildContext).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _SummaryRow(
              label: L10n.current.contract,
              value: context.contractName,
            ),
            const Divider(height: 24),
            _SummaryRow(
              label: L10n.current.contractId,
              value: context.displayId,
            ),
            const Divider(height: 24),
            _SummaryRow(
              label: L10n.current.yourRole,
              value: _roleLabel(context.role),
            ),
            const Divider(height: 24),
            _SummaryRow(
              label: L10n.current.status,
              value: _statusLabel(context.contractStatus),
            ),
            if (context.hasOtherParty) ...<Widget>[
              const Divider(height: 24),
              _SummaryRow(
                label: L10n.current.otherPartyTitle,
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
                      child: Text(context.l10n.retryRequest),
                    ),
                  if (onReturnToContract != null)
                    OutlinedButton(
                      onPressed: onReturnToContract,
                      child: Text(context.l10n.backToContract),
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
                    ? context.l10n.terminationRequestPending
                    : context.l10n.terminationRequestUnavailable,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Text(
                hasPendingTermination
                    ? context.l10n.terminationAwaitingOtherParty
                    : context.l10n.cannotRequestTerminationState,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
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
                    ? context.l10n.contractUnavailable
                    : context.l10n.couldNotLoadContract,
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

String _roleLabel(RentalContractRole role) {
  return switch (role) {
    RentalContractRole.landlord => L10n.current.roleLandlord,
    RentalContractRole.tenant => L10n.current.roleTenant,
  };
}

String _statusLabel(RentalContractStatus status) {
  return switch (status) {
    RentalContractStatus.draft => L10n.current.statusDraft,
    RentalContractStatus.waitingForTenantVerification =>
      L10n.current.statusWaitingTenantVerification,
    RentalContractStatus.tenantVerificationRejected =>
      L10n.current.statusTenantVerificationRejected,
    RentalContractStatus.waitingForTenantReview =>
      L10n.current.statusWaitingTenantReview,
    RentalContractStatus.returnedWithNotes =>
      L10n.current.statusReturnedWithNotesAlt,
    RentalContractStatus.approved => L10n.current.statusApproved,
    RentalContractStatus.readyToStart => L10n.current.statusReadyToStart,
    RentalContractStatus.active => L10n.current.statusActive,
    RentalContractStatus.expired => L10n.current.statusExpired,
    RentalContractStatus.terminationRequested =>
      L10n.current.statusTerminationRequested,
    RentalContractStatus.terminationRejected =>
      L10n.current.statusTerminationRejected,
    RentalContractStatus.terminated => L10n.current.statusTerminated,
    RentalContractStatus.cancelled => L10n.current.statusCancelled,
  };
}
