import 'package:darra_app/features/rentals/presentation/providers/rental_contract_attachments_provider.dart';
import 'package:darra_app/features/rentals/presentation/widgets/rental_contract_attachments_widgets.dart';
import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_submission_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_share_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_submission_provider.dart';
import 'package:darra_app/features/rentals/presentation/widgets/rental_category_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class RentalContractSavedScreen extends ConsumerWidget {
  const RentalContractSavedScreen({this.result, super.key});

  /// Optional explicit result mainly useful for isolated rendering/tests.
  ///
  /// In the normal RNT-03 -> RNT-04 workflow the authoritative creation
  /// result is consumed from [rentalContractSubmissionProvider].
  final RentalContractCreateResult? result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final RentalContractSubmissionState submissionState = ref.watch(
      rentalContractSubmissionProvider,
    );

    final RentalContractCreateResult? creationResult =
        result ??
        (submissionState.hasCreateSucceeded
            ? submissionState.createResult
            : null);

    if (creationResult == null) {
      return _MissingContractResult(
        onReturnHome: () {
          _goToRentalsHome(context, ref);
        },
      );
    }

    final RentalContractShareState shareState = ref.watch(
      rentalContractShareProvider,
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? popResult) {
        if (didPop) {
          return;
        }

        _goToRentalsHome(context, ref);
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const _SuccessHeader(),
                    const SizedBox(height: 26),

                    _ContractSummaryCard(result: creationResult),
                    const SizedBox(height: 18),

                    // Optional contract images upload after the contract
                    // was saved; failures can be retried here.
                    RentalContractAttachmentUploadStatusCard(
                      contractId: creationResult.contractId,
                    ),
                    if (ref.watch(
                          rentalContractAttachmentUploadsProvider,
                        )[creationResult.contractId] !=
                        null)
                      const SizedBox(height: 18),

                    _ContractCodeCard(
                      result: creationResult,
                      shareState: shareState,
                      onCopy: creationResult.share.codeAvailable
                          ? () {
                              _copyContractCode(
                                context,
                                ref,
                                creationResult.share.contractCode,
                              );
                            }
                          : null,
                    ),
                    const SizedBox(height: 18),

                    _ApplicationLinkCard(
                      applicationLink: creationResult.share.appLink,
                      shareState: shareState,
                      onCopy: () {
                        _copyApplicationLink(
                          context,
                          ref,
                          creationResult.share.appLink,
                        );
                      },
                      onShare: () {
                        _shareContract(context, ref, creationResult);
                      },
                    ),
                    const SizedBox(height: 18),

                    _TenantVerificationGuidance(
                      codeAvailable: creationResult.share.codeAvailable,
                    ),
                    const SizedBox(height: 14),

                    const _TrainingNotice(),
                    const SizedBox(height: 28),

                    OutlinedButton.icon(
                      key: const Key('view-contract-button'),
                      onPressed: shareState.isBusy
                          ? null
                          : () {
                              _goToContractDetails(
                                context,
                                ref,
                                creationResult.contractId,
                              );
                            },
                      icon: const Icon(Icons.description_outlined),
                      label: Text(context.l10n.viewContractUpper),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    FilledButton.icon(
                      key: const Key('go-to-rentals-home-button'),
                      onPressed: shareState.isBusy
                          ? null
                          : () {
                              _goToRentalsHome(context, ref);
                            },
                      iconAlignment: IconAlignment.end,
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: Text(context.l10n.goToRentalsHomeUpper),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        textStyle: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _copyContractCode(
    BuildContext context,
    WidgetRef ref,
    String contractCode,
  ) async {
    final bool wasCopied = await ref
        .read(rentalContractShareProvider.notifier)
        .copyContractCode(contractCode);

    if (!context.mounted) {
      return;
    }

    final RentalContractShareState state = ref.read(
      rentalContractShareProvider,
    );

    _showMessage(
      context,
      wasCopied
          ? context.l10n.contractCodeCopied
          : state.errorMessage ?? context.l10n.contractCodeCouldNotCopy,
      isError: !wasCopied,
    );
  }

  Future<void> _copyApplicationLink(
    BuildContext context,
    WidgetRef ref,
    String applicationLink,
  ) async {
    final bool wasCopied = await ref
        .read(rentalContractShareProvider.notifier)
        .copyApplicationLink(applicationLink);

    if (!context.mounted) {
      return;
    }

    final RentalContractShareState state = ref.read(
      rentalContractShareProvider,
    );

    _showMessage(
      context,
      wasCopied
          ? context.l10n.applicationLinkCopied
          : state.errorMessage ?? context.l10n.applicationLinkCouldNotCopy,
      isError: !wasCopied,
    );
  }

  Future<void> _shareContract(
    BuildContext context,
    WidgetRef ref,
    RentalContractCreateResult result,
  ) async {
    final RentalContractSharePayload payload = RentalContractSharePayload(
      title: context.l10n.shareItem(result.contractName),
      subject: context.l10n.darraRentalContractWithId(result.displayId),
      text: _buildShareText(result),
      sharePositionOrigin: _calculateShareOrigin(context),
    );

    final bool wasShared = await ref
        .read(rentalContractShareProvider.notifier)
        .shareContract(payload);

    if (!context.mounted || wasShared) {
      return;
    }

    final RentalContractShareState state = ref.read(
      rentalContractShareProvider,
    );

    _showMessage(
      context,
      state.errorMessage ?? context.l10n.contractCouldNotBeShared,
      isError: true,
    );
  }

  String _buildShareText(RentalContractCreateResult result) {
    final StringBuffer buffer = StringBuffer()
      ..writeln(L10n.current.darraRentalContract)
      ..writeln()
      ..writeln('${result.contractName} (${result.displayId})')
      ..writeln();

    if (result.share.codeAvailable) {
      buffer
        ..writeln(L10n.current.contractCodeLine(result.share.contractCode))
        ..writeln();
    }

    buffer
      ..writeln(L10n.current.applicationLinkLabel)
      ..writeln(result.share.appLink)
      ..writeln();

    if (result.share.codeAvailable) {
      buffer.writeln(L10n.current.shareUseCodeOrLink);
    } else {
      buffer.writeln(L10n.current.shareUseLink);
    }

    buffer.writeln(L10n.current.contractHiddenUntilApproved);

    return buffer.toString().trim();
  }

  Rect? _calculateShareOrigin(BuildContext context) {
    final RenderObject? renderObject = context.findRenderObject();

    if (renderObject is! RenderBox || !renderObject.hasSize) {
      return null;
    }

    final Offset position = renderObject.localToGlobal(Offset.zero);

    return position & renderObject.size;
  }

  void _goToContractDetails(
    BuildContext context,
    WidgetRef ref,
    String contractId,
  ) {
    _clearConsumedSuccessState(ref);

    context.go(AppRoutes.rentalDetails(contractId));
  }

  void _goToRentalsHome(BuildContext context, WidgetRef ref) {
    _clearConsumedSuccessState(ref);

    context.go(AppRoutes.rentals);
  }

  void _clearConsumedSuccessState(WidgetRef ref) {
    ref.read(rentalContractShareProvider.notifier).reset();

    // RNT-04 is the consumer of the successful Create payload.
    // Once the user deliberately leaves this screen, keeping that payload
    // would allow a stale success screen to be reopened later.
    ref.read(rentalContractSubmissionProvider.notifier).reset();
  }

  void _showMessage(
    BuildContext context,
    String message, {
    required bool isError,
  }) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? colors.error : colors.inverseSurface,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}

class _SuccessHeader extends StatelessWidget {
  const _SuccessHeader();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Column(
      children: <Widget>[
        Container(
          width: 82,
          height: 82,
          decoration: BoxDecoration(
            color: colors.primary,
            shape: BoxShape.circle,
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: colors.primary.withValues(alpha: 0.22),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Icon(Icons.check_rounded, size: 48, color: colors.onPrimary),
        ),
        const SizedBox(height: 20),
        Text(
          context.l10n.contractSaved,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: colors.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          context.l10n.shareCodeWithTenant,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _ContractSummaryCard extends StatelessWidget {
  const _ContractSummaryCard({required this.result});

  final RentalContractCreateResult result;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.8)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.04),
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
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(
                  rentalCategoryIcon(result.asset.category),
                  color: colors.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  context.l10n.contractSummary,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              RentalCategoryChip(category: result.asset.category),
            ],
          ),
          const SizedBox(height: 18),
          _SummaryRow(label: context.l10n.contract, value: result.contractName),
          const Divider(height: 24),
          _SummaryRow(label: context.l10n.contractId, value: result.displayId),
          const Divider(height: 24),
          _SummaryRow(
            label: context.l10n.status,
            value: result.status.name.toUpperCase(),
            emphasize: true,
          ),
        ],
      ),
    );
  }
}

