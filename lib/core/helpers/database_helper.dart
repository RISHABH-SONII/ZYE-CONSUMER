import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();

  static Database? _database;

  DatabaseHelper._internal();

  factory DatabaseHelper() => _instance;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'user_data.db');
    return await openDatabase(
      path,
      version: 3, // bumped version because we added auth table
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        phone_number TEXT UNIQUE NOT NULL,
        name TEXT,
        email TEXT,
        address TEXT,
        gender TEXT,
        emergency_contact_name TEXT,
        emergency_contact_number TEXT,
        referral_code TEXT,
        accept_terms INTEGER DEFAULT 0,
        accept_notifications INTEGER DEFAULT 0,
        language TEXT,
        city TEXT,
        state TEXT,
        pin_code TEXT,
        country TEXT,
        registration_code TEXT,
        created_at TEXT,
        is_synced INTEGER DEFAULT 0   -- NEW
      )
    ''');

    await db.execute('''
      CREATE TABLE saved_addresses(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        address TEXT NOT NULL,
        city TEXT NOT NULL,
        state TEXT NOT NULL,
        pin_code TEXT NOT NULL,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    await db.execute('''
      CREATE TABLE auth(
        token TEXT PRIMARY KEY
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
  print('Upgrading database from version $oldVersion to $newVersion');

    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE saved_addresses(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          type TEXT NOT NULL,
          address TEXT NOT NULL,
          city TEXT NOT NULL,
          state TEXT NOT NULL,
          pin_code TEXT NOT NULL,
          created_at TEXT DEFAULT CURRENT_TIMESTAMP
        )
      ''');
    }
    if (oldVersion < 3) {
    // Add new columns for version 3
      try {
        await db.execute('ALTER TABLE users ADD COLUMN emergency_contact_name TEXT');
        print('Added emergency_contact_name column');
      } catch (e) {
        print('emergency_contact_name column may already exist: $e');
      }
      
      try {
        await db.execute('ALTER TABLE users ADD COLUMN emergency_contact_number TEXT');
        print('Added emergency_contact_number column');
      } catch (e) {
        print('emergency_contact_number column may already exist: $e');
      }
      
      try {
        await db.execute('ALTER TABLE users ADD COLUMN referral_code TEXT');
        print('Added referral_code column');
      } catch (e) {
        print('referral_code column may already exist: $e');
      }
      
      try {
        await db.execute('ALTER TABLE users ADD COLUMN accept_terms INTEGER DEFAULT 0');
        print('Added accept_terms column');
      } catch (e) {
        print('accept_terms column may already exist: $e');
      }
      
      try {
        await db.execute('ALTER TABLE users ADD COLUMN accept_notifications INTEGER DEFAULT 0');
        print('Added accept_notifications column');
      } catch (e) {
        print('accept_notifications column may already exist: $e');
      }
      await db.execute('''
        CREATE TABLE auth(
          token TEXT PRIMARY KEY
        )
      ''');
    }
    if (oldVersion < 4) { // bump version to 4
      await db.execute('ALTER TABLE users ADD COLUMN is_synced INTEGER DEFAULT 0');
    }
  }

  // ---------------- Users ----------------

   // Method to reset database if migration fails
  Future<void> resetDatabase() async {
    String path = join(await getDatabasesPath(), 'user_data.db');
    
    // Close existing database
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
    
    // Delete the database file
    await deleteDatabase(path);
    print('Database reset completed');
    
    // Reinitialize with new schema
    _database = await _initDatabase();
  }

  Future<bool> _checkColumnExists(Database db, String tableName, String columnName) async {
    try {
      final result = await db.rawQuery("PRAGMA table_info($tableName)");
      for (var column in result) {
        if (column['name'] == columnName) {
          return true;
        }
      }
      return false;
    } catch (e) {
      print('Error checking column existence: $e');
      return false;
    }
  }

  Future<void> _ensureSchemaIsUpToDate() async {

    final db = await database;
    
     // Check if new columns exist, if not add them
    if (!await _checkColumnExists(db, 'users', 'emergency_contact_name')) {
      await db.execute('ALTER TABLE users ADD COLUMN emergency_contact_name TEXT');
      print('Added missing emergency_contact_name column');
    }
    
    if (!await _checkColumnExists(db, 'users', 'emergency_contact_number')) {
      await db.execute('ALTER TABLE users ADD COLUMN emergency_contact_number TEXT');
      print('Added missing emergency_contact_number column');
    }
    
    if (!await _checkColumnExists(db, 'users', 'referral_code')) {
      await db.execute('ALTER TABLE users ADD COLUMN referral_code TEXT');
      print('Added missing referral_code column');
    }
    
    if (!await _checkColumnExists(db, 'users', 'accept_terms')) {
      await db.execute('ALTER TABLE users ADD COLUMN accept_terms INTEGER DEFAULT 0');
      print('Added missing accept_terms column');
    }
    
    if (!await _checkColumnExists(db, 'users', 'accept_notifications')) {
      await db.execute('ALTER TABLE users ADD COLUMN accept_notifications INTEGER DEFAULT 0');
      print('Added missing accept_notifications column');
    }
  }

  Future<int> insertUser(Map<String, dynamic> userData) async {
    try {
      await _ensureSchemaIsUpToDate(); // Ensure schema is correct before inserting
      final db = await database;
      return await db.insert(
        'users',
        userData,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      print('Error inserting user data: $e');
      // If insertion fails due to schema issues, try to reset database
      if (e.toString().contains('no column named')) {
        print('Schema mismatch detected, resetting database...');
        await resetDatabase();
        final db = await database;
        return await db.insert(
          'users',
          userData,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      rethrow; // Re-throw if it's not a schema issue
    }
  }

  Future<Map<String, dynamic>?> getUserByPhone(String phoneNumber) async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query(
      'users',
      where: 'phone_number = ?',
      whereArgs: [phoneNumber],
    );
    return result.isNotEmpty ? result.first : null;
  }

  Future<int> updateUser(
      String phoneNumber, Map<String, dynamic> userData) async {
    final db = await database;
    return await db.update(
      'users',
      userData,
      where: 'phone_number = ?',
      whereArgs: [phoneNumber],
    );
  }

  Future<List<Map<String, dynamic>>> getAllUsers() async {
    final db = await database;
    return await db.query('users');
  }

  Future<void> deleteUser(String phoneNumber) async {
    final db = await database;
    await db.delete(
      'users',
      where: 'phone_number = ?',
      whereArgs: [phoneNumber],
    );
  }

  Future<void> clearAllUsers() async {
    final db = await database;
    await db.delete('users');
  }

  Future<Map<String, dynamic>?> getCurrentUser() async {
    final db = await database;
    final List<Map<String, dynamic>> result =
        await db.query('users', limit: 1);
    return result.isNotEmpty ? result.first : null;
  }

  Future<bool> userExists(String phoneNumber) async {
    final user = await getUserByPhone(phoneNumber);
    return user != null;
  }

  Future<String> getUserDisplayName(String phoneNumber) async {
    final user = await getUserByPhone(phoneNumber);
    if (user != null &&
        user['name'] != null &&
        user['name'].toString().isNotEmpty) {
      return user['name'];
    }
    return 'User';
  }

  Future<String> getUserFullAddress(String phoneNumber) async {
    final user = await getUserByPhone(phoneNumber);
    if (user != null) {
      List<String> addressParts = [];
      if (user['address'] != null && user['address'].toString().isNotEmpty) {
        addressParts.add(user['address']);
      }
      if (user['city'] != null && user['city'].toString().isNotEmpty) {
        addressParts.add(user['city']);
      }
      if (user['state'] != null && user['state'].toString().isNotEmpty) {
        addressParts.add(user['state']);
      }
      if (user['pin_code'] != null && user['pin_code'].toString().isNotEmpty) {
        addressParts.add(user['pin_code']);
      }
      if (user['country'] != null && user['country'].toString().isNotEmpty) {
        addressParts.add(user['country']);
      }
      return addressParts.join(', ');
    }
    return 'Address not available';
  }

  // ---------------- Saved Addresses ----------------

  // Saved Addresses Methods
  Future<int> saveAddress(Map<String, dynamic> addressData) async {
    final db = await database;
    return await db.insert(
      'saved_addresses',
      addressData,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getSavedAddresses() async {
    final db = await database;
    return await db.query(
      'saved_addresses',
      orderBy: 'created_at DESC',
    );
  }

  Future<void> deleteSavedAddress(int id) async {
    final db = await database;
    await db.delete(
      'saved_addresses',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateSavedAddress(int id, Map<String, dynamic> addressData) async {
    final db = await database;
    return await db.update(
      'saved_addresses',
      addressData,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Save/replace single user
  Future<void> saveUser(Map<String, dynamic> userData) async {
    final db = await database;
    userData['is_synced'] = 0; // default unsynced
    await db.insert(
      'users',
      userData,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Get the one user
  Future<Map<String, dynamic>?> getUser() async {
    final db = await database;
    final result = await db.query('users', limit: 1);
    return result.isNotEmpty ? result.first : null;
  }

  // Mark as synced
  Future<void> markUserAsSynced() async {
    final db = await database;
    await db.update('users', {'is_synced': 1});
  }

  // ---------------- Auth ----------------

  Future<void> saveAuthToken(String token) async {
    final db = await database;
    await db.insert(
      'auth',
      {'token': token},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getAuthToken() async {
    final db = await database;
    final result = await db.query('auth', limit: 1);
    if (result.isNotEmpty) {
      return result.first['token'] as String;
    }
    return null;
  }

  Future<void> clearAuthToken() async {
    final db = await database;
    await db.delete('auth');
  }
}
