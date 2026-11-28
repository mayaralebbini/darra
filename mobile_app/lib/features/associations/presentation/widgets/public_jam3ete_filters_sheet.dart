import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/features/associations/domain/models/public_association_models.dart';
import 'package:flutter/material.dart';

class PublicJam3eteFiltersSheet extends StatefulWidget {
  const PublicJam3eteFiltersSheet({required this.initialFilters, super.key});

  final PublicAssociationFilters initialFilters;

  @override
  State<PublicJam3eteFiltersSheet> createState() =>
      _PublicJam3eteFiltersSheetState();
}

class _PublicJam3eteFiltersSheetState extends State<PublicJam3eteFiltersSheet> {
  PublicAssociationStatus? _status;
  DateTime? _startDateFrom;
  DateTime? _startDateTo;
  int? _minimumAvailableShares;

  @override
  void initState() {
    super.initState();

    _status = widget.initialFilters.status;
    _startDateFrom = widget.initialFilters.startDateFrom;
    _startDateTo = widget.initialFilters.startDateTo;
    _minimumAvailableShares = widget.initialFilters.minimumAvailableShares;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.outlineVariant,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    context.l10n.filterPublicJam3ete,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: context.l10n.closeFilters,
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text(
              context.l10n.status,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                ChoiceChip(
                  label: Text(context.l10n.any),
                  selected: _status == null,
                  onSelected: (_) {
                    setState(() {
                      _status = null;
                    });
                  },
                ),
                ...PublicAssociationStatus.values.map((
                  PublicAssociationStatus status,
                ) {
                  return ChoiceChip(
                    label: Text(status.label),
                    selected: _status == status,
                    onSelected: (_) {
                      setState(() {
                        _status = status;
                      });
                    },
                  );
                }),
              ],
            ),
            const SizedBox(height: 26),
            Text(
              context.l10n.startDate,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _selectDateRange,
              icon: const Icon(Icons.date_range_outlined),
              label: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(_dateRangeLabel()),
              ),
            ),
            if (_startDateFrom != null || _startDateTo != null) ...<Widget>[
              const SizedBox(height: 6),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _startDateFrom = null;
                      _startDateTo = null;
                    });
                  },
                  icon: const Icon(Icons.close_rounded, size: 18),
                  label: Text(context.l10n.clearDateRange),
                ),
              ),
            ],
            const SizedBox(height: 20),
            Text(
              context.l10n.minimumAvailableShares,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                ChoiceChip(
                  label: Text(context.l10n.any),
                  selected: _minimumAvailableShares == null,
                  onSelected: (_) {
                    setState(() {
                      _minimumAvailableShares = null;
                    });
                  },
                ),
                ...<int>[1, 2, 3, 5].map((int minimum) {
                  return ChoiceChip(
                    label: Text('$minimum+'),
                    selected: _minimumAvailableShares == minimum,
                    onSelected: (_) {
                      setState(() {
                        _minimumAvailableShares = minimum;
                      });
                    },
                  );
                }),
              ],
            ),
            const SizedBox(height: 30),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(
                        context,
                      ).pop(const PublicAssociationFilters());
                    },
                    child: Text(context.l10n.clearFilters),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      Navigator.of(context).pop(
                        PublicAssociationFilters(
                          status: _status,
                          startDateFrom: _startDateFrom,
                          startDateTo: _startDateTo,
                          minimumAvailableShares: _minimumAvailableShares,
                        ),
                      );
                    },
                    child: Text(context.l10n.applyFilters),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDateRange() async {
    final DateTime now = DateTime.now();

    final DateTimeRange? result = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 5, 12, 31),
      initialDateRange: _startDateFrom != null && _startDateTo != null
          ? DateTimeRange(start: _startDateFrom!, end: _startDateTo!)
          : null,
    );

    if (!mounted || result == null) {
      return;
    }

    setState(() {
      _startDateFrom = result.start;
      _startDateTo = result.end;
    });
  }

  String _dateRangeLabel() {
    if (_startDateFrom == null || _startDateTo == null) {
      return context.l10n.anyFutureDate;
    }

    return '${_formatDate(_startDateFrom!)}'
        ' — '
        '${_formatDate(_startDateTo!)}';
  }

  String _formatDate(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');

    return '${date.year}-$month-$day';
  }
}
