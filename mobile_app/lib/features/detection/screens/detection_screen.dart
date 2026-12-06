import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../../app/routes/app_navigator.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/routes/app_router.dart';
import '../../../core/localization/l10n_extension.dart';
import '../../../core/network/api_service.dart';
import '../../../services/notification_service.dart';
import '../../../services/pdf_report_service.dart';

class DetectionScreen extends StatefulWidget {
  const DetectionScreen({super.key});

  @override
  State<DetectionScreen> createState() => _DetectionScreenState();
}

class _DetectionScreenState extends State<DetectionScreen> {
  final ImagePicker _picker = ImagePicker();

  File? _selectedImage;
  bool _isAnalyzing = false;

  String? _disease;
  double? _confidence;

  // Grad-CAM
  String? _gradcamUrl;

  // Severity & Health Score
  String? _severity;
  int? _healthScore;
  String? _severityDescription;

  List<String> _organicTreatment = [];
  List<String> _chemicalTreatment = [];
  List<String> _prevention = [];
  List<String> _safety = [];

  // Disease details
  List<String> _symptoms = [];
  List<String> _causes = [];
  List<String> _affectedCrops = [];

  // ---------------------------------------------------------
  // Reset diagnosis data
  // ---------------------------------------------------------

  void _resetDiagnosisData() {
    _disease = null;
    _confidence = null;

    _gradcamUrl = null;

    _severity = null;
    _healthScore = null;
    _severityDescription = null;

    _organicTreatment = [];
    _chemicalTreatment = [];
    _prevention = [];
    _safety = [];

    _symptoms = [];
    _causes = [];
    _affectedCrops = [];
  }

  // ---------------------------------------------------------
  // Camera
  // ---------------------------------------------------------

  Future<void> _pickFromCamera() async {
    final image = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );

    if (image == null || !mounted) return;

