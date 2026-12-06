import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/routes/app_navigator.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/localization/l10n_extension.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../models/farm_model.dart';
import '../services/farm_service.dart';
import 'add_edit_farm_screen.dart';
import 'farm_location_picker_screen.dart';
import '../../qr_code/screens/qr_display_screen.dart';

class FarmDetailScreen extends StatefulWidget {
  const FarmDetailScreen({super.key, required this.farm});

  final FarmModel farm;

  @override
  State<FarmDetailScreen> createState() => _FarmDetailScreenState();
}

class _FarmDetailScreenState extends State<FarmDetailScreen> {
  final FarmService _farmService = FarmService();
  bool _isLoading = false;
  late FarmModel _farm;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _farm = widget.farm;
    _loadFarm();
  }

  Future<void> _loadFarm() async {
    try {
      final farm = await _farmService.fetchFarm(widget.farm.id);
      if (!mounted) return;
      setState(() {
        _farm = farm;
        _errorMessage = null;
      });
    } catch (_) {
      // Preserves existing farm data if network reload fails
    }
  }

  void _editFarm() {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => AddEditFarmScreen(existingFarm: _farm),
          ),
        )
        .then((_) => _loadFarm());
  }

  Future<void> _pickAndSaveLocation() async {
    final existingCoords = _farm.latitude != null && _farm.longitude != null
        ? LatLng(_farm.latitude!, _farm.longitude!)
        : null;

    final LatLng? picked = await Navigator.of(context).push<LatLng>(
      MaterialPageRoute(
        builder: (_) => FarmLocationPickerScreen(
          farmName: _farm.name,
          initialLocation: existingCoords,
        ),
      ),
    );

    if (picked == null || !mounted) return;

    if (existingCoords != null) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(context.l10n.confirmOverwriteLocationTitle),
          content: Text(context.l10n.confirmOverwriteLocationMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(context.l10n.confirm),
            ),
          ],
        ),
      );

      if (confirm != true || !mounted) return;
    }

    setState(() => _isLoading = true);
    try {
      final updated = await _farmService.updateFarm(_farm.id, {
        'latitude': picked.latitude,
        'longitude': picked.longitude,
      });

      if (!mounted) return;
      setState(() {
        _farm = updated;
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.locationSetSuccess)),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.somethingWentWrong)),
      );
    }
  }

  Future<void> _openExternalMap() async {
    if (_farm.latitude == null || _farm.longitude == null) return;
    final url = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${_farm.latitude},${_farm.longitude}',
    );

    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.openInMapsError)),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.openInMapsError)),
      );
    }
  }

  Future<void> _deleteFarm() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.deleteFarmConfirmTitle),
        content: Text(context.l10n.deleteFarmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton.tonalIcon(
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.delete_outline_rounded),
            label: Text(context.l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);
    try {
      await _farmService.deleteFarm(widget.farm.id);
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = context.l10n.somethingWentWrong;
      });
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return context.l10n.notProvided;
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final farm = _farm;
    final hasCoords = farm.latitude != null && farm.longitude != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.farmDetails),
        actions: [
          IconButton(
            onPressed: () {
              AppNavigator.pushNamed(
                context,
                AppRoutes.qrDisplay,
                arguments: QrDisplayScreenArguments(
                  type: 'farm',
                  targetId: farm.id,
                  initialTitle: farm.name,
                  initialSubtitle: '${farm.cropName} (${farm.cropVariety})',
                ),
              );
            },
            icon: const Icon(Icons.qr_code_2_rounded),
            tooltip: context.l10n.generateQrCode,
          ),
          IconButton(
            onPressed: _isLoading ? null : _editFarm,
            icon: const Icon(Icons.edit_outlined),
            tooltip: context.l10n.editFarm,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline_rounded, size: 64),
                    const SizedBox(height: 16),
                    Text(
                      context.l10n.farmUnavailable,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(_errorMessage!),
                    const SizedBox(height: 22),
                    AppButton(label: context.l10n.retry, onPressed: _loadFarm),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.local_florist_rounded,
                        size: 42,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 18),
                      Text(
                        farm.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            color: Colors.white,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              farm.location,
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Location & GPS Map Card
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            context.l10n.farmLocation,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit_location_alt_outlined),
                            tooltip: hasCoords
                                ? context.l10n.updateLocation
                                : context.l10n.setLocation,
                            onPressed: _pickAndSaveLocation,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (hasCoords) ...[
                        _buildInfoRow(
                          Icons.my_location_rounded,
                          'GPS Coordinates',
                          '${farm.latitude!.toStringAsFixed(5)}, ${farm.longitude!.toStringAsFixed(5)}',
                        ),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _openExternalMap,
                            icon: const Icon(Icons.open_in_new_rounded, size: 18),
                            label: Text(context.l10n.openInMaps),
                          ),
                        ),
                      ] else ...[
                        Text(
                          context.l10n.noCoordinatesSet,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.tonalIcon(
                            onPressed: _pickAndSaveLocation,
                            icon: const Icon(Icons.add_location_alt_outlined),
                            label: Text(context.l10n.setLocation),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.cropInformation,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 18),
                      _buildInfoRow(
                        Icons.spa_rounded,
                        context.l10n.cropName,
                        farm.cropName,
                      ),
                      _buildInfoRow(
                        Icons.eco_outlined,
                        context.l10n.farmCropVariety,
                        farm.cropVariety,
                      ),
                      _buildInfoRow(
                        Icons.scale_rounded,
                        context.l10n.farmAreaAcres,
                        context.l10n.acresUnit(
                          farm.area.toStringAsFixed(1),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.growingSchedule,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 18),
                      _buildInfoRow(
                        Icons.calendar_today_outlined,
                        context.l10n.plantingDateLabel,
                        _formatDate(farm.plantingDate),
                      ),
                      _buildInfoRow(
                        Icons.date_range_outlined,
                        context.l10n.expectedHarvestLabel,
                        _formatDate(farm.expectedHarvestDate),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                if (farm.notes.isNotEmpty)
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.farmNotes,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(farm.notes),
                      ],
                    ),
                  ),
                const SizedBox(height: 18),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.quickActions,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.history_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        title: Text(
                          context.l10n.diseaseHistory,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                        onTap: () => AppNavigator.pushNamed(
                          context,
                          AppRoutes.history,
                          arguments: farm.id,
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.water_drop_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        title: Text(
                          context.l10n.smartIrrigation,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                        onTap: () => AppNavigator.pushNamed(
                          context,
                          AppRoutes.irrigation,
                          arguments: farm.id,
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.timeline_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        title: Text(
                          context.l10n.cropGrowthMonitoring,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                        onTap: () => AppNavigator.pushNamed(
                          context,
                          AppRoutes.cropGrowth,
                          arguments: farm.id,
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.auto_graph_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        title: Text(
                          context.l10n.aiYieldPrediction,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                        onTap: () => AppNavigator.pushNamed(
                          context,
                          AppRoutes.yieldPrediction,
                          arguments: farm.id,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                AppButton(
                  label: context.l10n.editFarm,
                  icon: Icons.edit_outlined,
                  onPressed: _editFarm,
                ),
                const SizedBox(height: 12),
                AppButton(
                  label: context.l10n.deleteFarmAction,
                  type: AppButtonType.secondary,
                  icon: Icons.delete_outline_rounded,
                  onPressed: _isLoading ? null : _deleteFarm,
                ),
              ],
            ),
    );
  }
}
