import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../app/routes/app_navigator.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/localization/l10n_extension.dart';
import '../../../core/network/api_service.dart';
import '../../../features/farms/models/farm_model.dart';
import '../../../features/farms/services/farm_service.dart';

class IrrigationScreen extends StatefulWidget {
  const IrrigationScreen({super.key, this.initialFarmId});

  final String? initialFarmId;

  @override
  State<IrrigationScreen> createState() => _IrrigationScreenState();
}

class _IrrigationScreenState extends State<IrrigationScreen> {
  final FarmService _farmService = FarmService();

  bool _isLoadingFarms = true;
  bool _isLoadingRecommendation = false;
  String? _error;
  List<FarmModel> _farms = [];
  FarmModel? _selectedFarm;
  Map<String, dynamic>? _recommendation;

  @override
  void initState() {
    super.initState();
    _loadFarms();
  }

  Future<void> _loadFarms() async {
    if (!mounted) return;

    setState(() {
      _isLoadingFarms = true;
      _error = null;
    });

    try {
      final farms = await _farmService.fetchFarms();
      if (!mounted) return;

      FarmModel? selected;
      if (widget.initialFarmId != null && widget.initialFarmId!.isNotEmpty) {
        final matches = farms.where((f) => f.id == widget.initialFarmId);
        if (matches.isNotEmpty) {
          selected = matches.first;
        } else {
          setState(() {
            _farms = farms;
            _selectedFarm = null;
            _isLoadingFarms = false;
            _error = context.l10n.farmUnavailable;
          });
          return;
        }
      } else {
        selected = farms.isNotEmpty ? farms.first : null;
      }

      setState(() {
        _farms = farms;
        _selectedFarm = selected;
        _isLoadingFarms = false;
      });

      if (_selectedFarm != null) {
        await _loadRecommendation(_selectedFarm!.id);
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoadingFarms = false;
        _error = 'Unable to load your farms.';
      });
    }
  }

  Future<void> _loadRecommendation(String farmId) async {
    if (!mounted) return;

    setState(() {
      _isLoadingRecommendation = true;
      _error = null;
    });

    try {
      final response = await ApiService.getIrrigationRecommendation(farmId);
      if (!mounted) return;

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        setState(() {
          _recommendation = body;
        });
      } else {
        final detail = _extractError(response.body);
        setState(() {
          _error = detail;
          _recommendation = null;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'Unable to generate the irrigation recommendation.';
        _recommendation = null;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingRecommendation = false;
        });
      }
    }
  }

  Future<void> _onFarmChanged(FarmModel? farm) async {
    if (farm == null) return;
    setState(() {
      _selectedFarm = farm;
      _recommendation = null;
    });
    await _loadRecommendation(farm.id);
  }

  String _extractError(dynamic body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final detail = decoded['detail'];
        if (detail is String && detail.isNotEmpty) return detail;
      }
    } catch (_) {}

    return 'Unable to fetch irrigation recommendation.';
  }

  Color _statusColor(String? status) {
    switch (status) {
      case 'recommended':
      case 'Irrigation Recommended':
        return Colors.orange;
      case 'not_required':
      case 'Irrigation Not Required':
        return Colors.green;
      case 'delay':
      case 'Rain Expected — Delay Irrigation':
        return Colors.blue;
      case 'high':
      case 'High Water Requirement':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _statusIcon(String? status) {
    switch (status) {
      case 'recommended':
      case 'Irrigation Recommended':
        return Icons.water_drop_rounded;
      case 'not_required':
      case 'Irrigation Not Required':
        return Icons.check_circle_rounded;
      case 'delay':
      case 'Rain Expected — Delay Irrigation':
        return Icons.cloud_done_rounded;
      case 'high':
      case 'High Water Requirement':
        return Icons.warning_amber_rounded;
      default:
        return Icons.info_outline_rounded;
    }
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: const TextStyle(color: Colors.grey)),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasFarms = _farms.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.irrigationTitle),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await _loadFarms();
        },
        child: _isLoadingFarms
            ? const Center(child: CircularProgressIndicator())
            : _error != null && !hasFarms
              ? _buildErrorState()
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (hasFarms) ...[
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: DropdownButtonFormField<FarmModel>(
                            initialValue: _selectedFarm,
                            decoration: InputDecoration(
                              labelText: context.l10n.selectFarm,
                              border: const OutlineInputBorder(),
                            ),
                            items: _farms
                                .map(
                                  (farm) => DropdownMenuItem(
                                    value: farm,
                                    child: Text(farm.name),
                                  ),
                                )
                                .toList(),
                            onChanged: _onFarmChanged,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (_isLoadingRecommendation)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 32),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (_recommendation != null)
                      _buildRecommendationCard()
                    else if (!hasFarms)
                      _buildEmptyState()
                    else if (_error != null)
                      _buildErrorState(),
                  ],
                ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.agriculture_rounded, size: 56, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              context.l10n.noFarmsFound,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.farmsEmptySubtitle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () {
                AppNavigator.pushNamed(context, AppRoutes.farms);
              },
              child: Text(context.l10n.myFarms),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.error_outline_rounded, size: 52, color: Colors.red),
            const SizedBox(height: 12),
            Text(
              _error ?? 'Unable to load irrigation recommendation.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _loadFarms,
              child: Text(context.l10n.retry),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationCard() {
    final status = (_recommendation?['status'] ?? 'Unknown').toString();
    final statusCode = (_recommendation?['status_code'] ?? status).toString();
    final cropName = (_recommendation?['crop_name'] ?? 'Crop').toString();
    final farmName = (_recommendation?['farm_name'] ?? 'Farm').toString();
    final action = (_recommendation?['recommended_action'] ?? '').toString();
    final reason = (_recommendation?['reason'] ?? '').toString();
    final nextTime = (_recommendation?['next_recommended_time'] ?? '').toString();
    final temperature = (_recommendation?['temperature'] as num?)?.toStringAsFixed(1) ?? '--';
    final humidity = (_recommendation?['humidity'] as num?)?.toStringAsFixed(0) ?? '--';
    final rainForecast = (_recommendation?['rain_forecast_mm'] as num?)?.toStringAsFixed(1) ?? '--';
    final weather = (_recommendation?['current_weather'] ?? 'Weather unavailable').toString();
    final sourceNote = (_recommendation?['source_note'] ?? '').toString();

    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      _statusIcon(statusCode),
                      color: _statusColor(statusCode),
                      size: 42,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        status,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: _statusColor(statusCode),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _buildDetailRow(context.l10n.farmName, farmName),
                _buildDetailRow(context.l10n.farmCropType, cropName),
                _buildDetailRow(context.l10n.weatherSummary, weather),
                _buildDetailRow(context.l10n.rainForecast, '$rainForecast mm'),
                _buildDetailRow(context.l10n.currentTemperature, '$temperature°C'),
                _buildDetailRow(context.l10n.humidity, '$humidity%'),
                _buildDetailRow(context.l10n.nextIrrigationTime, nextTime),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.recommendedAction,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(action, style: const TextStyle(fontSize: 15)),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 12),
                Text(
                  context.l10n.weatherAdvice,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(reason, style: const TextStyle(fontSize: 15)),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    sourceNote,
                    style: const TextStyle(fontSize: 12, color: Colors.green),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
