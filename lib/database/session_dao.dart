import 'package:sqflite/sqflite.dart';

import '../models/charging_session.dart';
import '../utils/constants.dart';
import 'database_helper.dart';

class SessionDao {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insert(ChargingSession session) async {
    final db = await _dbHelper.database;
    return await db.insert('charging_sessions', session.toMap());
  }

  Future<int> update(ChargingSession session) async {
    final db = await _dbHelper.database;
    return await db.update(
      'charging_sessions',
      session.toMap(),
      where: 'id = ?',
      whereArgs: [session.id],
    );
  }

  Future<int> completeSession(int sessionId, double fee, {String? notes}) async {
    final db = await _dbHelper.database;
    return await db.update(
      'charging_sessions',
      {
        'pick_up_at': DateTime.now().toIso8601String(),
        'fee': fee,
        'status': sessionStatusCompleted,
        'notes': notes,
      },
      where: 'id = ?',
      whereArgs: [sessionId],
    );
  }

  Future<ChargingSession?> getById(int id) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('''
      SELECT cs.*, c.name as customer_name, c.phone as customer_phone,
             c.device_type as customer_device_type
      FROM charging_sessions cs
      JOIN customers c ON cs.customer_id = c.id
      WHERE cs.id = ?
    ''', [id]);
    if (result.isEmpty) return null;
    return ChargingSession.fromMap(result.first);
  }

  Future<ChargingSession?> getActiveSessionForCustomer(int customerId) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('''
      SELECT cs.*, c.name as customer_name, c.phone as customer_phone,
             c.device_type as customer_device_type
      FROM charging_sessions cs
      JOIN customers c ON cs.customer_id = c.id
      WHERE cs.customer_id = ? AND cs.status = ?
      ORDER BY cs.drop_off_at DESC
      LIMIT 1
    ''', [customerId, sessionStatusCharging]);
    if (result.isEmpty) return null;
    return ChargingSession.fromMap(result.first);
  }

  Future<List<ChargingSession>> getAll({String? status, int? limit}) async {
    final db = await _dbHelper.database;
    String query = '''
      SELECT cs.*, c.name as customer_name, c.phone as customer_phone,
             c.device_type as customer_device_type
      FROM charging_sessions cs
      JOIN customers c ON cs.customer_id = c.id
    ''';
    final args = <dynamic>[];
    if (status != null) {
      query += ' WHERE cs.status = ?';
      args.add(status);
    }
    query += ' ORDER BY cs.drop_off_at DESC';
    if (limit != null) {
      query += ' LIMIT ?';
      args.add(limit);
    }
    final result = await db.rawQuery(query, args);
    return result.map((map) => ChargingSession.fromMap(map)).toList();
  }

  Future<List<ChargingSession>> getByCustomerId(int customerId) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('''
      SELECT cs.*, c.name as customer_name, c.phone as customer_phone,
             c.device_type as customer_device_type
      FROM charging_sessions cs
      JOIN customers c ON cs.customer_id = c.id
      WHERE cs.customer_id = ?
      ORDER BY cs.drop_off_at DESC
    ''', [customerId]);
    return result.map((map) => ChargingSession.fromMap(map)).toList();
  }

  Future<List<ChargingSession>> getByDateRange(
    DateTime start,
    DateTime end, {
    String? status,
  }) async {
    final db = await _dbHelper.database;
    String query = '''
      SELECT cs.*, c.name as customer_name, c.phone as customer_phone,
             c.device_type as customer_device_type
      FROM charging_sessions cs
      JOIN customers c ON cs.customer_id = c.id
      WHERE cs.drop_off_at >= ? AND cs.drop_off_at <= ?
    ''';
    final args = <dynamic>[start.toIso8601String(), end.toIso8601String()];
    if (status != null) {
      query += ' AND cs.status = ?';
      args.add(status);
    }
    query += ' ORDER BY cs.drop_off_at DESC';
    final result = await db.rawQuery(query, args);
    return result.map((map) => ChargingSession.fromMap(map)).toList();
  }

  // Dashboard queries
  Future<int> getActiveCount() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM charging_sessions WHERE status = ?',
      [sessionStatusCharging],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> getCompletedCountForDate(DateTime date) async {
    final db = await _dbHelper.database;
    final dayStart = DateTime(date.year, date.month, date.day);
    final dayEnd = dayStart.add(const Duration(days: 1));
    final result = await db.rawQuery(
      '''SELECT COUNT(*) as count FROM charging_sessions
         WHERE status = ? AND pick_up_at >= ? AND pick_up_at < ?''',
      [sessionStatusCompleted, dayStart.toIso8601String(), dayEnd.toIso8601String()],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<double> getRevenueForDate(DateTime date) async {
    final db = await _dbHelper.database;
    final dayStart = DateTime(date.year, date.month, date.day);
    final dayEnd = dayStart.add(const Duration(days: 1));
    final result = await db.rawQuery(
      '''SELECT COALESCE(SUM(fee), 0) as total FROM charging_sessions
         WHERE status = ? AND pick_up_at >= ? AND pick_up_at < ?''',
      [sessionStatusCompleted, dayStart.toIso8601String(), dayEnd.toIso8601String()],
    );
    return (result.first['total'] as num).toDouble();
  }

  Future<double> getRevenueForDateRange(DateTime start, DateTime end) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      '''SELECT COALESCE(SUM(fee), 0) as total FROM charging_sessions
         WHERE status = ? AND pick_up_at >= ? AND pick_up_at < ?''',
      [sessionStatusCompleted, start.toIso8601String(), end.toIso8601String()],
    );
    return (result.first['total'] as num).toDouble();
  }

  Future<List<Map<String, dynamic>>> getDailyRevenueForWeek(DateTime weekStart) async {
    final db = await _dbHelper.database;
    final weekEnd = weekStart.add(const Duration(days: 7));
    return await db.rawQuery('''
      SELECT DATE(pick_up_at) as date,
             COALESCE(SUM(fee), 0) as revenue,
             COUNT(*) as count
      FROM charging_sessions
      WHERE status = ? AND pick_up_at >= ? AND pick_up_at < ?
      GROUP BY DATE(pick_up_at)
      ORDER BY date ASC
    ''', [sessionStatusCompleted, weekStart.toIso8601String(), weekEnd.toIso8601String()]);
  }

  Future<List<Map<String, dynamic>>> getHourlyDropOffCounts() async {
    final db = await _dbHelper.database;
    return await db.rawQuery('''
      SELECT CAST(strftime('%H', drop_off_at) AS INTEGER) as hour,
             COUNT(*) as count
      FROM charging_sessions
      GROUP BY hour
      ORDER BY hour ASC
    ''');
  }
}
