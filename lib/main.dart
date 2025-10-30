import 'package:flutter/material.dart';
import 'dart:math' as math;

void main() {
  runApp(Calculator());
}

class Calculator extends StatefulWidget {
  @override
  _CalculatorState createState() => _CalculatorState();
}

class _CalculatorState extends State<Calculator> {
  String display = '0';
  String currentInput = '';

  void pressBtn(String btn) {
    setState(() {
      if (display == 'Error') {
        display = '0';
        currentInput = '';
      }

      if ('0123456789'.contains(btn)) {
        if (currentInput == '0') {
          currentInput = btn;
        } else {
          currentInput += btn;
        }
        display = currentInput;
        return;
      }

      if (['+', '-', '*', '/', '^', '.',].contains(btn)) {
        if (currentInput.isNotEmpty && !'+-*/^.'.contains(currentInput[currentInput.length-1])) {
          currentInput += btn; display = currentInput;
        }
        return;
      }

      if (btn == '=') {
        if (currentInput.isEmpty) return;
        try {
          double result = calculate(currentInput);
          if (result.isNaN || result.isInfinite) {
            display = 'Error';
          } else {
            display = result.toString().replaceAll('.0', '');
          }
          currentInput = display;
        } catch (e) {
          display = 'Error';
          currentInput = '';
        }
        return;
      }

      if (btn == 'sqrt') {
        try {
          double number = double.parse(currentInput);
          double result = math.sqrt(number);
          if (result.isNaN || result.isInfinite) {
            display = 'Error';
          } else {
            display = result.toString().replaceAll('.0', '');
          }
          currentInput = display;
        } catch (e) {
          display = 'Error';
          currentInput = '';
        }
        return;
      }

      if (btn == 'C') {
        currentInput = '';
        display = '0';
        return;
      }

      if (btn == 'Del') {
        if (currentInput.isNotEmpty) {
          currentInput = currentInput.substring(0, currentInput.length - 1);
          display = currentInput.isEmpty ? '0' : currentInput;
        }
        return;
      }
    });
  }

  // тут мы считаем
  double calculate(String expr) {
    List<String> tokens = [];
    String current = '';

    for (int i = 0; i < expr.length; i++) {
      String char = expr[i];
      if ('+-*/^'.contains(char)) {
        if (current.isNotEmpty) {
          tokens.add(current);
          current = '';
        }
        tokens.add(char);
      } else {
        current += char;
      }
    }
    if (current.isNotEmpty){
      tokens.add(current);
    }

    double result = double.parse(tokens[0]);

    for (int i = 1; i < tokens.length; i += 2) {
      if (i + 1 >= tokens.length) break;

      String operator = tokens[i];
      double next = double.parse(tokens[i + 1]);

      switch (operator) {
        case '+': result += next; break;
        case '-': result -= next; break;
        case '*': result *= next; break;
        case '/':
          if (next == 0) throw Exception('Error');
          result /= next;
          break;
        case '^':
          result = math.pow(result, next).toDouble();
          break;
        case 'sqrt':
          result = math.sqrt(result);
          break;
      }
    }

    return result;
  }

  Color BtnColor(String text) {
    final colorMap = {
      '=': Color(0xFF3C4F7E),
      'C': Color(0xFF608132),
      'Del': Color(0xFF608132),
      '+': Color(0xFFFB7CB99),
      '-': Color(0xFFFB7CB99),
      '*': Color(0xFFFB7CB99),
      '/': Color(0xFFFB7CB99),
      '^': Color(0xFFFB7CB99),
      'sqrt': Color(0xFFFB7CB99),
    };
    return colorMap[text] ?? Color(0xFF778FD2);
  }

  Color PressedColor(String text) {
    final colorMap = {
      '=': Color(0xFF193A5C),
      'C': Color(0xFF3D5220),
      'Del': Color(0xFF3D5220),
      '+': Color(0xFF788564),
      '-': Color(0xFF788564),
      '*': Color(0xFF788564),
      '/': Color(0xFF788564),
      '^': Color(0xFF788564),
      'sqrt': Color(0xFF788564),
    };
    return colorMap[text] ?? Color(0xFF566798);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      home: Scaffold(
        backgroundColor: Color(0xFF3A5E67),
        appBar: AppBar(
          backgroundColor:  Color(0xFF3A5E67),
          title: Text('Calculator'),
        ),
        body: Column(
          children: [
            // Дисплей
            Container(
              padding: EdgeInsets.all(24),
              alignment: Alignment.centerRight,
              child: Text(
                display,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 50,
                ),
              ),
            ),
            // Штука чтобы кнопки были прижаты к низу
            Expanded(
              child: Container(),
            ),
            // Кнопки
            Padding(
              padding: EdgeInsets.all(10),
              child: Column(
                children: [
                  Row(children: ['7','8','9','/'].map(makeBtn).toList()),
                  Row(children: ['4','5','6','*'].map(makeBtn).toList()),
                  Row(children: ['1','2','3','-'].map(makeBtn).toList()),
                  Row(children: ['0','.','=','+'].map(makeBtn).toList()),
                  Row(children: ['C','Del','^','sqrt'].map(makeBtn).toList()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // сама кнопка
  Widget makeBtn(String text) {
    return Expanded(
      child: Padding(
        padding: EdgeInsets.all(4),
        child: ElevatedButton(
          onPressed: () => pressBtn(text),
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.resolveWith((states) {
              return states.contains(WidgetState.pressed)
                  ? PressedColor(text)
                  : BtnColor(text);
            }),
            foregroundColor: WidgetStatePropertyAll(Colors.white),
            padding: WidgetStatePropertyAll(EdgeInsets.all(20)),
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
          child: Text(
            text,
            style: TextStyle(fontSize: 25),
          ),
        ),
      ),
    );
  }
}