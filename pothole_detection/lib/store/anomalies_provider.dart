import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/anomaly.dart';
import '../services/database_service.dart';

final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService();
});

class AnomaliesNotifier extends StateNotifier<AsyncValue<List<Anomaly>>> {
  final DatabaseService _db;

  AnomaliesNotifier(this._db) : super(const AsyncValue.loading()) {
    loadAnomalies();
  }

  Future<void> loadAnomalies({
    String? searchQuery,
    String? severityFilter,
    int page = 0,
    int pageSize = 10,
  }) async {
    state = const AsyncValue.loading();
    try {
      final anomalies = await _db.getAllAnomalies(
        searchQuery: searchQuery,
        severityFilter: severityFilter,
        limit: pageSize,
        offset: page * pageSize,
      );
      state = AsyncValue.data(anomalies);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addAnomaly(Anomaly anomaly) async {
    await _db.insertAnomaly(anomaly);
    await loadAnomalies();
  }

  Future<void> markAsFixed(String id) async {
    await _db.updateAnomalyStatus(id, AnomalyStatus.fixed);
    final current = state.valueOrNull ?? [];
    state = AsyncValue.data(
      current
          .map((a) => a.id == id ? a.copyWith(status: AnomalyStatus.fixed) : a)
          .toList(),
    );
  }

  Future<void> deleteAnomaly(String id) async {
    await _db.deleteAnomaly(id);
    final current = state.valueOrNull ?? [];
    state = AsyncValue.data(current.where((a) => a.id != id).toList());
  }

  Future<void> deleteAnomalies(List<String> ids) async {
    await _db.deleteAnomalies(ids);
    final current = state.valueOrNull ?? [];
    state =
        AsyncValue.data(current.where((a) => !ids.contains(a.id)).toList());
  }

  Future<void> clearAll() async {
    await _db.clearAll();
    state = const AsyncValue.data([]);
  }
}

final anomaliesProvider =
    StateNotifierProvider<AnomaliesNotifier, AsyncValue<List<Anomaly>>>(
  (ref) => AnomaliesNotifier(ref.watch(databaseServiceProvider)),
);

final anomalyCountProvider = FutureProvider<int>((ref) async {
  final db = ref.watch(databaseServiceProvider);
  return db.getAnomalyCount();
});

final severityCountsProvider =
    FutureProvider<Map<String, int>>((ref) async {
  final db = ref.watch(databaseServiceProvider);
  return db.getSeverityCounts();
});

final allMapAnomaliesProvider =
    FutureProvider<List<Anomaly>>((ref) async {
  final db = ref.watch(databaseServiceProvider);
  return db.getAllAnomalies();
});
