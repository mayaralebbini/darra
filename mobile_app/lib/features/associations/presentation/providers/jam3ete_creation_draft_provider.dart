import 'package:darra_app/features/associations/domain/models/jam3ete_creation_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final jam3eteCreationDraftProvider = NotifierProvider<
    Jam3eteCreationDraftNotifier,
    Jam3eteCreationDraft>(
  Jam3eteCreationDraftNotifier.new,
);

class Jam3eteCreationDraftNotifier
    extends Notifier<Jam3eteCreationDraft> {
  @override
  Jam3eteCreationDraft build() {
    return Jam3eteCreationDraft.initial();
  }

  void setName(String value) {
    state = state.copyWith(
      name: value,
    );
  }

  void setType(Jam3eteCreationType value) {
    state = state.copyWith(
      type: value,
    );
  }

  void setMonthlyReceivingAmountFromText(String value) {
    final String normalizedValue = value
        .trim()
        .replaceAll(',', '');

    final double? parsedValue = normalizedValue.isEmpty
        ? null
        : double.tryParse(normalizedValue);

    state = state.copyWith(
      monthlyReceivingAmount: parsedValue,
    );
  }

  void setTotalShares(int value) {
    final int adjustedShares = value
        .clamp(
          Jam3eteCreationDraft.minimumShares,
          Jam3eteCreationDraft.maximumShares,
        )
        .toInt();

    final int adjustedOwnerTurn = state.ownerReceivingTurn
        .clamp(1, adjustedShares)
        .toInt();

    state = state.copyWith(
      totalShares: adjustedShares,
      ownerReceivingTurn: adjustedOwnerTurn,
    );
  }

  void incrementShares() {
    setTotalShares(
      state.totalShares + 1,
    );
  }

  void decrementShares() {
    setTotalShares(
      state.totalShares - 1,
    );
  }

  void setStartDate(DateTime value) {
    state = state.copyWith(
      startDate: DateTime(
        value.year,
        value.month,
        value.day,
      ),
    );
  }

  void clearStartDate() {
    state = state.copyWith(
      startDate: null,
    );
  }

  void setOwnerReceivingTurn(int value) {
    final int adjustedTurn = value
        .clamp(1, state.totalShares)
        .toInt();

    state = state.copyWith(
      ownerReceivingTurn: adjustedTurn,
    );
  }

  void setDescription(String value) {
    state = state.copyWith(
      description: value,
    );
  }

  void setConditions(String value) {
    state = state.copyWith(
      conditions: value,
    );
  }

  void replaceDraft(Jam3eteCreationDraft draft) {
    state = draft;
  }

  void resetDraft() {
    state = Jam3eteCreationDraft.initial();
  }
}