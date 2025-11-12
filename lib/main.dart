import 'package:flutter/material.dart';

void main() {
  runApp(Converter());
}

class Converter extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Converter',
      home: MainScreen(),
    );
  }
}

class MainScreen extends StatelessWidget {
  final List<Map<String, dynamic>> categories = [
    {
      'name': 'Длина',
      'units': [
        {'name': 'Метры', 'symbol': 'м', 'value': 1.0},
        {'name': 'Сантиметры', 'symbol': 'см', 'value': 100.0},
        {'name': 'Километры', 'symbol': 'км', 'value': 0.001},
        {'name': 'Мили', 'symbol': 'мили', 'value': 0.000621371},
        {'name': 'Дюймы', 'symbol': 'дюйм', 'value': 39.37},
      ]
    },
    {
      'name': 'Вес',
      'units': [
        {'name': 'Килограммы', 'symbol': 'кг', 'value': 1.0},
        {'name': 'Граммы', 'symbol': 'г', 'value': 1000.0},
        {'name': 'Фунты', 'symbol': 'фунты', 'value': 2.20462},
        {'name': 'Унции', 'symbol': 'унции', 'value': 35.274},
      ]
    },
    {
      'name': 'Температура',
      'units': [
        {'name': 'Цельсий', 'symbol': 'C', 'value': 1.0},
        {'name': 'Фаренгейт', 'symbol': 'F', 'value': 32},
        {'name': 'Кельвин', 'symbol': 'K', 'value': 273.15},
      ]
    },
    {
      'name': 'Площадь',
      'units': [
        {'name': 'Кв. метры', 'symbol': 'м²', 'value': 1.0},
        {'name': 'Гектары', 'symbol': 'га', 'value': 0.0001},
        {'name': 'Акры', 'symbol': 'акры', 'value': 0.000247105},
        {'name': 'Кв. футы', 'symbol': 'фут²', 'value': 10.7639},
      ]
    },
    {
      'name': 'Валюта',
      'units': [
        {'name': 'Рубли', 'symbol': 'RUR', 'value': 1.0},
        {'name': 'Доллары', 'symbol': 'USD', 'value': 0.0123},
        {'name': 'Евро', 'symbol': 'EUR', 'value': 0.0001},
        {'name': 'Сом', 'symbol': 'KGS', 'value': 0.1077},
      ]
    },
    {
      'name': 'Мощность',
      'units': [
        {'name': 'Ватты', 'symbol': 'Вт', 'value': 1.0},
        {'name': 'Киловатты', 'symbol': 'кВт', 'value': 0.001},
        {'name': 'Джоуль', 'symbol': 'л.с.', 'value': 3600},
        {'name': 'Британская тепловая единица', 'symbol': 'ккал/с', 'value': 3.41214},
      ]
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF9b8ac8),
      appBar: AppBar(
        backgroundColor: Color(0xFF9b8ac8),
        title: Text('Конвертер единиц'),
      ),
      body: ListView.builder(
        itemCount: categories.length,
        itemBuilder: (context, index) {
          var category = categories[index];
          return Card(
            margin: EdgeInsets.all(8),
            color: Color(0xFF89c8b9),
            child: ListTile(
              title: Text(
                category['name'],
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ConversionScreen(category: category),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class ConversionScreen extends StatefulWidget {
  final Map<String, dynamic> category;  
  ConversionScreen({required this.category});
  @override
  _ConversionScreenState createState() => _ConversionScreenState();
}

class _ConversionScreenState extends State<ConversionScreen> {
  String display = '0';
  String currentInput = '';
  String fromUnit = '';
  String toUnit = '';
  String resultDisplay = '0';
  bool isPressed = false;
  String? pressedButton;

  String _formatNumber(double number) {
    String formatted = number.toString();
    if (formatted.contains('.')) {
      formatted = formatted.replaceAll(RegExp(r'0*$'), '');
      formatted = formatted.replaceAll(RegExp(r'\.$'), '');
    }
    return formatted.isEmpty ? '0' : formatted;
  }

  @override
  void initState() {
    super.initState();
    if (widget.category['units'].length >= 2) {
      fromUnit = widget.category['units'][0]['name'];
      toUnit = widget.category['units'][1]['name'];
    }
    _calculate();
  }

  void pressBtn(String btn) {
    setState(() {
      if (resultDisplay == 'Error') {
        currentInput = '';
        display = '0';
        resultDisplay = '0';
      }

      if ('0123456789'.contains(btn)) {
        if (currentInput == '0') {
          currentInput = btn;
        } else {
          currentInput += btn;
        }
        display = currentInput;
        _calculate();
        return;
      }

      if (btn == '.') {
        if (currentInput.isEmpty || !currentInput.contains('.')) {
          currentInput = currentInput.isEmpty ? '0.' : currentInput + '.';
          display = currentInput;
          _calculate();
        }
        return;
      }

      if (btn == 'C') {
        currentInput = '';
        display = '0';
        resultDisplay = '0';
        return;
      }

      if (btn == 'Del') {
        if (currentInput.isNotEmpty) {
          currentInput = currentInput.substring(0, currentInput.length - 1);
          display = currentInput.isEmpty ? '0' : currentInput;
          _calculate();
        }
        return;
      }
    });
  }

  void _calculate() {
    if (currentInput.isEmpty || fromUnit.isEmpty || toUnit.isEmpty) {
      resultDisplay = '0';
      return;
    }
    
    try {
      double inputValue = double.parse(currentInput);
      
      var fromData = widget.category['units'].firstWhere((unit) => unit['name'] == fromUnit);
      var toData = widget.category['units'].firstWhere((unit) => unit['name'] == toUnit);
      
      if (widget.category['name'] == 'Температура') {
        double result = _convertTemperature(inputValue, fromData['name'], toData['name']);
        resultDisplay = _formatNumber(result);
      } else {
        double result = inputValue * (toData['value'] / fromData['value']);
        resultDisplay = _formatNumber(result);
      }
      
    } catch (e) {
      resultDisplay = 'Error';
    }
  }

  double _convertTemperature(double value, String from, String to) {
    double celsius;
    if (from == 'Цельсий') {
      celsius = value;
    } else if (from == 'Фаренгейт') {
      celsius = (value - 32) * 5/9;
    } else { // Кельвин
      celsius = value - 273.15;
    }
    
    if (to == 'Цельсий') {
      return celsius;
    } else if (to == 'Фаренгейт') {
      return (celsius * 9/5) + 32;
    } else { // Кельвин
      return celsius + 273.15;
    }
  }

  Color BtnColor(String text) {
    final colorMap = {
      'C': Color(0xFFC88998),
      'Del': Color(0xFFC88998),
    };
    return colorMap[text] ?? Color(0xFFB7C889);
  }

  Color PressedColor(String text) {
    final colorMap = {
      'C': Color(0xFFBF7587),
      'Del': Color(0xFFBF7587),
    };
    return colorMap[text] ?? Color(0xFFA4B96A);
  }

  @override
  Widget build(BuildContext context) {
    var units = widget.category['units'];

    List<DropdownMenuItem<String>> fromItems = units.map<DropdownMenuItem<String>>((unit) {
      return DropdownMenuItem<String>(
        value: unit['name'],
        child: Text('${unit['name']} (${unit['symbol']})', style: TextStyle(color: Colors.white)),
      );
    }).toList();

    List<DropdownMenuItem<String>> toItems = units.map<DropdownMenuItem<String>>((unit) {
      return DropdownMenuItem<String>(
        value: unit['name'],
        child: Text('${unit['name']} (${unit['symbol']})', style: TextStyle(color: Colors.white)),
      );
    }).toList();

    return Scaffold(
      backgroundColor: Color(0xFF9B8AC8),
      appBar: AppBar(
        backgroundColor: Color(0xFF9B8AC8),
        title: Text(widget.category['name']),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Color(0xFF9380C8),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white),
              ),
              child: DropdownButton<String>(
                value: fromUnit,
                items: fromItems,
                onChanged: (v) {
                  setState(() {
                    fromUnit = v!;
                    _calculate();
                  });
                },
                dropdownColor: Color(0xFF9380C8),
                style: TextStyle(color: Colors.white, fontSize: 16),
                isExpanded: true,
                underline: Container(),
                icon: Icon(Icons.arrow_drop_down, color: Colors.white),
              ),
            ),
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Color(0xFF89c8b9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                display,
                style: TextStyle(color: Colors.white, fontSize: 28),
                textAlign: TextAlign.center,
              ),
            ),

            SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Color(0xFF9380C8),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white),
              ),
              child: DropdownButton<String>(
                value: toUnit,
                items: toItems,
                onChanged: (v) {
                  setState(() {
                    toUnit = v!;
                    _calculate();
                  });
                },
                dropdownColor: Color(0xFF9380C8),
                style: TextStyle(color: Colors.white, fontSize: 16),
                isExpanded: true,
                underline: Container(),
                icon: Icon(Icons.arrow_drop_down, color: Colors.white),
              ),
            ),
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Color(0xFF89c8b9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                resultDisplay,
                style: TextStyle(color: Colors.white, fontSize: 28),
                textAlign: TextAlign.center,
              ),
            ),

            Spacer(),

            Row(children: ['7','8','9','C'].map(makeBtn).toList()),
            Row(children: ['4','5','6','Del'].map(makeBtn).toList()),
            Row(children: ['1','2','3','.'].map(makeBtn).toList()),
            Row(children: ['0'].map((text) => makeBtn(text)).toList()),
          ],
        ),
      ),
    );
  }

  Widget makeBtn(String text) {
    return Expanded(
      child: Padding(
        padding: EdgeInsets.all(4),
        child: GestureDetector(
          onTapDown: (_) {
            setState(() {
              pressedButton = text;
            });
          },
          onTapUp: (_) {
            setState(() {
              pressedButton = null;
            });
            pressBtn(text);
          },
          onTapCancel: () {
            setState(() {
              pressedButton = null;
            });
          },
          child: Container(
            height: 70,
            decoration: BoxDecoration(
              color: pressedButton == text ? PressedColor(text) : BtnColor(text),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                text, 
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}