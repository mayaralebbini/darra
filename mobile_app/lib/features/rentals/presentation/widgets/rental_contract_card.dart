import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/presentation/widgets/rental_category_widgets.dart';
import 'package:flutter/material.dart';

class RentalContractCard extends StatelessWidget {
  const RentalContractCard({
    required this.contract,
    required this.onTap,
    super.key,
  });

  final RentalContractSummary contract;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final _RentalStatusPresentation statusPresentation = _presentationForStatus(
      contract.status,
    );

    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(17),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              _RoleBadge(role: contract.role),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  contract.displayId,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.end,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            contract.contractName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colors.onSurface,
                              fontWeight: FontWeight.w800,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Row(
                            children: <Widget>[
                              Icon(
                                rentalCategoryIcon(contract.category),
                                size: 18,
                                color: colors.onSurfaceVariant,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  contract.propertyName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: statusPresentation.backgroundColor(colors),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        statusPresentation.icon,
                        color: statusPresentation.foregroundColor(colors),
                        size: 24,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    _StatusBadge(
                      label: contract.status.label,
                      presentation: statusPresentation,
                    ),
                    RentalCategoryChip(category: contract.category),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: <Widget>[
                      _DetailRow(
                        icon: Icons.person_outline_rounded,
                        label: context.l10n.otherParty,
                        value:
                            contract.otherPartyName?.trim().isNotEmpty == true
                            ? contract.otherPartyName!.trim()
                            : context.l10n.notLinkedYet,
                      ),
                      const SizedBox(height: 13),
                      _DetailRow(
                        icon: Icons.payments_outlined,
                        label: contract.pricingUnit == RentalPricingUnit.month
                            ? context.l10n.monthlyRent
                            : contract.pricingUnit.priceLabel,
                        value: L10n.current.amountJod(
                          _formatAmount(contract.monthlyRent),
                        ),
                      ),
                      const SizedBox(height: 13),
                      _DetailRow(
                        icon: Icons.repeat_rounded,
                        label: context.l10n.paymentCycle,
                        value: contract.pricingUnit == RentalPricingUnit.month
                            ? _paymentFrequencyLabel(
                                contract.paymentFrequencyMonths ?? 1,
                              )
                            : rentalBillingLabel(
                                contract.pricingUnit,
                                contract.paymentFrequencyMonths,
                              ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _DateBlock(
                        label: context.l10n.startUpper,
                        value: _formatDate(contract.startDate),
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 38,
                      margin: const EdgeInsets.symmetric(horizontal: 14),
                      color: colors.outlineVariant,
                    ),
                    Expanded(
                      child: _DateBlock(
                        label: context.l10n.endUpper,
                        value: _formatDate(contract.endDate),
                      ),
                    ),
                  ],
                ),
                if (onTap != null) ...<Widget>[
                  const SizedBox(height: 16),
                  Divider(height: 1, color: colors.outlineVariant),
                  const SizedBox(height: 13),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        context.l10n.viewContract,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_rounded,
                        color: colors.primary,
                        size: 19,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatAmount(double amount) {
    if (amount == amount.roundToDouble()) {
      return amount.toStringAsFixed(0);
    }

    return amount.toStringAsFixed(2);
  }

  String _paymentFrequencyLabel(int months) {
    return switch (months) {
      1 => L10n.current.frequencyEveryMonth,
      3 => L10n.current.frequencyEvery3Months,
      6 => L10n.current.frequencyEvery6Months,
      12 => L10n.current.frequencyEveryYear,
      _ => L10n.current.frequencyEveryNMonths(months),
    };
  }

  String _formatDate(DateTime value) {
    final List<String> months = L10n.monthShortNames;

    return L10n.current.dateMonthDayYear(
      months[value.month - 1],
      value.day,
      value.year,
    );
  }

  _RentalStatusPresentation _presentationForStatus(
    RentalContractStatus status,
  ) {
    return switch (status) {
      RentalContractStatus.draft => const _RentalStatusPresentation(
        icon: Icons.edit_outlined,
        tone: _RentalStatusTone.neutral,
      ),

      RentalContractStatus.waitingForTenantVerification =>
        const _RentalStatusPresentation(
          icon: Icons.person_search_outlined,
          tone: _RentalStatusTone.warning,
        ),

      RentalContractStatus.tenantVerificationRejected =>
        const _RentalStatusPresentation(
          icon: Icons.person_off_outlined,
          tone: _RentalStatusTone.error,
        ),

      RentalContractStatus.waitingForTenantReview =>
        const _RentalStatusPresentation(
          icon: Icons.fact_check_outlined,
          tone: _RentalStatusTone.primary,
        ),

      RentalContractStatus.returnedWithNotes => const _RentalStatusPresentation(
        icon: Icons.edit_note_outlined,
        tone: _RentalStatusTone.warning,
      ),

      RentalContractStatus.approved => const _RentalStatusPresentation(
        icon: Icons.check_circle_outline_rounded,
        tone: _RentalStatusTone.success,
      ),

      RentalContractStatus.readyToStart => const _RentalStatusPresentation(
        icon: Icons.schedule_outlined,
        tone: _RentalStatusTone.primary,
      ),

      RentalContractStatus.active => const _RentalStatusPresentation(
        icon: Icons.home_outlined,
        tone: _RentalStatusTone.success,
      ),

      RentalContractStatus.expired => const _RentalStatusPresentation(
        icon: Icons.history_outlined,
        tone: _RentalStatusTone.neutral,
      ),

      RentalContractStatus.terminationRequested =>
        const _RentalStatusPresentation(
          icon: Icons.warning_amber_rounded,
          tone: _RentalStatusTone.error,
        ),

      RentalContractStatus.terminationRejected =>
        const _RentalStatusPresentation(
          icon: Icons.undo_outlined,
          tone: _RentalStatusTone.warning,
        ),

      RentalContractStatus.terminated => const _RentalStatusPresentation(
        icon: Icons.cancel_outlined,
        tone: _RentalStatusTone.neutral,
      ),

      RentalContractStatus.cancelled => const _RentalStatusPresentation(
        icon: Icons.block_outlined,
        tone: _RentalStatusTone.neutral,
      ),
    };
  }
}

class _RoleBadge extends StatelessWidget {
  const _RoleBadge({required this.role});

  final RentalContractRole role;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        role.label.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: colors.primary,
          fontWeight: FontWeight.w800,
          letterSpacing: L10n.tracking(0.4),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.presentation});

  final String label;
  final _RentalStatusPresentation presentation;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Align(
      widthFactor: 1,
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: presentation.backgroundColor(colors),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: presentation.foregroundColor(colors),
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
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

    return Row(
      children: <Widget>[
        Icon(icon, size: 20, color: colors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _DateBlock extends StatelessWidget {
  const _DateBlock({required this.label, required this.value});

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
            letterSpacing: L10n.tracking(0.7),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

enum _RentalStatusTone { primary, success, warning, error, neutral }

class _RentalStatusPresentation {
  const _RentalStatusPresentation({required this.icon, required this.tone});

  final IconData icon;
  final _RentalStatusTone tone;

  Color backgroundColor(ColorScheme colors) {
    return switch (tone) {
      _RentalStatusTone.primary => colors.primaryContainer.withValues(
        alpha: 0.16,
      ),
      _RentalStatusTone.success => colors.tertiaryContainer.withValues(
        alpha: 0.28,
      ),
      _RentalStatusTone.warning => colors.secondaryContainer.withValues(
        alpha: 0.28,
      ),
      _RentalStatusTone.error => colors.errorContainer,
      _RentalStatusTone.neutral => colors.surfaceContainerHighest,
    };
  }

  Color foregroundColor(ColorScheme colors) {
    return switch (tone) {
      _RentalStatusTone.primary => colors.primary,
      _RentalStatusTone.success => colors.onTertiaryContainer,
      _RentalStatusTone.warning => colors.onSecondaryContainer,
      _RentalStatusTone.error => colors.onErrorContainer,
      _RentalStatusTone.neutral => colors.onSurfaceVariant,
    };
  }
}
