import 'package:darra_app/core/localization/l10n.dart';
import 'rental_contract_draft.dart';

enum RentalContractReviewMode { create, resubmit }

extension RentalContractReviewModeLabel on RentalContractReviewMode {
  String get title {
    return switch (this) {
      RentalContractReviewMode.create => L10n.current.reviewContract,
      RentalContractReviewMode.resubmit => L10n.current.reviewChanges,
    };
  }

  String get actionLabel {
    return switch (this) {
      RentalContractReviewMode.create => L10n.current.saveAndGenerateCodeUpper,
      RentalContractReviewMode.resubmit => L10n.current.resubmitToTenantUpper,
    };
  }

  String get supportingText {
    return switch (this) {
      RentalContractReviewMode.create => L10n.current.reviewCompleteContract,
      RentalContractReviewMode.resubmit => L10n.current.reviewCorrectedRevision,
    };
  }
}

enum RentalSchedulePreviewState {
  available,
  unavailableInvalidDraft,
  unavailableUpfrontRemainder,
  upfrontCoversEntireContract,
  requiresBackendConfirmation,
}

extension RentalSchedulePreviewStateLabel on RentalSchedulePreviewState {
  String get message {
    return switch (this) {
      RentalSchedulePreviewState.available => L10n.current.schedulePreviewLocal,

      RentalSchedulePreviewState.unavailableInvalidDraft =>
        L10n.current.schedulePreviewInvalidDraft,

      RentalSchedulePreviewState.unavailableUpfrontRemainder =>
        L10n.current.upfrontRemainderNote,

      RentalSchedulePreviewState.upfrontCoversEntireContract =>
        L10n.current.upfrontCoversPeriodNote,

      RentalSchedulePreviewState.requiresBackendConfirmation =>
        L10n.current.scheduleCannotDetermineNote,
    };
  }

  bool get hasWarning {
    return this != RentalSchedulePreviewState.available;
  }
}

class RentalContractReviewSnapshot {
  const RentalContractReviewSnapshot({
    required this.mode,
    required this.draft,
    required this.validation,
    required this.paymentPreview,
    required this.durationLabel,
    required this.schedulePreview,
  });

  factory RentalContractReviewSnapshot.fromDraft(RentalContractDraft draft) {
    final RentalContractDraftValidation validation = draft.validateForReview();

    final RentalContractReviewMode mode = draft.isEditMode
        ? RentalContractReviewMode.resubmit
        : RentalContractReviewMode.create;

    final RentalPaymentPreview paymentPreview = draft.paymentPreview;

    final RentalSchedulePreview schedulePreview =
        RentalSchedulePreview.fromDraft(draft, validation: validation);

    return RentalContractReviewSnapshot(
      mode: mode,
      draft: draft,
      validation: validation,
      paymentPreview: paymentPreview,
      durationLabel: draft.isMonthly
          ? _durationLabel(draft.startDate, draft.endDate)
          : draft.contractDays == null || draft.contractDays! < 1
          ? L10n.current.notAvailable
          : L10n.current.daysDuration(draft.contractDays!),
      schedulePreview: schedulePreview,
    );
  }

  final RentalContractReviewMode mode;
  final RentalContractDraft draft;
  final RentalContractDraftValidation validation;
  final RentalPaymentPreview paymentPreview;
  final String durationLabel;
  final RentalSchedulePreview schedulePreview;

  bool get isCreateMode => mode == RentalContractReviewMode.create;

  bool get isResubmitMode => mode == RentalContractReviewMode.resubmit;

  bool get canSubmit => validation.isValid;

  bool get hasValidationErrors => validation.hasErrors;

  String? get firstValidationError => validation.firstError;

  DateTime? get firstDeductionDatePreview => schedulePreview.firstDeductionDate;

  int get totalPreviewPayments => schedulePreview.items.length;

  bool get hasTenantReturnContext {
    return isResubmitMode && draft.hasTenantReturnNotes;
  }

  int? get reviewedRevisionNumber {
    if (!isResubmitMode) {
      return null;
    }

    return draft.revisionNumber;
  }
}

class RentalSchedulePreview {
  const RentalSchedulePreview({
    required this.state,
    required this.firstDeductionDate,
    required this.items,
    required this.scheduledPaymentAmount,
  });

