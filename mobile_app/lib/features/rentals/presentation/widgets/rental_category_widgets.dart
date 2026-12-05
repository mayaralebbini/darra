import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/features/rentals/domain/models/rental_category_models.dart';
import 'package:flutter/material.dart';

/// Icon of a rental category (residential keeps the existing property icon).
IconData rentalCategoryIcon(RentalCategory category) {
  return switch (category) {
    RentalCategory.residential => Icons.home_work_outlined,
    RentalCategory.commercial => Icons.storefront_outlined,
    RentalCategory.vehicle => Icons.directions_car_outlined,
    RentalCategory.machinery => Icons.construction_outlined,
  };
}

/// Small category pill, styled like the existing role / status badges.
class RentalCategoryChip extends StatelessWidget {
  const RentalCategoryChip({required this.category, super.key});

  final RentalCategory category;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      key: Key('rental_category_chip_${category.apiValue}'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(rentalCategoryIcon(category), size: 15, color: colors.primary),
          const SizedBox(width: 5),
          Text(
            category.label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

/// RNT-01 "What are you renting?" bottom sheet (same style as the other
/// modal bottom sheets in the app). Returns the chosen category.
Future<RentalCategory?> showRentalCategoryPicker(
  BuildContext context, {
  RentalCategory? selected,
}) {
  return showModalBottomSheet<RentalCategory>(
    context: context,
    // Sized to its content, scrollable on short screens or large text.
    isScrollControlled: true,
    builder: (BuildContext sheetContext) {
      final ThemeData theme = Theme.of(sheetContext);
      final ColorScheme colors = theme.colorScheme;

      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
            key: const Key('rental_category_picker'),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Text(
                  sheetContext.l10n.rentalCategoryPickerTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              ...RentalCategory.values.map(
                (RentalCategory category) => ListTile(
                  key: Key('rental_category_option_${category.apiValue}'),
                  leading: Icon(
                    rentalCategoryIcon(category),
                    color: colors.primary,
                  ),
                  title: Text(
                    category.label,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(category.pickerDescription),
                  trailing: category == selected
                      ? Icon(Icons.check_rounded, color: colors.primary)
                      : null,
                  onTap: () => Navigator.of(sheetContext).pop(category),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
    },
  );
}

/// Section title of the asset information card per category.
String rentalAssetInformationTitle(RentalCategory category) {
  final AppLocalizations l10n = L10n.current;

  return switch (category) {
    RentalCategory.vehicle => l10n.vehicleInformation,
    RentalCategory.machinery => l10n.equipmentInformation,
    _ => l10n.propertyInformation,
  };
}

/// Section title of the asset details card per category.
String rentalAssetDetailsTitle(RentalCategory category) {
  final AppLocalizations l10n = L10n.current;

  return switch (category) {
    RentalCategory.vehicle => l10n.vehicleDetails,
    RentalCategory.machinery => l10n.equipmentDetails,
    _ => l10n.propertyDetails,
  };
}

/// Label of the shared address field (pickup location / work site).
String rentalAddressLabel(RentalCategory category) {
  final AppLocalizations l10n = L10n.current;

  return switch (category) {
    RentalCategory.vehicle => l10n.pickupLocation,
    RentalCategory.machinery => l10n.workSite,
    _ => l10n.detailedAddress,
  };
}

/// One metric box value under the asset card (RNT-06 / RNT-07).
class RentalAssetMetric {
  const RentalAssetMetric({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;
}

/// Metric boxes per category: Residential = rooms / bathrooms / area;
/// Commercial = area / floor / frontage; Vehicles = year / transmission /
/// km per day; Machinery = capacity / operator / hours per day.
List<RentalAssetMetric> rentalAssetMetrics({
  required RentalAssetInfo asset,
  required int? rooms,
  required int? bathrooms,
  required double? approximateAreaSqM,
}) {
  final AppLocalizations l10n = L10n.current;
  final Map<String, Object> attributes = asset.attributes;

  String attribute(String key, {String? fallback}) {
    final Object? value = attributes[key];

    if (value == null) {
      return fallback ?? '—';
    }

    return rentalAttributeDisplayValue(
      RentalCategoryRegistry.field(asset.category, key),
      value,
    );
  }

  String area() {
    final double? value = approximateAreaSqM;

    if (value == null) {
      return '—';
    }

    final String formatted = value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(1);

    return l10n.areaSquareMeters(formatted);
  }

  return switch (asset.category) {
    RentalCategory.residential => <RentalAssetMetric>[
      RentalAssetMetric(
        icon: Icons.bed_outlined,
        label: l10n.roomsUpper,
        value: rooms?.toString() ?? '—',
      ),
      RentalAssetMetric(
        icon: Icons.bathtub_outlined,
        label: l10n.bathroomsUpper,
        value: bathrooms?.toString() ?? '—',
      ),
      RentalAssetMetric(
        icon: Icons.square_foot_rounded,
        label: l10n.areaUpper,
        value: area(),
      ),
    ],
    RentalCategory.commercial => <RentalAssetMetric>[
      RentalAssetMetric(
        icon: Icons.square_foot_rounded,
        label: l10n.areaUpper,
        value: area(),
      ),
      RentalAssetMetric(
        icon: Icons.layers_outlined,
        label: rentalAttributeLabel('floorLevel'),
        value: attribute('floorLevel'),
      ),
      RentalAssetMetric(
        icon: Icons.straighten_rounded,
        label: rentalAttributeLabel('frontageWidthM'),
        value: attribute('frontageWidthM'),
      ),
    ],
    RentalCategory.vehicle => <RentalAssetMetric>[
      RentalAssetMetric(
        icon: Icons.event_outlined,
        label: rentalAttributeLabel('year'),
        value: attribute('year'),
      ),
      RentalAssetMetric(
        icon: Icons.settings_outlined,
        label: rentalAttributeLabel('transmission'),
        value: attribute('transmission'),
      ),
      RentalAssetMetric(
        icon: Icons.speed_outlined,
        label: rentalAttributeLabel('includedKmPerDay'),
        value: attribute('includedKmPerDay', fallback: l10n.valueUnlimited),
      ),
    ],
    RentalCategory.machinery => <RentalAssetMetric>[
      RentalAssetMetric(
        icon: Icons.fitness_center_outlined,
        label: rentalAttributeLabel('capacityValue'),
        value: attributes['capacityValue'] == null
            ? '—'
            : '${attribute('capacityValue')} '
                      '${attribute('capacityUnit', fallback: '')}'
                  .trim(),
      ),
      RentalAssetMetric(
        icon: Icons.engineering_outlined,
        label: rentalAttributeLabel('operatorIncluded'),
        value: attribute('operatorIncluded'),
      ),
      RentalAssetMetric(
        icon: Icons.schedule_outlined,
        label: rentalAttributeLabel('maxHoursPerDay'),
        value: attribute('maxHoursPerDay'),
      ),
    ],
  };
}
