import 'package:darra_app/core/localization/l10n.dart';

export 'rental_category_models.dart';

enum RentalPropertyType { apartment, studio, house, villa, other }

extension RentalPropertyTypeX on RentalPropertyType {
  String get apiValue {
    return switch (this) {
      RentalPropertyType.apartment => 'APARTMENT',
      RentalPropertyType.studio => 'STUDIO',
      RentalPropertyType.house => 'HOUSE',
      RentalPropertyType.villa => 'VILLA',
      RentalPropertyType.other => 'OTHER',
    };
  }

  String get label {
    return switch (this) {
      RentalPropertyType.apartment => L10n.current.propertyApartment,
      RentalPropertyType.studio => L10n.current.propertyStudio,
      RentalPropertyType.house => L10n.current.propertyHouse,
      RentalPropertyType.villa => L10n.current.propertyVilla,
      RentalPropertyType.other => L10n.current.propertyOther,
    };
  }

  static RentalPropertyType? fromApiValue(String? value) {
    final String normalized = value?.trim().toUpperCase() ?? '';

    return switch (normalized) {
      'APARTMENT' => RentalPropertyType.apartment,
      'STUDIO' => RentalPropertyType.studio,
      'HOUSE' => RentalPropertyType.house,
      'VILLA' => RentalPropertyType.villa,
      'OTHER' => RentalPropertyType.other,
      _ => null,
    };
  }
}

enum RentalPaymentFrequency {
  monthly(1),
  everyThreeMonths(3),
  everySixMonths(6),

  /// Annual billing (commercial contracts only).
  annually(12);

  const RentalPaymentFrequency(this.months);

  final int months;

  String get apiValue => months.toString();

  String get label {
    return switch (this) {
      RentalPaymentFrequency.monthly => L10n.current.frequencyEveryMonth,
      RentalPaymentFrequency.everyThreeMonths =>
        L10n.current.frequencyEvery3Months,
      RentalPaymentFrequency.everySixMonths =>
        L10n.current.frequencyEvery6Months,
      RentalPaymentFrequency.annually => L10n.current.frequencyEveryYear,
    };
  }

  String get shortLabel {
    return switch (this) {
      RentalPaymentFrequency.monthly => L10n.current.frequency1Month,
      RentalPaymentFrequency.everyThreeMonths => L10n.current.frequency3Months,
      RentalPaymentFrequency.everySixMonths => L10n.current.frequency6Months,
      RentalPaymentFrequency.annually => L10n.current.frequency12Months,
    };
  }

  static RentalPaymentFrequency? fromMonths(int? months) {
    if (months == null) {
      return null;
    }

    for (final RentalPaymentFrequency frequency
        in RentalPaymentFrequency.values) {
      if (frequency.months == months) {
        return frequency;
      }
    }

    return null;
  }
}

/// Localized display name for a governorate value. The underlying value sent
/// to and received from the backend is never changed; unknown values are
/// shown as-is.
String localizedGovernorate(String value) {
  final AppLocalizations l10n = L10n.current;

  return switch (value.trim()) {
    'Amman' => l10n.governorateAmman,
    'Balqa' => l10n.governorateBalqa,
    'Zarqa' => l10n.governorateZarqa,
    'Madaba' => l10n.governorateMadaba,
    'Irbid' => l10n.governorateIrbid,
    'Mafraq' => l10n.governorateMafraq,
    'Jerash' => l10n.governorateJerash,
    'Ajloun' => l10n.governorateAjloun,
    'Karak' => l10n.governorateKarak,
    'Tafilah' => l10n.governorateTafilah,
    "Ma'an" => l10n.governorateMaan,
    'Aqaba' => l10n.governorateAqaba,
    _ => value,
  };
}
