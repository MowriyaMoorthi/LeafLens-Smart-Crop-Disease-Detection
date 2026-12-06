import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../app/routes/app_navigator.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/localization/l10n_extension.dart';
import '../../../core/network/api_service.dart';
import '../../../core/widgets/language_selector_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoadingHistory = true;
  List<Map<String, dynamic>> _history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      final response = await ApiService.getDiagnosisHistory();

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data is List) {
          setState(() {
            _history = data.whereType<Map<String, dynamic>>().toList();
            _isLoadingHistory = false;
          });
        } else {
          setState(() {
            _history = [];
            _isLoadingHistory = false;
          });
        }
      } else {
        setState(() {
          _isLoadingHistory = false;
        });
      }
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isLoadingHistory = false;
      });
    }
  }

  void _openProfile() {
    AppNavigator.pushNamed(context, AppRoutes.profile);
  }

  void _openDetection() {
    AppNavigator.pushNamed(context, AppRoutes.diseaseDetection);
  }

  void _openHistory() {
    AppNavigator.pushNamed(context, AppRoutes.history).then((_) {
      _loadHistory();
    });
  }

  void _openWeather() {
    AppNavigator.pushNamed(context, AppRoutes.weather);
  }

  void _openIrrigation() {
    AppNavigator.pushNamed(context, AppRoutes.irrigation);
  }

  void _openCropGrowth() {
    AppNavigator.pushNamed(context, AppRoutes.cropGrowth);
  }

  void _openYieldPrediction() {
    AppNavigator.pushNamed(context, AppRoutes.yieldPrediction);
  }

  void _openCropRecommendation() {
    AppNavigator.pushNamed(context, AppRoutes.cropRecommendation);
  }

  void _openTreatmentCost() {
    AppNavigator.pushNamed(context, AppRoutes.treatmentCost);
  }

  void _openNutrient() {
    AppNavigator.pushNamed(context, AppRoutes.nutrientAdvisory);
  }

  void _openAnalytics() {
    AppNavigator.pushNamed(context, AppRoutes.diagnosis);
  }

  void _openFarms() {
    AppNavigator.pushNamed(context, AppRoutes.farms);
  }

  void _openNotifications() {
    AppNavigator.pushNamed(context, AppRoutes.notifications);
  }

  void _openForum() {
    AppNavigator.pushNamed(context, AppRoutes.forum);
  }

  void _openQrScanner() {
    AppNavigator.pushNamed(context, AppRoutes.qrScanner);
  }


  String _formatDiseaseName(String disease) {
    return disease.trim().isEmpty
        ? 'Unknown disease'
        : disease.replaceAll('___', ' - ').replaceAll('_', ' ');
  }

  num? _parseNumericValue(dynamic value) {
    if (value is num) return value;
    if (value is String) return num.tryParse(value);
    return null;
  }

  String _formatConfidence(dynamic value) {
    final parsed = _parseNumericValue(value);
    if (parsed == null) return value?.toString() ?? 'N/A';
    return '${parsed.toStringAsFixed(2)}%';
  }

  String _formatHealthScore(dynamic value) {
    final parsed = _parseNumericValue(value);
    if (parsed == null) return value?.toString() ?? 'N/A';
    return '${parsed.toInt()} / 100';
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

  Widget _buildQuickAction({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Icon(icon, size: 32, color: Colors.green),
                const SizedBox(height: 10),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRecentDiagnosis() {
    final l10n = context.l10n;

    if (_isLoadingHistory) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (_history.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Icon(Icons.history, size: 50, color: Colors.grey),
              const SizedBox(height: 10),
              Text(
                l10n.noHistoryTitle,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.noHistorySubtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 14),
              OutlinedButton(
                onPressed: _openDetection,
                child: Text(l10n.scanCropLeaf),
              ),
            ],
          ),
        ),
      );
    }

    final recent = _history.first;

    final disease = _formatDiseaseName(
      recent['disease']?.toString() ?? l10n.healthy,
    );

    final severity = (recent['severity']?.toString() ?? 'Unknown').trim();
    final confidenceText = _formatConfidence(recent['confidence']);
    final healthScoreText = _formatHealthScore(recent['health_score']);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.local_florist, color: Colors.green),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.recentDiagnoses,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                TextButton(
                  onPressed: _openHistory,
                  child: Text(l10n.viewAll),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),
            Text(
              disease,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _buildDiagnosisInfo(
                    l10n.confidence,
                    confidenceText,
                    Icons.analytics,
                  ),
                ),
                Expanded(
                  child: _buildDiagnosisInfo(
                    l10n.healthScore,
                    healthScoreText,
                    Icons.health_and_safety,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(Icons.warning_amber_rounded, size: 20),
                const SizedBox(width: 7),
                Text('${l10n.severityLevel}: '),
                Text(
                  context.localizedSeverity(severity),
                  style: TextStyle(
                    color: _severityColor(severity),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiagnosisInfo(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 22, color: Colors.green),
        const SizedBox(width: 7),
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
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          const LanguageSelectorButton(isCompact: false),
          IconButton(
            onPressed: _openQrScanner,
            icon: const Icon(Icons.qr_code_scanner),
            tooltip: l10n.scanQrCode,
          ),
          IconButton(
            onPressed: _openNotifications,
            icon: const Icon(Icons.notifications_none),
            tooltip: l10n.notificationsTitle,
          ),
          IconButton(
            onPressed: _openProfile,
            icon: const Icon(Icons.person_outline),
            tooltip: l10n.profileTitle,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadHistory,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 8),

            Text(
              '${l10n.homeGreeting}! 🌱',
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Text(
              l10n.appSubtitle,
              style: const TextStyle(fontSize: 15, color: Colors.grey),
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _openDetection,
                icon: const Icon(Icons.camera_alt),
                label: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    l10n.scanCropLeaf,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _openIrrigation,
                icon: const Icon(Icons.water_drop_rounded),
                label: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    l10n.smartIrrigation,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _openCropGrowth,
                icon: const Icon(Icons.timeline_rounded),
                label: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    l10n.cropGrowth,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _openYieldPrediction,
                icon: const Icon(Icons.auto_graph_rounded),
                label: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    l10n.yieldPrediction,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _openCropRecommendation,
                icon: const Icon(Icons.recommend_rounded),
                label: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    l10n.cropRecommendation,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _openTreatmentCost,
                icon: const Icon(Icons.receipt_long_rounded),
                label: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    l10n.treatmentCost,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Detect & History
            Row(
              children: [
                _buildQuickAction(
                  icon: Icons.camera_alt,
                  title: l10n.diseaseDetection,
                  subtitle: l10n.scanCropLeaf,
                  onTap: _openDetection,
                ),
                const SizedBox(width: 12),
                _buildQuickAction(
                  icon: Icons.history,
                  title: l10n.historyTitle,
                  subtitle: l10n.recentDiagnoses,
                  onTap: _openHistory,
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Weather & Nutrients
            Row(
              children: [
                _buildQuickAction(
                  icon: Icons.cloud,
                  title: l10n.weatherTitle,
                  subtitle: l10n.diseaseRiskIndicator,
                  onTap: _openWeather,
                ),
                const SizedBox(width: 12),
                _buildQuickAction(
                  icon: Icons.eco,
                  title: l10n.nutrientTitle,
                  subtitle: l10n.possibleDeficiency,
                  onTap: _openNutrient,
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Analytics & Farm Management
            Row(
              children: [
                _buildQuickAction(
                  icon: Icons.insights,
                  title: l10n.diagnosisResults,
                  subtitle: l10n.aiExplanation,
                  onTap: _openAnalytics,
                ),
                const SizedBox(width: 12),
                _buildQuickAction(
                  icon: Icons.local_florist_rounded,
                  title: l10n.farmsTitle,
                  subtitle: l10n.farmsTitle,
                  onTap: _openFarms,
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Community Forum
            Card(
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE8F5E9),
                  child: Icon(Icons.forum_rounded, color: Colors.green),
                ),
                title: Text(
                  l10n.communityForum,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(l10n.forumSubtitle),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.grey),
                onTap: _openForum,
              ),
            ),


            const SizedBox(height: 12),

            // QR Code
            Card(
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE8F5E9),
                  child: Icon(Icons.qr_code_scanner, color: Colors.green),
                ),
                title: Text(
                  l10n.scanQrCode,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(l10n.qrScanSubtitle),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.grey),
                onTap: _openQrScanner,
              ),
            ),

            const SizedBox(height: 28),

            Text(
              l10n.recentDiagnoses,
              style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            _buildRecentDiagnosis(),

            const SizedBox(height: 24),

            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.lightbulb_outline,
                  color: Colors.green,
                ),
                title: Text(
                  l10n.learnMore,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(l10n.uploadGuidelines),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
