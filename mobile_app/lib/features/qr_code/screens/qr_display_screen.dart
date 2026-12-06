import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/localization/l10n_extension.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../models/qr_payload_model.dart';
import '../services/qr_service.dart';

class QrDisplayScreenArguments {
  final String type;
  final String targetId;
  final String? initialTitle;
  final String? initialSubtitle;

  const QrDisplayScreenArguments({
    required this.type,
    required this.targetId,
    this.initialTitle,
    this.initialSubtitle,
  });
}

class QrDisplayScreen extends StatefulWidget {
  const QrDisplayScreen({
    super.key,
    required this.type,
    required this.targetId,
    this.initialTitle,
    this.initialSubtitle,
  });

  final String type;
  final String targetId;
  final String? initialTitle;
  final String? initialSubtitle;

  @override
  State<QrDisplayScreen> createState() => _QrDisplayScreenState();
}

class _QrDisplayScreenState extends State<QrDisplayScreen> {
  final QrService _qrService = const QrService();

  bool _isLoading = true;
  String? _errorMessage;
  QrPayloadModel? _payload;

  @override
  void initState() {
    super.initState();
    _loadQr();
  }

  Future<void> _loadQr() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final payload = await _qrService.generateQr(
        type: widget.type,
        targetId: widget.targetId,
      );

      if (!mounted) return;
      setState(() {
        _payload = payload;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _copyQrLink() {
    if (_payload == null) return;
    Clipboard.setData(ClipboardData(text: _payload!.qrData));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.qrCopied)),
    );
  }

  Future<void> _shareOrPrintPdf() async {
    if (_payload == null) return;

    final doc = pw.Document();
    final qrData = _payload!.qrData;
    final title = _payload!.title;
    final subtitle = _payload!.subtitle;
    final typeLabel = _payload!.type == 'farm' ? 'Farm Record' : 'Crop Diagnosis Report';

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(32),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Text(
                  'LeafLens - Smart Crop Farming Assistant',
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.green800,
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Text(
                  typeLabel,
                  style: const pw.TextStyle(fontSize: 14, color: PdfColors.grey700),
                ),
                pw.Divider(thickness: 1, color: PdfColors.grey300),
                pw.SizedBox(height: 24),

                pw.BarcodeWidget(
                  barcode: pw.Barcode.qrCode(),
                  data: qrData,
                  width: 180,
                  height: 180,
                ),
                pw.SizedBox(height: 24),

                pw.Text(
                  title,
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 6),
                pw.Text(
                  subtitle,
                  style: const pw.TextStyle(fontSize: 14, color: PdfColors.grey800),
                ),
                pw.SizedBox(height: 16),

                pw.Text(
                  'Scan this QR code with the LeafLens app to access this record.',
                  style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey600),
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      name: 'LeafLens_${widget.type}_${widget.targetId}.pdf',
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.qrCode),
        actions: [
          if (_payload != null)
            IconButton(
              icon: const Icon(Icons.share_rounded),
              tooltip: l10n.shareQrCode,
              onPressed: _shareOrPrintPdf,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline_rounded, size: 56, color: AppColors.error),
                        const SizedBox(height: 16),
                        Text(
                          _errorMessage!,
                          style: const TextStyle(fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: _loadQr,
                          icon: const Icon(Icons.refresh),
                          label: Text(l10n.retry),
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // QR Card
                      AppCard(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _payload!.type.toUpperCase(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                  fontSize: 12,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),

                            // QR Image
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.grey.shade200),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: QrImageView(
                                data: _payload!.qrData,
                                version: QrVersions.auto,
                                size: 220,
                                eyeStyle: const QrEyeStyle(
                                  eyeShape: QrEyeShape.square,
                                  color: AppColors.primary,
                                ),
                                dataModuleStyle: const QrDataModuleStyle(
                                  dataModuleShape: QrDataModuleShape.square,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),

                            Text(
                              _payload!.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _payload!.subtitle,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 15,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Actions
                      Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              label: l10n.shareQrCode,
                              type: AppButtonType.secondary,
                              icon: Icons.copy_rounded,
                              onPressed: _copyQrLink,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AppButton(
                              label: l10n.saveQrCode,
                              icon: Icons.print_rounded,
                              onPressed: _shareOrPrintPdf,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
    );
  }
}

