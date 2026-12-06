import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../core/localization/l10n_extension.dart';
import '../../../core/network/api_service.dart';

class NutrientScreen extends StatefulWidget {
  const NutrientScreen({super.key});

  @override
  State<NutrientScreen> createState() => _NutrientScreenState();
}

class _NutrientScreenState extends State<NutrientScreen> {
  bool _isLoading = false;

  String? _message;
  String? _disclaimer;

  List<Map<String, dynamic>> _recommendations = [];

  final Set<String> _selectedSymptoms = {};

  final List<String> _symptoms = [
    'Older leaves are turning yellow',
    'Overall plant growth appears slow',
    'Leaves look pale green',
    'Plant growth is stunted',
    'Older leaves may develop dark green or purplish coloration',
    'Root development appears weak',
    'Older leaf edges are yellow or brown',
    'Leaf margins may appear scorched',
    'Plant may have weak stems',
    'Young leaves become yellow',
    'Leaf veins may remain greener than the leaf tissue',
    'New growth appears pale',
    'Older leaves show yellowing between veins',
    'Leaf veins may remain green',
    'Yellowing begins on older foliage',
  ];

  Future<void> _analyzeSymptoms() async {
    if (_selectedSymptoms.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.selectSymptomsPrompt),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _message = null;
      _disclaimer = null;
      _recommendations = [];
    });

    try {
      final response = await ApiService.analyzeNutrients(
        symptoms: _selectedSymptoms.toList(),
      );

      if (response.statusCode != 200) {
        throw Exception('Nutrient service returned ${response.statusCode}');
      }

      final body = jsonDecode(response.body) as Map<String, dynamic>;

      final data = body['data'] as Map<String, dynamic>;

      final recommendations =
          (data['recommendations'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .toList() ??
          [];

      if (!mounted) return;

      setState(() {
        _message = data['message']?.toString();
        _disclaimer = data['disclaimer']?.toString();
        _recommendations = recommendations;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _message = context.l10n.somethingWentWrong;
        _recommendations = [];
      });
    }

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedSymptoms.clear();
      _message = null;
      _disclaimer = null;
      _recommendations = [];
    });
  }

  Widget _buildSymptomCard(String symptom) {
    final selected = _selectedSymptoms.contains(symptom);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: CheckboxListTile(
        value: selected,
        onChanged: (value) {
          setState(() {
            if (value == true) {
              _selectedSymptoms.add(symptom);
            } else {
              _selectedSymptoms.remove(symptom);
            }
          });
        },
        title: Text(
          _localizedSymptom(symptom),
          style: const TextStyle(fontSize: 14),
        ),
        controlAffinity: ListTileControlAffinity.leading,
        activeColor: Colors.green,
      ),
    );
  }

  String _localizedSymptom(String symptom) {
    final l10n = context.l10n;
    return switch (symptom) {
      'Older leaves are turning yellow' => l10n.nutrientSymptom1,
      'Overall plant growth appears slow' => l10n.nutrientSymptom2,
      'Leaves look pale green' => l10n.nutrientSymptom3,
      'Plant growth is stunted' => l10n.nutrientSymptom4,
      'Older leaves may develop dark green or purplish coloration' =>
        l10n.nutrientSymptom5,
      'Root development appears weak' => l10n.nutrientSymptom6,
      'Older leaf edges are yellow or brown' => l10n.nutrientSymptom7,
      'Leaf margins may appear scorched' => l10n.nutrientSymptom8,
      'Plant may have weak stems' => l10n.nutrientSymptom9,
      'Young leaves become yellow' => l10n.nutrientSymptom10,
      'Leaf veins may remain greener than the leaf tissue' =>
        l10n.nutrientSymptom11,
      'New growth appears pale' => l10n.nutrientSymptom12,
      'Older leaves show yellowing between veins' => l10n.nutrientSymptom13,
      'Leaf veins may remain green' => l10n.nutrientSymptom14,
      'Yellowing begins on older foliage' => l10n.nutrientSymptom15,
      _ => symptom,
    };
  }

  Widget _buildRecommendationCard(Map<String, dynamic> recommendation) {
    final nutrient =
        recommendation['nutrient']?.toString() ?? 'Unknown nutrient';

    final score = recommendation['match_score'];

    final matchingSymptoms =
        (recommendation['matching_symptoms'] as List<dynamic>?)
            ?.map((item) => item.toString())
            .toList() ??
        [];

    final advice = recommendation['advice']?.toString() ?? '';

    final sources =
        (recommendation['possible_sources'] as List<dynamic>?)
            ?.map((item) => item.toString())
            .toList() ??
        [];

    final scoreText = score is num
        ? '${score.toStringAsFixed(0)}% ${context.l10n.symptomMatch}'
        : '$score';

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFE8F5E9),
                  child: Icon(Icons.eco, color: Colors.green),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    nutrient,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                scoreText,
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            if (matchingSymptoms.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                context.l10n.symptoms,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...matchingSymptoms.map(
                (symptom) => Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.check_circle_outline,
                        size: 18,
                        color: Colors.green,
                      ),
                      const SizedBox(width: 7),
                      Expanded(child: Text(symptom)),
                    ],
                  ),
                ),
              ),
            ],

            if (advice.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                context.l10n.nutrientAdvice,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(advice),
            ],

            if (sources.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                context.l10n.recommendedAmendments,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              ...sources.map(
                (source) => Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• '),
                      Expanded(child: Text(source)),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.nutrientTitle),
        actions: [
          if (_selectedSymptoms.isNotEmpty)
            IconButton(
              onPressed: _clearSelection,
              icon: const Icon(Icons.clear_all),
              tooltip: context.l10n.cancel,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.eco, color: Colors.green, size: 28),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          context.l10n.nutrientTitle,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    context.l10n.selectSymptomsPrompt,
                    style: const TextStyle(color: Colors.grey, height: 1.4),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 22),

          Text(
            context.l10n.selectSymptomsPrompt,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 10),

          ..._symptoms.map(_buildSymptomCard),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _analyzeSymptoms,
              icon: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.search),
              label: Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Text(
                  _isLoading ? context.l10n.loading : context.l10n.analyzeNutrients,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          ),

          if (_message != null) ...[
            const SizedBox(height: 24),
            Text(
              context.l10n.possibleDeficiency,
              style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(_message!, style: const TextStyle(height: 1.4)),
              ),
            ),
          ],

          if (_recommendations.isNotEmpty) ...[
            const SizedBox(height: 12),
            ..._recommendations.map(_buildRecommendationCard),
          ],

          if (_disclaimer != null) ...[
            const SizedBox(height: 8),
            Card(
              color: Colors.orange.withValues(alpha: 0.08),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline, color: Colors.orange),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _disclaimer!,
                        style: const TextStyle(fontSize: 13, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
