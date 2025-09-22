import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env"); // Load environment variables
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: WeatherHomePage(),
    );
  }
}

class WeatherHomePage extends StatefulWidget {
  const WeatherHomePage({super.key});

  @override
  State<WeatherHomePage> createState() => _WeatherHomePageState();
}

class _WeatherHomePageState extends State<WeatherHomePage> {
  final TextEditingController _cityController = TextEditingController();
  String city = '';
  String region = '';
  String country = '';
  Map<String, dynamic>? weatherData;
  List<dynamic> forecastData = [];
  String dateTime = '';
  bool isDay = true;
  bool isEvening = false;

  final String apiKey = dotenv.env['WEATHER_API_KEY'] ?? '';

  @override
  void initState() {
    super.initState();
    _requestLocationAndFetchWeather();
  }

  Future<void> _requestLocationAndFetchWeather() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _fetchWeatherByCity("New Delhi");
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      _fetchWeatherByCity("New Delhi");
      return;
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      _fetchWeatherByCoordinates(position.latitude, position.longitude);
    } catch (e) {
      debugPrint("Location error: $e");
      _fetchWeatherByCity("New Delhi");
    }
  }

  Future<void> _fetchWeatherByCoordinates(double lat, double lon) async {
    final url =
        'https://api.weatherapi.com/v1/forecast.json?key=$apiKey&q=$lat,$lon&days=6&aqi=no&alerts=no';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _updateWeatherState(data);
      } else {
        _fetchWeatherByCity("New Delhi");
      }
    } catch (e) {
      debugPrint("Error fetching weather by coordinates: $e");
    }
  }

  Future<void> _fetchWeatherByCity(String cityName) async {
    final url =
        'https://api.weatherapi.com/v1/forecast.json?key=$apiKey&q=$cityName&days=6&aqi=no&alerts=no';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _updateWeatherState(data);
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('City not found')));
      }
    } catch (e) {
      debugPrint("Error fetching weather by city: $e");
    }
  }

  void _updateWeatherState(dynamic data) {
    setState(() {
      weatherData = data['current'];
      forecastData = List.from(data['forecast']['forecastday']);
      if (forecastData.isNotEmpty) forecastData.removeAt(0);

      city = data['location']['name'];
      region = data['location']['region'];
      country = data['location']['country'];

      dateTime = DateFormat(
        'EEEE, MMM d, yyyy – hh:mm a',
      ).format(DateTime.parse(data['location']['localtime']));
      isDay = data['current']['is_day'] == 1;

      final localTime = DateTime.parse(data['location']['localtime']);
      final hour = localTime.hour;
      isEvening = (hour >= 17 && hour <= 19 && isDay);
    });
  }

  @override
  Widget build(BuildContext context) {
    final gradientColors = isDay && !isEvening
        ? [
            Colors.blue.shade400,
            Colors.lightBlue.shade200,
            Colors.orange.shade100,
          ]
        : isEvening
        ? [
            Colors.deepOrange.shade400,
            Colors.purple.shade600,
            Colors.indigo.shade900,
          ]
        : [Colors.indigo.shade900, Colors.blueGrey.shade900, Colors.black87];

    final titleStyle = TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.bold,
      color: isDay && !isEvening
          ? Colors.blue.shade900
          : isEvening
          ? Colors.orangeAccent
          : Colors.purpleAccent.shade100,
    );

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text("🌦️ Weather App", style: titleStyle),
          centerTitle: true,
        ),
        body: weatherData == null
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Search bar
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: TextField(
                          controller: _cityController,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: '🔍 Search city...',
                            hintStyle: const TextStyle(color: Colors.white70),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 15,
                              horizontal: 20,
                            ),
                            suffixIcon: IconButton(
                              icon: const Icon(
                                Icons.search,
                                color: Colors.white,
                              ),
                              onPressed: () {
                                if (_cityController.text.isNotEmpty) {
                                  _fetchWeatherByCity(_cityController.text);
                                }
                              },
                            ),
                          ),
                          onSubmitted: (value) {
                            if (value.isNotEmpty) {
                              _fetchWeatherByCity(value);
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                      // City + Date
                      Text(
                        '$city${region.isNotEmpty ? ", $region" : ""}, $country\n$dateTime',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Weather icon + temp
                      Icon(
                        _getWeatherIcon(weatherData!['condition']['text']),
                        size: 100,
                        color: Colors.yellowAccent,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${weatherData!['temp_c'].round()}°C',
                        style: const TextStyle(
                          fontSize: 60,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        weatherData!['condition']['text'],
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w400,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 20),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          WeatherInfoCard(
                            icon: Icons.air,
                            label: "Wind",
                            value: '${weatherData!['wind_kph']} km/h',
                          ),
                          WeatherInfoCard(
                            icon: Icons.water_drop,
                            label: "Humidity",
                            value: '${weatherData!['humidity']}%',
                          ),
                          WeatherInfoCard(
                            icon: Icons.cloud,
                            label: "Cloud",
                            value: '${weatherData!['cloud']}%',
                          ),
                          WeatherInfoCard(
                            icon: Icons.umbrella,
                            label: "Rain",
                            value:
                                '${weatherData!['precip_mm'] > 0 ? weatherData!['precip_mm'] : 0} mm',
                          ),
                        ],
                      ),
                      const SizedBox(height: 25),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "2-Day Forecast",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      SizedBox(
                        height: 220,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: forecastData.length,
                          itemBuilder: (context, index) {
                            final item = forecastData[index];
                            final date = DateFormat(
                              'EEE, d MMM',
                            ).format(DateTime.parse(item['date']));
                            final avgTemp = item['day']['avgtemp_c'];
                            final condition = item['day']['condition']['text'];
                            final chanceOfRain =
                                item['day']['daily_chance_of_rain'];
                            final wind = item['day']['maxwind_kph'];
                            final humidity = item['day']['avghumidity'];

                            return ForecastCard(
                              day: date,
                              temp: '${avgTemp.round()}°C',
                              icon: _getWeatherIcon(condition),
                              precipitation: '$chanceOfRain%',
                              wind: '$wind km/h',
                              humidity: '$humidity%',
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  IconData _getWeatherIcon(String condition) {
    final cond = condition.toLowerCase();
    if (cond.contains('sun') || cond.contains('clear')) return Icons.wb_sunny;
    if (cond.contains('cloud')) return Icons.cloud;
    if (cond.contains('rain')) return Icons.beach_access;
    if (cond.contains('snow')) return Icons.ac_unit;
    if (cond.contains('thunder')) return Icons.flash_on;
    return Icons.wb_cloudy;
  }
}

class WeatherInfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const WeatherInfoCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 30, color: Colors.white),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 16, color: Colors.white)),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }
}

class ForecastCard extends StatelessWidget {
  final String day;
  final String temp;
  final IconData icon;
  final String precipitation;
  final String wind;
  final String humidity;

  const ForecastCard({
    super.key,
    required this.day,
    required this.temp,
    required this.icon,
    required this.precipitation,
    required this.wind,
    required this.humidity,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(right: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: Colors.white.withOpacity(0.2),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              day,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            Icon(icon, size: 40, color: Colors.yellowAccent),
            const SizedBox(height: 10),
            Text(
              temp,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "💧 Rain: $precipitation",
              style: const TextStyle(fontSize: 14, color: Colors.white70),
            ),
            Text(
              "💨 $wind",
              style: const TextStyle(fontSize: 14, color: Colors.white70),
            ),
            Text(
              "💦 $humidity",
              style: const TextStyle(fontSize: 14, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