  factory RentalSchedulePreview.fromDraft(
    RentalContractDraft draft, {
    RentalContractDraftValidation? validation,
  }) {
    final RentalContractDraftValidation resolvedValidation =
        validation ?? draft.validateForReview();

    final double scheduledPaymentAmount =
        draft.paymentPreview.scheduledPaymentAmount;

    if (!resolvedValidation.isValid ||
        draft.startDate == null ||
        draft.endDate == null ||
        (draft.isMonthly && draft.paymentFrequency == null) ||
        draft.monthlyRent == null ||
        draft.monthlyRent! <= 0) {
      return RentalSchedulePreview(
        state: RentalSchedulePreviewState.unavailableInvalidDraft,
        firstDeductionDate: null,
        items: const <RentalSchedulePreviewItem>[],
        scheduledPaymentAmount: scheduledPaymentAmount,
      );
    }

    if (!draft.isMonthly) {
      return _shortTermPreview(draft, scheduledPaymentAmount);
    }

    if (draft.hasUpfrontRemainder) {
      return RentalSchedulePreview(
        state: RentalSchedulePreviewState.unavailableUpfrontRemainder,
        firstDeductionDate: null,
        items: const <RentalSchedulePreviewItem>[],
        scheduledPaymentAmount: scheduledPaymentAmount,
      );
    }

    final DateTime startDate = _dateOnly(draft.startDate!);

    final DateTime endDate = _dateOnly(draft.endDate!);

    final int coveredMonths = draft.fullMonthsCovered;

    if (_calendarMonthAdditionWouldClamp(startDate, coveredMonths)) {
      return RentalSchedulePreview(
        state: RentalSchedulePreviewState.requiresBackendConfirmation,
        firstDeductionDate: null,
        items: const <RentalSchedulePreviewItem>[],
        scheduledPaymentAmount: scheduledPaymentAmount,
      );
    }

    final DateTime firstDeductionDate = _addCalendarMonths(
      startDate,
      coveredMonths,
    );

    final DateTime dayAfterContract = endDate.add(const Duration(days: 1));

    if (!firstDeductionDate.isBefore(dayAfterContract)) {
      return RentalSchedulePreview(
        state: RentalSchedulePreviewState.upfrontCoversEntireContract,
        firstDeductionDate: firstDeductionDate,
        items: const <RentalSchedulePreviewItem>[],
        scheduledPaymentAmount: scheduledPaymentAmount,
      );
    }

    final int frequencyMonths = _frequencyMonths(draft.paymentFrequency!);

    final List<RentalSchedulePreviewItem> items = <RentalSchedulePreviewItem>[];

    DateTime periodStart = firstDeductionDate;

    int sequence = 1;

    bool requiresBackendConfirmation = false;

    while (!periodStart.isAfter(endDate)) {
      if (_calendarMonthAdditionWouldClamp(periodStart, frequencyMonths)) {
        requiresBackendConfirmation = true;
        break;
      }

      final DateTime nextPeriodStart = _addCalendarMonths(
        periodStart,
        frequencyMonths,
      );

      final DateTime periodEnd = nextPeriodStart.subtract(
        const Duration(days: 1),
      );

      if (periodEnd.isAfter(endDate)) {
        requiresBackendConfirmation = true;
        break;
      }

      items.add(
        RentalSchedulePreviewItem(
          sequence: sequence,
          periodStart: periodStart,
          periodEnd: periodEnd,
          scheduledDate: periodStart,
          amount: scheduledPaymentAmount,
        ),
      );

      sequence += 1;
      periodStart = nextPeriodStart;

      if (sequence > 600) {
        requiresBackendConfirmation = true;
        break;
      }
    }

    return RentalSchedulePreview(
      state: requiresBackendConfirmation
          ? RentalSchedulePreviewState.requiresBackendConfirmation
          : RentalSchedulePreviewState.available,
      firstDeductionDate: firstDeductionDate,
      items: List<RentalSchedulePreviewItem>.unmodifiable(items),
      scheduledPaymentAmount: scheduledPaymentAmount,
    );
  }

  /// DAY / WEEK preview: consecutive periods from the start date; leading
  /// periods covered by the upfront payment are not scheduled.
  static RentalSchedulePreview _shortTermPreview(
    RentalContractDraft draft,
    double scheduledPaymentAmount,
  ) {
    final RentalShortTermPreview? preview = draft.shortTermPreview;
    final int? covered = preview?.installmentsCoveredBy(
      (draft.effectiveUpfrontAmount * 100).round(),
    );

    if (preview == null || covered == null) {
      return RentalSchedulePreview(
        state: RentalSchedulePreviewState.requiresBackendConfirmation,
        firstDeductionDate: null,
        items: const <RentalSchedulePreviewItem>[],
        scheduledPaymentAmount: scheduledPaymentAmount,
      );
    }

    final List<RentalSchedulePreviewItem> items = <RentalSchedulePreviewItem>[];
    DateTime periodStart = _dateOnly(draft.startDate!);
    DateTime? firstDeductionDate;

    for (int index = 0; index < preview.installmentCount; index += 1) {
      final DateTime periodEnd = DateTime(
        periodStart.year,
        periodStart.month,
        periodStart.day + preview.installmentDays[index] - 1,
      );

      if (index >= covered) {
        firstDeductionDate ??= periodStart;

        items.add(
          RentalSchedulePreviewItem(
            sequence: items.length + 1,
            periodStart: periodStart,
            periodEnd: periodEnd,
            scheduledDate: periodStart,
            amount: preview.installmentCents[index] / 100,
          ),
        );
      }

      periodStart = DateTime(
        periodEnd.year,
        periodEnd.month,
        periodEnd.day + 1,
      );
    }

    return RentalSchedulePreview(
      state: items.isEmpty
          ? RentalSchedulePreviewState.upfrontCoversEntireContract
          : RentalSchedulePreviewState.available,
      firstDeductionDate: firstDeductionDate,
      items: List<RentalSchedulePreviewItem>.unmodifiable(items),
      scheduledPaymentAmount: scheduledPaymentAmount,
    );
  }

