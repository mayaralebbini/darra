import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/rentals/domain/models/rental_category_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_tenant_verification_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_tenant_verification_provider.dart';
import 'package:darra_app/features/rentals/presentation/widgets/rental_category_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class RentalTenantVerificationScreen extends ConsumerStatefulWidget {
  const RentalTenantVerificationScreen({required this.requestId, super.key});

  final String requestId;

  @override
  ConsumerState<RentalTenantVerificationScreen> createState() {
    return _RentalTenantVerificationScreenState();
  }
}

class _RentalTenantVerificationScreenState
    extends ConsumerState<RentalTenantVerificationScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      ref
          .read(rentalTenantVerificationProvider.notifier)
          .load(widget.requestId);
    });
  }

  @override
  void didUpdateWidget(covariant RentalTenantVerificationScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.requestId == widget.requestId) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      ref
          .read(rentalTenantVerificationProvider.notifier)
          .load(widget.requestId, force: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final RentalTenantVerificationState state = ref.watch(
      rentalTenantVerificationProvider,
    );

    final RentalTenantVerificationRequest? request = state.request;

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
          child: _buildBody(context, state: state, request: request),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required RentalTenantVerificationState state,
    required RentalTenantVerificationRequest? request,
  }) {
    if ((state.isIdle || state.isLoading) && request == null) {
      return const _VerificationLoadingView();
    }

    if (state.hasFailure && request == null) {
      return _VerificationFailureView(
        failure: state.failure ?? RentalTenantVerificationFailure.unexpected(),
        onRetry: state.canRetry
            ? () {
                ref.read(rentalTenantVerificationProvider.notifier).retry();
              }
            : null,
        onReturnHome: _goToRentalsHome,
      );
    }

    if (request == null) {
      return _VerificationFailureView(
        failure: RentalTenantVerificationFailure.unexpected(),
        onRetry: () {
          ref
              .read(rentalTenantVerificationProvider.notifier)
              .load(widget.requestId, force: true);
        },
        onReturnHome: _goToRentalsHome,
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _VerificationHeader(request: request),
              const SizedBox(height: 24),

              if (state.feedbackMessage != null) ...<Widget>[
                _FeedbackBanner(
                  message: state.feedbackMessage!,
                  status: request.status,
                ),
                const SizedBox(height: 16),
              ],

              if (state.hasFailure) ...<Widget>[
                _InlineFailureBanner(
                  failure:
                      state.failure ??
                      RentalTenantVerificationFailure.unexpected(),
                  onRetry: state.canRetry
                      ? () {
                          ref
                              .read(rentalTenantVerificationProvider.notifier)
                              .retry();
                        }
                      : null,
                ),
                const SizedBox(height: 16),
              ],

              if (state.isLoading) ...<Widget>[
                const LinearProgressIndicator(
                  key: Key('tenant-verification-refresh-progress'),
                ),
                const SizedBox(height: 16),
              ],

              _RequesterCard(request: request),
              const SizedBox(height: 18),

              _ContractSummaryCard(
                request: request,
                onOpenContract: state.isBusy
                    ? null
                    : () {
                        _openContract(request.contractId);
                      },
              ),
              const SizedBox(height: 18),

              _VerificationExplanation(request: request),
              const SizedBox(height: 18),

              const _TrainingNotice(),
              const SizedBox(height: 26),

              if (request.isPending)
                _PendingDecisionActions(
                  state: state,
                  request: request,
                  onApprove: () {
                    _confirmApprove(request);
                  },
                  onReject: () {
                    _confirmReject(request);
                  },
                )
              else
                _ProcessedDecisionActions(
                  request: request,
                  onOpenContract: state.isBusy
                      ? null
                      : () {
                          _openContract(request.contractId);
                        },
                  onReturnHome: state.isBusy ? null : _goToRentalsHome,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmApprove(RentalTenantVerificationRequest request) async {
    if (!request.canApprove) {
      return;
    }

    final bool approved =
        await showDialog<bool>(
          context: context,
          builder: (BuildContext dialogContext) {
            return AlertDialog(
              key: const Key('tenant-verification-approve-dialog'),
              title: Text(context.l10n.approveUsername),
              content: Text(
                context.l10n.confirmIntendedTenant(
                  request.requester.usernameLabel,
                ),
              ),
              actions: <Widget>[
                TextButton(
                  key: const Key('tenant-verification-approve-cancel'),
                  onPressed: () {
                    Navigator.of(dialogContext).pop(false);
                  },
                  child: Text(context.l10n.cancelUpper),
                ),
                FilledButton(
                  key: const Key('tenant-verification-approve-confirm'),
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

    await ref.read(rentalTenantVerificationProvider.notifier).approve();
  }

  Future<void> _confirmReject(RentalTenantVerificationRequest request) async {
    if (!request.canReject) {
      return;
    }

    final _RejectDialogResult? result = await showDialog<_RejectDialogResult>(
      context: context,
      builder: (BuildContext dialogContext) {
        return const _RejectUsernameDialog();
      },
    );

    if (result == null || !mounted) {
      return;
    }

    await ref
        .read(rentalTenantVerificationProvider.notifier)
        .reject(reason: result.reason);
  }

  void _openContract(String contractId) {
    final String normalizedContractId = contractId.trim();

    if (normalizedContractId.isEmpty) {
      return;
    }

    context.go(AppRoutes.rentalDetails(normalizedContractId));
  }

  void _goToRentalsHome() {
    ref.read(rentalTenantVerificationProvider.notifier).reset();

    context.go(AppRoutes.rentals);
  }
}

class _VerificationHeader extends StatelessWidget {
  const _VerificationHeader({required this.request});

  final RentalTenantVerificationRequest request;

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
            Icons.person_search_outlined,
            size: 36,
            color: colors.onPrimaryContainer,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          request.isPending
              ? context.l10n.isIntendedTenantAccount
              : context.l10n.tenantVerification,
          key: const Key('tenant-verification-heading'),
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          request.isPending
              ? context.l10n.userEnteredContractCode
              : _processedHeaderMessage(request),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  String _processedHeaderMessage(RentalTenantVerificationRequest request) {
    if (request.isApproved) {
      return L10n.current.usernameApprovedReady;
    }

    return L10n.current.usernameRejectedReadOnly;
  }
}

class _RequesterCard extends StatelessWidget {
  const _RequesterCard({required this.request});

  final RentalTenantVerificationRequest request;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      key: const Key('tenant-verification-requester-card'),
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.75),
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: <Widget>[
          _InitialsAvatar(initials: request.requester.initials),
          const SizedBox(height: 14),
          Text(
            request.requester.fullName,
            key: const Key('tenant-verification-requester-name'),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              L10n.isolateLtr(request.requester.usernameLabel),
              key: const Key('tenant-verification-requester-username'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onPrimaryContainer,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Divider(),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: _RequesterMetadata(
                  label: context.l10n.requestStatusUpper,
                  value: request.status.label,
                  emphasize: true,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _RequesterMetadata(
                  label: context.l10n.requestedUpper,
                  value: _formatDateTime(request.requestedAt),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InitialsAvatar extends StatelessWidget {
  const _InitialsAvatar({required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final String safeInitials = initials.trim().isEmpty
        ? '--'
        : initials.trim().toUpperCase();

    return Container(
      key: const Key('tenant-verification-avatar'),
      width: 82,
      height: 82,
      decoration: BoxDecoration(color: colors.primary, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(
        safeInitials,
        style: theme.textTheme.headlineSmall?.copyWith(
          color: colors.onPrimary,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _RequesterMetadata extends StatelessWidget {
  const _RequesterMetadata({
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

    return Column(
      children: <Widget>[
        Text(
          label,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelSmall?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w800,
            letterSpacing: L10n.tracking(0.6),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: emphasize ? colors.primary : colors.onSurface,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _ContractSummaryCard extends StatelessWidget {
  const _ContractSummaryCard({
    required this.request,
    required this.onOpenContract,
  });

  final RentalTenantVerificationRequest request;
  final VoidCallback? onOpenContract;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      key: const Key('tenant-verification-contract-summary'),
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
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
                child: Icon(
                  Icons.description_outlined,
                  color: colors.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  context.l10n.contractSummary,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              RentalCategoryChip(category: request.category),
            ],
          ),
          const SizedBox(height: 18),
          _SummaryRow(
            label: context.l10n.contract,
            value: request.contractName,
          ),
          const Divider(height: 24),
          _SummaryRow(
            label: context.l10n.contractId,
            value: request.contractDisplayId,
          ),
          const Divider(height: 24),
          _SummaryRow(
            label: switch (request.category) {
              RentalCategory.vehicle => context.l10n.vehicleName,
              RentalCategory.machinery => context.l10n.equipmentName,
              _ => context.l10n.property,
            },
            value: request.propertyName,
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('tenant-verification-open-contract-button'),
              onPressed: onOpenContract,
              icon: const Icon(Icons.open_in_new_rounded),
              label: Text(context.l10n.openContractUpper),
            ),
          ),
        ],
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
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _VerificationExplanation extends StatelessWidget {
  const _VerificationExplanation({required this.request});

  final RentalTenantVerificationRequest request;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      key: const Key('tenant-verification-explanation'),
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: colors.secondaryContainer.withValues(alpha: 0.38),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            request.isPending
                ? Icons.info_outline_rounded
                : request.isApproved
                ? Icons.check_circle_outline_rounded
                : Icons.block_outlined,
            color: colors.onSecondaryContainer,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _message(request),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSecondaryContainer,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _message(RentalTenantVerificationRequest request) {
    if (request.isApproved) {
      return L10n.current.usernameLinkedNote;
    }

    if (request.isRejected) {
      return L10n.current.usernameRejectedNote;
    }

    return L10n.current.approvingUsernameNote;
  }
}

class _PendingDecisionActions extends StatelessWidget {
  const _PendingDecisionActions({
    required this.state,
    required this.request,
    required this.onApprove,
    required this.onReject,
  });

  final RentalTenantVerificationState state;
  final RentalTenantVerificationRequest request;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        FilledButton.icon(
          key: const Key('tenant-verification-approve-button'),
          onPressed: state.isBusy || !request.canApprove ? null : onApprove,
          icon: state.isApproving
              ? SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: colors.onPrimary,
                  ),
                )
              : const Icon(Icons.how_to_reg_outlined),
          label: Text(
            state.isApproving
                ? context.l10n.approvingUpper
                : context.l10n.approveUsernameUpper,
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
          key: const Key('tenant-verification-reject-button'),
          onPressed: state.isBusy || !request.canReject ? null : onReject,
          icon: state.isRejecting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2.2),
                )
              : const Icon(Icons.person_remove_outlined),
          label: Text(
            state.isRejecting
                ? context.l10n.rejectingUpper
                : context.l10n.rejectUsernameUpper,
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

class _ProcessedDecisionActions extends StatelessWidget {
  const _ProcessedDecisionActions({
    required this.request,
    required this.onOpenContract,
    required this.onReturnHome,
  });

  final RentalTenantVerificationRequest request;
  final VoidCallback? onOpenContract;
  final VoidCallback? onReturnHome;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          key: const Key('tenant-verification-read-only-status'),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: request.isApproved
                ? colors.primaryContainer
                : colors.errorContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: <Widget>[
              Icon(
                request.isApproved
                    ? Icons.check_circle_outline_rounded
                    : Icons.block_rounded,
                color: request.isApproved
                    ? colors.onPrimaryContainer
                    : colors.onErrorContainer,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  request.isApproved
                      ? context.l10n.approvedReadyForReview
                      : context.l10n.rejectedNotLinked,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: request.isApproved
                        ? colors.onPrimaryContainer
                        : colors.onErrorContainer,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          key: const Key('tenant-verification-read-only-open-contract-button'),
          onPressed: onOpenContract,
          icon: const Icon(Icons.description_outlined),
          label: Text(context.l10n.openContractUpper),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
          ),
        ),
        const SizedBox(height: 10),
        FilledButton.icon(
          key: const Key('tenant-verification-return-home-button'),
          onPressed: onReturnHome,
          iconAlignment: IconAlignment.end,
          icon: const Icon(Icons.arrow_forward_rounded),
          label: Text(context.l10n.backToRentalsUpper),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
        ),
      ],
    );
  }
}

class _RejectUsernameDialog extends StatefulWidget {
  const _RejectUsernameDialog();

  @override
  State<_RejectUsernameDialog> createState() {
    return _RejectUsernameDialogState();
  }
}

class _RejectUsernameDialogState extends State<_RejectUsernameDialog> {
  late final TextEditingController _reasonController;

  @override
  void initState() {
    super.initState();

    _reasonController = TextEditingController();
  }

  @override
  void dispose() {
    _reasonController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      key: const Key('tenant-verification-reject-dialog'),
      title: Text(context.l10n.rejectUsername),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(context.l10n.rejectUsernameQuestion),
          const SizedBox(height: 16),
          TextField(
            key: const Key('tenant-verification-reject-reason'),
            controller: _reasonController,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: context.l10n.reasonOptional,
              hintText: context.l10n.reasonHint,
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          key: const Key('tenant-verification-reject-cancel'),
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text(context.l10n.cancelUpper),
        ),
        FilledButton(
          key: const Key('tenant-verification-reject-confirm'),
          onPressed: () {
            Navigator.of(
              context,
            ).pop(_RejectDialogResult(reason: _reasonController.text));
          },
          child: Text(context.l10n.rejectUpper),
        ),
      ],
    );
  }
}

class _RejectDialogResult {
  const _RejectDialogResult({required this.reason});

  final String reason;
}

class _FeedbackBanner extends StatelessWidget {
  const _FeedbackBanner({required this.message, required this.status});

  final String message;
  final RentalTenantVerificationStatus status;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      key: const Key('tenant-verification-feedback'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: status.isRejected
            ? colors.errorContainer
            : colors.primaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            status.isRejected
                ? Icons.info_outline_rounded
                : Icons.check_circle_outline_rounded,
            color: status.isRejected
                ? colors.onErrorContainer
                : colors.onPrimaryContainer,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: status.isRejected
                    ? colors.onErrorContainer
                    : colors.onPrimaryContainer,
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

  final RentalTenantVerificationFailure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      key: const Key('tenant-verification-inline-error'),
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
              key: const Key('tenant-verification-inline-retry'),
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
      key: const Key('tenant-verification-training-notice'),
      width: double.infinity,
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
              context.l10n.verificationTrainingNotice,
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

class _VerificationLoadingView extends StatelessWidget {
  const _VerificationLoadingView();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      key: const Key('tenant-verification-loading'),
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
                width: 240,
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
              _SkeletonCard(height: 220, color: colors.surfaceContainerLow),
              const SizedBox(height: 18),
              _SkeletonCard(height: 190, color: colors.surfaceContainerLow),
              const SizedBox(height: 18),
              _SkeletonCard(height: 90, color: colors.surfaceContainerLow),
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

class _VerificationFailureView extends StatelessWidget {
  const _VerificationFailureView({
    required this.failure,
    required this.onRetry,
    required this.onReturnHome,
  });

  final RentalTenantVerificationFailure failure;
  final VoidCallback? onRetry;
  final VoidCallback onReturnHome;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final _FailurePresentation presentation = _failurePresentation(failure);

    return Center(
      child: SingleChildScrollView(
        key: const Key('tenant-verification-failure'),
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
                key: const Key('tenant-verification-failure-message'),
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
                    key: const Key('tenant-verification-retry-button'),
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
                  key: const Key('tenant-verification-failure-home-button'),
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
    RentalTenantVerificationFailure failure,
  ) {
    return switch (failure.type) {
      RentalTenantVerificationFailureType.permissionDenied =>
        _FailurePresentation(
          title: L10n.current.accessNotAvailable,
          icon: Icons.lock_outline_rounded,
          isError: true,
        ),
      RentalTenantVerificationFailureType.authenticationRequired =>
        _FailurePresentation(
          title: L10n.current.sessionRequired,
          icon: Icons.lock_clock_outlined,
          isError: true,
        ),
      RentalTenantVerificationFailureType.notFound => _FailurePresentation(
        title: L10n.current.requestNotFound,
        icon: Icons.search_off_rounded,
        isError: false,
      ),
      RentalTenantVerificationFailureType.stateConflict ||
      RentalTenantVerificationFailureType.alreadyProcessed =>
        _FailurePresentation(
          title: L10n.current.requestUpdated,
          icon: Icons.sync_problem_outlined,
          isError: false,
        ),
      _ => _FailurePresentation(
        title: L10n.current.unableToLoadRequest,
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

String _formatDateTime(DateTime value) {
  final DateTime localValue = value.toLocal();

  final List<String> months = L10n.monthShortNames;

  final int hour12 = localValue.hour % 12 == 0 ? 12 : localValue.hour % 12;

  final String minute = localValue.minute.toString().padLeft(2, '0');

  final String period = localValue.hour >= 12
      ? L10n.current.timePm
      : L10n.current.timeAm;

  return L10n.current.dateWithTime(
    L10n.current.dateMonthDayYear(
      months[localValue.month - 1],
      localValue.day,
      localValue.year,
    ),
    '$hour12:$minute $period',
  );
}
