import 'package:flutter/material.dart';

void main() {
  runApp(CalendarApp());
}

class CalendarApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calendar',
      theme: ThemeData(
        primaryColor: Color(0xFFe5d5f6),
      ),
      home: CalendarScreen(),
    );
  }
}

class CalendarScreen extends StatefulWidget {
  @override
  _CalendarScreenState createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime now = DateTime.now();
  DateTime currentDate = DateTime.now();

  int calculateWeekday(int year, int month, int day) {
    if (month < 3) {
      month += 12;
      year -= 1;
    }
    int k = year % 100;
    int j = year ~/ 100;
    int h = (day + ((13 * (month + 1)) ~/ 5) + k + (k ~/ 4) + (j ~/ 4) - (2 * j)) % 7;
    
    return ((h + 5) % 7) + 1;
  }

  int getDaysInMonth(int year, int month) {
    if (month == 2) {
      if ((year % 4 == 0 && year % 100 != 0) || (year % 400 == 0)) {
        return 29;
      }
      return 28;
    }
    if ([4, 6, 9, 11].contains(month)) {
      return 30;
    }
    return 31;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Calendar'),
        backgroundColor: Color(0xFFe5d5f6),
      ),
      body: Container(
        color: Color(0xFFe5d5f6),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back_ios),
                    onPressed: () {
                      setState(() {
                        currentDate = DateTime(currentDate.year - 1, currentDate.month);
                      });
                    },
                  ),
                  Container(
                    padding: EdgeInsets.all(8),
                    child: Text(
                      currentDate.year.toString(),
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.arrow_forward_ios),
                    onPressed: () {
                      setState(() {
                        currentDate = DateTime(currentDate.year + 1, currentDate.month);
                      });
                    },
                  ),
                ],
              ),
            ),

            //месяц            
            Container(
              padding: EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back_ios),
                    onPressed: () {
                      setState(() {
                        if (currentDate.month == 1) {
                          currentDate = DateTime(currentDate.year - 1, 12);
                        } else {
                          currentDate = DateTime(currentDate.year, currentDate.month - 1);
                        }
                      });
                    },
                  ),
                  Container(
                    padding: EdgeInsets.all(8),
                    child: Text(
                      _getMonthName(currentDate.month),
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.arrow_forward_ios),
                    onPressed: () {
                      setState(() {
                        if (currentDate.month == 12) {
                          currentDate = DateTime(currentDate.year + 1, 1);
                        } else {
                          currentDate = DateTime(currentDate.year, currentDate.month + 1);
                        }
                      });
                    },
                  ),
                ],
              ),
            ),

            if (currentDate.month != now.month || currentDate.year != now.year)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Color(0xFFb3757c),
                  ),
                  onPressed: () {
                    setState(() {
                      currentDate = DateTime.now();
                    });
                  },
                  child: Text('Вернуться к текущему месяцу'),
                ),
              ),

            Padding(
              padding: EdgeInsets.all(8),
              child: Row(
                children: ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'].map((day) {
                  return Expanded(
                    child: Container(
                      padding: EdgeInsets.all(12),
                      child: Text(
                        day,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFb3757c),
                          fontSize: 16
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            Expanded(
              child: Container(
                color: Color(0xFFe5d5f6),
                child: _buildCalendar(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getMonthName(int month) {
    List<String> months = [
      'Январь', 'Февраль', 'Март', 'Апрель', 'Май', 'Июнь',
      'Июль', 'Август', 'Сентябрь', 'Октябрь', 'Ноябрь', 'Декабрь'
    ];
    return months[month - 1];
  }

  Widget _buildCalendar() {
    int year = currentDate.year;
    int month = currentDate.month;
    
    int firstDayWeekday = calculateWeekday(year, month, 1);
    int daysInMonth = getDaysInMonth(year, month);
    
    List<Widget> rows = [];
    List<Widget> week = [];

    //пустые клетки
    for (int i = 0; i < firstDayWeekday - 1; i++) {
      week.add(Expanded(child: Container()));
    }

    //дни месяца
    for (int day = 1; day <= daysInMonth; day++) {
      bool today = year == now.year && month == now.month && day == now.day;

      week.add(
        Expanded(
          child: Container(
            margin: EdgeInsets.all(4),
            height: 60,
            decoration: BoxDecoration(
              color: today ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: Center(
              child: Text(
                day.toString(),
                style: TextStyle(
                  color: Color(0xFFb3757c),
                  fontWeight: today ? FontWeight.bold : FontWeight.normal,
                  fontSize: 18,
                ),
              ),
            ),
          ),
        ),
      );

      if (week.length == 7) {
        rows.add(Row(children: week));
        week = [];
      }
    }

    //оставшиеся пустые клетки
    if (week.length > 0) {
      while (week.length < 7) {
        week.add(Expanded(child: Container()));
      }
      rows.add(Row(children: week));
    }

    return SingleChildScrollView(
      child: Column(
        children: rows,
      ),
    );
  }
}