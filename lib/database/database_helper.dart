import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:contact_app/models/user.dart';
import 'package:contact_app/models/contact.dart';
import 'package:contact_app/utils/constants.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  // Getter untuk database
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB(AppConstants.dbName);
    return _database!;
  }

  // Inisialisasi database
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: AppConstants.dbVersion, // UPDATE VERSION
      onCreate: _createDB,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE contacts ADD COLUMN whatsapp TEXT');
        }
      },
    );
  }

  // Membuat tabel
  Future _createDB(Database db, int version) async {
    // Tabel users
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        fullName TEXT NOT NULL
      )
    ''');

    // Tabel contacts - UPDATE SCHEMA
    await db.execute('''
      CREATE TABLE contacts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT NOT NULL,
        email TEXT NOT NULL,
        whatsapp TEXT,
        address TEXT,
        notes TEXT
      )
    ''');

    // Insert default user untuk testing
    await db.insert('users', {
      'username': 'admin',
      'password': 'admin123',
      'fullName': 'Administrator',
    });
  }

  // === USER OPERATIONS ===

  // Create user
  Future<int> createUser(User user) async {
    final db = await database;
    return await db.insert('users', user.toMap());
  }

  // Get user by username
  Future<User?> getUserByUsername(String username) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username],
    );

    if (maps.isEmpty) return null;
    return User.fromMap(maps.first);
  }

  // === CONTACT OPERATIONS (CRUD) ===

  // CREATE - Tambah kontak
  Future<int> createContact(Contact contact) async {
    final db = await database;
    return await db.insert('contacts', contact.toMap());
  }

  // READ - Ambil semua kontak
  Future<List<Contact>> getAllContacts() async {
    final db = await database;
    final maps = await db.query('contacts', orderBy: 'name ASC');
    return maps.map((map) => Contact.fromMap(map)).toList();
  }

  // READ - Ambil kontak berdasarkan ID
  Future<Contact?> getContactById(int id) async {
    final db = await database;
    final maps = await db.query(
      'contacts',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return Contact.fromMap(maps.first);
  }

  // UPDATE - Update kontak
  Future<int> updateContact(Contact contact) async {
    final db = await database;
    return await db.update(
      'contacts',
      contact.toMap(),
      where: 'id = ?',
      whereArgs: [contact.id],
    );
  }

  // DELETE - Hapus kontak
  Future<int> deleteContact(int id) async {
    final db = await database;
    return await db.delete(
      'contacts',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Search contacts
  Future<List<Contact>> searchContacts(String query) async {
    final db = await database;
    final maps = await db.query(
      'contacts',
      where: 'name LIKE ? OR phone LIKE ? OR email LIKE ? OR whatsapp LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%', '%$query%'],
    );
    return maps.map((map) => Contact.fromMap(map)).toList();
  }

  // Close database
  Future close() async {
    final db = await database;
    db.close();
  }
}
