import 'package:darra_app/core/localization/l10n.dart';
import 'dart:async';

import 'package:darra_app/features/associations/domain/models/association_management_models.dart';
import 'package:darra_app/features/associations/presentation/providers/association_management_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AssociationManagementFinalizationPanel extends ConsumerWidget {
  const AssociationManagementFinalizationPanel({required this.data, super.key});

  final AssociationManagementData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool showActions =
        data.permissions.canWithdrawShares ||
        data.permissions.canCancelAssociation;

    if (!data.showReadiness && !showActions) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (data.showReadiness) _ReadinessCard(readiness: data.readiness),
        if (data.showReadiness && showActions) const SizedBox(height: 14),
        if (showActions)
          _LifecycleActions(
            data: data,
            onWithdraw: () {
              unawaited(_withdraw(context, ref));
            },
            onCancel: () {
              unawaited(_cancel(context, ref));
            },
          ),
      ],
    );
  }

  Future<void> _withdraw(BuildContext context, WidgetRef ref) async {
    final Set<String> selected = <String>{};

    final List<String>? shareIds = await showDialog<List<String>>(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return AlertDialog(
              title: Text(context.l10n.withdrawSharesLower),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(context.l10n.withdrawSharesQuestion),
                    const SizedBox(height: 12),
                    ...data.ownedShares.map((AssociationOwnedShare share) {
                      final bool checked = selected.contains(share.shareId);

                      return CheckboxListTile(
                        value: checked,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          context.l10n.shareNumberHash(share.shareNumber),
                        ),
                        subtitle: share.receivingTurnNumber == null
                            ? Text(context.l10n.noReceivingTurnAssigned)
                            : Text(
                                context.l10n.receivingTurnHash(
                                  share.receivingTurnNumber!,
                                ),
                              ),
                        onChanged: (bool? value) {
                          setState(() {
                            if (value == true) {
                              selected.add(share.shareId);
                            } else {
                              selected.remove(share.shareId);
                            }
                          });
                        },
                      );
                    }),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                  },
                  child: Text(context.l10n.keepShares),
                ),
                FilledButton(
                  onPressed: selected.isEmpty
                      ? null
                      : () {
                          Navigator.of(
                            dialogContext,
                          ).pop(selected.toList(growable: false));
                        },
                  child: Text(context.l10n.withdraw),
                ),
              ],
            );
          },
        );
      },
    );

    if (shareIds == null || shareIds.isEmpty) {
      return;
    }

    try {
      final AssociationWithdrawalResult result = await ref
          .read(associationManagementActionsProvider)
          .withdrawShares(
            associationId: data.associationId,
            shareIds: shareIds,
          );

      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.sharesWithdrawnOwnerNotified)),
      );

      if (result.membershipEnded) {
        Navigator.of(context).maybePop();
      }
    } on AssociationManagementActionFailure catch (error) {
      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(context.l10n.cancelJam3eteQuestion),
          content: Text(context.l10n.cancelAssociationMessage),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: Text(context.l10n.keepAssociation),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: Text(context.l10n.cancelAssociation),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    try {
      await ref
          .read(associationManagementActionsProvider)
          .cancelAssociation(data.associationId);

      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.associationCancelled)),
      );
    } on AssociationManagementActionFailure catch (error) {
      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    }
  }
}

class _ReadinessCard extends StatelessWidget {
  const _ReadinessCard({required this.readiness});

  final AssociationManagementReadiness readiness;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              context.l10n.startReadiness,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            _ReadinessRow(
              label: context.l10n.allSharesAssigned,
              complete: readiness.sharesAssigned,
            ),
            _ReadinessRow(
              label: context.l10n.membersApproved,
              complete: readiness.membersApproved,
            ),
            _ReadinessRow(
              label: context.l10n.invitationsResolved,
              complete: readiness.invitationsResolved,
            ),
            _ReadinessRow(
              label: context.l10n.receivingTurnsAssigned,
              complete: readiness.turnsAssigned,
            ),
            _ReadinessRow(
              label: context.l10n.mockPaymentCardsReady,
              complete: readiness.paymentCardsReady,
            ),
            if (!readiness.isComplete &&
                readiness.missingItems.isNotEmpty) ...<Widget>[
              const SizedBox(height: 10),
              Text(
                context.l10n.cannotStartUntilReady,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ReadinessRow extends StatelessWidget {
  const _ReadinessRow({required this.label, required this.complete});

  final String label;
  final bool complete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: <Widget>[
          Icon(
            complete
                ? Icons.check_circle_outline
                : Icons.radio_button_unchecked,
            size: 20,
          ),
          const SizedBox(width: 9),
          Expanded(child: Text(label)),
        ],
      ),
    );
  }
}

class _LifecycleActions extends StatelessWidget {
  const _LifecycleActions({
    required this.data,
    required this.onWithdraw,
    required this.onCancel,
  });

  final AssociationManagementData data;
  final VoidCallback onWithdraw;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (data.permissions.canWithdrawShares)
              OutlinedButton.icon(
                key: const Key('management-withdraw-shares-button'),
                onPressed: onWithdraw,
                icon: const Icon(Icons.undo_rounded),
                label: Text(context.l10n.withdrawShares),
              ),
            if (data.permissions.canWithdrawShares &&
                data.permissions.canCancelAssociation)
              const SizedBox(height: 10),
            if (data.permissions.canCancelAssociation)
              FilledButton.tonalIcon(
                key: const Key('management-cancel-association-button'),
                onPressed: onCancel,
                icon: const Icon(Icons.cancel_outlined),
                label: Text(context.l10n.cancelAssociation),
              ),
          ],
        ),
      ),
    );
  }
}
