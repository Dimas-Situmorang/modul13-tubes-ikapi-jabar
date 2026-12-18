import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/app_user.dart';
import '../models/book.dart';
import '../models/loan.dart';
import '../models/publisher.dart';

class LocalDb {
  Database? _db;
  Future<Database> get database async => _db ??= await _open();
  Future<Database> _open() async => openDatabase(
    p.join(await getDatabasesPath(), 'ppbl_catalog.db'),
    version: 1,
    onCreate: (db, version) async {
      await db.execute(
        'CREATE TABLE session (id INTEGER PRIMARY KEY CHECK (id=1), token TEXT NOT NULL, user_json TEXT NOT NULL)',
      );
      await db.execute(
        'CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
      );
      await db.execute(
        'CREATE TABLE books (id INTEGER PRIMARY KEY, data TEXT NOT NULL)',
      );
      await db.execute(
        'CREATE TABLE loans (id INTEGER PRIMARY KEY, data TEXT NOT NULL)',
      );
      await db.execute(
        'CREATE TABLE publishers (id INTEGER PRIMARY KEY, data TEXT NOT NULL)',
      );
      await db.execute(
        'CREATE TABLE sync_queue (id INTEGER PRIMARY KEY AUTOINCREMENT, entity TEXT NOT NULL, action TEXT NOT NULL, payload TEXT NOT NULL, created_at TEXT NOT NULL)',
      );
    },
  );
  Future<void> saveSession(String token, AppUser user) async {
    final db = await database;
    await db.insert('session', {
      'id': 1,
      'token': token,
      'user_json': jsonEncode(user.toMap()),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Map<String, Object?>?> readSession() async {
    final rows = await (await database).query('session', where: 'id=1');
    return rows.isEmpty ? null : rows.first;
  }

  Future<void> clearSession() async {
    await (await database).delete('session', where: 'id=1');
  }

  Future<void> setSetting(String key, String value) async {
    await (await database).insert('settings', {
      'key': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<String?> getSetting(String key) async {
    final rows = await (await database).query(
      'settings',
      where: 'key=?',
      whereArgs: [key],
    );
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  Future<void> saveBooks(List<Book> items) async {
    final db = await database;
    final batch = db.batch();
    batch.delete('books');
    for (final item in items) {
      batch.insert('books', {
        'id': item.id,
        'data': jsonEncode(item.toMap()),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
    await setSetting('last_sync', DateTime.now().toIso8601String());
  }

  Future<List<Book>> readBooks() async =>
      (await (await database).query('books', orderBy: 'id DESC'))
          .map(
            (r) => Book.fromMap(
              Map<String, dynamic>.from(jsonDecode(r['data'] as String) as Map),
            ),
          )
          .toList();
  Future<void> saveLoans(List<Loan> items) async {
    final db = await database;
    final batch = db.batch();
    batch.delete('loans');
    for (final item in items) {
      batch.insert('loans', {
        'id': item.id,
        'data': jsonEncode(item.toMap()),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
    await setSetting('last_sync', DateTime.now().toIso8601String());
  }

  Future<List<Loan>> readLoans() async =>
      (await (await database).query('loans', orderBy: 'id DESC'))
          .map(
            (r) => Loan.fromMap(
              Map<String, dynamic>.from(jsonDecode(r['data'] as String) as Map),
            ),
          )
          .toList();
  Future<void> savePublishers(List<Publisher> items) async {
    final db = await database;
    final batch = db.batch();
    batch.delete('publishers');
    for (final item in items) {
      batch.insert('publishers', {
        'id': item.id,
        'data': jsonEncode(item.toMap()),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
    await setSetting('last_sync', DateTime.now().toIso8601String());
  }

  Future<List<Publisher>> readPublishers() async =>
      (await (await database).query('publishers', orderBy: 'id DESC'))
          .map(
            (r) => Publisher.fromMap(
              Map<String, dynamic>.from(jsonDecode(r['data'] as String) as Map),
            ),
          )
          .toList();
}
