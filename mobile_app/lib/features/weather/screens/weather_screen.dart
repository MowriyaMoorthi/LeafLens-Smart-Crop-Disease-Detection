import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../core/localization/l10n_extension.dart';
import '../../../core/network/api_service.dart';
import '../../../services/notification_service.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  bool _isLoading = false;
  String? _error;

  double? _temperature;
  double? _humidity;
  double? _rain;
  String? _timezone;

  int? _riskScore;
  String? _riskLevel;
  String? _riskLevelCode;
  String? _advice;
  List<String> _reasons = [];

  // Prevent repeated notifications during the same Weather screen session.
  bool _highRiskNotificationShown = false;

  // Chennai coordinates for initial testing.
  // Later we can replace these with the user's farm location.
  static const double _latitude = 13.0827;
  static const double _longitude = 80.2707;

  @override
  void initState() {
    super.initState();
    _loadWeather();
  }

  Future<void> _loadWeather() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final response = await ApiService.getWeather(
        latitude: _latitude,
        longitude: _longitude,
      );

      if (response.statusCode != 200) {
        throw Exception('Weather service returned ${response.statusCode}');
      }

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final data = body['data'] as Map<String, dynamic>;

      final current = data['current'] as Map<String, dynamic>;
      final diseaseRisk = data['disease_risk'] as Map<String, dynamic>;

      final temperature = (current['temperature'] as num?)?.toDouble();

      final humidity = (current['humidity'] as num?)?.toDouble();

      final rain = (current['rain'] as num?)?.toDouble();

      final timezone = data['timezone']?.toString();

      final riskScore = (diseaseRisk['risk_score'] as num?)?.toInt();

      final riskLevel = diseaseRisk['risk_level']?.toString();
      final riskLevelCode = diseaseRisk['risk_level_code']?.toString();

      final advice = diseaseRisk['advice']?.toString();

      final reasons =
          (diseaseRisk['reasons'] as List<dynamic>?)
              ?.map((item) => item.toString())
              .toList() ??
          [];

      if (!mounted) return;

      setState(() {
        _temperature = temperature;
        _humidity = humidity;
        _rain = rain;
        _timezone = timezone;

        _riskScore = riskScore;
        _riskLevel = riskLevel;
        _riskLevelCode = riskLevelCode;
        _advice = advice;
        _reasons = reasons;
      });

      // ---------------------------------------------------------
      // Weather disease-risk notification
      // ---------------------------------------------------------
      if ((riskLevelCode ?? riskLevel)?.toLowerCase() == 'high') {
        if (!_highRiskNotificationShown) {
          await NotificationService.instance.showWeatherRiskAlert(
            riskLevel: riskLevel ?? 'High',
            riskScore: riskScore ?? 0,
            advice: advice ?? 'Please monitor your crop carefully.',
          );

          _highRiskNotificationShown = true;
        }
      } else {
        // Allow a new notification later if risk becomes High again.
        _highRiskNotificationShown = false;
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = context.l10n.serverError;
      });
    }

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });
  }

  Color _riskColor() {
    switch ((_riskLevelCode ?? _riskLevel)?.toLowerCase()) {
      case 'high':
        return Colors.red;
      case 'moderate':
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  IconData _riskIcon() {
    switch ((_riskLevelCode ?? _riskLevel)?.toLowerCase()) {
      case 'high':
        return Icons.warning_rounded;
      case 'moderate':
        return Icons.info_rounded;
      default:
        return Icons.check_circle_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.weatherTitle)),
      body: RefreshIndicator(
        onRefresh: _loadWeather,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              context.l10n.currentTemperature,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 16),

            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: CircularProgressIndicator(),
                ),
              ),

            if (_error != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Icon(Icons.cloud_off, size: 48),
                      const SizedBox(height: 12),
                      Text(_error!, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _loadWeather,
                        child: Text(context.l10n.retry),
                      ),
                    ],
                  ),
                ),
              ),

            if (!_isLoading && _error == null && _temperature != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Icon(Icons.wb_sunny_rounded, size: 56),
                      const SizedBox(height: 12),
                      Text(
                        '${_temperature!.toStringAsFixed(1)}°C',
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${context.l10n.humidity}: '
                        '${_humidity?.toStringAsFixed(0) ?? '--'}%',
                      ),
                      Text(
                        '${context.l10n.rainForecast}: '
                        '${_rain?.toStringAsFixed(1) ?? '--'} mm',
                      ),
                      if (_timezone != null)
                        Text(
                          _timezone!,
                          style: const TextStyle(color: Colors.grey),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Text(
                context.l10n.diseaseRiskIndicator,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Icon(_riskIcon(), size: 60, color: _riskColor()),
                      const SizedBox(height: 10),
                      Text(
                        _riskLevel ?? context.l10n.noInformationAvailable,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: _riskColor(),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${context.l10n.riskScore}: ${_riskScore ?? '--'}/100',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              if (_reasons.isNotEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.weatherAdvice,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ..._reasons.map(
                          (reason) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('• '),
                                Expanded(child: Text(reason)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              if (_advice != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.weatherAdvice,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(_advice!),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 12),

              Text(
                context.l10n.weatherRiskDisclaimer,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
