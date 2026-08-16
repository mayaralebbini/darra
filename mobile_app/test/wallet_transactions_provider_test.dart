import 'package:darra_app/features/wallet/domain/models/wallet_models.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_transactions_models.dart';
import 'package:darra_app/features/wallet/presentation/providers/wallet_transactions_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('walletTransactionsProvider', () {
    test('loads filter options and the first page', () async {
      final WalletTransactionFilterOptions options = _validFilterOptions();

      final WalletTransactionsPage page = WalletTransactionsPage(
        transactions: <WalletTransactionRecord>[
          _transaction(id: 'tx-1', occurredAt: DateTime(2026, 8, 16, 18)),
        ],
        hasMore: false,
      );

      final ProviderContainer container = ProviderContainer(
        overrides: [
          walletTransactionFilterOptionsLoaderProvider.overrideWithValue(
            () async => options,
          ),
          walletTransactionsPageLoaderProvider.overrideWithValue((
            WalletTransactionsQuery query,
          ) async {
            expect(query.isFirstPage, isTrue);
            expect(query.filters.hasActiveFilters, isFalse);
            expect(query.limit, WalletTransactionsPage.mob09PageSize);
            return page;
          }),
        ],
      );
      addTearDown(container.dispose);

      final WalletTransactionsViewState state = await container.read(
        walletTransactionsProvider.future,
      );

      expect(state.filters.hasActiveFilters, isFalse);
      expect(state.filterOptions, same(options));
      expect(state.transactions, hasLength(1));
      expect(state.transactions.single.transactionId, 'tx-1');
      expect(state.hasMore, isFalse);
      expect(state.nextCursor, isNull);
      expect(state.contentFailure, isNull);
      expect(state.paginationFailure, isNull);
    });

    test('applies filters and replaces the first page', () async {
      final List<WalletTransactionsQuery> queries = <WalletTransactionsQuery>[];

      final ProviderContainer container = ProviderContainer(
        overrides: [
          walletTransactionFilterOptionsLoaderProvider.overrideWithValue(
            () async => _validFilterOptions(),
          ),
          walletTransactionsPageLoaderProvider.overrideWithValue((
            WalletTransactionsQuery query,
          ) async {
            queries.add(query);

            if (query.filters.module ==
                WalletTransactionsModuleFilter.jam3ete) {
              return WalletTransactionsPage(
                transactions: <WalletTransactionRecord>[
                  _transaction(
                    id: 'jam3ete-1',
                    type: WalletTransactionType.jam3eteContribution,
                    sourceObjectId: 'association-001',
                    sourceDisplayName: 'Family Circle',
                    occurredAt: DateTime(2026, 8, 15, 12),
                  ),
                ],
                hasMore: false,
              );
            }

            return WalletTransactionsPage(
              transactions: <WalletTransactionRecord>[
                _transaction(
                  id: 'rental-1',
                  occurredAt: DateTime(2026, 8, 16, 12),
                ),
              ],
              hasMore: false,
            );
          }),
        ],
      );
      addTearDown(container.dispose);

      await container.read(walletTransactionsProvider.future);

      const WalletTransactionFilters filters = WalletTransactionFilters(
        module: WalletTransactionsModuleFilter.jam3ete,
      );

      await container
          .read(walletTransactionsProvider.notifier)
          .applyFilters(filters);

      final WalletTransactionsViewState state = container
          .read(walletTransactionsProvider)
          .requireValue;

      expect(queries, hasLength(2));
      expect(
        queries.last.filters.module,
        WalletTransactionsModuleFilter.jam3ete,
      );
      expect(state.filters.module, WalletTransactionsModuleFilter.jam3ete);
      expect(state.transactions.single.transactionId, 'jam3ete-1');
      expect(state.isRefreshing, isFalse);
      expect(state.contentFailure, isNull);
    });

    test(
      'loads the next cursor page and preserves newest-first order',
      () async {
        final ProviderContainer container = ProviderContainer(
          overrides: [
            walletTransactionFilterOptionsLoaderProvider.overrideWithValue(
              () async => _validFilterOptions(),
            ),
            walletTransactionsPageLoaderProvider.overrideWithValue((
              WalletTransactionsQuery query,
            ) async {
              if (query.cursor == null) {
                return WalletTransactionsPage(
                  transactions: <WalletTransactionRecord>[
                    _transaction(
                      id: 'tx-newer',
                      occurredAt: DateTime(2026, 8, 16, 18),
                    ),
                  ],
                  hasMore: true,
                  nextCursor: 'cursor-2',
                );
              }

              expect(query.cursor, 'cursor-2');

              return WalletTransactionsPage(
                transactions: <WalletTransactionRecord>[
                  _transaction(
                    id: 'tx-older',
                    occurredAt: DateTime(2026, 8, 15, 18),
                  ),
                ],
                hasMore: false,
              );
            }),
          ],
        );
        addTearDown(container.dispose);

        await container.read(walletTransactionsProvider.future);

        await container.read(walletTransactionsProvider.notifier).loadMore();

        final WalletTransactionsViewState state = container
            .read(walletTransactionsProvider)
            .requireValue;

        expect(
          state.transactions.map(
            (WalletTransactionRecord transaction) => transaction.transactionId,
          ),
          <String>['tx-newer', 'tx-older'],
        );
        expect(state.hasMore, isFalse);
        expect(state.nextCursor, isNull);
        expect(state.isLoadingMore, isFalse);
        expect(state.paginationFailure, isNull);
      },
    );

    test('keeps current items when loading the next page fails', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          walletTransactionFilterOptionsLoaderProvider.overrideWithValue(
            () async => _validFilterOptions(),
          ),
          walletTransactionsPageLoaderProvider.overrideWithValue((
            WalletTransactionsQuery query,
          ) async {
            if (query.cursor == null) {
              return WalletTransactionsPage(
                transactions: <WalletTransactionRecord>[
                  _transaction(
                    id: 'tx-1',
                    occurredAt: DateTime(2026, 8, 16, 18),
                  ),
                ],
                hasMore: true,
                nextCursor: 'cursor-2',
              );
            }

            throw WalletFailure.network();
          }),
        ],
      );
      addTearDown(container.dispose);

      await container.read(walletTransactionsProvider.future);

      await container.read(walletTransactionsProvider.notifier).loadMore();

      final WalletTransactionsViewState state = container
          .read(walletTransactionsProvider)
          .requireValue;

      expect(state.transactions, hasLength(1));
      expect(state.transactions.single.transactionId, 'tx-1');
      expect(state.hasMore, isTrue);
      expect(state.nextCursor, 'cursor-2');
      expect(state.paginationFailure?.type, WalletFailureType.network);
      expect(state.isLoadingMore, isFalse);
    });

    test(
      'refresh preserves existing items if the refresh request fails',
      () async {
        int requestCount = 0;

        final ProviderContainer container = ProviderContainer(
          overrides: [
            walletTransactionFilterOptionsLoaderProvider.overrideWithValue(
              () async => _validFilterOptions(),
            ),
            walletTransactionsPageLoaderProvider.overrideWithValue((
              WalletTransactionsQuery query,
            ) async {
              requestCount++;

              if (requestCount == 1) {
                return WalletTransactionsPage(
                  transactions: <WalletTransactionRecord>[
                    _transaction(
                      id: 'tx-1',
                      occurredAt: DateTime(2026, 8, 16, 18),
                    ),
                  ],
                  hasMore: false,
                );
              }

              throw WalletFailure.network();
            }),
          ],
        );
        addTearDown(container.dispose);

        await container.read(walletTransactionsProvider.future);

        await container.read(walletTransactionsProvider.notifier).refresh();

        final WalletTransactionsViewState state = container
            .read(walletTransactionsProvider)
            .requireValue;

        expect(state.transactions, hasLength(1));
        expect(state.transactions.single.transactionId, 'tx-1');
        expect(state.contentFailure?.type, WalletFailureType.network);
        expect(state.isRefreshing, isFalse);
      },
    );

    test('rejects inconsistent filter options', () async {
      const WalletTransactionFilterOptions invalidOptions =
          WalletTransactionFilterOptions(
            jam3eteSources: <WalletTransactionSourceOption>[
              WalletTransactionSourceOption(
                sourceObjectId: 'bad-source',
                module: WalletTransactionModule.rentals,
                displayName: 'Wrong Module',
              ),
            ],
            rentalSources: <WalletTransactionSourceOption>[],
          );

      final ProviderContainer container = ProviderContainer(
        overrides: [
          walletTransactionFilterOptionsLoaderProvider.overrideWithValue(
            () async => invalidOptions,
          ),
          walletTransactionsPageLoaderProvider.overrideWithValue(
            (WalletTransactionsQuery query) async =>
                const WalletTransactionsPage(
                  transactions: <WalletTransactionRecord>[],
                  hasMore: false,
                ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(walletTransactionsProvider.future),
        throwsA(
          isA<WalletFailure>().having(
            (WalletFailure failure) => failure.type,
            'type',
            WalletFailureType.inconsistentResponse,
          ),
        ),
      );
    });

    test('rejects duplicate transactions across cursor pages', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          walletTransactionFilterOptionsLoaderProvider.overrideWithValue(
            () async => _validFilterOptions(),
          ),
          walletTransactionsPageLoaderProvider.overrideWithValue((
            WalletTransactionsQuery query,
          ) async {
            if (query.cursor == null) {
              return WalletTransactionsPage(
                transactions: <WalletTransactionRecord>[
                  _transaction(
                    id: 'duplicate-id',
                    occurredAt: DateTime(2026, 8, 16, 18),
                  ),
                ],
                hasMore: true,
                nextCursor: 'cursor-2',
              );
            }

            return WalletTransactionsPage(
              transactions: <WalletTransactionRecord>[
                _transaction(
                  id: 'duplicate-id',
                  occurredAt: DateTime(2026, 8, 15, 18),
                ),
              ],
              hasMore: false,
            );
          }),
        ],
      );
      addTearDown(container.dispose);

      await container.read(walletTransactionsProvider.future);

      await container.read(walletTransactionsProvider.notifier).loadMore();

      final WalletTransactionsViewState state = container
          .read(walletTransactionsProvider)
          .requireValue;

      expect(state.transactions, hasLength(1));
      expect(
        state.paginationFailure?.type,
        WalletFailureType.inconsistentResponse,
      );
    });
  });
}

WalletTransactionFilterOptions _validFilterOptions() {
  return const WalletTransactionFilterOptions(
    jam3eteSources: <WalletTransactionSourceOption>[
      WalletTransactionSourceOption(
        sourceObjectId: 'association-001',
        module: WalletTransactionModule.jam3ete,
        displayName: 'Family Circle',
      ),
    ],
    rentalSources: <WalletTransactionSourceOption>[
      WalletTransactionSourceOption(
        sourceObjectId: 'rental-contract-001',
        module: WalletTransactionModule.rentals,
        displayName: 'Dabouq Apartment',
      ),
    ],
  );
}

WalletTransactionRecord _transaction({
  required String id,
  required DateTime occurredAt,
  WalletTransactionType type = WalletTransactionType.rentalReceived,
  WalletTransactionStatus status = WalletTransactionStatus.completed,
  String sourceObjectId = 'rental-contract-001',
  String sourceDisplayName = 'Dabouq Apartment',
}) {
  return WalletTransactionRecord(
    transactionId: id,
    type: type,
    status: status,
    title: type.displayLabel,
    sourceObjectId: sourceObjectId,
    sourceDisplayName: sourceDisplayName,
    canOpenSource: true,
    amount: 100,
    occurredAt: occurredAt,
  );
}
