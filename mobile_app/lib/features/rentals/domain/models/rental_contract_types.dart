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
      RentalPropertyType.apartment => 'Apartment',
      RentalPropertyType.studio => 'Studio',
      RentalPropertyType.house => 'House',
      RentalPropertyType.villa => 'Villa',
      RentalPropertyType.other => 'Other',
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
  everySixMonths(6);

  const RentalPaymentFrequency(this.months);

  final int months;

  String get apiValue => months.toString();

  String get label {
    return switch (this) {
      RentalPaymentFrequency.monthly => 'Every month',
      RentalPaymentFrequency.everyThreeMonths => 'Every 3 months',
      RentalPaymentFrequency.everySixMonths => 'Every 6 months',
    };
  }

  String get shortLabel {
    return switch (this) {
      RentalPaymentFrequency.monthly => '1 Month',
      RentalPaymentFrequency.everyThreeMonths => '3 Months',
      RentalPaymentFrequency.everySixMonths => '6 Months',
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