  final RentalSchedulePreviewState state;

  /// Local preview only.
  ///
  /// When the upfront amount contains a remainder,
  /// this remains null because the approved business
  /// contract does not define how the remainder changes
  /// the first deduction date.
  final DateTime? firstDeductionDate;

  final List<RentalSchedulePreviewItem> items;

  final double scheduledPaymentAmount;

  bool get isAvailable {
    return state == RentalSchedulePreviewState.available;
  }

  bool get hasWarning => state.hasWarning;

  bool get hasItems => items.isNotEmpty;

  bool get isEmpty => items.isEmpty;

  int get totalPayments => items.length;

  List<RentalSchedulePreviewItem> get firstThreeItems {
    if (items.length <= 3) {
      return items;
    }

    return List<RentalSchedulePreviewItem>.unmodifiable(items.take(3));
  }

  bool get hasMoreThanThreeItems => items.length > 3;

  int get remainingAfterFirstThree {
    if (items.length <= 3) {
      return 0;
    }

    return items.length - 3;
  }
}

class RentalSchedulePreviewItem {
  const RentalSchedulePreviewItem({
    required this.sequence,
    required this.periodStart,
    required this.periodEnd,
    required this.scheduledDate,
    required this.amount,
  });

  final int sequence;
  final DateTime periodStart;
  final DateTime periodEnd;
  final DateTime scheduledDate;
  final double amount;

  /// This is intentionally not a persisted payment status.
  ///
  /// Before contract creation/resubmission the mobile app
  /// only displays a preview. The authoritative schedule
  /// and statuses come from the backend.
  String get displayStatus => 'PREVIEW';
}

String _durationLabel(DateTime? startDate, DateTime? endDate) {
  if (startDate == null || endDate == null || !endDate.isAfter(startDate)) {
    return L10n.current.notAvailable;
  }

  final int? exactMonths = _exactRentalMonths(startDate, endDate);

  if (exactMonths != null) {
    return L10n.current.monthsDuration(exactMonths);
  }

  final int days = endDate.difference(startDate).inDays + 1;

  return L10n.current.daysDuration(days);
}

int? _exactRentalMonths(DateTime startDate, DateTime endDate) {
  final DateTime normalizedStart = _dateOnly(startDate);

  final DateTime normalizedEnd = _dateOnly(endDate);

  for (int months = 1; months <= 600; months += 1) {
    final DateTime expectedEnd = _addCalendarMonths(
      normalizedStart,
      months,
    ).subtract(const Duration(days: 1));

    if (_isSameDate(expectedEnd, normalizedEnd)) {
      return months;
    }

    if (expectedEnd.isAfter(normalizedEnd)) {
      break;
    }
  }

  return null;
}

int _frequencyMonths(RentalPaymentFrequency frequency) {
  return switch (frequency) {
    RentalPaymentFrequency.monthly => 1,
    RentalPaymentFrequency.everyThreeMonths => 3,
    RentalPaymentFrequency.everySixMonths => 6,
    RentalPaymentFrequency.annually => 12,
  };
}

bool _calendarMonthAdditionWouldClamp(DateTime source, int months) {
  if (months == 0) {
    return false;
  }

  final int targetMonthIndex = source.month - 1 + months;
  final int targetYear = source.year + targetMonthIndex ~/ 12;
  final int targetMonth = (targetMonthIndex % 12) + 1;
  final int lastDayOfTargetMonth = DateTime(targetYear, targetMonth + 1, 0).day;

  return source.day > lastDayOfTargetMonth;
}

DateTime _addCalendarMonths(DateTime source, int months) {
  final int targetMonthIndex = source.month - 1 + months;

  final int targetYear = source.year + targetMonthIndex ~/ 12;

  final int normalizedMonthIndex = targetMonthIndex % 12;

  final int targetMonth = normalizedMonthIndex + 1;

  final int lastDayOfTargetMonth = DateTime(targetYear, targetMonth + 1, 0).day;

  final int targetDay = source.day > lastDayOfTargetMonth
      ? lastDayOfTargetMonth
      : source.day;

  return DateTime(targetYear, targetMonth, targetDay);
}

DateTime _dateOnly(DateTime value) {
  return DateTime(value.year, value.month, value.day);
}

bool _isSameDate(DateTime first, DateTime second) {
  return first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;
}
