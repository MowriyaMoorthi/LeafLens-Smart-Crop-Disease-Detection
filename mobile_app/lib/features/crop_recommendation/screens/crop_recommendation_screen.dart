import 'package:flutter/material.dart';

import '../../../app/routes/app_navigator.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/localization/l10n_extension.dart';
import '../../../core/widgets/app_card.dart';
import '../../farms/models/farm_model.dart';
import '../../farms/services/farm_service.dart';
import '../models/crop_recommendation_model.dart';
import '../services/crop_recommendation_service.dart';

class CropRecommendationScreen extends StatefulWidget {
  const CropRecommendationScreen({super.key});

  @override
  State<CropRecommendationScreen> createState() =>
      _CropRecommendationScreenState();
}

class _CropRecommendationScreenState extends State<CropRecommendationScreen> {
  final _farmService = FarmService();
  final _recommendationService = CropRecommendationService();
  bool _loadingFarms = true;
  bool _loadingRecommendations = false;
  String? _error;
  List<FarmModel> _farms = const [];
  FarmModel? _selectedFarm;
  CropRecommendationModel? _recommendation;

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
      setState(() {
        _farms = farms;
        _selectedFarm = farms.isEmpty ? null : farms.first;
        _loadingFarms = false;
      });
      if (_selectedFarm != null) {
        await _loadRecommendations(_selectedFarm!.id);
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _loadingFarms = false;
          _error = context.l10n.serverError;
        });
      }
    }
  }

  Future<void> _loadRecommendations(String farmId) async {
    setState(() {
      _loadingRecommendations = true;
      _recommendation = null;
      _error = null;
    });
    try {
      final recommendation = await _recommendationService.fetchRecommendations(
        farmId,
      );
      if (mounted) setState(() => _recommendation = recommendation);
    } catch (error) {
      if (mounted) setState(() => _error = context.l10n.serverError);
    } finally {
      if (mounted) setState(() => _loadingRecommendations = false);
    }
  }

  Future<void> _onFarmChanged(FarmModel? farm) async {
    if (farm == null) return;
    setState(() => _selectedFarm = farm);
    await _loadRecommendations(farm.id);
  }

  Color _statusColor(String status) => switch (status) {
    'Suitable' => AppColors.success,
    'Lower suitability' => AppColors.warning,
    _ => AppColors.info,
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.cropRecommendation)),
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
                      labelText: context.l10n.selectFarmLocation,
                      border: OutlineInputBorder(),
                    ),
                    items: _farms
                        .map(
                          (farm) => DropdownMenuItem(
                            value: farm,
                            child: Text(
                              '${farm.name} — ${farm.location}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: _onFarmChanged,
                  ),
                ),
                const SizedBox(height: 16),
                if (_loadingRecommendations)
                  const Padding(
                    padding: EdgeInsets.all(36),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_error != null)
                  _errorState()
                else if (_recommendation != null)
                  _content(_recommendation!),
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
        context.l10n.farmsEmptySubtitle,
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
          _error ?? context.l10n.serverError,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _selectedFarm == null
              ? _loadFarms
              : () => _loadRecommendations(_selectedFarm!.id),
          child: Text(context.l10n.retry),
        ),
      ],
    ),
  );

  Widget _content(CropRecommendationModel recommendation) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                recommendation.estimationStatus,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              _detail(context.l10n.farmLabel, recommendation.farmName),
              _detail(
                context.l10n.farmStoredLocation,
                recommendation.farmLocation,
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.locationBasedCropNote,
              ),
            ],
          ),
        ),
        if (recommendation.dataNote != null) ...[
          const SizedBox(height: 16),
          AppCard(
            child: Text(
              recommendation.dataNote!,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ],
        const SizedBox(height: 16),
        Text(
          context.l10n.recommendedCropsTitle,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        for (final crop in recommendation.recommendations) ...[
          _cropCard(crop),
          const SizedBox(height: 12),
        ],
        AppCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline_rounded),
              const SizedBox(width: 10),
              Expanded(child: Text(recommendation.methodNote)),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _cropCard(CropRecommendationItem crop) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.eco_rounded, color: AppColors.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                crop.cropName,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Chip(
              label: Text('${crop.suitabilityScore}/100'),
              backgroundColor: _statusColor(crop.suitabilityStatus)
                  .withValues(alpha: 0.12),
            ),
          ],
        ),
        Text(
          switch (crop.suitabilityStatus) {
            'Suitable' => context.l10n.suitable,
            'Lower suitability' => context.l10n.lowerSuitability,
            _ => crop.suitabilityStatus,
          },
          style: TextStyle(
            color: _statusColor(crop.suitabilityStatus),
            fontWeight: FontWeight.w600,
          ),
        ),
        const Divider(height: 24),
        _detail(context.l10n.suitableSeason, crop.suitableSeason),
        _detail(context.l10n.waterRequirement, crop.waterRequirement),
        _detail(context.l10n.growingDuration, crop.growingDuration),
        const SizedBox(height: 8),
        Text(
          context.l10n.whyRecommended,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        for (final reason in crop.reasons)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text('• $reason'),
          ),
      ],
    ),
  );

  Widget _detail(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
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
