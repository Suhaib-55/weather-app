import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:new_10/bloc/weather_bloc_bloc.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<String> _popularCities = <String>[
    'Riyadh',
    'Jeddah',
    'Dubai',
    'Cairo',
    'London',
    'Paris',
  ];

  Future<void> _showCityPicker() async {
    final TextEditingController controller = TextEditingController();
    final String? cityName = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('تغيير المنطقة'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'اكتب اسم المدينة بالإنجليزية',
            ),
            onSubmitted: (value) => Navigator.of(context).pop(value),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(controller.text),
              child: const Text('تطبيق'),
            ),
          ],
        );
      },
    );

    final String selectedCity = (cityName ?? '').trim();
    if (selectedCity.isNotEmpty && mounted) {
      context.read<WeatherBlocBloc>().add(FetchWeatherByCity(selectedCity));
    }
  }

  Widget getWeatherIcon(int code, {double size = 120}) {
    switch (code) {
      case >= 200 && < 300:
        return Icon(Icons.thunderstorm, color: Colors.amber, size: size);
      case >= 300 && < 400:
        return Icon(Icons.grain, color: Colors.lightBlueAccent, size: size);
      case >= 500 && < 600:
        return Icon(Icons.umbrella, color: Colors.lightBlue, size: size);
      case >= 600 && < 700:
        return Icon(Icons.ac_unit, color: Colors.white, size: size);
      case >= 700 && < 800:
        return Icon(Icons.foggy, color: Colors.blueGrey, size: size);
      case == 800:
        return Icon(Icons.wb_sunny, color: Colors.orangeAccent, size: size);
      case > 800 && <= 804:
        return Icon(Icons.cloud, color: Colors.white70, size: size);
      default:
        return Icon(Icons.cloud, color: Colors.white70, size: size);
    }
  }

  Widget _metricTile({
    required IconData icon,
    required String title,
    required String value,
    required Color accent,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accent.withValues(alpha: 0.22),
            const Color(0xFF151B30).withValues(alpha: 0.9),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.55)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.25),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1020),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle:
            const SystemUiOverlayStyle(statusBarBrightness: Brightness.dark),
        title: const Text(
          'Weather Now',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: _showCityPicker,
            icon: const Icon(Icons.search),
            tooltip: 'تغيير المنطقة',
          ),
        ],
      ),
      body: Stack(
        children: [
          Align(
            alignment: const AlignmentDirectional(2.2, -1.1),
            child: Container(
              height: 220,
              width: 220,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF6C4DF6),
              ),
            ),
          ),
          Align(
            alignment: const AlignmentDirectional(-2.2, -0.8),
            child: Container(
              height: 240,
              width: 240,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF2D9CDB),
              ),
            ),
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 120, sigmaY: 120),
            child: const SizedBox.expand(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: BlocBuilder<WeatherBlocBloc, WeatherBlocState>(
              builder: (context, state) {
                if (state is WeatherBlocSuccess) {
                  final weather = state.weather;
                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 40,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemBuilder: (context, index) {
                              final city = _popularCities[index];
                              return ActionChip(
                                backgroundColor: const Color(0xFF1E2A4A)
                                    .withValues(alpha: 0.95),
                                side: BorderSide(
                                  color: const Color(0xFF5C7CFA)
                                      .withValues(alpha: 0.65),
                                ),
                                label: Text(
                                  city,
                                  style: const TextStyle(
                                    color: Color(0xFFEAF1FF),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                                onPressed: () {
                                  context
                                      .read<WeatherBlocBloc>()
                                      .add(FetchWeatherByCity(city));
                                },
                              );
                            },
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 8),
                            itemCount: _popularCities.length,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            gradient: const LinearGradient(
                              colors: [Color(0xFF2B3A67), Color(0xFF1A213F)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.15),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '📍 ${weather.areaName ?? 'Unknown'}',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${weather.temperature?.celsius?.round() ?? '--'}°C',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 52,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        Text(
                                          (weather.weatherMain ?? 'Unknown')
                                              .toUpperCase(),
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            letterSpacing: 1,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  getWeatherIcon(
                                    weather.weatherConditionCode ?? 800,
                                    size: 90,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                DateFormat('EEEE dd MMM •').add_jm().format(
                                      weather.date ?? DateTime.now(),
                                    ),
                                style: const TextStyle(color: Colors.white60),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'تفاصيل اليوم',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _metricTile(
                                icon: Icons.wb_twilight,
                                title: 'Sunrise',
                                value: DateFormat()
                                    .add_jm()
                                    .format(weather.sunrise ?? DateTime.now()),
                                accent: const Color(0xFFFFA726),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _metricTile(
                                icon: Icons.nightlight_round,
                                title: 'Sunset',
                                value: DateFormat()
                                    .add_jm()
                                    .format(weather.sunset ?? DateTime.now()),
                                accent: const Color(0xFF7E57C2),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _metricTile(
                                icon: Icons.trending_up,
                                title: 'Temp Max',
                                value:
                                    '${weather.tempMax?.celsius?.round() ?? '--'}°C',
                                accent: const Color(0xFFEF5350),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _metricTile(
                                icon: Icons.trending_down,
                                title: 'Temp Min',
                                value:
                                    '${weather.tempMin?.celsius?.round() ?? '--'}°C',
                                accent: const Color(0xFF42A5F5),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }
                if (state is WeatherBlocLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is WeatherBlocFailure) {
                  return Center(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.07),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: const Text(
                        'تعذر جلب الطقس.\nتأكد من المفتاح أو الإنترنت، ثم جرّب تغيير المنطقة.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}
