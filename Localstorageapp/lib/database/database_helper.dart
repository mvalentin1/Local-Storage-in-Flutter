import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/post.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'posts_database.db');
    
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE posts(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        author TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
  }

  // CREATE: Insert a new post
  Future<int> insertPost(Post post) async {
    Database db = await database;
    return await db.insert('posts', post.toMap());
  }

  // READ: Get all posts
  Future<List<Post>> getAllPosts() async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'posts',
      orderBy: 'created_at DESC',
    );
    
    return List.generate(maps.length, (i) {
      return Post.fromMap(maps[i]);
    });
  }

  // READ: Get a single post by ID
  Future<Post?> getPostById(int id) async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'posts',
      where: 'id = ?',
      whereArgs: [id],
    );
    
    if (maps.isNotEmpty) {
      return Post.fromMap(maps.first);
    }
    return null;
  }

  // UPDATE: Update an existing post
  Future<int> updatePost(Post post) async {
    Database db = await database;
    return await db.update(
      'posts',
      post.toMap(),
      where: 'id = ?',
      whereArgs: [post.id],
    );
  }

  // DELETE: Delete a post by ID
  Future<int> deletePost(int id) async {
    Database db = await database;
    return await db.delete(
      'posts',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // DELETE: Delete all posts
  Future<int> deleteAllPosts() async {
    Database db = await database;
    return await db.delete('posts');
  }

  // SEARCH: Search posts by title or content
  Future<List<Post>> searchPosts(String query) async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'posts',
      where: 'title LIKE ? OR content LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'created_at DESC',
    );
    
    return List.generate(maps.length, (i) {
      return Post.fromMap(maps[i]);
    });
  }
}