import 'dart:math';
import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text(
                  'Summative Warning Score: 3/10',
                  style: const TextStyle(
                    fontSize: 18.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16.0),
                Text(
                  'Last Updated Vitals:',
                  style: const TextStyle(
                    fontSize: 16.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16.0),
                Container(
                  height: screenHeight * 0.45,
                  child: Column(
                    children: [
                      Flexible(
                        flex: 2,
                        child: Center(
                          child: VitalWheel(value: '90', label: 'O2 (%)', size: screenHeight * 0.18),
                        ),
                      ),
                      const SizedBox(height: 16.0), // Increased spacing between top and bottom wheels
                      Flexible(
                        flex: 2,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            VitalWheel(value: '79', label: 'HR (BPM)', size: screenHeight * 0.18),
                            VitalWheel(value: '30', label: 'GL (MG)', size: screenHeight * 0.18),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          Text(
            'Prescriptions to Take Soon:',
            style: const TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16.0),
          PrescriptionBox(),
          const Spacer(),
          BottomNavigationBar(
            items: const <BottomNavigationBarItem>[
              BottomNavigationBarItem(
                icon: Icon(Icons.home),
                label: 'Overview',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.bar_chart),
                label: 'Visualisation',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.calendar_today),
                label: 'Calendar',
              ),
            ],
            currentIndex: 0,
            selectedItemColor: Colors.blue,
            onTap: (index) {
              if (index == 0) {
                Navigator.pushNamed(context, '/');
              } else if (index == 1) {
                // Handle Visualisation tab click
              } else if (index == 2) {
                Navigator.pushNamed(context, '/calendar');
              }
            },
          ),
        ],
      ),
    );
  }
}

class VitalWheel extends StatelessWidget {
  final String value;
  final String label;
  final double size;

  const VitalWheel({
    required this.value,
    required this.label,
    this.size = 60,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: size,
          height: size,
          child: CustomPaint(
            painter: WheelPainter(),
            child: Center(
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 24.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8.0),
        Text(
          label,
          style: const TextStyle(
            fontSize: 18.0,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class WheelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0; // Thinner border

    double radius = size.width / 2;
    double innerRadius = radius / 3; // Adjusted the inner radius to be smaller
    Offset center = Offset(size.width / 2, size.height / 2);

    // Draw outer circle with thin black border
    paint.color = Colors.black;
    canvas.drawCircle(center, radius, paint);

    // Draw segments
    paint.style = PaintingStyle.fill;

    // Green segment (top half of the circle)
    paint.color = Colors.green.withOpacity(0.5);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      pi,
      true,
      paint,
    );

    // Yellow segment (1/6 of the circle on the left of green)
    paint.color = Colors.yellow.withOpacity(0.5);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2 - pi / 3,
      pi / 3,
      true,
      paint,
    );

    // Yellow segment (1/6 of the circle on the right of green)
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      pi / 2,
      pi / 3,
      true,
      paint,
    );

    // Red segment (remaining portion on the left)
    paint.color = Colors.red.withOpacity(0.5);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi,
      pi / 6,
      true,
      paint,
    );

    // Red segment (remaining portion on the right)
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      pi / 2 + pi / 3,
      pi / 6,
      true,
      paint,
    );

    // Draw inner white circle with black border
    paint.color = Colors.black;
    paint.style = PaintingStyle.stroke;
    canvas.drawCircle(center, innerRadius, paint);

    paint.color = Colors.white;
    paint.style = PaintingStyle.fill;
    canvas.drawCircle(center, innerRadius, paint);

    // Draw pointer as an elongated triangle starting from the circumference of the inner circle
    paint.color = Colors.black;
    paint.style = PaintingStyle.stroke; // Change to stroke to make it transparent

    double pointerLength = radius - innerRadius - 10; // Shorten the pointer length so it doesn't touch the outer circle
    double pointerBaseWidth = 6.0; // Slimmer pointer
    double pointerAngle = 0; // Pointing right

    Offset start = Offset(
      center.dx + innerRadius * cos(pointerAngle),
      center.dy + innerRadius * sin(pointerAngle),
    );

    Offset end = Offset(
      center.dx + (innerRadius + pointerLength) * cos(pointerAngle),
      center.dy + (innerRadius + pointerLength) * sin(pointerAngle),
    );

    Offset leftBase = Offset(
      start.dx + pointerBaseWidth * cos(pointerAngle + pi / 2),
      start.dy + pointerBaseWidth * sin(pointerAngle + pi / 2),
    );

    Offset rightBase = Offset(
      start.dx + pointerBaseWidth * cos(pointerAngle - pi / 2),
      start.dy + pointerBaseWidth * sin(pointerAngle - pi / 2),
    );

    Path pointerPath = Path();
    pointerPath.moveTo(end.dx, end.dy); // Tip of the triangle
    pointerPath.lineTo(leftBase.dx, leftBase.dy); // Bottom left of the triangle
    pointerPath.lineTo(rightBase.dx, rightBase.dy); // Bottom right of the triangle
    pointerPath.close();

    canvas.drawPath(pointerPath, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return false;
  }
}



class PrescriptionBox extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.9,
      height: MediaQuery.of(context).size.height * 0.2,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black),
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: GridView.builder(
        padding: const EdgeInsets.all(8.0),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          childAspectRatio: 1.0,
        ),
        itemCount: 4,
        itemBuilder: (context, index) {
          bool isHighlighted = index == 0 || index == 2; // Highlight first and third compartments for example
          return Container(
            margin: const EdgeInsets.all(4.0),
            decoration: BoxDecoration(
              color: isHighlighted ? Colors.lightBlue.withOpacity(0.5) : Colors.white,
              border: Border.all(color: Colors.black),
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Center(
              child: Text(
                '2x Aspirin\n3:30',
                style: const TextStyle(
                  fontSize: 14.0,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          );
        },
      ),
    );
  }
}
