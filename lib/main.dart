import 'package:flutter/material.dart';
import 'settings_page.dart'; // Import the settings page
import 'package:intl/intl.dart'; // Add this import
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'home_page.dart'; // Import the homepage

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Prescription Box',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => HomePage(),
        '/calendar': (context) => WeekView(),
        // Add other routes if necessary
      },
    );
  }
}

class WeekView extends StatefulWidget {
  @override
  _WeekViewState createState() => _WeekViewState();
}

class _WeekViewState extends State<WeekView> {
  final List<String> days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  DateTime currentWeek = DateTime.now();
  Map<String, List<Map<String, dynamic>>> prescriptions = {};

  @override
  void initState() {
    super.initState();
    fetchPrescriptions();
  }

  void fetchPrescriptions() async {
    final DateTime startOfWeek = currentWeek.subtract(Duration(days: currentWeek.weekday - 1));
    final String formattedStartOfWeek = DateFormat('yyyy-MM-dd').format(startOfWeek);

    final response = await http.get(Uri.parse('http://10.10.10.81:3000/prescriptions?startOfWeek=$formattedStartOfWeek'));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      final Map<String, List<Map<String, dynamic>>> fetchedPrescriptions = {};

      for (var item in data) {
        final DateTime date = DateTime.parse(item['date']);
        final String day = DateFormat('EEEE').format(date);

        if (!fetchedPrescriptions.containsKey(day)) {
          fetchedPrescriptions[day] = [];
        }

        fetchedPrescriptions[day]!.add({
          'time': item['time'],
          'medication': '${item['medication']} - Comp ${item['compartment']}',
          'status': 'Not Checked', // Adjust based on your logic
        });
      }

      setState(() {
        prescriptions = fetchedPrescriptions;
      });
    }
  }

  void navigateWeek(int offset) {
    setState(() {
      currentWeek = currentWeek.add(Duration(days: offset * 7));
      fetchPrescriptions();
    });
  }

  String getWeekRange() {
    final DateTime startOfWeek = currentWeek.subtract(Duration(days: currentWeek.weekday - 1));
    final DateTime endOfWeek = startOfWeek.add(Duration(days: 6));
    final DateFormat formatter = DateFormat('MMM d');

    return '${formatter.format(startOfWeek)} - ${formatter.format(endOfWeek)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: Icon(Icons.arrow_left),
              onPressed: () => navigateWeek(-1),
            ),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('Current Week: ${getWeekRange()}'),
              ),
            ),
            IconButton(
              icon: Icon(Icons.arrow_right),
              onPressed: () => navigateWeek(1),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SettingsPage(),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: days.map((day) {
          Color dayColor = prescriptions[day]?.any((p) => p['status'] == 'Not Taken') == true
              ? Colors.red
              : Colors.greenAccent;

          return Expanded(
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DayView(day: day, prescriptions: prescriptions[day] ?? []),
                  ),
                );
              },
              child: Container(
                margin: const EdgeInsets.all(4.0),
                padding: const EdgeInsets.all(16.0),
                color: dayColor,
                child: Center(
                  child: Text(
                    day,
                    style: const TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold, color: Colors.lightBlue),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Overview'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Visualisation'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Calendar'),
        ],
        currentIndex: 2,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushNamed(context, '/');
          } else if (index == 2) {
            Navigator.pushNamed(context, '/calendar');
          }
        },
      ),
    );
  }
}

class DayView extends StatelessWidget {
  final String day;
  final List<Map<String, dynamic>> prescriptions;

  const DayView({required this.day, required this.prescriptions});

  double _calculateOffsetForTime(String time, double blockHeight, double prescriptionBlockHeight) {
    int hour = int.parse(time.split(':')[0]);
    int minute = int.parse(time.split(':')[1]);
    return (hour + minute / 60.0) * blockHeight - (prescriptionBlockHeight / 2);
  }

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height - kToolbarHeight - MediaQuery.of(context).padding.top;
    double blockHeight = screenHeight / 24; // Height for each 1-hour block
    double prescriptionBlockHeight = blockHeight * 2.0; // Further increased height for prescription blocks to fit text

    return Scaffold(
      appBar: AppBar(
        title: Text(day),
      ),
      body: SingleChildScrollView(
        child: Stack(
          children: [
            Column(
              children: List.generate(
                24,
                (index) => Container(
                  height: blockHeight,
                  width: double.infinity,
                  alignment: Alignment.topLeft,
                  padding: const EdgeInsets.only(left: 8.0),
                  child: Text(
                    '${(index + 1).toString().padLeft(2, '0')}:00',
                    style: TextStyle(fontSize: 12, color: Colors.lightBlue),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: CustomPaint(
                painter: DashedLinePainter(blockHeight: blockHeight),
              ),
            ),
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.only(left: 50.0, right: 10.0), // Adjusted padding to provide margin on the right
                child: Stack(
                  children: prescriptions.map((prescription) {
                    double offset = _calculateOffsetForTime(prescription['time'], blockHeight, prescriptionBlockHeight);
                    Color statusColor;
                    BorderSide borderSide;

                    if (prescription['status'] == 'Taken') {
                      statusColor = Colors.green;
                      borderSide = BorderSide(color: Colors.green, width: 2);
                    } else if (prescription['status'] == 'Not Taken') {
                      statusColor = Colors.red;
                      borderSide = BorderSide(color: Colors.red, width: 2);
                    } else {
                      statusColor = Colors.white;
                      borderSide = BorderSide(color: Colors.grey, width: 2);
                    }

                    return Positioned(
                      top: offset,
                      left: 0,
                      right: 0,
                      height: prescriptionBlockHeight,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4.0),
                        padding: const EdgeInsets.symmetric(vertical: 5.0, horizontal: 20.0),  // Increased padding for better readability
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.3),
                          border: Border.fromBorderSide(borderSide),
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              prescription['time'],
                              style: const TextStyle(fontSize: 12.0, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 4.0),
                            Text(
                              prescription['medication'],
                              style: const TextStyle(fontSize: 10.0),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DashedLinePainter extends CustomPainter {
  final double blockHeight;

  DashedLinePainter({required this.blockHeight});

  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = Colors.lightBlue.withOpacity(0.5)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 24; i++) {
      double top = blockHeight * i;
      drawDashedLine(canvas, Offset(0, top), Offset(size.width, top), paint);
    }
  }

  void drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
    double dashWidth = 5, dashSpace = 5, distance = (end - start).distance;
    for (double i = 0; i < distance; i += dashWidth + dashSpace) {
      canvas.drawLine(
        start + Offset(i, 0),
        start + Offset(i + dashWidth, 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
