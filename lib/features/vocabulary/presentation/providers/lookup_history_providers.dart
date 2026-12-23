import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/features/vocabulary/data/repositories/lookup_history_repository.dart';
import 'package:mekuru/main.dart';

final lookupHistoryRepositoryProvider = Provider<LookupHistoryRepository>(
  (ref) => LookupHistoryRepository(ref.watch(databaseProvider)),
);

/// Whether any word was looked up. Cheap, for deciding what to show.
final hasLookupHistoryProvider = StreamProvider.autoDispose<bool>(
  (ref) => ref.watch(lookupHistoryRepositoryProvider).watchHasWords(),
);

/// What the history list shows. Forgotten when the Vocabulary tab goes.
final lookupHistoryFilterProvider =
    StateProvider.autoDispose<({String query, LookupHistorySort sort})>(
      (ref) => (query: '', sort: LookupHistorySort.recent),
    );

/// The looked-up words [lookupHistoryFilterProvider] asks for.
final lookupHistoryProvider = StreamProvider.autoDispose<List<LookedUpWord>>((
  ref,
) {
  final (:query, :sort) = ref.watch(lookupHistoryFilterProvider);
  return ref
      .watch(lookupHistoryRepositoryProvider)
      .watch(query: query, sort: sort);
});
