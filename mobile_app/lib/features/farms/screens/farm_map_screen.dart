import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/routes/app_navigator.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/localization/l10n_extension.dart';
import '../../../../core/widgets/app_button.dart';
import '../models/farm_model.dart';
import '../services/farm_service.dart';

class FarmMapScreen extends StatefulWidget {
  const FarmMapScreen({super.key});

  @override
  State<FarmMapScreen> createState() => _FarmMapScreenState();
}

class _FarmMapScreenState extends State<FarmMapScreen> {
  final FarmService _farmService = FarmService();
  late final MapController _mapController;

  bool _isLoading = true;
  String? _errorMessage;
  List<FarmModel> _farms = [];
  FarmModel? _selectedFarm;

  static const LatLng _defaultCenter = LatLng(20.5937, 78.9629);

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _loadFarms();
  }

  Future<void> _loadFarms() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final farms = await _farmService.fetchFarms();
      if (!mounted) return;

      setState(() {
        _farms = farms;
        _isLoading = false;
      });

      // If we have farms with coordinates, move map to first one or fit bounds
      final locatedFarms = _farms.where((f) => f.latitude != null && f.longitude != null).toList();
      if (locatedFarms.isNotEmpty) {
        final first = locatedFarms.first;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _mapController.move(LatLng(first.latitude!, first.longitude!), 12);
          }
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = context.l10n.farmLoadError;
        _isLoading = false;
      });
    }
  }

  Future<void> _openInExternalMaps(FarmModel farm) async {
    if (farm.latitude == null || farm.longitude == null) return;
    final lat = farm.latitude!;
    final lng = farm.longitude!;

    final Uri googleMapsUrl = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
    );

    try {
      if (await canLaunchUrl(googleMapsUrl)) {
        await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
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

  void _onFarmSelected(FarmModel farm) {
    setState(() {
      _selectedFarm = farm;
    });
    if (farm.latitude != null && farm.longitude != null) {
      _mapController.move(LatLng(farm.latitude!, farm.longitude!), 14);
    }
  }

  Widget _buildFarmBottomSheet(FarmModel farm) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.agriculture_rounded,
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      farm.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${farm.cropName} (${farm.cropVariety})',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => setState(() => _selectedFarm = null),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.place_outlined,
                  size: 16, color: theme.colorScheme.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  farm.location,
                  style: theme.textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.scale_rounded,
                  size: 16, color: theme.colorScheme.primary),
              const SizedBox(width: 6),
              Text(
                context.l10n.acresUnit(farm.area.toStringAsFixed(1)),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openInExternalMaps(farm),
                  icon: const Icon(Icons.navigation_outlined, size: 18),
                  label: Text(context.l10n.openInMaps),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    AppNavigator.pushNamed(
                      context,
                      AppRoutes.farmDetail,
                      arguments: farm,
                    ).then((_) => _loadFarms());
                  },
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: Text(context.l10n.viewDetails),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final farmsWithLocation =
        _farms.where((f) => f.latitude != null && f.longitude != null).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.farmMapTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: context.l10n.refresh,
            onPressed: _isLoading ? null : _loadFarms,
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
                          _errorMessage!,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 18),
                        AppButton(
                          label: context.l10n.retry,
                          onPressed: _loadFarms,
                        ),
                      ],
                    ),
                  ),
                )
              : Stack(
                  children: [
                    FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: farmsWithLocation.isNotEmpty
                            ? LatLng(farmsWithLocation.first.latitude!,
                                farmsWithLocation.first.longitude!)
                            : _defaultCenter,
                        initialZoom: farmsWithLocation.isNotEmpty ? 12.0 : 5.0,
                        onTap: (_, p) {
                          if (_selectedFarm != null) {
                            setState(() => _selectedFarm = null);
                          }
                        },
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.leaflens.smartcrop',
                          additionalOptions: const {
                            'User-Agent': 'com.leaflens.smartcrop/1.0.0 (contact: support@leaflens.app)',
                          },
                          fallbackUrl:
                              'https://a.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}@2x.png',
                        ),
                        MarkerLayer(
                          markers: farmsWithLocation.map((farm) {
                            final isSelected = _selectedFarm?.id == farm.id;
                            return Marker(
                              point: LatLng(farm.latitude!, farm.longitude!),
                              width: 60,
                              height: 60,
                              child: GestureDetector(
                                onTap: () => _onFarmSelected(farm),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.location_on,
                                      size: isSelected ? 42 : 34,
                                      color: isSelected
                                          ? theme.colorScheme.error
                                          : theme.colorScheme.primary,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                    if (farmsWithLocation.isEmpty)
                      Positioned(
                        top: 20,
                        left: 20,
                        right: 20,
                        child: Material(
                          elevation: 4,
                          borderRadius: BorderRadius.circular(14),
                          color: theme.colorScheme.surface
                              .withValues(alpha: 0.95),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Icon(Icons.info_outline,
                                    color: theme.colorScheme.primary),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    context.l10n.noFarmsOnMap,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    if (_selectedFarm != null)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: _buildFarmBottomSheet(_selectedFarm!),
                      ),
                  ],
                ),
    );
  }
}
