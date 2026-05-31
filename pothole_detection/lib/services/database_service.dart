import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/anomaly.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  // ── SQLite (mobile/desktop) ──────────────────────────────────────────────
  Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'pothole_detection.db');
    final db = await openDatabase(path, version: 1, onCreate: _onCreate);
    _db = db;
    await insertMockAnomalies(force: false);
    return db;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE anomalies (
        id TEXT PRIMARY KEY,
        detection_type TEXT NOT NULL,
        confidence REAL NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        heading REAL,
        speed REAL,
        timestamp TEXT NOT NULL,
        worker_id TEXT,
        status TEXT DEFAULT 'pending',
        photo_path TEXT,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        severity TEXT DEFAULT 'low',
        area REAL,
        filename TEXT
      )
    ''');
    await db.execute('CREATE INDEX idx_location ON anomalies(latitude, longitude)');
    await db.execute('CREATE INDEX idx_timestamp ON anomalies(timestamp)');
    await db.execute('CREATE INDEX idx_status ON anomalies(status)');
  }

  // ── In-memory store (web) ────────────────────────────────────────────────
  final List<Anomaly> _webStore = [];
  bool _webStoreReady = false;

  void _ensureWebStore() {
    if (_webStoreReady) return;
    _webStoreReady = true;
    _webStore.addAll(_mockRows());
  }

  // ── Shared mock data ─────────────────────────────────────────────────────
  List<Anomaly> _mockRows() {
    final now = DateTime.now().toIso8601String();
    final h1 = DateTime.now().subtract(const Duration(hours: 1)).toIso8601String();
    final d1 = DateTime.now().subtract(const Duration(days: 1)).toIso8601String();
    final d2 = DateTime.now().subtract(const Duration(days: 2)).toIso8601String();

    return [
      Anomaly(id: 'pothole_sample_1', detectionType: 'pothole', confidence: 0.94, latitude: 33.6822, longitude: 73.0305, heading: 90.0, speed: 45.2, timestamp: now, createdAt: now, severity: SeverityLevel.high, area: 2.10, filename: 'pothole_kashmir_hwy.jpg'),
      Anomaly(id: 'pothole_sample_2', detectionType: 'pothole', confidence: 0.81, latitude: 33.6894, longitude: 73.0531, heading: 180.0, speed: 35.8, timestamp: h1, createdAt: h1, severity: SeverityLevel.medium, area: 1.15, filename: 'pothole_jinnah_ave.jpg', status: AnomalyStatus.inspected),
      Anomaly(id: 'pothole_sample_3', detectionType: 'pothole', confidence: 0.68, latitude: 33.7077, longitude: 73.0498, heading: 270.0, speed: 12.5, timestamp: d1, createdAt: d1, severity: SeverityLevel.low, area: 0.42, filename: 'pothole_centaurus_mall.jpg', status: AnomalyStatus.fixed),
      Anomaly(id: 'mock_fp_g11_1', detectionType: 'pothole', confidence: 0.89, latitude: 33.6685, longitude: 72.9962, heading: 120.0, speed: 15.4, timestamp: now, createdAt: now, severity: SeverityLevel.high, area: 1.45, filename: 'pothole_g11_1_alpha.jpg', status: AnomalyStatus.falsePositive),
      Anomaly(id: 'mock_fp_g11_2', detectionType: 'pothole', confidence: 0.76, latitude: 33.6702, longitude: 72.9984, heading: 240.0, speed: 8.2, timestamp: h1, createdAt: h1, severity: SeverityLevel.medium, area: 0.85, filename: 'pothole_g11_1_beta.jpg', status: AnomalyStatus.falsePositive),
      Anomaly(id: 'mock_fp_g11_3', detectionType: 'pothole', confidence: 0.62, latitude: 33.6672, longitude: 72.9991, heading: 45.0, speed: 22.1, timestamp: d2, createdAt: d2, severity: SeverityLevel.low, area: 0.32, filename: 'pothole_g11_1_gamma.jpg', status: AnomalyStatus.falsePositive),
      Anomaly(id: 'pothole_sample_7', detectionType: 'pothole', confidence: 0.91, latitude: 33.7214, longitude: 73.0815, heading: 30.0, speed: 50.0, timestamp: d2, createdAt: d2, severity: SeverityLevel.high, area: 1.85, filename: 'pothole_blue_area.jpg'),
      Anomaly(id: 'pothole_sample_8', detectionType: 'pothole', confidence: 0.72, latitude: 33.7297, longitude: 73.0622, heading: 210.0, speed: 40.5, timestamp: d2, createdAt: d2, severity: SeverityLevel.medium, area: 0.95, filename: 'pothole_e7_sector.jpg', status: AnomalyStatus.fixed),
    ];
  }

  // ── Public API ────────────────────────────────────────────────────────────

  Future<void> insertMockAnomalies({bool force = false}) async {
    if (kIsWeb) {
      _ensureWebStore();
      return;
    }
    final db = await database;
    if (!force) {
      final result = await db.rawQuery('SELECT COUNT(*) as count FROM anomalies');
      final count = Sqflite.firstIntValue(result) ?? 0;
      if (count > 0) return;
    }
    for (final a in _mockRows()) {
      await db.insert('anomalies', a.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  Future<void> insertAnomaly(Anomaly anomaly) async {
    if (kIsWeb) {
      _ensureWebStore();
      _webStore.removeWhere((a) => a.id == anomaly.id);
      _webStore.insert(0, anomaly);
      return;
    }
    final db = await database;
    await db.insert('anomalies', anomaly.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Anomaly>> getAllAnomalies({
    int? limit,
    int? offset,
    String? searchQuery,
    String? severityFilter,
    String? statusFilter,
  }) async {
    if (kIsWeb) {
      _ensureWebStore();
      var list = List<Anomaly>.from(_webStore);
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final q = searchQuery.toLowerCase();
        list = list.where((a) =>
            (a.filename ?? '').toLowerCase().contains(q) ||
            a.detectionType.toLowerCase().contains(q)).toList();
      }
      if (severityFilter != null && severityFilter != 'all') {
        list = list.where((a) => a.severity.label.toLowerCase() == severityFilter).toList();
      }
      if (statusFilter != null && statusFilter != 'all') {
        list = list.where((a) => a.status.dbValue == statusFilter).toList();
      }
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      final start = offset ?? 0;
      final end = limit != null ? (start + limit).clamp(0, list.length) : list.length;
      return list.sublist(start.clamp(0, list.length), end);
    }

    final db = await database;
    final where = <String>[];
    final args = <dynamic>[];
    if (searchQuery != null && searchQuery.isNotEmpty) {
      where.add('(filename LIKE ? OR detection_type LIKE ?)');
      args.addAll(['%$searchQuery%', '%$searchQuery%']);
    }
    if (severityFilter != null && severityFilter != 'all') {
      where.add('severity = ?');
      args.add(severityFilter);
    }
    if (statusFilter != null && statusFilter != 'all') {
      where.add('status = ?');
      args.add(statusFilter);
    }
    final rows = await db.query(
      'anomalies',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'created_at DESC',
      limit: limit,
      offset: offset,
    );
    return rows.map(Anomaly.fromMap).toList();
  }

  Future<int> getAnomalyCount({String? searchQuery, String? severityFilter}) async {
    if (kIsWeb) {
      _ensureWebStore();
      var list = List<Anomaly>.from(_webStore);
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final q = searchQuery.toLowerCase();
        list = list.where((a) => (a.filename ?? '').toLowerCase().contains(q)).toList();
      }
      if (severityFilter != null && severityFilter != 'all') {
        list = list.where((a) => a.severity.label.toLowerCase() == severityFilter).toList();
      }
      return list.length;
    }

    final db = await database;
    final where = <String>[];
    final args = <dynamic>[];
    if (searchQuery != null && searchQuery.isNotEmpty) {
      where.add('filename LIKE ?');
      args.add('%$searchQuery%');
    }
    if (severityFilter != null && severityFilter != 'all') {
      where.add('severity = ?');
      args.add(severityFilter);
    }
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM anomalies'
      '${where.isEmpty ? '' : ' WHERE ${where.join(' AND ')}'}',
      args.isEmpty ? null : args,
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<void> updateAnomalyStatus(String id, AnomalyStatus status) async {
    if (kIsWeb) {
      _ensureWebStore();
      final idx = _webStore.indexWhere((a) => a.id == id);
      if (idx != -1) _webStore[idx] = _webStore[idx].copyWith(status: status);
      return;
    }
    final db = await database;
    await db.update('anomalies', {'status': status.dbValue}, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteAnomaly(String id) async {
    if (kIsWeb) {
      _ensureWebStore();
      _webStore.removeWhere((a) => a.id == id);
      return;
    }
    final db = await database;
    await db.delete('anomalies', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteAnomalies(List<String> ids) async {
    if (kIsWeb) {
      _ensureWebStore();
      _webStore.removeWhere((a) => ids.contains(a.id));
      return;
    }
    final db = await database;
    final placeholders = ids.map((_) => '?').join(',');
    await db.delete('anomalies', where: 'id IN ($placeholders)', whereArgs: ids);
  }

  Future<void> clearAll() async {
    if (kIsWeb) {
      _ensureWebStore();
      _webStore.clear();
      return;
    }
    final db = await database;
    await db.delete('anomalies');
  }

  Future<Map<String, int>> getSeverityCounts() async {
    if (kIsWeb) {
      _ensureWebStore();
      final counts = <String, int>{};
      for (final a in _webStore) {
        final key = a.severity.label.toLowerCase();
        counts[key] = (counts[key] ?? 0) + 1;
      }
      return counts;
    }
    final db = await database;
    final result = await db.rawQuery(
      'SELECT severity, COUNT(*) as count FROM anomalies GROUP BY severity',
    );
    final counts = <String, int>{};
    for (final row in result) {
      counts[row['severity'] as String] = row['count'] as int;
    }
    return counts;
  }

  Future<int> getDatabaseSizeBytes() async {
    if (kIsWeb) return 0;
    try {
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, 'pothole_detection.db');
      final file = await openDatabase(path);
      final result = await file.rawQuery('PRAGMA page_count');
      final pageCount = Sqflite.firstIntValue(result) ?? 0;
      final pageSize = await file.rawQuery('PRAGMA page_size');
      final ps = Sqflite.firstIntValue(pageSize) ?? 4096;
      return pageCount * ps;
    } catch (_) {
      return 0;
    }
  }
}