class _ContractCodeCard extends StatelessWidget {
  const _ContractCodeCard({
    required this.result,
    required this.shareState,
    required this.onCopy,
  });

  final RentalContractCreateResult result;
  final RentalContractShareState shareState;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final bool isAvailable = result.share.codeAvailable;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            context.l10n.singleUseContractCodeUpper,
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w800,
              letterSpacing: L10n.tracking(0.8),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 10, 12),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: SelectableText(
                    isAvailable
                        ? result.share.contractCode
                        : context.l10n.codeUnavailableUpper,
                    key: const Key('contract-code-value'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: isAvailable
                          ? colors.primary
                          : colors.onSurfaceVariant,
                      fontWeight: FontWeight.w800,
                      letterSpacing: isAvailable ? 2 : 0.4,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  key: const Key('copy-contract-code-button'),
                  onPressed: shareState.isBusy ? null : onCopy,
                  tooltip: context.l10n.copyContractCode,
                  icon: shareState.isCopyingCode
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2.2),
                        )
                      : const Icon(Icons.content_copy_rounded),
                ),
              ],
            ),
          ),
          if (!isAvailable) ...<Widget>[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(Icons.info_outline_rounded, size: 18, color: colors.error),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.l10n.contractCodeUnavailableReturn,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.error,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ApplicationLinkCard extends StatelessWidget {
  const _ApplicationLinkCard({
    required this.applicationLink,
    required this.shareState,
    required this.onCopy,
    required this.onShare,
  });

  final String applicationLink;
  final RentalContractShareState shareState;
  final VoidCallback onCopy;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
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
              Icon(Icons.ios_share_rounded, color: colors.primary),
              const SizedBox(width: 10),
              Text(
                context.l10n.shareWithTenant,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: colors.outlineVariant.withValues(alpha: 0.7),
              ),
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.link_rounded,
                  size: 19,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    applicationLink,
                    key: const Key('application-link-value'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('copy-application-link-button'),
                  onPressed: shareState.isBusy ? null : onCopy,
                  icon: shareState.isCopyingLink
                      ? const SizedBox(
                          width: 17,
                          height: 17,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.content_copy_rounded, size: 19),
                  label: Text(context.l10n.copyLinkUpper),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  key: const Key('share-contract-button'),
                  onPressed: shareState.isBusy ? null : onShare,
                  icon: shareState.isSharing
                      ? const SizedBox(
                          width: 17,
                          height: 17,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.share_rounded, size: 19),
                  label: Text(context.l10n.shareUpper),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TenantVerificationGuidance extends StatelessWidget {
  const _TenantVerificationGuidance({required this.codeAvailable});

  final bool codeAvailable;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: colors.secondaryContainer.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            Icons.verified_user_outlined,
            color: colors.onSecondaryContainer,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  context.l10n.tenantVerificationNext,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colors.onSecondaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  codeAvailable
                      ? context.l10n.tenantNoDetailsUntilApproved
                      : context.l10n.tenantCannotVerifyWithoutCode,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSecondaryContainer,
                    height: 1.45,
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

class _TrainingNotice extends StatelessWidget {
  const _TrainingNotice();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            Icons.science_outlined,
            size: 20,
            color: colors.onSurfaceVariant,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              context.l10n.contractTrainingNotice,
              style: theme.textTheme.bodySmall?.copyWith(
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

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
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
        const SizedBox(width: 16),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: emphasize ? colors.primary : colors.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _MissingContractResult extends StatelessWidget {
  const _MissingContractResult({required this.onReturnHome});

  final VoidCallback onReturnHome;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? popResult) {
        if (!didPop) {
          onReturnHome();
        }
      },
      child: Scaffold(
        backgroundColor: colors.surface,
        body: SafeArea(
          top: false,
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  children: <Widget>[
                    Container(
                      width: 82,
                      height: 82,
                      decoration: BoxDecoration(
                        color: colors.errorContainer,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.info_outline_rounded,
                        size: 41,
                        color: colors.onErrorContainer,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      context.l10n.contractResultNotAvailable,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      context.l10n.contractResultNotAvailableMessage,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 26),
                    FilledButton.icon(
                      key: const Key('missing-result-rentals-home-button'),
                      onPressed: onReturnHome,
                      icon: const Icon(Icons.home_outlined),
                      label: Text(context.l10n.goToRentalsHomeUpper),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(54),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
