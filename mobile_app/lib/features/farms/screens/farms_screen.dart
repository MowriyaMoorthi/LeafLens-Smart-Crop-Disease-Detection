import 'package:flutter/material.dart';

import '../../../app/routes/app_navigator.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/localization/l10n_extension.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../models/farm_model.dart';
import '../services/farm_service.dart';

class FarmsScreen extends StatefulWidget {
  const FarmsScreen({super.key});

  @override
  State<FarmsScreen> createState() => _FarmsScreenState();
}

class _FarmsScreenState extends State<FarmsScreen> {
  final FarmService _farmService = FarmService();
  bool _isLoading = true;
  bool _isRefreshing = false;
  String? _errorMessage;
  List<FarmModel> _farms = [];

  @override
  void initState() {
    super.initState();
    _loadFarms();
  }

  Future<void> _loadFarms({bool refresh = false}) async {
    if (refresh) {
      setState(() => _isRefreshing = true);
    } else {
      setState(() => _isLoading = true);
    }
    setState(() => _errorMessage = null);

    try {
      final farms = await _farmService.fetchFarms();
      if (!mounted) return;
      setState(() {
        _farms = farms;
        _isLoading = false;
        _isRefreshing = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = context.l10n.farmLoadError;
        _isLoading = false;
        _isRefreshing = false;
      });
    }
  }

  void _openAddFarm() {
    AppNavigator.pushNamed(
      context,
      AppRoutes.addFarm,
    ).then((_) => _loadFarms(refresh: true));
  }

  void _openFarm(FarmModel farm) {
    AppNavigator.pushNamed(
      context,
      AppRoutes.farmDetail,
      arguments: farm,
    ).then((_) => _loadFarms(refresh: true));
  }

  String _formatDate(DateTime? date) {
    if (date == null) return context.l10n.notProvided;
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  Widget buildFarmCard(FarmModel farm) {
    return AppCard(
      onTap: () => _openFarm(farm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.local_florist_rounded, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      farm.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      farm.cropName,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.room_outlined, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  farm.location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.crop_rounded, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${farm.cropVariety} • ${context.l10n.acresUnit(farm.area.toStringAsFixed(1))}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined, size: 18),
              const SizedBox(width: 8),
              Text(
                context.l10n.plantedOn(_formatDate(farm.plantingDate)),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.agriculture_rounded,
              size: 84,
              color: Theme.of(context).colorScheme.primary
                  .withValues(alpha: 0.55),
            ),
            const SizedBox(height: 22),
            Text(
              context.l10n.farmsEmptyTitle,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.farmsEmptySubtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            AppButton(
              label: context.l10n.addFarm,
              icon: Icons.add_rounded,
              onPressed: _openAddFarm,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, size: 68),
            const SizedBox(height: 18),
            Text(
              context.l10n.farmLoadError,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.serverError,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            AppButton(
              label: context.l10n.retry,
              icon: Icons.refresh_rounded,
              onPressed: () => _loadFarms(),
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
        title: Text(context.l10n.farmsTitle),
        actions: [ IconButton(onPressed: () => AppNavigator.pushNamed(context, AppRoutes.farmMap), icon: const Icon(Icons.map_outlined), tooltip: context.l10n.farmMapTooltip,),
          IconButton(
            onPressed: _isLoading || _isRefreshing
                ? null
                : () => _loadFarms(refresh: true),
            icon: const Icon(Icons.refresh_rounded),
            tooltip: context.l10n.refresh,
          ),
          IconButton(
            onPressed: _openAddFarm,
            icon: const Icon(Icons.add_rounded),
            tooltip: context.l10n.addFarm,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddFarm,
        icon: const Icon(Icons.add_rounded),
        label: Text(context.l10n.addFarm),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? _buildErrorState()
          : _farms.isEmpty
          ? _buildEmptyState()
          : RefreshIndicator(
              onRefresh: () => _loadFarms(refresh: true),
              child: ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: _farms.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 14),
                itemBuilder: (context, index) => buildFarmCard(_farms[index]),
              ),
            ),
    );
  }
}
