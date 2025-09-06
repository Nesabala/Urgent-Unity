// lib/features/user_auth/presentation/pages/WeatherData.dart

import 'dart:convert';
import 'dart:ui'; // ✅ Needed for ImageFilter.blur
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:animate_do/animate_do.dart';

/// ============================================================================
///   WEATHER DATA MODEL
/// ============================================================================

class WeatherData {
  String condition;
  num temperature;
  num feelsLike;
  num pressure;
  num visibility;
  String humidity;
  num windSpeed;
  String country;
  String name;
  String icon;
  List<WeatherData> forecastData;
  List<String> weatherAlerts;

  WeatherData({
    required this.condition,
    required this.temperature,
    required this.feelsLike,
    required this.pressure,
    required this.visibility,
    required this.humidity,
    required this.windSpeed,
    required this.country,
    required this.name,
    required this.icon,
    required this.forecastData,
    required this.weatherAlerts,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    return WeatherData(
      condition: json['weather'][0]['main'],
      temperature: (json['main']['temp']).round(),
      feelsLike: (json['main']['feels_like']).round(),
      visibility: (json['visibility'] / 1000).round(),
      pressure: (json['main']['pressure']),
      humidity: json['main']['humidity'].toString(),
      windSpeed: (json['wind']['speed'] * 3.6),
      country: json['sys']['country'],
      name: json['name'],
      icon: json['weather'][0]['icon'],
      forecastData: [],
      weatherAlerts: [],
    );
  }
}

/// ============================================================================
///   WEATHER SERVICE (OpenWeatherMap API)
/// ============================================================================

class WeatherService {
  final String apiKey = "YOUR_API_KEY"; // 🔑 Replace with your OpenWeatherMap API key

  Future<WeatherData> fetchWeather(String city) async {
    final url =
        "https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric";
    final res = await http.get(Uri.parse(url));
    if (res.statusCode == 200) {
      return WeatherData.fromJson(jsonDecode(res.body));
    } else {
      throw Exception("Failed to load weather data");
    }
  }
}

/// ============================================================================
///   MAIN WEATHER PAGE
/// ============================================================================

class WeatherPage extends StatefulWidget {
  final String city;
  const WeatherPage({super.key, required this.city});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage>
    with TickerProviderStateMixin {
  late Future<WeatherData> _weatherFuture;
  late AnimationController _refreshController;

  @override
  void initState() {
    super.initState();
    _weatherFuture = WeatherService().fetchWeather(widget.city);
    _refreshController =
        AnimationController(vsync: this, duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  void _refreshWeather() {
    setState(() {
      _weatherFuture = WeatherService().fetchWeather(widget.city);
      _refreshController.forward(from: 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("🌤 Weather Dashboard"),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          RotationTransition(
            turns: _refreshController,
            child: IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              onPressed: _refreshWeather,
            ),
          )
        ],
      ),
      body: FutureBuilder<WeatherData>(
        future: _weatherFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                "❌ Error: ${snapshot.error}",
                style: const TextStyle(color: Colors.red, fontSize: 16),
              ),
            );
          }

          final data = snapshot.data!;
          return _buildWeatherUI(data);
        },
      ),
    );
  }

  Widget _buildWeatherUI(WeatherData data) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.deepPurple, Colors.indigo, Colors.blue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),
            FadeInDown(
              child: Text(
                "${data.name}, ${data.country}",
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 5),
            FadeInUp(
              child: Text(
                data.condition,
                style: const TextStyle(fontSize: 18, color: Colors.white70),
              ),
            ),
            const SizedBox(height: 20),

            /// MAIN GLASS CARD
            Expanded(
              child: GlassCard(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _weatherIcon(data.icon),
                    const SizedBox(height: 15),
                    Text(
                      "${data.temperature}°C",
                      style: const TextStyle(
                        fontSize: 52,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "Feels like ${data.feelsLike}°C",
                      style:
                          const TextStyle(fontSize: 16, color: Colors.white70),
                    ),
                    const SizedBox(height: 20),
                    _buildInfoGrid(data),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            /// FORECAST CAROUSEL
            SizedBox(
              height: 180,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: 7,
                itemBuilder: (context, index) {
                  return ForecastCard(day: "Day ${index + 1}");
                },
              ),
            ),

            /// ALERTS SECTION
            if (data.weatherAlerts.isNotEmpty)
              FadeInUp(
                child: Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning, color: Colors.white),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          data.weatherAlerts.join(", "),
                          style: const TextStyle(
                              color: Colors.white, fontSize: 14),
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

  Widget _weatherIcon(String code) {
    IconData icon;
    switch (code) {
      case "01d":
        icon = FontAwesomeIcons.sun;
        break;
      case "01n":
        icon = FontAwesomeIcons.moon;
        break;
      case "02d":
      case "02n":
        icon = FontAwesomeIcons.cloudSun;
        break;
      case "09d":
      case "09n":
        icon = FontAwesomeIcons.cloudRain;
        break;
      case "10d":
      case "10n":
        icon = FontAwesomeIcons.cloudShowersHeavy;
        break;
      case "11d":
      case "11n":
        icon = FontAwesomeIcons.bolt;
        break;
      case "13d":
      case "13n":
        icon = FontAwesomeIcons.snowflake;
        break;
      default:
        icon = FontAwesomeIcons.cloud;
    }
    return BounceInDown(
      child: FaIcon(icon, size: 80, color: Colors.white),
    );
  }

  Widget _buildInfoGrid(WeatherData data) {
    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 2,
      childAspectRatio: 2.5,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _infoTile("💧 Humidity", "${data.humidity}%"),
        _infoTile("🌬 Wind", "${data.windSpeed.toStringAsFixed(1)} km/h"),
        _infoTile("👀 Visibility", "${data.visibility} km"),
        _infoTile("📊 Pressure", "${data.pressure} hPa"),
      ],
    );
  }

  Widget _infoTile(String label, String value) {
    return FadeIn(
      child: Card(
        color: Colors.white.withOpacity(0.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label,
                  style: const TextStyle(
                      fontSize: 14, color: Colors.white70)),
              const SizedBox(height: 4),
              Text(value,
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }
}

/// ============================================================================
///   GLASSMORPHIC CARD WIDGET
/// ============================================================================

class GlassCard extends StatelessWidget {
  final Widget child;
  const GlassCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
        gradient: LinearGradient(
          colors: [Colors.white.withOpacity(0.2), Colors.white.withOpacity(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6), // ✅ Fixed error
          child: child,
        ),
      ),
    );
  }
}

/// ============================================================================
///   FORECAST CARD WIDGET
/// ============================================================================

class ForecastCard extends StatelessWidget {
  final String day;
  const ForecastCard({super.key, required this.day});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white.withOpacity(0.15),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const FaIcon(FontAwesomeIcons.cloudSun,
              size: 32, color: Colors.white),
          const SizedBox(height: 10),
          Text(day,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          const Text("28°C",
              style: TextStyle(color: Colors.white70, fontSize: 14)),
        ],
      ),
    );
  }
}
