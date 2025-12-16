import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

void main() {
  runApp(WeatherApp());
}

class WeatherApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Погода',
      theme: ThemeData(primaryColor: Colors.blue),
      home: WeatherScreen(),
    );
  }
}

class WeatherScreen extends StatefulWidget {
  @override
  _WeatherScreenState createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  List<Map<String, dynamic>> cities = [
    {'id': 1503772, 'name': 'Ханты-Мансийск'},
    {'id': 1497543, 'name': 'Нижневартовск'},
    {'id': 1490796, 'name': 'Стрежевой'},
    {'id': 524901, 'name': 'Москва'},
    {'id': 498817, 'name': 'Санкт-Петербург'},
    {'id': 1490624, 'name': 'Сургут'},
  ];

  String apiKey = '863d811561715037981d823ba4084342';
  Map<String, dynamic>? selectedCity; // выбранный город
  Map<String, dynamic>? weather; // погода сейчас
  List<Map<String, dynamic>> forecast = []; // прогноз 5 дней
  bool loading = false;

  @override
  void initState() {
    super.initState();
    selectedCity = cities[0];
    getWeather();
  }

  // получить погоду
  Future<void> getWeather() async {
    if (selectedCity == null) return;

    setState(() {
      loading = true;
    });

    try {
      // погода сейчас
      var currentUrl = Uri.parse(
          'http://api.openweathermap.org/data/2.5/weather?id=${selectedCity!['id']}&appid=$apiKey&units=metric&lang=ru');
      // прогноз
      var forecastUrl = Uri.parse(
          'http://api.openweathermap.org/data/2.5/forecast?id=${selectedCity!['id']}&appid=$apiKey&units=metric&lang=ru');

      var currentRes = await http.get(currentUrl);
      var forecastRes = await http.get(forecastUrl);

      if (currentRes.statusCode == 200 && forecastRes.statusCode == 200) {
        var currentData = jsonDecode(currentRes.body);
        var forecastData = jsonDecode(forecastRes.body);

        setState(() {
          weather = {
            'temp': currentData['main']['temp'],
            'feels': currentData['main']['feels_like'],
            'humidity': currentData['main']['humidity'],
            'wind': currentData['wind']['speed'],
            'pressure': currentData['main']['pressure'],
            'condition': currentData['weather'][0]['main'],
            'desc': currentData['weather'][0]['description'],
          };

          forecast = getForecast(forecastData);
        });
      }
    } catch (e) {
      print('Ошибка: $e');
    } finally {
      setState(() {
        loading = false;
      });
    }
  }

  // обработать прогноз
  List<Map<String, dynamic>> getForecast(Map<String, dynamic> data) {
    List<Map<String, dynamic>> result = [];
    var list = data['list']; // список прогнозов

    for (int i = 0; i < list.length; i += 8) {
      if (result.length >= 5) break;
      var item = list[i];
      result.add({
        'time': item['dt'],
        'temp': item['main']['temp'],
        'max': item['main']['temp_max'],
        'min': item['main']['temp_min'],
        'condition': item['weather'][0]['main'],
        'desc': item['weather'][0]['description'],
      });
    }
    return result;
  }

  // иконка погоды
  IconData getIcon(String condition) {
    if (condition == 'Clear') return Icons.wb_sunny;
    if (condition == 'Clouds') return Icons.cloud;
    if (condition == 'Rain' || condition == 'Drizzle') return Icons.grain;
    if (condition == 'Thunderstorm') return Icons.flash_on;
    if (condition == 'Snow') return Icons.ac_unit;
    return Icons.wb_sunny;
  }

  // день недели
  String getDay(int timestamp) {
    var days = ['Вс', 'Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб'];
    var date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    return days[date.weekday % 7];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Погода'),
        backgroundColor: Colors.blue,
      ),
      body: Container(
        color: Colors.white,
        child: Column(
          children: [
            // выбор города
            Padding(
              padding: EdgeInsets.all(16),
              child: DropdownButton<Map<String, dynamic>>(
                value: selectedCity,
                items: cities.map((city) {
                  return DropdownMenuItem(
                    value: city,
                    child: Text(city['name']),
                  );
                }).toList(),
                onChanged: (newCity) {
                  setState(() {
                    selectedCity = newCity;
                    getWeather();
                  });
                },
              ),
            ),

            // контент
            if (weather != null)
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // текущая погода
                      Container(
                        margin: EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Icon(getIcon(weather!['condition']),
                                color: Colors.blue, size: 60),
                            SizedBox(height: 10),
                            Text(
                              '${weather!['temp'].round()}°C',
                              style: TextStyle(fontSize: 40),
                            ),
                            SizedBox(height: 5),
                            Text(weather!['desc']),
                            SizedBox(height: 10),
                            Text(selectedCity!['name'],
                                style: TextStyle(fontSize: 20)),
                            SizedBox(height: 5),
                            Text('Ощущается: ${weather!['feels'].round()}°C',
                                style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      ),

                      // детали
                      Container(
                        margin: EdgeInsets.all(16),
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Влажность'),
                                Text('${weather!['humidity']}%'),
                              ],
                            ),
                            Divider(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Ветер'),
                                Text('${weather!['wind'].round()} м/с'),
                              ],
                            ),
                            Divider(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Давление'),
                                Text('${weather!['pressure']} гПа'),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // прогноз
                      if (forecast.isNotEmpty)
                        Container(
                          margin: EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Прогноз на 5 дней',
                                  style: TextStyle(fontSize: 18)),
                              SizedBox(height: 10),
                              for (var day in forecast)
                                Container(
                                  margin: EdgeInsets.only(bottom: 8),
                                  padding: EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.grey),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      Text(getDay(day['time'])),
                                      SizedBox(width: 20),
                                      Icon(getIcon(day['condition']),
                                          color: Colors.blue),
                                      SizedBox(width: 20),
                                      Expanded(child: Text(day['desc'])),
                                      Text('${day['max'].round()}°'),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}