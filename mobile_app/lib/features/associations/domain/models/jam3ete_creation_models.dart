enum Jam3eteCreationType {
  publicGroup,
  privateGroup,
}

extension Jam3eteCreationTypeDetails on Jam3eteCreationType {
  String get label {
    return switch (this) {
      Jam3eteCreationType.publicGroup => 'Public',
      Jam3eteCreationType.privateGroup => 'Private',
    };
  }

  String get apiValue {
    return switch (this) {
      Jam3eteCreationType.publicGroup => 'PUBLIC',
      Jam3eteCreationType.privateGroup => 'PRIVATE',
    };
  }

  String get description {
    return switch (this) {
      Jam3eteCreationType.publicGroup =>
        'Appears in the Public Jam3ete directory. '
            'Joining still requires your approval.',
      Jam3eteCreationType.privateGroup =>
        'Hidden from the public directory. Members access it '
            'using a private code or invitation.',
    };
  }
}

const Object _notProvided = Object();

class Jam3eteCreationDraft {
  const Jam3eteCreationDraft({
    required this.name,
    required this.type,
    required this.monthlyReceivingAmount,
    required this.totalShares,
    required this.startDate,
    required this.ownerReceivingTurn,
    required this.description,
    required this.conditions,
  });

  factory Jam3eteCreationDraft.initial() {
    return const Jam3eteCreationDraft(
      name: '',
      type: Jam3eteCreationType.publicGroup,
      monthlyReceivingAmount: null,
      totalShares: defaultTotalShares,
      startDate: null,
      ownerReceivingTurn: defaultOwnerReceivingTurn,
      description: '',
      conditions: '',
    );
  }

  static const int minimumShares = 2;
  static const int maximumShares = 50;
  static const int defaultTotalShares = 10;
  static const int defaultOwnerReceivingTurn = 1;

  static const int minimumNameLength = 3;
  static const int maximumNameLength = 60;

  static const int minimumDescriptionLength = 10;
  static const int maximumDescriptionLength = 300;

  static const int minimumConditionsLength = 10;
  static const int maximumConditionsLength = 500;

  final String name;
  final Jam3eteCreationType type;
  final double? monthlyReceivingAmount;
  final int totalShares;
  final DateTime? startDate;
  final int ownerReceivingTurn;
  final String description;
  final String conditions;

  int get monthlyCycles {
    return totalShares;
  }

  double? get monthlyContributionPerShare {
    final double? amount = monthlyReceivingAmount;

    if (amount == null || amount <= 0 || totalShares <= 0) {
      return null;
    }

    return amount / totalShares;
  }

  bool get hasUserInput {
    return name.trim().isNotEmpty ||
        monthlyReceivingAmount != null ||
        startDate != null ||
        description.trim().isNotEmpty ||
        conditions.trim().isNotEmpty ||
        type != Jam3eteCreationType.publicGroup ||
        totalShares != defaultTotalShares ||
        ownerReceivingTurn != defaultOwnerReceivingTurn;
  }

  String? get nameError {
    final String value = name.trim();

    if (value.isEmpty) {
      return 'Enter a Jam3ete name.';
    }

    if (value.length < minimumNameLength) {
      return 'The Jam3ete name must contain at least '
          '$minimumNameLength characters.';
    }

    if (value.length > maximumNameLength) {
      return 'The Jam3ete name must not exceed '
          '$maximumNameLength characters.';
    }

    return null;
  }

  String? get monthlyReceivingAmountError {
    final double? amount = monthlyReceivingAmount;

    if (amount == null) {
      return 'Enter the monthly receiving amount.';
    }

    if (amount <= 0) {
      return 'The monthly receiving amount must be greater than zero.';
    }

    if (amount > 1000000) {
      return 'The monthly receiving amount is too large.';
    }

    return null;
  }

  String? get totalSharesError {
    if (totalShares < minimumShares ||
        totalShares > maximumShares) {
      return 'Total shares must be between '
          '$minimumShares and $maximumShares.';
    }

    return null;
  }

  String? startDateError({
    DateTime? currentDate,
  }) {
    final DateTime? value = startDate;

    if (value == null) {
      return 'Select a start date.';
    }

    final DateTime now = currentDate ?? DateTime.now();

    final DateTime today = DateTime(
      now.year,
      now.month,
      now.day,
    );

    final DateTime selectedDate = DateTime(
      value.year,
      value.month,
      value.day,
    );

    if (!selectedDate.isAfter(today)) {
      return 'The start date must be in the future.';
    }

    return null;
  }

  String? get ownerReceivingTurnError {
    if (ownerReceivingTurn < 1 ||
        ownerReceivingTurn > totalShares) {
      return 'Select an owner receiving turn between '
          '1 and $totalShares.';
    }

    return null;
  }

  String? get descriptionError {
    final String value = description.trim();

    if (value.isEmpty) {
      return 'Enter a short Jam3ete description.';
    }

    if (value.length < minimumDescriptionLength) {
      return 'The description must contain at least '
          '$minimumDescriptionLength characters.';
    }

    if (value.length > maximumDescriptionLength) {
      return 'The description must not exceed '
          '$maximumDescriptionLength characters.';
    }

    return null;
  }

  String? get conditionsError {
    final String value = conditions.trim();

    if (value.isEmpty) {
      return 'Enter the Jam3ete conditions.';
    }

    if (value.length < minimumConditionsLength) {
      return 'The conditions must contain at least '
          '$minimumConditionsLength characters.';
    }

    if (value.length > maximumConditionsLength) {
      return 'The conditions must not exceed '
          '$maximumConditionsLength characters.';
    }

    return null;
  }

  bool isValid({
    DateTime? currentDate,
  }) {
    return nameError == null &&
        monthlyReceivingAmountError == null &&
        totalSharesError == null &&
        startDateError(currentDate: currentDate) == null &&
        ownerReceivingTurnError == null &&
        descriptionError == null &&
        conditionsError == null;
  }

  Map<String, dynamic> toCreateRequest() {
    final DateTime? date = startDate;

    return <String, dynamic>{
      'name': name.trim(),
      'visibility': type.apiValue,
      'monthlyReceivingAmount': monthlyReceivingAmount,
      'totalShares': totalShares,
      'startDate': date == null ? null : _formatDate(date),
      'ownerReceivingTurn': ownerReceivingTurn,
      'description': description.trim(),
      'conditions': conditions.trim(),
    };
  }

  Jam3eteCreationDraft copyWith({
    String? name,
    Jam3eteCreationType? type,
    Object? monthlyReceivingAmount = _notProvided,
    int? totalShares,
    Object? startDate = _notProvided,
    int? ownerReceivingTurn,
    String? description,
    String? conditions,
  }) {
    return Jam3eteCreationDraft(
      name: name ?? this.name,
      type: type ?? this.type,
      monthlyReceivingAmount:
          identical(monthlyReceivingAmount, _notProvided)
              ? this.monthlyReceivingAmount
              : monthlyReceivingAmount as double?,
      totalShares: totalShares ?? this.totalShares,
      startDate: identical(startDate, _notProvided)
          ? this.startDate
          : startDate as DateTime?,
      ownerReceivingTurn:
          ownerReceivingTurn ?? this.ownerReceivingTurn,
      description: description ?? this.description,
      conditions: conditions ?? this.conditions,
    );
  }

  static String _formatDate(DateTime date) {
    final String year = date.year.toString().padLeft(4, '0');
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }
}