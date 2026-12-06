import 'package:flutter/material.dart';

import '../../../app/routes/app_navigator.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/localization/l10n_extension.dart';
import '../../../core/widgets/app_card.dart';
import '../../farms/models/farm_model.dart';
import '../../farms/services/farm_service.dart';
import '../models/yield_prediction_model.dart';
import '../services/yield_prediction_service.dart';

class YieldPredictionScreen extends StatefulWidget {
  const YieldPredictionScreen({super.key, this.initialFarmId});

  final String? initialFarmId;

  @override
  State<YieldPredictionScreen> createState() => _YieldPredictionScreenState();
}

class _YieldPredictionScreenState extends State<YieldPredictionScreen> {
  final _farmService = FarmService();
  final _predictionService = YieldPredictionService();
  bool _loadingFarms = true;
  bool _loadingPrediction = false;
  String? _error;
  List<FarmModel> _farms = const [];
  FarmModel? _selectedFarm;
  YieldPredictionModel? _prediction;

  @override
  void initState() {
    super.initState();
    _loadFarms();
  }

  Future<void> _loadFarms() async {
    setState(() {
      _loadingFarms = true;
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
            _loadingFarms = false;
            _error = context.l10n.farmUnavailable;
          });
          return;
        }
      } else {
        selected = farms.isEmpty ? null : farms.first;
      }

      setState(() {
        _farms = farms;
        _selectedFarm = selected;
        _loadingFarms = false;
      });
      if (_selectedFarm != null) await _loadPrediction(_selectedFarm!.id);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadingFarms = false;
        _error = error.toString();
      });
    }
  }

  Future<void> _loadPrediction(String farmId) async {
    setState(() {
      _loadingPrediction = true;
      _prediction = null;
      _error = null;
    });
    try {
      final prediction = await _predictionService.fetchPrediction(farmId);
      if (mounted) setState(() => _prediction = prediction);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loadingPrediction = false);
    }
  }

  Future<void> _onFarmChanged(FarmModel? farm) async {
    if (farm == null) return;
    setState(() => _selectedFarm = farm);
    await _loadPrediction(farm.id);
  }

  String _date(String? value) {
    final date = value == null ? null : DateTime.tryParse(value);
    if (date == null) return 'Not provided';
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  Color _factorColor(String impact) => switch (impact) {
    'positive' => AppColors.success,
    'negative' => AppColors.error,
    _ => AppColors.info,
  };

  IconData _factorIcon(String impact) => switch (impact) {
    'positive' => Icons.trending_up_rounded,
    'negative' => Icons.trending_down_rounded,
    _ => Icons.info_outline_rounded,
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.yieldPrediction)),
    body: RefreshIndicator(
      onRefresh: _loadFarms,
      child: _loadingFarms
          ? const Center(child: CircularProgressIndicator())
          : _farms.isEmpty
          ? _emptyState()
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
                const SizedBox(height: 16),
                if (_loadingPrediction)
                  const Padding(
                    padding: EdgeInsets.all(36),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_error != null)
                  _errorState()
                else if (_prediction != null)
                  _content(_prediction!),
              ],
            ),
    ),
  );

  Widget _emptyState() => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      const SizedBox(height: 100),
      const Icon(Icons.agriculture_rounded, size: 64, color: Colors.grey),
      const SizedBox(height: 16),
      Text(
        context.l10n.noFarmsAvailable,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      Text(
        context.l10n.addFarmForYield,
        textAlign: TextAlign.center,
      ),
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
          _error ?? context.l10n.unableToEstimateYield,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _selectedFarm == null
              ? _loadFarms
              : () => _loadPrediction(_selectedFarm!.id),
          child: Text(context.l10n.retry),
        ),
      ],
    ),
  );

  Widget _content(YieldPredictionModel prediction) {
    final progress = prediction.growthProgressPercent;
    final predictionStatus = switch (prediction.estimationStatus) {
      'Baseline prediction' => context.l10n.baselinePredictionStatus,
      'Baseline prediction with limited data' =>
        context.l10n.baselinePredictionLimitedStatus,
      _ => context.l10n.baselineYieldNotice,
    };
    final progressValue = progress == null
        ? null
        : (progress / 100).clamp(0.0, 1.0).toDouble();
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.estimatedYield,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${prediction.estimatedYield.toStringAsFixed(2)} ${prediction.yieldUnit}',
                style: theme.textTheme.displaySmall?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Chip(
                avatar: const Icon(Icons.auto_graph_rounded, size: 18),
                label: Text(predictionStatus),
              ),
              const SizedBox(height: 8),
              Text(context.l10n.baselineYieldNotice),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.farmAndCropDetails,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              _row(context.l10n.farmNameLabel, prediction.farmName),
              _row(context.l10n.cropName, prediction.cropName),
              _row(
                context.l10n.farmAreaAcres,
                context.l10n.acresUnit(
                  prediction.farmAreaAcres.toStringAsFixed(2),
                ),
              ),
              _row(
                context.l10n.plantingDateLabel,
                _date(prediction.plantingDate),
              ),
              _row(
                context.l10n.currentGrowthStage,
                prediction.currentGrowthStage,
              ),
              _row(
                context.l10n.expectedHarvestPeriod,
                prediction.expectedHarvestPeriod,
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: progressValue, minHeight: 8),
              const SizedBox(height: 6),
              Text(
                progress == null
                    ? context.l10n.growthProgressUnavailable
                    : context.l10n.scheduledGrowthProgress(
                        progress.toStringAsFixed(1),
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
                context.l10n.factorsAffectingEstimate,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              for (final factor in prediction.factors)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    _factorIcon(factor.impact),
                    color: _factorColor(factor.impact),
                  ),
                  title: Text(
                    factor.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(factor.detail),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline_rounded),
              const SizedBox(width: 10),
              Expanded(child: Text(prediction.methodNote)),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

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
