import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/horse.dart';
import '../models/activity.dart';
import '../models/appointment.dart';

class DatabaseService {
  static Database? _database;
  static const String _databaseName = 'paardenbeheer.db';
  static const int _databaseVersion = 1;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    final documentsDirectory = await getDatabasesPath();
    final path = join(documentsDirectory, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _createDatabase,
    );
  }

  static Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE horses(
        id TEXT PRIMARY KEY,
        naam TEXT NOT NULL,
        kleur TEXT NOT NULL,
        ras TEXT NOT NULL,
        geboortedatum INTEGER NOT NULL,
        afbeelding TEXT,
        hoefsmid_nummer TEXT,
        dierenarts_nummer TEXT,
        tandarts_nummer TEXT,
        aangemaakt_op INTEGER NOT NULL,
        bijgewerkt_op INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE activities(
        id TEXT PRIMARY KEY,
        horse_id TEXT NOT NULL,
        datum INTEGER NOT NULL,
        type TEXT NOT NULL,
        notities TEXT,
        aangemaakt_op INTEGER NOT NULL,
        bijgewerkt_op INTEGER NOT NULL,
        FOREIGN KEY (horse_id) REFERENCES horses (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE appointments(
        id TEXT PRIMARY KEY,
        horse_id TEXT NOT NULL,
        datum INTEGER NOT NULL,
        type TEXT NOT NULL,
        persoon_naam TEXT,
        telefoonnummer TEXT,
        notities TEXT,
        herinnering_verstuurd INTEGER NOT NULL DEFAULT 0,
        aangemaakt_op INTEGER NOT NULL,
        bijgewerkt_op INTEGER NOT NULL,
        FOREIGN KEY (horse_id) REFERENCES horses (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_activities_horse_datum ON activities(horse_id, datum);
    ''');

    await db.execute('''
      CREATE INDEX idx_appointments_horse_datum ON appointments(horse_id, datum);
    ''');
  }

  // Horse CRUD operations
  static Future<List<Horse>> getHorses() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'horses',
      orderBy: 'naam ASC',
    );

    return List.generate(maps.length, (i) {
      return Horse.fromMap(maps[i]);
    });
  }

  static Future<Horse?> getHorse(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'horses',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Horse.fromMap(maps.first);
    }
    return null;
  }

  static Future<void> insertHorse(Horse horse) async {
    final db = await database;
    await db.insert(
      'horses',
      horse.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<void> updateHorse(Horse horse) async {
    final db = await database;
    await db.update(
      'horses',
      horse.toMap(),
      where: 'id = ?',
      whereArgs: [horse.id],
    );
  }

  static Future<void> deleteHorse(String id) async {
    final db = await database;
    await db.delete(
      'horses',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Activity CRUD operations
  static Future<List<Activity>> getActivities({
    String? horseId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final db = await database;
    String whereClause = '';
    List<dynamic> whereArgs = [];

    if (horseId != null) {
      whereClause = 'horse_id = ?';
      whereArgs.add(horseId);
    }

    if (startDate != null && endDate != null) {
      if (whereClause.isNotEmpty) {
        whereClause += ' AND ';
      }
      whereClause += 'datum BETWEEN ? AND ?';
      whereArgs.add(startDate.millisecondsSinceEpoch);
      whereArgs.add(endDate.millisecondsSinceEpoch);
    }

    final List<Map<String, dynamic>> maps = await db.query(
      'activities',
      where: whereClause.isEmpty ? null : whereClause,
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'datum ASC',
    );

    return List.generate(maps.length, (i) {
      return Activity.fromMap(maps[i]);
    });
  }

  static Future<Activity?> getActivity(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'activities',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Activity.fromMap(maps.first);
    }
    return null;
  }

  static Future<void> insertActivity(Activity activity) async {
    final db = await database;
    await db.insert(
      'activities',
      activity.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<void> updateActivity(Activity activity) async {
    final db = await database;
    await db.update(
      'activities',
      activity.toMap(),
      where: 'id = ?',
      whereArgs: [activity.id],
    );
  }

  static Future<void> deleteActivity(String id) async {
    final db = await database;
    await db.delete(
      'activities',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Appointment CRUD operations
  static Future<List<Appointment>> getAppointments({
    String? horseId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final db = await database;
    String whereClause = '';
    List<dynamic> whereArgs = [];

    if (horseId != null) {
      whereClause = 'horse_id = ?';
      whereArgs.add(horseId);
    }

    if (startDate != null && endDate != null) {
      if (whereClause.isNotEmpty) {
        whereClause += ' AND ';
      }
      whereClause += 'datum BETWEEN ? AND ?';
      whereArgs.add(startDate.millisecondsSinceEpoch);
      whereArgs.add(endDate.millisecondsSinceEpoch);
    }

    final List<Map<String, dynamic>> maps = await db.query(
      'appointments',
      where: whereClause.isEmpty ? null : whereClause,
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'datum ASC',
    );

    return List.generate(maps.length, (i) {
      return Appointment.fromMap(maps[i]);
    });
  }

  static Future<Appointment?> getAppointment(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'appointments',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Appointment.fromMap(maps.first);
    }
    return null;
  }

  static Future<void> insertAppointment(Appointment appointment) async {
    final db = await database;
    await db.insert(
      'appointments',
      appointment.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<void> updateAppointment(Appointment appointment) async {
    final db = await database;
    await db.update(
      'appointments',
      appointment.toMap(),
      where: 'id = ?',
      whereArgs: [appointment.id],
    );
  }

  static Future<void> deleteAppointment(String id) async {
    final db = await database;
    await db.delete(
      'appointments',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Get upcoming appointments for notifications
  static Future<List<Appointment>> getUpcomingAppointments(int daysAhead) async {
    final db = await database;
    final now = DateTime.now();
    final future = now.add(Duration(days: daysAhead));
    
    final List<Map<String, dynamic>> maps = await db.query(
      'appointments',
      where: 'datum BETWEEN ? AND ? AND herinnering_verstuurd = 0',
      whereArgs: [
        now.millisecondsSinceEpoch,
        future.millisecondsSinceEpoch,
      ],
      orderBy: 'datum ASC',
    );

    return List.generate(maps.length, (i) {
      return Appointment.fromMap(maps[i]);
    });
  }
}