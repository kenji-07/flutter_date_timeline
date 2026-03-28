import 'package:flutter/material.dart';
import 'package:flutter_date_timeline/flutter_date_timeline.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: DateTimeLine(
            DateTime.now(),
            height: 80,
            width: 65,
            daysCount: 7,
            // initialSelectedDate:
            selectionColor: Colors.white,
            selectedTextColor: Colors.white,
            deactivatedColor: Colors.white,
            locale: 'en_US',
            dateTextStyle: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
            dayTextStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
            onDateChange: (date) {},
          ),
        ),
      ),
    );
  }
}
