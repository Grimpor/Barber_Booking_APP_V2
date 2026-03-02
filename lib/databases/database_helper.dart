import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instanceDB = DatabaseHelper._init();
  static Database? _conDB;

  DatabaseHelper._init();

  Future _createDB(Database db, int version) async {
    var sql = ''' 
    CREATE TABLE booking (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    booking_date TEXT NOT NULL,
    booking_time TEXT NOT NULL,
    booking_service TEXT NOT NULL,
    booking_employee TEXT NOT NULL,
    UNIQUE(booking_date, booking_time, booking_employee)
    )
    ''';
    await db.execute(sql);
  }

  Future<Database> _initDB(String filePath) async {
    var dbPath = await getDatabasesPath();
    var path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<Database> get conDB async {
    if (_conDB != null) return _conDB!;
    _conDB = await _initDB('barber_booking.db');
    return _conDB ?? await _initDB('barber_booking.db');
  }
}
