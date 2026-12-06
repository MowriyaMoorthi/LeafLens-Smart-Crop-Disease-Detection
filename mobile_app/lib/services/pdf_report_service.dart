import 'dart:typed_data';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfReportService {
  static Future<void> generateAndShareReport({
    required String disease,
    required double confidence,
    required String severity,
    required int healthScore,
    required String severityDescription,
    required List<String> organicTreatment,
    required List<String> chemicalTreatment,
    required List<String> prevention,
    required List<String> safety,
    required List<String> symptoms,
    required List<String> causes,
    required List<String> affectedCrops,
    String? originalImagePath,
    String? gradcamUrl,
  }) async {
    final pdf = pw.Document();

    Uint8List? originalImageBytes;
    Uint8List? gradcamImageBytes;

    // ---------------------------------------------------------
    // Load original leaf image
    // ---------------------------------------------------------

    if (originalImagePath != null && originalImagePath.isNotEmpty) {
      try {
        final file = await _readFile(originalImagePath);
        originalImageBytes = file;
      } catch (_) {}
    }

    // ---------------------------------------------------------
    // Load Grad-CAM image
    // ---------------------------------------------------------

    if (gradcamUrl != null && gradcamUrl.isNotEmpty) {
      try {
        final response = await http.get(Uri.parse(gradcamUrl));

        if (response.statusCode == 200) {
          gradcamImageBytes = response.bodyBytes;
        }
      } catch (_) {}
    }

    final generatedDate = DateTime.now();

    final dateText =
        '${generatedDate.day.toString().padLeft(2, '0')}/'
        '${generatedDate.month.toString().padLeft(2, '0')}/'
        '${generatedDate.year}';

    final timeText =
        '${generatedDate.hour.toString().padLeft(2, '0')}:'
        '${generatedDate.minute.toString().padLeft(2, '0')}';

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (context) {
          return pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 15),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Smart Crop Disease Detection',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  'Diagnosis Report',
                  style: const pw.TextStyle(fontSize: 11),
                ),
              ],
            ),
          );
        },
        footer: (context) {
          return pw.Container(
            margin: const pw.EdgeInsets.only(top: 15),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'AI-Powered Smart Crop Disease Detection and Treatment Recommendation',
                  style: const pw.TextStyle(fontSize: 8),
                ),
                pw.Text(
                  'Page ${context.pageNumber}',
                  style: const pw.TextStyle(fontSize: 8),
                ),
              ],
            ),
          );
        },
        build: (context) {
          return [
            // -------------------------------------------------
            // Title
            // -------------------------------------------------

            pw.Center(
              child: pw.Text(
                'CROP DISEASE DIAGNOSIS REPORT',
                style: pw.TextStyle(
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),

            pw.SizedBox(height: 8),

            pw.Center(
              child: pw.Text(
                'AI-Powered Smart Crop Disease Detection and Treatment Recommendation',
                textAlign: pw.TextAlign.center,
                style: const pw.TextStyle(fontSize: 10),
              ),
            ),

            pw.SizedBox(height: 20),

            // -------------------------------------------------
            // Date
            // -------------------------------------------------
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey400),
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Diagnosis Date: $dateText',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                  pw.Text('Time: $timeText'),
                ],
              ),
            ),

            pw.SizedBox(height: 20),

            // -------------------------------------------------
            // Images
            // -------------------------------------------------
            if (originalImageBytes != null || gradcamImageBytes != null)
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'AI Image Analysis',
                    style: pw.TextStyle(
                      fontSize: 17,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),

                  pw.SizedBox(height: 10),

                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      if (originalImageBytes != null)
                        pw.Expanded(
                          child: pw.Column(
                            children: [
                              pw.Text(
                                'Original Leaf',
                                style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                              pw.SizedBox(height: 6),
                              pw.ClipRRect(
                                horizontalRadius: 8,
                                verticalRadius: 8,
                                child: pw.Image(
                                  pw.MemoryImage(originalImageBytes),
                                  height: 190,
                                  fit: pw.BoxFit.cover,
                                ),
                              ),
                            ],
                          ),
                        ),

                      if (originalImageBytes != null &&
                          gradcamImageBytes != null)
                        pw.SizedBox(width: 15),

                      if (gradcamImageBytes != null)
                        pw.Expanded(
                          child: pw.Column(
                            children: [
                              pw.Text(
                                'AI Focus Area (Grad-CAM)',
                                textAlign: pw.TextAlign.center,
                                style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                              pw.SizedBox(height: 6),
                              pw.ClipRRect(
                                horizontalRadius: 8,
                                verticalRadius: 8,
                                child: pw.Image(
                                  pw.MemoryImage(gradcamImageBytes),
                                  height: 190,
                                  fit: pw.BoxFit.cover,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),

                  pw.SizedBox(height: 20),
                ],
              ),

            // -------------------------------------------------
            // Diagnosis Result
            // -------------------------------------------------
            _sectionTitle('AI Diagnosis Result'),

            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(15),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.green700, width: 1.5),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  _infoRow('Detected Disease', _formatDiseaseName(disease)),
                  pw.SizedBox(height: 8),
                  _infoRow(
                    'AI Confidence',
                    '${confidence.toStringAsFixed(2)}%',
                  ),
                  pw.SizedBox(height: 8),
                  _infoRow('Severity', severity),
                  pw.SizedBox(height: 8),
                  _infoRow('Crop Health Score', '$healthScore / 100'),
                ],
              ),
            ),

            pw.SizedBox(height: 18),

            // -------------------------------------------------
            // Severity
            // -------------------------------------------------
            _sectionTitle('Crop Health Assessment'),

            pw.Text(
              severityDescription.isEmpty
                  ? 'The severity level is based on the current AI diagnosis assessment.'
                  : severityDescription,
              style: const pw.TextStyle(fontSize: 11),
            ),

            pw.SizedBox(height: 18),

            // -------------------------------------------------
            // Disease Details
            // -------------------------------------------------
            if (affectedCrops.isNotEmpty ||
                symptoms.isNotEmpty ||
                causes.isNotEmpty) ...[
              _sectionTitle('Disease Details'),

              if (affectedCrops.isNotEmpty)
                _bulletSection('Affected Crops', affectedCrops),

              if (symptoms.isNotEmpty) _bulletSection('Symptoms', symptoms),

              if (causes.isNotEmpty) _bulletSection('Causes', causes),

              pw.SizedBox(height: 10),
            ],

            // -------------------------------------------------
            // Organic Treatment
            // -------------------------------------------------
            if (organicTreatment.isNotEmpty)
              _bulletSection('Organic Treatment', organicTreatment),

            // -------------------------------------------------
            // Chemical Treatment
            // -------------------------------------------------
            if (chemicalTreatment.isNotEmpty)
              _bulletSection('Chemical Treatment', chemicalTreatment),

            // -------------------------------------------------
            // Prevention
            // -------------------------------------------------
            if (prevention.isNotEmpty) _bulletSection('Prevention', prevention),

            // -------------------------------------------------
            // Safety
            // -------------------------------------------------
            if (safety.isNotEmpty)
              _bulletSection('Safety Recommendations', safety),

            pw.SizedBox(height: 20),

            // -------------------------------------------------
            // Disclaimer
            // -------------------------------------------------
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey400),
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Text(
                'Disclaimer: This report is generated using an AI-based '
                'crop disease classification system. The result should be '
                'used as a decision-support aid and does not replace '
                'professional agricultural advice.',
                style: const pw.TextStyle(fontSize: 9),
              ),
            ),
          ];
        },
      ),
    );

    // ---------------------------------------------------------
    // Share / Print PDF
    // ---------------------------------------------------------

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename:
          'crop_disease_diagnosis_${generatedDate.millisecondsSinceEpoch}.pdf',
    );
  }

  // -----------------------------------------------------------
  // Read local file
  // -----------------------------------------------------------

  static Future<Uint8List> _readFile(String path) async {
    final file = await _FileHelper.read(path);
    return file;
  }

  // -----------------------------------------------------------
  // Section title
  // -----------------------------------------------------------

  static pw.Widget _sectionTitle(String title) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Text(
        title,
        style: pw.TextStyle(fontSize: 17, fontWeight: pw.FontWeight.bold),
      ),
    );
  }

  // -----------------------------------------------------------
  // Info row
  // -----------------------------------------------------------

  static pw.Widget _infoRow(String label, String value) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: 150,
          child: pw.Text(
            label,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
        ),
        pw.Expanded(child: pw.Text(value)),
      ],
    );
  }

  // -----------------------------------------------------------
  // Bullet section
  // -----------------------------------------------------------

  static pw.Widget _bulletSection(String title, List<String> items) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 14),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          ...items.map(
            (item) => pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 4),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('• '),
                  pw.Expanded(
                    child: pw.Text(
                      item,
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // -----------------------------------------------------------
  // Disease name formatting
  // -----------------------------------------------------------

  static String _formatDiseaseName(String disease) {
    return disease.replaceAll('___', ' - ').replaceAll('_', ' ');
  }
}

// =============================================================
// File helper
// =============================================================

class _FileHelper {
  static Future<Uint8List> read(String path) async {
    // dart:io is intentionally accessed through this helper.
    final file = File(path);
    return await file.readAsBytes();
  }
}
