import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../app/routes/app_navigator.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/localization/l10n_extension.dart';
import '../../../core/network/api_service.dart';
import '../../../core/widgets/app_card.dart';
import '../../farms/models/farm_model.dart';
import '../../farms/services/farm_service.dart';
import '../models/treatment_cost_model.dart';
import '../services/treatment_cost_service.dart';

class TreatmentCostScreen extends StatefulWidget {
  const TreatmentCostScreen({super.key});

  @override
  State<TreatmentCostScreen> createState() => _TreatmentCostScreenState();
}

class _TreatmentCostScreenState extends State<TreatmentCostScreen> {
  final _farmService = FarmService();
  final _costService = TreatmentCostService();
  bool _loading = true;
  bool _loadingEstimate = false;
  String? _error;
  List<FarmModel> _farms = const [];
  List<Map<String, dynamic>> _diagnoses = const [];
  FarmModel? _selectedFarm;
  Map<String, dynamic>? _selectedDiagnosis;
  TreatmentCostModel? _estimate;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait<dynamic>([
        _farmService.fetchFarms(),
        ApiService.getDiagnosisHistory(),
      ]);
      final farms = results[0] as List<FarmModel>;
      final historyResponse = results[1];
      if (historyResponse.statusCode != 200) {
        throw Exception('Unable to load diagnosis history.');
      }
      final decoded = jsonDecode(historyResponse.body);
      final diagnoses = decoded is List
          ? decoded.whereType<Map<String, dynamic>>().toList()
          : <Map<String, dynamic>>[];
      if (!mounted) return;
      setState(() {
        _farms = farms;
        _diagnoses = diagnoses;
        _selectedFarm = farms.isEmpty ? null : farms.first;
        _selectedDiagnosis = diagnoses.isEmpty ? null : diagnoses.first;
        _loading = false;
      });
      if (_selectedFarm != null) await _loadEstimate(_selectedFarm!.id);
    } catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = context.l10n.serverError;
        });
      }
    }
  }

  Future<void> _loadEstimate(String farmId) async {
    setState(() {
      _loadingEstimate = true;
      _estimate = null;
      _error = null;
    });
    try {
      final estimate = await _costService.fetchEstimate(
        farmId,
        diagnosisId: _selectedDiagnosis?['id']?.toString(),
      );
      if (mounted) setState(() => _estimate = estimate);
    } catch (error) {
      if (mounted) setState(() => _error = context.l10n.serverError);
    } finally {
      if (mounted) setState(() => _loadingEstimate = false);
    }
  }

  Future<void> _onFarmChanged(FarmModel? farm) async {
    if (farm == null) return;
    setState(() => _selectedFarm = farm);
    await _loadEstimate(farm.id);
  }

  Future<void> _onDiagnosisChanged(Map<String, dynamic>? diagnosis) async {
    setState(() => _selectedDiagnosis = diagnosis);
    if (_selectedFarm != null) await _loadEstimate(_selectedFarm!.id);
  }

  String _diagnosisLabel(Map<String, dynamic> diagnosis) {
    final disease =
        diagnosis['disease']?.toString() ?? context.l10n.unknownDisease;
    final severity = context.localizedSeverity(
      diagnosis['severity']?.toString() ?? '',
    );
    return '$disease — $severity';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.treatmentCostTitle)),
    body: RefreshIndicator(
      onRefresh: _loadData,
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : _farms.isEmpty
          ? _emptyState(
              context.l10n.noFarmForCostTitle,
              context.l10n.addFarmForCost,
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                AppCard(
                  child: DropdownButtonFormField<FarmModel>(
                    initialValue: _selectedFarm,
                    decoration: InputDecoration(
                      labelText: context.l10n.selectFarm,
                      border: OutlineInputBorder(),
                    ),
                    items: _farms
                        .map(
                          (farm) => DropdownMenuItem(
                            value: farm,
                            child: Text(
                              '${farm.name} — ${farm.cropName}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: _onFarmChanged,
                  ),
                ),
                const SizedBox(height: 12),
                if (_diagnoses.isNotEmpty)
                  AppCard(
                    child: DropdownButtonFormField<Map<String, dynamic>>(
                      initialValue: _selectedDiagnosis,
                      decoration: InputDecoration(
                        labelText: context.l10n.selectDiagnosis,
                        border: OutlineInputBorder(),
                      ),
                      items: _diagnoses
                          .map(
                            (diagnosis) => DropdownMenuItem(
                              value: diagnosis,
                              child: Text(
                                _diagnosisLabel(diagnosis),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: _onDiagnosisChanged,
                    ),
                  ),
                const SizedBox(height: 16),
                if (_loadingEstimate)
                  const Padding(
                    padding: EdgeInsets.all(36),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_error != null)
                  _errorState()
                else if (_estimate != null)
                  _content(_estimate!),
              ],
            ),
    ),
  );

  Widget _emptyState(String title, String message) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      const SizedBox(height: 100),
      const Icon(Icons.receipt_long_rounded, size: 64, color: Colors.grey),
      const SizedBox(height: 16),
      Text(
        title,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      Text(message, textAlign: TextAlign.center),
      const SizedBox(height: 18),
      FilledButton(
        onPressed: () => AppNavigator.pushNamed(context, AppRoutes.farms),
        child: Text(context.l10n.openFarmManagement),
      ),
    ],
  );

  Widget _errorState() => AppCard(
    child: Column(
      children: [
        const Icon(
          Icons.error_outline_rounded,
          size: 52,
          color: AppColors.error,
        ),
        const SizedBox(height: 12),
        Text(
          _error ?? context.l10n.unableToEstimateTreatmentCost,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _selectedFarm == null
              ? _loadData
              : () => _loadEstimate(_selectedFarm!.id),
          child: Text(context.l10n.retry),
        ),
      ],
    ),
  );

  Widget _content(TreatmentCostModel estimate) {
    if (!estimate.hasEstimate) {
      return AppCard(
        child: Column(
          children: [
            Icon(
              estimate.status == 'no_treatment_needed'
                  ? Icons.check_circle
                  : Icons.history,
              size: 56,
              color: AppColors.primary,
            ),
            const SizedBox(height: 12),
            Text(
              estimate.message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            if (_diagnoses.isEmpty) ...[
              const SizedBox(height: 12),
              const Text(
                'Run disease detection and save a diagnosis first.',
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      );
    }
    final diagnosis = estimate.diagnosis!;
    final treatment = estimate.treatment!;
    final cost = estimate.cost!;
    final breakdown = (cost['breakdown'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.estimatedCost,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                '${estimate.currencySymbol}${_money(cost['estimated_total_treatment_cost_inr'])}',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                estimate.pricingStatus,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.diagnosisAndFarm,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              _row(context.l10n.cropName, estimate.cropName),
              _row(
                context.l10n.detectedDisease,
                diagnosis['disease']?.toString() ?? context.l10n.unknownDisease,
              ),
              _row(
                context.l10n.severityLevel,
                context.localizedSeverity(
                  diagnosis['severity']?.toString() ?? '',
                ),
              ),
              _row(
                context.l10n.farmAreaAcres,
                context.l10n.acresUnit(
                  estimate.farmAreaAcres.toStringAsFixed(2),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.recommendedTreatment,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                treatment['recommended_treatment']?.toString() ??
                    context.l10n.treatmentUnavailable,
              ),
              const SizedBox(height: 6),
              Text(
                treatment['summary']?.toString() ?? '',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 10),
              _row(
                context.l10n.estimatedQuantity,
                '${cost['estimated_quantity']} ${cost['quantity_unit']}',
              ),
              _row(
                context.l10n.estimatedUnitCost,
                '${estimate.currencySymbol}${_money(cost['estimated_unit_cost_inr'])} / ${cost['quantity_unit']}',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.costBreakdown,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              for (final item in breakdown)
                _row(
                  item['label']?.toString() ??                   context.l10n.costEstimation,
                  '${estimate.currencySymbol}${_money(item['amount_inr'])}',
                ),
              const Divider(),
              _row(
                context.l10n.totalEstimatedTreatmentCost,
                '${estimate.currencySymbol}${_money(cost['estimated_total_treatment_cost_inr'])}',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Text(
            estimate.disclaimer,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  String _money(dynamic value) =>
      value is num ? value.toStringAsFixed(2) : '--';

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ),
        Expanded(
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