    setState(() {
      _selectedImage = File(image.path);
      _resetDiagnosisData();
    });
  }

  // ---------------------------------------------------------
  // Gallery
  // ---------------------------------------------------------

  Future<void> _pickFromGallery() async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (image == null || !mounted) return;

    setState(() {
      _selectedImage = File(image.path);
      _resetDiagnosisData();
    });
  }

  // ---------------------------------------------------------
  // Image source options
  // ---------------------------------------------------------

  void _showImageSourceOptions() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  ctx.l10n.selectLeafImage,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: Text(ctx.l10n.takePhoto),
                  subtitle: Text(ctx.l10n.scanLeafSubtitle),
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickFromCamera();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library),
                  title: Text(ctx.l10n.chooseFromGallery),
                  subtitle: Text(ctx.l10n.uploadGuidelines),
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickFromGallery();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------
  // Analyze image
  // ---------------------------------------------------------

  Future<void> _analyzeImage() async {
    if (_selectedImage == null || _isAnalyzing) return;

    setState(() {
      _isAnalyzing = true;
      _resetDiagnosisData();
    });

    try {
      final streamedResponse = await ApiService.predictDisease(_selectedImage!);

      final response = await http.Response.fromStream(streamedResponse);

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final prediction = data['prediction'];
        final treatment = data['treatment'];
        final diseaseDetails = data['disease_details'];
        final severity = data['severity'];
        final gradcam = data['gradcam'];

        if (prediction is Map<String, dynamic>) {
          final disease = prediction['disease'];
          final confidence = prediction['confidence'];

          // Grad-CAM data
          String? gradcamUrl;

          if (gradcam is Map<String, dynamic>) {
            final gradcamFilename = gradcam['filename'];

            if (gradcamFilename != null &&
                gradcamFilename.toString().isNotEmpty) {
              gradcamUrl = ApiService.getGradcamUrl(gradcamFilename.toString());
            }
          }

          List<String> organic = [];
          List<String> chemical = [];
          List<String> prevention = [];
          List<String> safety = [];

          List<String> symptoms = [];
          List<String> causes = [];
          List<String> affectedCrops = [];

          // Severity data
          String? severityLevel;
          int? healthScore;
          String? severityDescription;

          if (severity is Map<String, dynamic>) {
            severityLevel = severity['severity']?.toString();

            final score = severity['health_score'];

            healthScore = score is num
                ? score.toInt()
                : int.tryParse(score.toString());

            severityDescription = severity['description']?.toString();
          }

          // Treatment data
          if (treatment is Map<String, dynamic>) {
            organic = List<String>.from(treatment['organic_treatment'] ?? []);

            chemical = List<String>.from(treatment['chemical_treatment'] ?? []);

            prevention = List<String>.from(treatment['prevention'] ?? []);

            safety = List<String>.from(treatment['safety'] ?? []);
          }

          // Disease details data
          if (diseaseDetails is Map<String, dynamic> &&
              diseaseDetails['available'] == true) {
            symptoms = List<String>.from(diseaseDetails['symptoms'] ?? []);

            causes = List<String>.from(diseaseDetails['causes'] ?? []);

            affectedCrops = List<String>.from(
              diseaseDetails['affected_crops'] ?? [],
            );
          }

          setState(() {
            _disease = disease?.toString();

            _confidence = confidence is num
                ? confidence.toDouble()
                : double.tryParse(confidence.toString());

            _gradcamUrl = gradcamUrl;

            _severity = severityLevel;
            _healthScore = healthScore;
            _severityDescription = severityDescription;

            _organicTreatment = organic;
            _chemicalTreatment = chemical;
            _prevention = prevention;
            _safety = safety;

            _symptoms = symptoms;
            _causes = causes;
            _affectedCrops = affectedCrops;
          });

          // Disease notification
          // Healthy results do not generate a disease alert.

          if (disease != null &&
              disease.toString().toLowerCase() != 'healthy') {
            await NotificationService.instance.showDiseaseAlert(
              disease: _formatDiseaseName(disease.toString()),
              severity: context.localizedSeverity(severityLevel ?? ''),
              confidence: confidence is num ? confidence.toDouble() : 0,
            );
          }

          // Automatically save successful diagnosis to history

          if (disease != null &&
              confidence is num &&
              severityLevel != null &&
              healthScore != null) {
            final backendFilename =
                data['filename']?.toString() ??
                _selectedImage!.path.split(Platform.pathSeparator).last;

            final historyResponse = await ApiService.saveDiagnosisHistory(
              filename: backendFilename,
              disease: disease.toString(),
              confidence: confidence.toDouble(),
              severity: severityLevel,
              healthScore: healthScore,
            );

            if (!mounted) return;

            if (historyResponse.statusCode == 201) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(context.l10n.diagnosisAnalyzedAndSaved),
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(context.l10n.somethingWentWrong),
                ),
              );
            }
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.somethingWentWrong),
            ),
          );
        }
      } else {
        String message = context.l10n.aiPredictionFailed;

        try {
          final data = jsonDecode(response.body);

          if (data is Map<String, dynamic> && data['detail'] != null) {
            message = data['detail'].toString();
          }
        } catch (_) {
          // Keep the default error message.
        }

        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.serverError),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
        });
      }
    }
  }

  // ---------------------------------------------------------
  // Open Farming Assistant with diagnosis details
  // ---------------------------------------------------------

  void _openFarmingAssistant() {
    if (_disease == null || _confidence == null) return;

    AppNavigator.pushNamed(
      context,
      AppRoutes.chatbot,
      arguments: ChatbotRouteArguments(
        disease: _formatDiseaseName(_disease!),
        confidence: _confidence!,
        severity: _severity ?? 'Unknown',
      ),
    );
  }

  // ---------------------------------------------------------
  // Generate PDF diagnosis report
  // ---------------------------------------------------------

  Future<void> _generatePdfReport() async {
    if (_selectedImage == null ||
        _disease == null ||
        _confidence == null ||
        _severity == null ||
        _healthScore == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.somethingWentWrong),
        ),
      );
      return;
    }

    try {
      await PdfReportService.generateAndShareReport(
        disease: _disease!,
        confidence: _confidence!,
        severity: _severity!,
        healthScore: _healthScore!,
        severityDescription: _severityDescription ?? '',
        organicTreatment: _organicTreatment,
        chemicalTreatment: _chemicalTreatment,
        prevention: _prevention,
        safety: _safety,
        symptoms: _symptoms,
        causes: _causes,
        affectedCrops: _affectedCrops,
        originalImagePath: _selectedImage!.path,
        gradcamUrl: _gradcamUrl,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.reportGeneratedSuccess),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.somethingWentWrong)),
      );
    }
  }

  // ---------------------------------------------------------
  // Disease name formatting
  // ---------------------------------------------------------

  String _formatDiseaseName(String disease) {
    return disease.replaceAll('___', ' - ').replaceAll('_', ' ');
  }

  // ---------------------------------------------------------
  // Grad-CAM card
  // ---------------------------------------------------------

  Widget _buildGradcamCard() {
    if (_gradcamUrl == null) {
      return const SizedBox.shrink();
    }

    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.psychology, size: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.l10n.aiFocusArea,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.aiFocusAreaDesc,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.network(
                _gradcamUrl!,
                width: double.infinity,
                fit: BoxFit.cover,
                loadingBuilder: (ctx, child, loadingProgress) {
                  if (loadingProgress == null) {
                    return child;
                  }

                  return const SizedBox(
                    height: 250,
                    child: Center(child: CircularProgressIndicator()),
                  );
                },
                errorBuilder: (ctx, error, stackTrace) {
                  return SizedBox(
                    height: 180,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.image_not_supported, size: 45),
                          const SizedBox(height: 8),
                          Text(ctx.l10n.unableToLoadAiFocusImage),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // Health assessment
  // ---------------------------------------------------------

  Widget _buildHealthAssessmentCard() {
    if (_severity == null || _healthScore == null) {
      return const SizedBox.shrink();
    }

    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.cropHealthAssessment,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                const Icon(
                  Icons.health_and_safety,
                  size: 28,
                  color: Colors.green,
                ),
                const SizedBox(width: 10),
                Text(
                  context.l10n.severityLevel,
                  style: const TextStyle(fontSize: 15, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              context.localizedSeverity(_severity!),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 18),
            Text(
              context.l10n.cropHealthScore,
              style: const TextStyle(fontSize: 15, color: Colors.grey),
            ),
            const SizedBox(height: 5),
            Text(
              '$_healthScore / 100',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: (_healthScore! / 100).clamp(0.0, 1.0),
                minHeight: 12,
              ),
            ),
            if (_severityDescription != null) ...[
              const SizedBox(height: 14),
              Text(_severityDescription!, style: const TextStyle(fontSize: 14)),
            ],
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // Disease details
  // ---------------------------------------------------------

  Widget _buildDiseaseDetailsSection() {
    if (_symptoms.isEmpty && _causes.isEmpty && _affectedCrops.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        Text(
          context.l10n.diagnosisResults,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        if (_affectedCrops.isNotEmpty)
          _buildTreatmentCard(
            title: '🌱 ${context.l10n.affectedCrops}',
            items: _affectedCrops,
          ),
        if (_affectedCrops.isNotEmpty &&
            (_symptoms.isNotEmpty || _causes.isNotEmpty))
          const SizedBox(height: 12),
        if (_symptoms.isNotEmpty)
          _buildTreatmentCard(title: '🔍 ${context.l10n.symptoms}', items: _symptoms),
        if (_symptoms.isNotEmpty && _causes.isNotEmpty)
          const SizedBox(height: 12),
        if (_causes.isNotEmpty)
          _buildTreatmentCard(title: '🦠 ${context.l10n.causes}', items: _causes),
      ],
    );
  }

  // ---------------------------------------------------------
  // Treatment
  // ---------------------------------------------------------

  Widget _buildTreatmentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        Text(
          context.l10n.treatmentRecommendations,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        _buildTreatmentCard(
          title: '🌿 ${context.l10n.organicTreatment}',
          items: _organicTreatment,
        ),
        const SizedBox(height: 12),
        _buildTreatmentCard(
          title: '🧪 ${context.l10n.chemicalTreatment}',
          items: _chemicalTreatment,
        ),
        const SizedBox(height: 12),
        _buildTreatmentCard(title: '🛡️ ${context.l10n.prevention}', items: _prevention),
        const SizedBox(height: 12),
        _buildTreatmentCard(title: '⚠️ ${context.l10n.safetyPrecautions}', items: _safety),
      ],
    );
  }

  // ---------------------------------------------------------
  // Treatment card
  // ---------------------------------------------------------

  Widget _buildTreatmentCard({
    required String title,
    required List<String> items,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (items.isEmpty)
              Text(
                context.l10n.noInformationAvailable,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              )
            else
              ...items.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• ', style: TextStyle(fontSize: 16)),
                      Expanded(
                        child: Text(item, style: const TextStyle(fontSize: 14)),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // Build UI
  // ---------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.diseaseDetection)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.local_florist, size: 70, color: Colors.green),
              const SizedBox(height: 16),
              Text(
                context.l10n.scanCropLeaf,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                context.l10n.scanLeafSubtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 30),

              // Image preview
              Container(
                height: 300,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.green, width: 2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: _selectedImage == null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.image_outlined,
                              size: 80,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              context.l10n.noLeafImageSelected,
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.file(
                          _selectedImage!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                      ),
              ),

              const SizedBox(height: 24),

              // Select image
              FilledButton.icon(
                onPressed: _isAnalyzing ? null : _showImageSourceOptions,
                icon: const Icon(Icons.add_a_photo),
                label: Text(
                  _selectedImage == null ? context.l10n.selectLeafImage : context.l10n.changeImage,
                ),
              ),

              const SizedBox(height: 16),

              // Analyze
              OutlinedButton.icon(
                onPressed: _selectedImage == null || _isAnalyzing
                    ? null
                    : _analyzeImage,
                icon: _isAnalyzing
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.psychology),
                label: Text(
                  _isAnalyzing ? context.l10n.analyzingLeaf : context.l10n.analyzeDisease,
                ),
              ),

              const SizedBox(height: 28),

              // AI diagnosis result
              if (_disease != null && _confidence != null)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.green, width: 2),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.check_circle,
                        size: 48,
                        color: Colors.green,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        context.l10n.diagnosisResults,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          context.l10n.detectedDisease,
                          style: const TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _formatDiseaseName(_disease!),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          context.l10n.confidence,
                          style: const TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${_confidence!.toStringAsFixed(2)}%',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Grad-CAM
              _buildGradcamCard(),

              // Severity & health score
              if (_disease != null) _buildHealthAssessmentCard(),

              // Disease details
              if (_disease != null) _buildDiseaseDetailsSection(),

              // Treatment
              if (_disease != null) _buildTreatmentSection(),

              // -------------------------------------------------
              // Ask Farming Assistant
              // -------------------------------------------------
              if (_disease != null && _confidence != null) ...[
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _openFarmingAssistant,
                  icon: const Icon(Icons.chat),
                  label: Text(context.l10n.askAiAboutDisease),
                ),
              ],

              // -------------------------------------------------
              // PDF Diagnosis Report
              // -------------------------------------------------
              if (_disease != null &&
                  _confidence != null &&
                  _severity != null &&
                  _healthScore != null) ...[
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _generatePdfReport,
                  icon: const Icon(Icons.picture_as_pdf),
                  label: Text(context.l10n.generateReport),
                ),
              ],

              const SizedBox(height: 20),

              Text(
                context.l10n.uploadGuidelines,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
