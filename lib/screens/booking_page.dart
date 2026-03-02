import 'package:booking_barber_app_v2/databases/booking_repository.dart';
import 'package:booking_barber_app_v2/models/booking.dart';
import 'package:booking_barber_app_v2/screens/handle_booking_page.dart';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class BookingPage extends StatefulWidget {
  const BookingPage({super.key});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  DateTime selectedDay = DateTime.now().add(const Duration(days: 1));
  DateTime focusedDay = DateTime.now().add(const Duration(days: 1));

  String selectedDate = "";
  String selectedTime = "";
  String selectedService = "";
  String selectedEmployee = "";

  List<String> occupiedSlots = [];
  List<String> occupiedEmployees = [];

  List<String> service = [
    'ตัดผมชาย',
    'ตัดผมหญิง',
    'สระไดร์',
    'ทำสีผม',
    'โกนหนวด',
  ];

  List<String> employee = [
    'สมชาย',
    'สมศรี',
    'สมศักดิ์',
    'ยุภา',
    'ยุภิณ',
    'ยุทธนา',
  ];

  List<String> allTimeSlot = [
    '09:00',
    '10:00',
    '11:00',
    '13:00',
    '14:00',
    '15:00',
    '16:00',
    '17:00',
  ];

  final BookingRepository repository = BookingRepository();

  Future<void> loadOccupiedSlot() async {
    selectedDate = selectedDay.toIso8601String().split('T')[0];
    var occupiedslot = await repository.getOccupiedSlots(
      selectedDate,
      employee.length,
    );

    setState(() {
      occupiedSlots = occupiedslot;
      selectedTime = "";
      selectedEmployee = "";
      occupiedEmployees = [];
    });
  }

  Future<void> loadOccupiedEmployees() async {
    if (selectedTime.isEmpty) {
      setState(() => occupiedEmployees = []);
      return;
    }

    var occupiedemp = await repository.getOccupiedEmployees(
      selectedDate,
      selectedTime,
    );

    setState(() {
      occupiedEmployees = occupiedemp;
      selectedEmployee = "";
    });
  }

  @override
  void initState() {
    super.initState();
    loadOccupiedSlot();
  }

  void checkData(BuildContext context) {
    selectedDate = selectedDay.toIso8601String().split('T')[0];
    String text = "";
    if (selectedDate.isEmpty) {
      text = "กรุณาเลือกวันที่ ที่ต้องการจอง";
    } else if (selectedTime.isEmpty) {
      text = "กรุณาเลือกเวลาที่สะดวก";
    } else if (selectedService.isEmpty) {
      text = "กรุณาเลือกรูปแบบบริการ";
    } else if (selectedEmployee.isEmpty) {
      text = "กรุณาเลือกพนักงาน";
    }

    if (text.isEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => HandleBookingPage(
            bookingDetails: Booking(
              day: selectedDate,
              time: selectedTime,
              service: selectedService,
              employee: selectedEmployee,
            ),
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(text, style: TextStyle(fontSize: 20)),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('จองคิวทำผม'),
        centerTitle: true,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TableCalendar(
              focusedDay: focusedDay,
              firstDay: DateTime.now().add(const Duration(days: 1)),
              lastDay: DateTime.now().add(const Duration(days: 30)),
              selectedDayPredicate: (day) {
                return isSameDay(selectedDay, day);
              },
              onDaySelected: (stdDay, fcsDay) {
                setState(() {
                  selectedDay = stdDay;
                  focusedDay = fcsDay;
                });
                loadOccupiedSlot();
              },
            ),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'รููปแบบบริการ: ',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                children: service.map((serve) {
                  return ChoiceChip(
                    label: Text(serve),
                    selected: selectedService == serve,
                    onSelected: (selected) {
                      setState(() {
                        selectedService = selected ? serve : "";
                      });
                    },
                    selectedColor: Colors.blue,
                    labelStyle: TextStyle(
                      color: selectedService == serve
                          ? Colors.white
                          : Colors.black,
                    ),
                  );
                }).toList(),
              ),
            ),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'พนักงาน: ',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                children: employee.map((emp) {
                  bool isOccupiedEmp = occupiedEmployees.contains(emp);
                  return ChoiceChip(
                    label: Text(emp),
                    selected: selectedEmployee == emp,
                    onSelected: (selected) {
                      if (isOccupiedEmp) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'ขออภัย พนักงานท่านนี้ยังไม่ว่างในเวลาดังกล่าว',
                              style: TextStyle(fontSize: 20),
                            ),
                            backgroundColor: Colors.red,
                            duration: Duration(seconds: 1),
                          ),
                        );
                      } else {
                        setState(() {
                          selectedEmployee = selected ? emp : "";
                        });
                      }
                    },
                    selectedColor: Colors.blue,
                    backgroundColor: isOccupiedEmp ? Colors.grey : Colors.white,
                    labelStyle: TextStyle(
                      color: isOccupiedEmp
                          ? Colors.white
                          : (selectedEmployee == emp
                                ? Colors.white
                                : Colors.black),
                    ),
                  );
                }).toList(),
              ),
            ),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'เลือกเวลาที่ว่าง: ',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.builder(
                shrinkWrap: true,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  childAspectRatio: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: allTimeSlot.length,
                itemBuilder: (context, index) {
                  var time = allTimeSlot[index];
                  var isFull = occupiedSlots.contains(time);
                  var isSelected = selectedTime == time;

                  return GestureDetector(
                    onTap: () {
                      if (isFull) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'ขออภัย เวลานี้มีผู้จองเต็มแล้ว',
                              style: TextStyle(fontSize: 20),
                            ),
                            backgroundColor: Colors.red,
                            duration: Duration(seconds: 1),
                          ),
                        );
                      } else {
                        setState(() {
                          selectedTime = time;
                        });
                        loadOccupiedEmployees();
                      }
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: isFull
                            ? Colors.grey
                            : (isSelected ? Colors.blue : Colors.white),
                        border: Border.all(
                          color: isSelected ? Colors.blue : Colors.white,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        time,
                        style: TextStyle(
                          fontSize: 14,
                          color: isFull
                              ? Colors.white
                              : (isSelected ? Colors.white : Colors.black),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    checkData(context);
                  },
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadiusGeometry.circular(12),
                    ),
                  ),
                  child: const Text(
                    'ยืนยันการจอง',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
