import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class MessagesDB {
  static const _databaseName = "messages.db";
  static const _databaseVersion = 1;

  static const String messagesTable = 'messages';

  MessagesDB._privateConstructor();
  static final MessagesDB instance = MessagesDB._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  _initDatabase() async {
    final dbPath = await getDatabasesPath();
    String path = join(dbPath, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $messagesTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        role TEXT NOT NULL,        -- 'user' or 'model'
        parts TEXT NOT NULL,       -- JSON stringified list: [{"text": "..."}]
        createdAt INTEGER NOT NULL -- epoch ms
      )
    ''');
  }

  // ---------------------------
  // Messages CRUD functions
  // ---------------------------

  /// Insert a message.
  /// parts should be a List<Map<String,dynamic>> like: [{"text":"..."}]
  Future<int> insertMessage({
    required String role,
    required List<Map<String, dynamic>> parts,
    int? createdAt,
  }) async {
    final db = await instance.database;
    final now = createdAt ?? DateTime.now().millisecondsSinceEpoch;
    final partsJson = jsonEncode(parts);
    return await db.insert(messagesTable, {
      'role': role,
      'parts': partsJson,
      'createdAt': now,
    });
  }

  /// Get all messages (ordered by id ascending)
  Future<List<Map<String, dynamic>>> getAllMessages() async {
    final db = await instance.database;
    final rows = await db.query(messagesTable, orderBy: 'id ASC');
    return rows.map((r) {
      return {
        'id': r['id'],
        'role': r['role'],
        'parts': jsonDecode(r['parts'] as String),
        'createdAt': r['createdAt'],
      };
    }).toList();
  }

  /// Get last N messages for context, returned oldest -> newest
  Future<List<Map<String, dynamic>>> getMessagesForContext({
    int limit = 50,
  }) async {
    final db = await instance.database;
    final rows = await db.query(
      messagesTable,
      orderBy: 'id DESC',
      limit: limit,
    );
    final list = rows.reversed.map((r) {
      return {
        'role': r['role'],
        'parts': jsonDecode(r['parts'] as String),
        'createdAt': r['createdAt'],
      };
    }).toList();
    return list;
  }

  /// Return messages in the AI payload format you want:
  /// [ { "role": "user", "parts":[{"text":"..."}] }, { "role":"model", "parts":[...]} ]
  Future<List<Map<String, dynamic>>> getMessagesAsPayload({
    int limit = 50,
  }) async {
    final msgs = await getMessagesForContext(limit: limit);
    return msgs.map((m) {
      return {'role': m['role'], 'parts': m['parts']};
    }).toList();
  }

  /// Delete a specific message by id
  Future<int> deleteMessage(int id) async {
    final db = await instance.database;
    return await db.delete(messagesTable, where: 'id = ?', whereArgs: [id]);
  }

  /// Clear all messages
  Future<int> clearAllMessages() async {
    final db = await instance.database;
    return await db.delete(messagesTable);
  }
}
