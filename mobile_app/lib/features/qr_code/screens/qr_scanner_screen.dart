import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../app/routes/app_navigator.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/localization/l10n_extension.dart';
import '../../../core/widgets/app_card.dart';
import '../../farms/models/farm_model.dart';
import '../models/qr_resolve_model.dart';
import '../services/qr_service.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen>
    with WidgetsBindingObserver {
  late final MobileScannerController _controller;
  final QrService _qrService = const QrService();

  bool _isProcessing = false;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
      autoStart: true,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_isDisposed) return;

    // Gracefully stop camera on background/inactive to prevent BufferQueue abandoned buffers
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        _controller.stop();
        break;
      case AppLifecycleState.resumed:
        if (!_isProcessing && !_isDisposed) {
          _controller.start();
        }
        break;
      case AppLifecycleState.detached:
        break;
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    WidgetsBinding.instance.removeObserver(this);
    // Stop the camera session before final controller disposal to cleanly release camera buffers
    _controller.stop();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleScannedContent(String rawValue) async {
    if (_isProcessing || _isDisposed) return;
    setState(() => _isProcessing = true);

    // Pause camera stream while resolving and displaying dialog/sheet
    await _controller.stop();

    try {
      final result = await _qrService.resolveQr(rawValue);
      if (!mounted || _isDisposed) return;

      _onResolvedSuccess(result);
    } catch (e) {
      if (!mounted || _isDisposed) return;

      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: AppColors.error),
              const SizedBox(width: 8),
              Expanded(child: Text(context.l10n.invalidQrCode)),
            ],
          ),
          content: Text(e.toString()),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(context.l10n.close),
            ),
          ],
        ),
      );

      if (mounted && !_isDisposed) {
        setState(() => _isProcessing = false);
        await _controller.start();
      }
    }
  }

  void _onResolvedSuccess(QrResolveResult result) {
    if (_isDisposed || !mounted) return;

    if (result.type == 'farm') {
      try {
        final farm = FarmModel.fromJson(result.details);
        AppNavigator.replaceNamed(
          context,
          AppRoutes.farmDetail,
          arguments: farm,
        );
      } catch (_) {
        _showErrorDialog('Unable to parse farm data from QR code.');
      }
    } else if (result.type == 'diagnosis') {
      _showDiagnosisResultModal(result);
    } else {
      _showErrorDialog('Unknown record type: ${result.type}');
    }
  }

  void _showErrorDialog(String message) {
    if (!mounted || _isDisposed) return;

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.somethingWentWrong),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              if (mounted && !_isDisposed) {
                setState(() => _isProcessing = false);
                _controller.start();
              }
            },
            child: Text(context.l10n.close),
          ),
        ],
      ),
    );
  }

  void _showDiagnosisResultModal(QrResolveResult result) {
    if (!mounted || _isDisposed) return;

    final details = result.details;
    final disease = result.title;
    final severity = details['severity']?.toString() ?? 'Unknown';
    final confidence = details['confidence']?.toString() ?? 'N/A';
    final healthScore = details['health_score']?.toString() ?? 'N/A';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.verified_rounded,
                    color: Colors.green,
                    size: 28,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      context.l10n.diagnosisResults,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              Text(
                disease,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.l10n.severityLevel),
                        Text(
                          severity,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.l10n.confidence),
                        Text(
                          '$confidence%',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.l10n.healthScore),
                        Text(
                          '$healthScore / 100',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    AppNavigator.replaceNamed(context, AppRoutes.history);
                  },
                  icon: const Icon(Icons.history_rounded),
                  label: Text(context.l10n.historyTitle),
                ),
              ),
            ],
          ),
        );
      },
    ).then((_) {
      if (mounted && !_isDisposed) {
        setState(() => _isProcessing = false);
        _controller.start();
      }
    });
  }

  Future<void> _showManualEntryDialog() async {
    final textController = TextEditingController();

    // Pause camera scanning during manual input dialog
    await _controller.stop();

    if (!mounted || _isDisposed) return;

    final entered = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.enterCodeManually),
        content: TextField(
          controller: textController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: context.l10n.enterQrCodeHint,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(null),
            child: Text(context.l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(textController.text.trim()),
            child: Text(context.l10n.submit),
          ),
        ],
      ),
    );

    if (entered != null && entered.isNotEmpty) {
      _handleScannedContent(entered);
    } else {
      if (mounted && !_isDisposed) {
        _controller.start();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.qrScannerTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on_rounded),
            tooltip: 'Flashlight',
            onPressed: () => _controller.toggleTorch(),
          ),
          IconButton(
            icon: const Icon(Icons.cameraswitch_rounded),
            tooltip: 'Switch Camera',
            onPressed: () => _controller.switchCamera(),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Camera scanner
          MobileScanner(
            controller: _controller,
            onDetect: (capture) {
              if (_isProcessing || _isDisposed) return;
              final barcodes = capture.barcodes;
              for (final barcode in barcodes) {
                final raw = barcode.rawValue;
                if (raw != null && raw.isNotEmpty && !_isProcessing) {
                  _handleScannedContent(raw);
                  break;
                }
              }
            },
          ),

          // Viewfinder Overlay
          Center(
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.green, width: 3),
                borderRadius: BorderRadius.circular(20),
                color: Colors.black.withValues(alpha: 0.1),
              ),
            ),
          ),

          // Bottom Controls & Manual Entry
          Positioned(
            left: 20,
            right: 20,
            bottom: 30,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    l10n.qrScannerSubtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black87,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: _showManualEntryDialog,
                  icon: const Icon(Icons.keyboard_alt_outlined),
                  label: Text(l10n.enterCodeManually),
                ),
              ],
            ),
          ),

          if (_isProcessing)
            Container(
              color: Colors.black.withValues(alpha: 0.5),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: Colors.white),
                    const SizedBox(height: 16),
                    Text(
                      l10n.validatingQr,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
