import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'WeatherData.dart';
import 'home_page.dart';
import 'Notifications.dart';
import 'DangerPage.dart';

class LiveWeatherForecast extends StatefulWidget {
  const LiveWeatherForecast({super.key});

  @override
  _LiveWeatherForecastState createState() => _LiveWeatherForecastState();
}

class _LiveWeatherForecastState extends State<LiveWeatherForecast> {
  WeatherData? _weatherData;
  List<String> _weatherAlerts = [];

  @override
  void initState() {
    super.initState();
    fetchWeatherData();
    fetchWeatherAlerts();
  }

  Future<void> fetchWeatherData() async {
    String apiKey = "aa78e1b182018a799fb9efed89d86c80";
    String apiUrl =
        "http://api.openweathermap.org/data/2.5/weather?units=metric&q=nashik&appid=$apiKey";

    var response = await http.get(Uri.parse(apiUrl));
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      setState(() {
        _weatherData = WeatherData.fromJson(jsonData);
      });
    } else {
      print('Failed to load weather data');
    }
  }

  Future<void> fetchWeatherAlerts() async {
    String apiKey = "aa78e1b182018a799fb9efed89d86c80";
    String apiUrl =
        "http://api.openweathermap.org/data/2.5/weather?q=nashik&appid=$apiKey";

    var response = await http.get(Uri.parse(apiUrl));
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      List<dynamic> alerts = jsonData['weather'];
      setState(() {
        _weatherAlerts = alerts
            .map((alert) => alert['description'].toString())
            .toList();
      });
    } else {
      print('Failed to load weather alerts');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kumbh Mela Weather - Maharashtra'),
        backgroundColor: const Color(0xFF294A6B),
        automaticallyImplyLeading: false,
      ),
      body: Stack(
        children: [
          Image.asset(
            'assets/kumbh_weather_bg.webp',
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withOpacity(0.1),
                  Colors.white.withOpacity(0.7),
                ],
              ),
            ),
            child: SingleChildScrollView(
              child: Center(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: _weatherData == null
                          ? const CircularProgressIndicator()
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Weather During Kumbh Mela - ${_weatherData!.name}',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Image.network(
                                  'http://openweathermap.org/img/wn/${_weatherData!.icon}.png',
                                  width: 100,
                                  height: 100,
                                ),
                                const SizedBox(height: 20),
                                Table(
                                  border: TableBorder.all(color: Colors.black),
                                  children: [
                                    weatherRow('Temperature', '${_weatherData!.temperature}°C'),
                                    weatherRow('Feels Like', '${_weatherData!.feelsLike}°C'),
                                    weatherRow('Condition', _weatherData!.condition),
                                    weatherRow('Visibility', '${_weatherData!.visibility} km'),
                                    weatherRow('Pressure', '${_weatherData!.pressure} hPa'),
                                    weatherRow('Humidity', '${_weatherData!.humidity}%'),
                                    weatherRow('Wind Speed', '${_weatherData!.windSpeed} km/hr'),
                                  ],
                                ),
                              ],
                            ),
                    ),
                    const SizedBox(height: 20),
                    _weatherAlerts.isEmpty
                        ? const CircularProgressIndicator()
                        : Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Weather Alerts in Nashik:',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                ..._weatherAlerts.map((alert) => Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Icon(Icons.warning, color: Colors.red, size: 20),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            alert,
                                            style:
                                                const TextStyle(color: Colors.black, fontSize: 16),
                                          ),
                                        ),
                                      ],
                                    )),
                              ],
                            ),
                          ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white.withOpacity(0.9),
        currentIndex: 1,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Notifications',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.dangerous),
            label: 'Danger',
          ),
        ],
        onTap: (index) {
          if (index == 0) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const Notifications()),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const HomePage()),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const DangerPage()),
            );
          }
        },
      ),
    );
  }

  TableRow weatherRow(String label, String value) {
    return TableRow(children: [
      Padding(
        padding: const EdgeInsets.all(8.0),
        child: Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(8.0),
        child: Text(
          value,
          style: const TextStyle(color: Colors.black),
        ),
      ),
    ]);
  }
}
