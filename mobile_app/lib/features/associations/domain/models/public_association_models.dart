import 'package:darra_app/core/localization/l10n.dart';

enum PublicAssociationStatus { openForJoining, full, ready, active }

extension PublicAssociationStatusLabel on PublicAssociationStatus {
  String get label {
    return switch (this) {
      PublicAssociationStatus.openForJoining =>
        L10n.current.statusOpenForJoining,
      PublicAssociationStatus.full => L10n.current.statusFull,
      PublicAssociationStatus.ready => L10n.current.statusReady,
      PublicAssociationStatus.active => L10n.current.statusActive,
    };
  }

  bool get acceptsJoinRequests {
    return this == PublicAssociationStatus.openForJoining;
  }
}

enum PublicAssociationQuickFilter { all, open, startingSoon, fewSharesLeft }

extension PublicAssociationQuickFilterLabel on PublicAssociationQuickFilter {
  String get label {
    return switch (this) {
      PublicAssociationQuickFilter.all => L10n.current.filterAll,
      PublicAssociationQuickFilter.open => L10n.current.statusOpen,
      PublicAssociationQuickFilter.startingSoon =>
        L10n.current.filterStartingSoon,
      PublicAssociationQuickFilter.fewSharesLeft =>
        L10n.current.filterFewSharesLeft,
    };
  }
}

class PublicAssociationFilters {
  const PublicAssociationFilters({
    this.status,
    this.startDateFrom,
    this.startDateTo,
    this.minimumAvailableShares,
  });

  final PublicAssociationStatus? status;
  final DateTime? startDateFrom;
  final DateTime? startDateTo;
  final int? minimumAvailableShares;

  bool get isActive {
    return status != null ||
        startDateFrom != null ||
        startDateTo != null ||
        minimumAvailableShares != null;
  }
}

class PublicAssociationSummary {
  const PublicAssociationSummary({
    required this.id,
    required this.name,
    required this.ownerName,
    required this.status,
    required this.monthlyContribution,
    required this.startDate,
    required this.totalShares,
    required this.filledShares,
    required this.isPublic,
  });

  final String id;
  final String name;
  final String ownerName;
  final PublicAssociationStatus status;
  final double monthlyContribution;
  final DateTime startDate;
  final int totalShares;
  final int filledShares;
  final bool isPublic;

  int get availableShares {
    final int available = totalShares - filledShares;

    if (available < 0) {
      return 0;
    }

    return available;
  }

  double get fillProgress {
    if (totalShares <= 0) {
      return 0;
    }

    final double progress = filledShares / totalShares;

    if (progress < 0) {
      return 0;
    }

    if (progress > 1) {
      return 1;
    }

    return progress;
  }

  bool get hasFewSharesLeft {
    return availableShares > 0 && availableShares <= 2;
  }
}
