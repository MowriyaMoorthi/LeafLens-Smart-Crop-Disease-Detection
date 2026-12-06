import 'package:flutter/material.dart';

import '../../../app/routes/app_navigator.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/localization/l10n_extension.dart';
import '../../../core/widgets/app_card.dart';
import '../../farms/models/farm_model.dart';
import '../../farms/services/farm_service.dart';
import '../models/crop_growth_model.dart';
import '../services/crop_growth_service.dart';

class CropGrowthScreen extends StatefulWidget {
  const CropGrowthScreen({super.key, this.initialFarmId});

  final String? initialFarmId;

  @override
  State<CropGrowthScreen> createState() => _CropGrowthScreenState();
}

class _CropGrowthScreenState extends State<CropGrowthScreen> {
  final FarmService _farmService = FarmService();
  final CropGrowthService _growthService = CropGrowthService();

  bool _isLoadingFarms = true;
  bool _isLoadingGrowth = false;
  String? _error;
  List<FarmModel> _farms = [];
  FarmModel? _selectedFarm;
  CropGrowthModel? _growth;

  @override
  void initState() {
    super.initState();
    _loadFarms();
  }

  Future<void> _loadFarms() async {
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
        selected = farms.isEmpty ? null : farms.first;
      }

      setState(() {
        _farms = farms;
        _selectedFarm = selected;
        _isLoadingFarms = false;
      });
      if (_selectedFarm != null) {
        await _loadGrowth(_selectedFarm!.id);
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoadingFarms = false;
        _error = context.l10n.serverError;
      });
    }
  }

  Future<void> _loadGrowth(String farmId) async {
    setState(() {
      _isLoadingGrowth = true;
      _error = null;
      _growth = null;
    });
    try {
      final growth = await _growthService.fetchGrowth(farmId);
      if (!mounted) return;
      setState(() => _growth = growth);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = context.l10n.serverError);
    } finally {
      if (mounted) setState(() => _isLoadingGrowth = false);
    }
  }

  Future<void> _onFarmChanged(FarmModel? farm) async {
    if (farm == null) return;
    setState(() {
      _selectedFarm = farm;
      _growth = null;
    });
    await _loadGrowth(farm.id);
  }

  String _formatDate(String? value) {
    if (value == null || value.isEmpty) return context.l10n.notProvided;
    final parsed = DateTime.tryParse(value);
    if (parsed == null) return context.l10n.notProvided;
    return '${parsed.day.toString().padLeft(2, '0')}/'
        '${parsed.month.toString().padLeft(2, '0')}/${parsed.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.cropGrowth)),
      body: RefreshIndicator(
        onRefresh: _loadFarms,
        child: _isLoadingFarms
            ? const Center(child: CircularProgressIndicator())
            : _farms.isEmpty
            ? _buildEmptyState()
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
                  if (_isLoadingGrowth)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_error != null)
                    _buildErrorState()
                  else if (_growth != null)
                    _buildGrowthContent(_growth!),
                ],
              ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return ListView(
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
          context.l10n.addFarmForGrowth,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: () => AppNavigator.pushNamed(context, AppRoutes.farms),
          child: Text(context.l10n.openFarmManagement),
        ),
      ],
    );
  }

  Widget _buildErrorState() {
    return AppCard(
      child: Column(
        children: [
          const Icon(Icons.error_outline_rounded, size: 48, color: Colors.red),
          const SizedBox(height: 12),
          Text(_error ?? context.l10n.unableToLoadCropGrowth),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _selectedFarm == null
                ? _loadFarms
                : () => _loadGrowth(_selectedFarm!.id),
            child: Text(context.l10n.retry),
          ),
        ],
      ),
    );
  }

  Widget _buildGrowthContent(CropGrowthModel growth) {
    final progress = growth.growthProgressPercent;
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
                growth.currentGrowthStage ?? context.l10n.growthStageUnavailable,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text('${growth.cropName} • ${growth.cropVariety}'),
              const SizedBox(height: 16),
              LinearProgressIndicator(value: progressValue, minHeight: 10),
              const SizedBox(height: 8),
              Text(
                progress == null
                    ? context.l10n.progressUnavailable
                    : context.l10n.estimatedProgress(
                        progress.toStringAsFixed(1),
                      ),
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              _infoRow(context.l10n.farmLabel, growth.farmName),
              _infoRow(
                context.l10n.plantingDateLabel,
                _formatDate(growth.plantingDate),
              ),
              _infoRow(
                context.l10n.expectedHarvestLabel,
                _formatDate(growth.expectedHarvestDate),
              ),
              _infoRow(
                context.l10n.daysSincePlanting,
                growth.daysSincePlanting?.toString() ?? context.l10n.unavailable,
              ),
              _infoRow(
                context.l10n.totalCropDuration,
                growth.totalDurationDays == null
                    ? context.l10n.unavailable
                    : context.l10n.daysUnit(growth.totalDurationDays!),
              ),
              _infoRow(
                context.l10n.estimatedDaysRemaining,
                growth.estimatedDaysRemaining?.toString() ??
                    context.l10n.unavailable,
              ),
            ],
          ),
        ),
        if (growth.timeline.isNotEmpty) ...[
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.growthTimeline,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                for (var index = 0; index < growth.timeline.length; index++)
                  _timelineItem(growth.timeline[index], index),
              ],
            ),
          ),
        ],
        if (growth.dataNote != null) ...[
          const SizedBox(height: 16),
          AppCard(
            child: Text(
              growth.dataNote!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        ],
        const SizedBox(height: 16),
        AppCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline_rounded),
              const SizedBox(width: 10),
              Expanded(child: Text(growth.sourceNote)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(color: Colors.grey)),
          ),
          const SizedBox(width: 12),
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

  Widget _timelineItem(Map<String, dynamic> item, int index) {
    final stage = item['stage']?.toString() ?? context.l10n.growthStage;
    final state = item['state']?.toString() ?? 'upcoming';
    final startDay = item['start_day']?.toString() ?? '--';
    final color = state == 'current'
        ? Theme.of(context).colorScheme.primary
        : state == 'completed'
        ? Colors.green
        : Colors.grey;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 28,
          child: Column(
            children: [
              Icon(
                state == 'completed'
                    ? Icons.check_circle_rounded
                    : state == 'current'
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: color,
                size: 20,
              ),
              if (index < 5)
                Container(
                  width: 2,
                  height: 32,
                  color: color.withValues(alpha: 0.4),
                ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 1, bottom: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    stage,
                    style: TextStyle(
                      fontWeight: state == 'current'
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: state == 'current' ? color : null,
                    ),
                  ),
                ),
                Text(context.l10n.fromDay(startDay)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
