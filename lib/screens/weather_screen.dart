import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  bool _loading = false;
  String _error = '';
  bool _hasSearched = false;

  final String apiKey = 'cbc5950f47641b5a609741b56b361558';
  final TextEditingController _cityController = TextEditingController(
    text: 'Manila',
  );

  String locationLabel = 'Manila';
  int currentTemp = 0;
  String currentDesc = '';
  double humidity = 0;
  double pressure = 0;
  double wind = 0;
  String iconCode = '01d';

  List<_HourItem> hours = [];

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final city = _cityController.text.trim();
    if (city.isEmpty) {
      setState(() => _error = 'Please enter a city name');
      return;
    }

    setState(() {
      _loading = true;
      _error = '';
      _hasSearched = true;
    });

    try {
      final uri = Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric',
      );

      final resp = await http.get(uri);

      if (resp.statusCode != 200) {
        final errorData = jsonDecode(resp.body);
        throw Exception(errorData['message'] ?? 'City not found');
      }

      final json = jsonDecode(resp.body);

      locationLabel = json['name'];
      currentTemp = (json['main']['temp'] as num).round();
      currentDesc = json['weather'][0]['description'].toString();
      humidity = (json['main']['humidity'] as num).toDouble();
      pressure = (json['main']['pressure'] as num).toDouble();
      wind = (json['wind']['speed'] as num).toDouble();
      iconCode = json['weather'][0]['icon'].toString();

      // Generate hourly forecast (simulated)
      hours = List.generate(6, (i) {
        final hour = (DateTime.now().hour + i) % 24;
        return _HourItem(
          label: _formatHour(hour),
          temp: currentTemp + (i - 3),
          iconCode: iconCode,
        );
      });

      setState(() => _loading = false);
    } catch (e) {
      setState(() {
        _loading = false;
        _error = 'Failed to load weather';
      });
    }
  }

  String _formatHour(int hour) {
    final suffix = hour >= 12 ? 'PM' : 'AM';
    int displayHour = hour % 12;
    if (displayHour == 0) displayHour = 12;
    return '$displayHour:00';
  }

  IconData _codeToIcon(String code) {
    if (code.startsWith('01')) return Icons.wb_sunny_outlined;
    if (code.startsWith('02')) return Icons.cloud_queue;
    if (code.startsWith('03') || code.startsWith('04')) return Icons.cloud;
    if (code.startsWith('09') || code.startsWith('10')) return Icons.umbrella;
    if (code.startsWith('11')) return Icons.bolt;
    if (code.startsWith('13')) return Icons.ac_unit;
    return Icons.cloud;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF595959),
      body: Stack(
        children: [
          // background image faded at the bottom
          Positioned.fill(
            child: ShaderMask(
              shaderCallback: (Rect rect) {
                return const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white, // top fully visible
                    Colors.white, // mid still visible
                    Colors.transparent, // fade out at bottom
                  ],
                  stops: [0.0, 0.4, 1.0],
                ).createShader(rect);
              },
              blendMode: BlendMode.dstIn,
              child: Image.asset(
                'assets/images/weather_bg.png',
                fit: BoxFit.cover,
                opacity: const AlwaysStoppedAnimation(0.6),
                errorBuilder: (_, __, ___) =>
                    Container(color: const Color(0xFF595959)),
              ),
            ),
          ),
          // overlay for readability + solid color behind fade
          Positioned.fill(
            child: Container(color: const Color(0xFF595959).withOpacity(0.35)),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
              child: Column(
                children: [
                  // Logo + title
                  Column(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(.3),
                              blurRadius: 10,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset(
                          'assets/images/logo.png',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.color_lens,
                            color: Colors.white,
                            size: 40,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Color Mix Lab',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: .3,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Search bar
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _cityController,
                            style: const TextStyle(
                              color: Color.fromARGB(255, 0, 0, 0),
                            ),
                            decoration: const InputDecoration(
                              hintText: 'Enter city name',
                              hintStyle: TextStyle(
                                color: Color.fromARGB(179, 0, 0, 0),
                              ),
                              border: InputBorder.none,
                            ),
                            onSubmitted: (_) => _load(),
                          ),
                        ),
                        IconButton(
                          onPressed: _load,
                          icon: const Icon(
                            Icons.search,
                            color: Color.fromARGB(255, 0, 0, 0),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // States
                  if (_loading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(48.0),
                        child: Column(
                          children: [
                            CircularProgressIndicator(color: Colors.white),
                            SizedBox(height: 16),
                            Text(
                              'Loading weather...',
                              style: TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (_error.isNotEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.cloud_off,
                              color: Colors.white70,
                              size: 48,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _error,
                              style: const TextStyle(color: Colors.white),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton(
                              onPressed: _load,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white.withOpacity(0.2),
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (!_hasSearched)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(48.0),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.search,
                                color: Colors.white70,
                                size: 64,
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Search for a city\nto view weather',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 16,
                                  height: 1.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 20),
                              ElevatedButton.icon(
                                onPressed: _load,
                                icon: const Icon(Icons.wb_sunny),
                                label: const Text('Get Weather'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white.withOpacity(0.2),
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else ...[
                        _bigCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    locationLabel,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(
                                    Icons.favorite,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '$currentTemp°',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 72,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Text(
                                      currentDesc,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _metricChip(
                              '${humidity.toStringAsFixed(0)}%',
                              'Humidity',
                              Icons.water_drop,
                            ),
                            _metricChip(
                              '${pressure.toStringAsFixed(0)} hPa',
                              'Pressure',
                              Icons.speed,
                            ),
                            _metricChip(
                              '${wind.toStringAsFixed(2)} m/s',
                              'Wind',
                              Icons.air,
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        _bigCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Hourly Forecast',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(height: 14),
                              SizedBox(
                                height: 108,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: hours.length,
                                  separatorBuilder: (_, __) =>
                                  const SizedBox(width: 12),
                                  itemBuilder: (_, i) {
                                    final h = hours[i];
                                    return _hourPill(
                                      icon: _codeToIcon(h.iconCode),
                                      temp: '${h.temp}°',
                                      time: h.label,
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bigCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.12),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.25),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _metricChip(String value, String label, IconData icon) {
    return Container(
      width: 110,
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _hourPill({
    required IconData icon,
    required String temp,
    required String time,
  }) {
    return Container(
      width: 78,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.18),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, size: 22, color: Colors.black54),
          Text(temp, style: const TextStyle(fontWeight: FontWeight.w800)),
          Text(
            time,
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}

class _HourItem {
  final String label;
  final int temp;
  final String iconCode;

  _HourItem({required this.label, required this.temp, required this.iconCode});
}
