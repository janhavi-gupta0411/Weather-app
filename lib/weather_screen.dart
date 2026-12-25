import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:weather_app/additional_into_item.dart';
import 'package:weather_app/hourly_forecaste_item.dart';
import 'package:http/http.dart' as http;

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  double temp = 0;

  @override
  void initState() {
    super.initState();
    getCurrentWeather();
  }

  Future<Map<String, dynamic>> getCurrentWeather() async {
    try {
      final openWeatherMapApiKey = dotenv.env['openWeatherMapApiKey']?.trim();
      if (openWeatherMapApiKey == null || openWeatherMapApiKey.isEmpty) {
        throw Exception(
          'Missing OpenWeatherMap API key in assets/weather.env.',
        );
      }
      String cityName = 'London';
      final res = await http.get(
        Uri.parse(
          //uri=uniform resource identifier
          'https://api.openweathermap.org/data/2.5/forecast?q=$cityName&APPID=$openWeatherMapApiKey',
        ),
      );
      final data = jsonDecode(res.body);
      if (data['cod'] != '200') {
        throw Exception('An unexpected error occurred.');
      }

      return data;
    } catch (e) {
      throw e.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Weather App',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              getCurrentWeather();
              setState(() {});
            },
          ),
        ],
      ),
      body: FutureBuilder(
        future: getCurrentWeather(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }

          final data = snapshot.data!;

          final currentWeatherData = data['list'][0];

          final currentTemp = currentWeatherData['main']['temp'];
          final currentWeather = currentWeatherData['weather'][0]['main'];

          final humidity = currentWeatherData['main']['humidity'];
          final windSpeed = currentWeatherData['wind']['speed'];
          final pressure = currentWeatherData['main']['pressure'];

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                //main card
                SizedBox(
                  width: double.infinity,
                  child: Card(
                    elevation: 10,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              Text(
                                '$currentTemp K',
                                style: TextStyle(
                                  fontSize: 35,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 16),
                              Icon(
                                currentWeather == 'Clear'
                                    ? Icons.sunny
                                    : currentWeather == 'Rain'
                                    ? Icons.cloudy_snowing
                                    : Icons.cloud,
                                size: 70,
                              ),
                              SizedBox(height: 16),
                              Text(
                                '$currentWeather',
                                style: TextStyle(fontSize: 20),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Hourly Forecast',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: [
                      // for (int i = 0; i < 5; i++)
                      //   HourlyForecastItem(
                      //     time: data['list'][i + 1]['dt_txt'].substring(11, 16),
                      //     icon:
                      //         data['list'][i + 1]['weather'][0]['main'] ==
                      //             'Clear'
                      //         ? Icons.sunny
                      //         : data['list'][i + 1]['weather'][0]['main'] ==
                      //               'Rain'
                      //         ? Icons.cloudy_snowing
                      //         : Icons.cloud,
                      //     temperature: data['list'][i + 1]['main']['temp']
                      //         .toString(),
                      //   ),
                      SizedBox(
                        height: 120,
                        child: ListView.builder(
                          shrinkWrap: true,
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: 5,
                          itemBuilder: (context, index) {
                            final forecastData = data['list'][index + 1];
                            final forecastTime = forecastData['dt_txt']
                                .substring(11, 16);
                            final forecastIcon =
                                forecastData['weather'][0]['main'] == 'Clear'
                                ? Icons.sunny
                                : forecastData['weather'][0]['main'] == 'Rain'
                                ? Icons.cloudy_snowing
                                : Icons.cloud;
                            final forecastTemp = forecastData['main']['temp']
                                .toString();

                            return HourlyForecastItem(
                              time: forecastTime,
                              icon: forecastIcon,
                              temperature: forecastTemp,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                //weather forecaste cards
                const SizedBox(height: 20),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Additional Information',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  spacing: 60,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    AdditionalInfoItem(
                      icon: Icons.water_drop,
                      label: 'Humidity',
                      value: '$humidity',
                    ),
                    AdditionalInfoItem(
                      icon: Icons.air,
                      label: 'Wind Speed',
                      value: '$windSpeed km/h',
                    ),
                    AdditionalInfoItem(
                      icon: Icons.speed,
                      label: 'Pressure',
                      value: '$pressure hPa',
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
