import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/associations/domain/models/public_association_models.dart';
import 'package:darra_app/features/associations/presentation/providers/public_associations_provider.dart';
import 'package:darra_app/features/associations/presentation/widgets/public_jam3ete_card.dart';
import 'package:darra_app/features/associations/presentation/widgets/public_jam3ete_filters_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class PublicJam3eteScreen extends ConsumerStatefulWidget {
  const PublicJam3eteScreen({super.key});

  @override
  ConsumerState<PublicJam3eteScreen> createState() =>
      _PublicJam3eteScreenState();
}

class _PublicJam3eteScreenState extends ConsumerState<PublicJam3eteScreen> {
  final TextEditingController _searchController = TextEditingController();

  PublicAssociationQuickFilter _quickFilter = PublicAssociationQuickFilter.open;

  PublicAssociationFilters _filters = const PublicAssociationFilters();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    ref.invalidate(publicAssociationsProvider);
    await ref.read(publicAssociationsProvider.future);
  }

  Future<void> _openFilters() async {
    final PublicAssociationFilters? result =
        await showModalBottomSheet<PublicAssociationFilters>(
          context: context,
          isScrollControlled: true,
          showDragHandle: false,
          builder: (BuildContext context) {
            return PublicJam3eteFiltersSheet(initialFilters: _filters);
          },
        );

    if (!mounted || result == null) {
      return;
    }

    setState(() {
      _filters = result;
    });
  }

  void _clearFilters() {
    _searchController.clear();

    setState(() {
      _quickFilter = PublicAssociationQuickFilter.open;
      _filters = const PublicAssociationFilters();
    });
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<PublicAssociationSummary>> associationsState = ref
        .watch(publicAssociationsProvider);

    return Column(
      children: <Widget>[
        _SearchAndFilterHeader(
          searchController: _searchController,
          selectedQuickFilter: _quickFilter,
          hasDetailedFilters: _filters.isActive,
          onSearchChanged: (_) {
            setState(() {});
          },
          onClearSearch: () {
            _searchController.clear();
            setState(() {});
          },
          onFiltersPressed: _openFilters,
          onQuickFilterSelected: (PublicAssociationQuickFilter filter) {
            setState(() {
              _quickFilter = filter;
            });
          },
        ),
        Expanded(
          child: associationsState.when(
            loading: () => const _LoadingList(),
            error: (_, _) => _ErrorList(
              onRetry: () {
                ref.invalidate(publicAssociationsProvider);
              },
            ),
            data: (List<PublicAssociationSummary> associations) {
              final List<PublicAssociationSummary> filteredAssociations =
                  _applyFilters(associations);

              if (filteredAssociations.isEmpty) {
                return _EmptyList(
                  isFiltered: _hasUserAppliedFilter,
                  onClearFilters: _clearFilters,
                  onCreateJam3ete: () {
                    context.push(AppRoutes.associationsCreate);
                  },
                  onRefresh: _refresh,
                );
              }

              return RefreshIndicator(
                onRefresh: _refresh,
                child: ListView.separated(
                  key: const Key('public_jam3ete_results_list'),
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                  itemCount: filteredAssociations.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (BuildContext context, int index) {
                    final PublicAssociationSummary association =
                        filteredAssociations[index];

                    return PublicJam3eteCard(
                      key: ValueKey<String>(association.id),
                      association: association,
                      onTap: () {
                        context.push(
                          AppRoutes.associationDetails(association.id),
                        );
                      },
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  bool get _hasUserAppliedFilter {
    return _searchController.text.trim().isNotEmpty ||
        _quickFilter != PublicAssociationQuickFilter.open ||
        _filters.isActive;
  }

  List<PublicAssociationSummary> _applyFilters(
    List<PublicAssociationSummary> associations,
  ) {
    final String search = _searchController.text.trim().toLowerCase();

    final List<PublicAssociationSummary> results = associations.where((
      PublicAssociationSummary association,
    ) {
      if (!association.isPublic) {
        return false;
      }

      if (search.isNotEmpty) {
        final bool matchesName = association.name.toLowerCase().contains(
          search,
        );

        final bool matchesOwner = association.ownerName.toLowerCase().contains(
          search,
        );

        if (!matchesName && !matchesOwner) {
          return false;
        }
      }

      if (!_matchesQuickFilter(association)) {
        return false;
      }

      if (_filters.status != null && association.status != _filters.status) {
        return false;
      }

      if (_filters.startDateFrom != null &&
          association.startDate.isBefore(_filters.startDateFrom!)) {
        return false;
      }

      if (_filters.startDateTo != null &&
          association.startDate.isAfter(_filters.startDateTo!)) {
        return false;
      }

      if (_filters.minimumAvailableShares != null &&
          association.availableShares < _filters.minimumAvailableShares!) {
        return false;
      }

      return true;
    }).toList();

    results.sort((
      PublicAssociationSummary first,
      PublicAssociationSummary second,
    ) {
      return first.startDate.compareTo(second.startDate);
    });

    return results;
  }

  bool _matchesQuickFilter(PublicAssociationSummary association) {
    return switch (_quickFilter) {
      PublicAssociationQuickFilter.all => true,
      PublicAssociationQuickFilter.open =>
        association.status == PublicAssociationStatus.openForJoining,
      PublicAssociationQuickFilter.startingSoon => _isStartingSoon(
        association.startDate,
      ),
      PublicAssociationQuickFilter.fewSharesLeft =>
        association.hasFewSharesLeft,
    };
  }

  bool _isStartingSoon(DateTime startDate) {
    final DateTime now = DateTime.now();

    final DateTime today = DateTime(now.year, now.month, now.day);

    final DateTime cutoff = DateTime(now.year, now.month + 3, now.day);

    return !startDate.isBefore(today) && !startDate.isAfter(cutoff);
  }
}

class _SearchAndFilterHeader extends StatelessWidget {
  const _SearchAndFilterHeader({
    required this.searchController,
    required this.selectedQuickFilter,
    required this.hasDetailedFilters,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onFiltersPressed,
    required this.onQuickFilterSelected,
  });

  final TextEditingController searchController;
  final PublicAssociationQuickFilter selectedQuickFilter;
  final bool hasDetailedFilters;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onFiltersPressed;
  final ValueChanged<PublicAssociationQuickFilter> onQuickFilterSelected;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
      decoration: BoxDecoration(
        color: colors.surface,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  key: const Key('public_jam3ete_search'),
                  controller: searchController,
                  onChanged: onSearchChanged,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search public Jam3ete groups',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: searchController.text.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            onPressed: onClearSearch,
                            icon: const Icon(Icons.close_rounded),
                          )
                        : null,
                    filled: true,
                    fillColor: colors.surfaceContainerLowest,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: colors.primary, width: 1.5),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Material(
                    color: colors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      key: const Key('public_jam3ete_filter_button'),
                      borderRadius: BorderRadius.circular(16),
                      onTap: onFiltersPressed,
                      child: SizedBox(
                        width: 56,
                        height: 56,
                        child: Icon(Icons.tune_rounded, color: colors.primary),
                      ),
                    ),
                  ),
                  if (hasDetailedFilters)
                    Positioned(
                      right: 5,
                      top: 5,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: colors.error,
                          shape: BoxShape.circle,
                          border: Border.all(color: colors.surface, width: 2),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: PublicAssociationQuickFilter.values.map((
                PublicAssociationQuickFilter filter,
              ) {
                final bool selected = selectedQuickFilter == filter;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    key: ValueKey<String>('quick_filter_${filter.name}'),
                    label: Text(filter.label),
                    selected: selected,
                    onSelected: (_) {
                      onQuickFilterSelected(filter);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingList extends StatelessWidget {
  const _LoadingList();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      itemCount: 3,
      itemBuilder: (BuildContext context, int index) {
        return Container(
          height: 260,
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(18),
          ),
        );
      },
    );
  }
}

class _ErrorList extends StatelessWidget {
  const _ErrorList({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(28),
      children: <Widget>[
        const SizedBox(height: 70),
        Icon(Icons.cloud_off_outlined, size: 54, color: colors.error),
        const SizedBox(height: 18),
        Text(
          'We could not load public Jam3ete groups.',
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          'Check your connection and try again.',
          textAlign: TextAlign.center,
          style: TextStyle(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        Center(
          child: FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Retry'),
          ),
        ),
      ],
    );
  }
}

class _EmptyList extends StatelessWidget {
  const _EmptyList({
    required this.isFiltered,
    required this.onClearFilters,
    required this.onCreateJam3ete,
    required this.onRefresh,
  });

  final bool isFiltered;
  final VoidCallback onClearFilters;
  final VoidCallback onCreateJam3ete;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(28),
        children: <Widget>[
          const SizedBox(height: 60),
          Icon(
            isFiltered ? Icons.search_off_rounded : Icons.groups_2_outlined,
            size: 58,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 18),
          Text(
            isFiltered
                ? 'No public Jam3ete groups match '
                      'your search or filters.'
                : 'No public Jam3ete groups are '
                      'available right now.',
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Text(
            isFiltered
                ? 'Clear the filters and try again.'
                : 'You can create a new training '
                      'Jam3ete group instead.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 22),
          if (isFiltered)
            Center(
              child: OutlinedButton.icon(
                onPressed: onClearFilters,
                icon: const Icon(Icons.filter_alt_off_outlined),
                label: const Text('Clear Filters'),
              ),
            )
          else
            Center(
              child: FilledButton.icon(
                onPressed: onCreateJam3ete,
                icon: const Icon(Icons.add_circle_outline),
                label: const Text('Create Jam3ete'),
              ),
            ),
        ],
      ),
    );
  }
}
