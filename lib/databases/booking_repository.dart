import 'package:booking_barber_app_v2/databases/database_helper.dart';
import 'package:sqflite/sqlite_api.dart';

class BookingRepository {
  final dbHelper = DatabaseHelper.instanceDB;

  Future<String> createBooking(
    String date,
    String time,
    String service,
    String employee,
  ) async {
    final db = await dbHelper.conDB;

    try {
      await db.insert('booking', {
        'booking_date': date,
        'booking_time': time,
        'booking_service': service,
        'booking_employee': employee,
      }, conflictAlgorithm: ConflictAlgorithm.fail);
      return 'Success: จองคิวสำเร็จ';
    } catch (e) {
      return 'Error: เวลานี้มีคนจองแล้ว {$e}';
    }
  }

  Future<List<String>> getOccupiedSlots(String date, int totalEmployees) async {
    final db = await dbHelper.conDB;
    final List<Map<String, dynamic>> result = await db.rawQuery(
      '''
      SELECT booking_time FROM booking
      WHERE booking_date = ?
      GROUP BY booking_time
      HAVING COUNT(booking_employee) >= ?
''',
      [date, totalEmployees],
    );
    return result.map((row) => row['booking_time'] as String).toList();
  }

  Future<List<String>> getOccupiedEmployees(String date, String time) async {
    final db = await dbHelper.conDB;
    final List<Map<String, dynamic>> result = await db.query(
      'booking',
      columns: ['booking_employee'],
      where: 'booking_date = ? AND booking_time = ?',
      whereArgs: [date, time],
    );

    return result.map((row) => row['booking_employee'] as String).toList();
  }
}
