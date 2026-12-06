import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/localization/l10n_extension.dart';
import '../../../../core/widgets/app_button.dart';

class FarmLocationPickerScreen extends StatefulWidget {
  const FarmLocationPickerScreen({
    super.key,
    this.initialLocation,
    required this.farmName,
  });

  final LatLng? initialLocation;
  final String farmName;

  @override
  State<FarmLocationPickerScreen> createState() =>
      _FarmLocationPickerScreenState();
}

class _FarmLocationPickerScreenState extends State<FarmLocationPickerScreen> {
  late final MapController _mapController;
  LatLng? _selectedLocation;
  bool _isLocating = false;

  // Default coordinate (India center fallback if nothing provided)
  static const LatLng _defaultCenter = LatLng(20.5937, 78.9629);

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _selectedLocation = widget.initialLocation;
  }

  Future<void> _useCurrentLocation() async {
    setState(() => _isLocating = true);

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.locationServiceDisabled)),
        );
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.locationPermissionDenied)),
          );
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.locationPermissionDenied)),
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      final current = LatLng(position.latitude, position.longitude);
      if (!mounted) return;
      setState(() {
        _selectedLocation = current;
      });
      _mapController.move(current, 15);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.somethingWentWrong)),
      );
    } finally {
      if (mounted) {
        setState(() => _isLocating = false);
      }
    }
  }

  void _onTapMap(TapPosition tapPosition, LatLng point) {
    setState(() {
      _selectedLocation = point;
    });
  }

  void _confirmSelection() {
    if (_selectedLocation == null) return;
    Navigator.of(context).pop(_selectedLocation);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initialCenter = _selectedLocation ?? _defaultCenter;
    final initialZoom = _selectedLocation != null ? 15.0 : 5.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.pickLocationTitle),
        actions: [
          if (_isLocating)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.my_location_rounded),
              tooltip: context.l10n.useCurrentLocation,
              onPressed: _useCurrentLocation,
            ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: initialCenter,
              initialZoom: initialZoom,
              onTap: _onTapMap,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.leaflens.smartcrop',
                additionalOptions: const {
                  'User-Agent': 'com.leaflens.smartcrop/1.0.0 (contact: support@leaflens.app)',
                },
                fallbackUrl: 'https://a.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}@2x.png',
              ),
              if (_selectedLocation != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _selectedLocation!,
                      width: 48,
                      height: 48,
                      child: Icon(
                        Icons.location_pin,
                        size: 48,
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Material(
              elevation: 4,
              borderRadius: BorderRadius.circular(12),
              color: theme.colorScheme.surface.withValues(alpha: 0.95),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    Icon(Icons.info_outline,
                        size: 20, color: theme.colorScheme.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _selectedLocation == null
                            ? context.l10n.tapMapToSelect
                            : 'Lat: ${_selectedLocation!.latitude.toStringAsFixed(5)}, '
                                'Lng: ${_selectedLocation!.longitude.toStringAsFixed(5)}',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 24,
            left: 20,
            right: 20,
            child: AppButton(
              label: context.l10n.confirmLocation,
              icon: Icons.check_circle_outline_rounded,
              onPressed: _selectedLocation != null ? _confirmSelection : null,
            ),
          ),
        ],
      ),
    );
  }
}

