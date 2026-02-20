import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/question.dart';
import '../models/response.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'faith_compass.db');

    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  /*
    Database database = await openDatabase(
      path,
      version: 2, // New version
      onCreate: (Database db, int version) async {
        // Initial table creation for version 1
        await db.execute('CREATE TABLE items (id INTEGER PRIMARY KEY, name TEXT)');
      },
      onUpgrade: (Database db, int oldVersion, int newVersion) async {
        // Handle migrations based on oldVersion and newVersion
        if (oldVersion == 1 && newVersion == 2) {
          await db.execute('ALTER TABLE items ADD COLUMN description TEXT');
        }
      },
    );
*/

  Future<void> _onCreate(Database db, int version) async {
    // Create questions table
    await db.execute('''
      CREATE TABLE questions(
        id TEXT PRIMARY KEY,
        content TEXT NOT NULL,
        language TEXT NOT NULL,
        inputMethod TEXT NOT NULL,
        createdAt INTEGER NOT NULL,
        processedAt INTEGER
      )
    ''');

    // Create advice history items table
    await db.execute('''
        CREATE TABLE advice_history_items (
        id TEXT PRIMARY KEY,
        questionId TEXT NOT NULL,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        language TEXT NOT NULL,
        createdAt INTEGER NOT NULL,
        generationTimeMs INTEGER NOT NULL,
        theologicallyReviewed INTEGER NOT NULL
        )
        ''');

    // Create biblical citations table
    await db.execute('''
      CREATE TABLE biblical_citations(
        id TEXT PRIMARY KEY,
        adviceId TEXT NOT NULL,
        biblicalTextId TEXT NOT NULL,
        book TEXT NOT NULL,
        chapter INTEGER NOT NULL,
        verse INTEGER NOT NULL,
        contentExcerpt TEXT NOT NULL
      )
    ''');

    // Create theological citations table
    await db.execute('''
      CREATE TABLE theological_citations(
        id TEXT PRIMARY KEY,
        adviceId TEXT NOT NULL,
        theologicalWorkId TEXT NOT NULL,
        workTitle TEXT NOT NULL,
        author TEXT NOT NULL,
        section TEXT NOT NULL,
        contentExcerpt TEXT NOT NULL
      )
    ''');

    // Create indexes
    await db.execute(
      'CREATE INDEX idx_advice_history_created_at ON advice_history_items(createdAt DESC)',
    );
  }

  // Question methods
  Future<int> insertQuestion(Question question) async {
    final db = await database;
    return await db.insert('questions', question.toMap());
  }

  Future<List<Question>> getQuestions() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('questions');
    return List.generate(maps.length, (i) {
      return Question.fromMap(maps[i]);
    });
  }

  Future<int> deleteQuestion(String id) async {
    final db = await database;
    return await db.delete('questions', where: 'id = ?', whereArgs: [id]);
  }

  // AdviceHistoryItem methods
  Future<int> insertAdviceHistoryItem(Response item) async {
    final db = await database;

    return await db.insert('advice_history_items', item.toMap());
  }

  Future<List<Response>> getAdviceHistoryItems() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'advice_history_items',
      orderBy: 'createdAt DESC',
    );

    return List.generate(maps.length, (i) {
      final map = maps[i];
      return Response.fromMap(map);
    });
  }

  Future<Response?> getAdviceHistoryItem(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'advice_history_items',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) {
      return null;
    }

    final map = maps.first;
    return Response.fromMap(map);
  }

  Future<int> deleteAdviceHistoryItem(String id) async {
    final db = await database;
    return await db.delete(
      'advice_history_items',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteAllAdviceHistoryItems() async {
    final db = await database;
    return await db.delete('advice_history_items');
  }

  // Close database
  Future<void> close() async {
    final db = await database;
    db.close();
  }
}
