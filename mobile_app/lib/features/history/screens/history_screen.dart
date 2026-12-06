import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../app/routes/app_navigator.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/localization/l10n_extension.dart';
import '../../../core/network/api_service.dart';
import '../../qr_code/screens/qr_display_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, this.initialFarmId});

  final String? initialFarmId;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool _isLoading = true;
  String? _errorMessage;

  List<Map<String, dynamic>> _history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await ApiService.getDiagnosisHistory();

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data is List) {
          setState(() {
            _history = data.whereType<Map<String, dynamic>>().toList();
            _isLoading = false;
          });
        } else {
          setState(() {
            _history = [];
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _errorMessage = 'Unable to load diagnosis history.';
          _isLoading = false;
        });
      }
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _errorMessage = context.l10n.serverError;
        _isLoading = false;
      });
    }
  }

  void _openQrDisplay(String diagnosisId, String diseaseName) {
    AppNavigator.pushNamed(
      context,
      AppRoutes.qrDisplay,
      arguments: QrDisplayScreenArguments(
        type: 'diagnosis',
        targetId: diagnosisId,
        initialTitle: diseaseName,
      ),
    );
  }

  void _openQrScanner() {
    AppNavigator.pushNamed(context, AppRoutes.qrScanner);
  }

  String _formatDiseaseName(String disease) {
    return disease.replaceAll('___', ' - ').replaceAll('_', ' ');
  }

  String _formatDate(String? date) {
    if (date == null) return 'Unknown date';

    try {
      DateTime parsedDate = DateTime.parse(date);

      // Backend timestamps without timezone are treated as UTC.
      if (!date.endsWith('Z') && !date.contains('+')) {
        parsedDate = DateTime.utc(
          parsedDate.year,
          parsedDate.month,
          parsedDate.day,
          parsedDate.hour,
          parsedDate.minute,
          parsedDate.second,
          parsedDate.millisecond,
          parsedDate.microsecond,
        );
      }

      parsedDate = parsedDate.toLocal();

      final day = parsedDate.day.toString().padLeft(2, '0');
      final month = parsedDate.month.toString().padLeft(2, '0');
      final year = parsedDate.year;

      final hour = parsedDate.hour % 12 == 0 ? 12 : parsedDate.hour % 12;

      final minute = parsedDate.minute.toString().padLeft(2, '0');

      final period = parsedDate.hour >= 12 ? 'PM' : 'AM';

      return '$day/$month/$year \u2022 $hour:$minute $period';
    } catch (_) {
      return date;
    }
  }

  Color _severityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'severe':
        return Colors.red;
      case 'moderate':
        return Colors.orange;
      case 'mild':
        return Colors.amber.shade700;
      case 'healthy':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Widget _buildHistoryCard(Map<String, dynamic> item) {
    final disease = item['disease']?.toString() ?? 'Unknown disease';

    final confidence = item['confidence'];

    final severity = item['severity']?.toString() ?? 'Unknown';

    final healthScore = item['health_score'];

    final filename = item['filename']?.toString() ?? 'Unknown image';

    final createdAt = item['created_at']?.toString();

    // Resolve the record ID from common field names the backend may use.
    final diagnosisId =
        (item['id'] ?? item['_id'] ?? '').toString();

    final confidenceText = confidence is num
        ? '${confidence.toStringAsFixed(2)}%'
        : '$confidence';

    final healthScoreText = healthScore is num
        ? '${healthScore.toInt()} / 100'
        : '$healthScore';

    final severityColor = _severityColor(severity);

    final formattedDisease = _formatDiseaseName(disease);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.local_florist,
                    color: Colors.green,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.detectedDisease,
                        style: const TextStyle(fontSize: 13, color: Colors.grey),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formattedDisease,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                // QR Code button — only shown when the record has an ID.
                if (diagnosisId.isNotEmpty)
                  IconButton(
                    onPressed: () =>
                        _openQrDisplay(diagnosisId, formattedDisease),
                    icon: const Icon(Icons.qr_code_2_rounded),
                    color: Colors.green,
                    tooltip: context.l10n.generateQrCode,
                  ),
              ],
            ),

            const SizedBox(height: 18),

            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    icon: Icons.analytics,
                    label: context.l10n.confidence,
                    value: confidenceText,
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    icon: Icons.health_and_safety,
                    label: context.l10n.cropHealthScore,
                    value: healthScoreText,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            Row(
              children: [
                const Icon(Icons.warning_amber_rounded, size: 20),
                const SizedBox(width: 8),
                Text(
                  '${context.l10n.severityLevel}: ',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Text(
                  context.localizedSeverity(severity),
                  style: TextStyle(
                    color: severityColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.image_outlined, size: 20, color: Colors.grey),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    filename,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                const Icon(Icons.calendar_today, size: 18, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  _formatDate(createdAt),
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 22, color: Colors.green),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 20),
            Text(
              context.l10n.noHistoryTitle,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              context.l10n.noHistorySubtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.historyTitle),
        actions: [
          // Scan QR code to quickly open a diagnosis record.
          IconButton(
            onPressed: _openQrScanner,
            icon: const Icon(Icons.qr_code_scanner),
            tooltip: context.l10n.scanQrCode,
          ),
          IconButton(
            onPressed: _isLoading ? null : _loadHistory,
            icon: const Icon(Icons.refresh),
            tooltip: context.l10n.refresh,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.cloud_off, size: 60, color: Colors.grey),
                    const SizedBox(height: 16),
                    Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: _loadHistory,
                      icon: const Icon(Icons.refresh),
                      label: Text(context.l10n.retry),
                    ),
                  ],
                ),
              ),
            )
          : _history.isEmpty
          ? _buildEmptyState()
          : RefreshIndicator(
              onRefresh: _loadHistory,
              child: ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: _history.length,
                itemBuilder: (context, index) {
                  return _buildHistoryCard(_history[index]);
                },
              ),
            ),
    );
  }
}
