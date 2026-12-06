import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../core/localization/l10n_extension.dart';
import '../../../core/network/api_service.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  bool _isLoading = true;
  String? _error;

  Map<String, dynamic>? _summary;

  List<Map<String, dynamic>> _diseaseFrequency = [];
  List<Map<String, dynamic>> _severityDistribution = [];
  List<Map<String, dynamic>> _healthScoreTrend = [];
  List<Map<String, dynamic>> _recentDiagnoses = [];

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  Future<void> _loadAnalytics() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await ApiService.getCropHealthAnalytics();

      if (response.statusCode != 200) {
        throw Exception('Analytics service returned ${response.statusCode}');
      }

      final body = jsonDecode(response.body) as Map<String, dynamic>;

      final data = body['data'] as Map<String, dynamic>;

      final summary = data['summary'] as Map<String, dynamic>;

      final diseaseFrequency =
          (data['disease_frequency'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .toList() ??
          [];

      final severityDistribution =
          (data['severity_distribution'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .toList() ??
          [];

      final healthScoreTrend =
          (data['health_score_trend'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .toList() ??
          [];

      final recentDiagnoses =
          (data['recent_diagnoses'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .toList() ??
          [];

      if (!mounted) return;

      setState(() {
        _summary = summary;
        _diseaseFrequency = diseaseFrequency;
        _severityDistribution = severityDistribution;
        _healthScoreTrend = healthScoreTrend;
        _recentDiagnoses = recentDiagnoses;
      });
    } catch (_) {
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

  String _formatDiseaseName(String disease) {
    return disease.replaceAll('___', ' - ').replaceAll('_', ' ');
  }

  String _formatDate(dynamic value) {
    if (value == null) {
      return context.l10n.unknownDate;
    }

    final date = DateTime.tryParse(value.toString());

    if (date == null) {
      return value.toString();
    }

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Widget _buildMetricCard({
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.green.withValues(alpha: 0.10),
              child: Icon(icon, color: Colors.green),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiseaseFrequencyCard() {
    if (_diseaseFrequency.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Text(context.l10n.noDiseaseFrequencyData),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.diseaseFrequency,
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            ..._diseaseFrequency.map((item) {
              final disease = item['disease']?.toString() ?? 'Unknown';

              final count = item['count'] ?? 0;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    const Icon(Icons.bug_report_outlined, color: Colors.green),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _formatDiseaseName(disease),
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$count',
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildSeverityCard() {
    if (_severityDistribution.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Text(context.l10n.noSeverityData),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.severityDistribution,
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            ..._severityDistribution.map((item) {
              final severity = item['severity']?.toString() ?? '';

              final count = item['count'] ?? 0;

              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.warning_amber_outlined),
                title: Text(context.localizedSeverity(severity)),
                trailing: Text(
                  '$count',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthTrendCard() {
    if (_healthScoreTrend.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Text(context.l10n.noHealthTrendData),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.healthScoreTrend,
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.healthScoreHistoryNote,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 14),
            ..._healthScoreTrend.map((item) {
              final score = (item['health_score'] as num?)?.toInt() ?? 0;

              final disease =
                  item['disease']?.toString() ?? context.l10n.unknownDisease;

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _formatDiseaseName(disease),
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ),
                        Text(
                          '$score/100',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: score / 100,
                        minHeight: 8,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _formatDate(item['date']),
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentDiagnosesCard() {
    if (_recentDiagnoses.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Text(context.l10n.noRecentDiagnoses),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.recentDiagnosesTitle,
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ..._recentDiagnoses.map((item) {
              final disease =
                  item['disease']?.toString() ?? context.l10n.unknownDisease;

              final confidence = (item['confidence'] as num?)?.toDouble() ?? 0;

              final severity = item['severity']?.toString() ?? '';

              final healthScore = (item['health_score'] as num?)?.toInt() ?? 0;

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey.withValues(alpha: 0.06),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _formatDiseaseName(disease),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        context.l10n.confidenceValue(
                          confidence.toStringAsFixed(2),
                        ),
                      ),
                      Text(
                        context.l10n.severityValue(
                          context.localizedSeverity(severity),
                        ),
                      ),
                      Text(
                        '${context.l10n.healthScore}: '
                        '$healthScore/100',
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatDate(item['created_at']),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.cropHealthAnalytics),
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _loadAnalytics,
            icon: const Icon(Icons.refresh),
            tooltip: context.l10n.refresh,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 12),
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _loadAnalytics,
                      icon: const Icon(Icons.refresh),
                      label: Text(context.l10n.retry),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadAnalytics,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    context.l10n.yourCropHealthOverview,
                    style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.analyticsHistoryNote,
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 20),

                  // Summary metrics
                  if (_summary != null) ...[
                    _buildMetricCard(
                      icon: Icons.analytics_outlined,
                      title: context.l10n.totalDiagnoses,
                      value: '${_summary!['total_diagnoses'] ?? 0}',
                      subtitle: context.l10n.savedDiagnosisRecords,
                    ),
                    _buildMetricCard(
                      icon: Icons.percent,
                      title: context.l10n.averageConfidence,
                      value:
                          '${(_summary!['average_confidence'] as num?)?.toStringAsFixed(2) ?? '0.00'}%',
                      subtitle: context.l10n.aiPredictionConfidence,
                    ),
                    _buildMetricCard(
                      icon: Icons.health_and_safety_outlined,
                      title: context.l10n.averageHealthScore,
                      value:
                          '${(_summary!['average_health_score'] as num?)?.toStringAsFixed(2) ?? '0.00'}/100',
                      subtitle: context.l10n.basedOnSavedDiagnoses,
                    ),
                  ],

                  const SizedBox(height: 12),

                  _buildDiseaseFrequencyCard(),

                  const SizedBox(height: 12),

                  _buildSeverityCard(),

                  const SizedBox(height: 12),

                  _buildHealthTrendCard(),

                  const SizedBox(height: 12),

                  _buildRecentDiagnosesCard(),

                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }
}
