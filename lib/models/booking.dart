class Booking {
  final String day;
  final String employee;
  final String service;
  final String time;

  Booking({
    required this.day,
    required this.employee,
    required this.service,
    required this.time,
  });

  Map<String, String> toMap() {
    return {'day': day, 'time': time, 'service': service, 'employee': employee};
  }

  factory Booking.fromMap(Map<String, String> map) {
    return Booking(
      day: map['day']!,
      employee: map['employee']!,
      service: map['service']!,
      time: map['time']!,
    );
  }
}
