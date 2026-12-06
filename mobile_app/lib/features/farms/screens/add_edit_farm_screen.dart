import 'package:flutter/material.dart';
import '../../../core/localization/l10n_extension.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../models/farm_model.dart';
import '../services/farm_service.dart';

class AddEditFarmScreen extends StatefulWidget {
  const AddEditFarmScreen({super.key, this.existingFarm});

  final FarmModel? existingFarm;

  @override
  State<AddEditFarmScreen> createState() => _AddEditFarmScreenState();
}

class _AddEditFarmScreenState extends State<AddEditFarmScreen> {
  final _formKey = GlobalKey<FormState>();
  final _farmService = FarmService();
  late final TextEditingController _nameController;
  late final TextEditingController _locationController;
  late final TextEditingController _cropNameController;
  late final TextEditingController _cropVarietyController;
  late final TextEditingController _areaController;
  late final TextEditingController _plantingDateController;
  late final TextEditingController _harvestDateController;
  late final TextEditingController _notesController;
  DateTime? _plantingDate;
  DateTime? _harvestDate;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final farm = widget.existingFarm;
    _nameController = TextEditingController(text: farm?.name ?? '');
    _locationController = TextEditingController(text: farm?.location ?? '');
    _cropNameController = TextEditingController(text: farm?.cropName ?? '');
    _cropVarietyController = TextEditingController(
      text: farm?.cropVariety ?? '',
    );
    _areaController = TextEditingController(text: farm?.area.toString() ?? '');
    _plantingDate = farm?.plantingDate;
    _harvestDate = farm?.expectedHarvestDate;
    _plantingDateController = TextEditingController(
      text: _formatDate(_plantingDate),
    );
    _harvestDateController = TextEditingController(
      text: _formatDate(_harvestDate),
    );
    _notesController = TextEditingController(text: farm?.notes ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _cropNameController.dispose();
    _cropVarietyController.dispose();
    _areaController.dispose();
    _plantingDateController.dispose();
    _harvestDateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime? value) {
    if (value == null) return '';
    return '${value.day.toString().padLeft(2, '0')}/'
        '${value.month.toString().padLeft(2, '0')}/${value.year}';
  }

  Future<void> _selectPlantingDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _plantingDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      helpText: context.l10n.selectPlantingDate,
    );
    if (selected == null || !mounted) return;
    setState(() {
      _plantingDate = DateUtils.dateOnly(selected);
      _plantingDateController.text = _formatDate(_plantingDate);
      _errorMessage = null;
    });
  }

  Future<void> _selectHarvestDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _harvestDate ?? _plantingDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      helpText: context.l10n.selectExpectedHarvestDate,
    );
    if (selected == null || !mounted) return;
    setState(() {
      _harvestDate = DateUtils.dateOnly(selected);
      _harvestDateController.text = _formatDate(_harvestDate);
      _errorMessage = null;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final plantingDate = _plantingDate;
    final harvestDate = _harvestDate;
    final area = double.tryParse(_areaController.text);

    if (plantingDate == null) {
      setState(() => _errorMessage = context.l10n.plantingDateRequired);
      return;
    }
    if (harvestDate == null) {
      setState(
        () => _errorMessage = context.l10n.expectedHarvestDateRequired,
      );
      return;
    }
    if (area == null || area <= 0) {
      setState(
        () => _errorMessage =
            context.l10n.positiveFarmAreaRequired,
      );
      return;
    }
    if (DateUtils.dateOnly(harvestDate).isBefore(DateUtils.dateOnly(plantingDate))) {
      setState(
        () => _errorMessage =
            context.l10n.harvestDateBeforePlanting,
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final farm = <String, dynamic>{
      'name': _nameController.text.trim(),
      'location': _locationController.text.trim(),
      'crop_name': _cropNameController.text.trim(),
      'crop_variety': _cropVarietyController.text.trim(),
      'area': area,
      'planting_date': DateUtils.dateOnly(plantingDate).toIso8601String(),
      'expected_harvest_date': DateUtils.dateOnly(harvestDate).toIso8601String(),
      'notes': _notesController.text.trim(),
    };

    try {
      if (widget.existingFarm == null) {
        await _farmService.createFarm(farm);
      } else {
        await _farmService.updateFarm(widget.existingFarm!.id, farm);
      }
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = context.l10n.serverError);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingFarm != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? context.l10n.editFarm : context.l10n.addFarm),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (_errorMessage != null)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.error
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            AppTextField(
              label: context.l10n.farmName,
              controller: _nameController,
              prefixIcon: Icons.home_outlined,
              hint: context.l10n.farmNameExample,
              validator: (value) => value == null || value.trim().isEmpty
                  ? context.l10n.farmNameRequiredPrompt
                  : null,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: context.l10n.farmLocation,
              controller: _locationController,
              prefixIcon: Icons.location_on_outlined,
              hint: context.l10n.farmLocationExample,
              validator: (value) => value == null || value.trim().isEmpty
                  ? context.l10n.locationRequiredPrompt
                  : null,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: context.l10n.cropName,
              controller: _cropNameController,
              prefixIcon: Icons.spa_rounded,
              hint: context.l10n.cropNameExample,
              validator: (value) => value == null || value.trim().isEmpty
                  ? context.l10n.cropNameRequired
                  : null,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: context.l10n.farmCropVariety,
              controller: _cropVarietyController,
              prefixIcon: Icons.eco_outlined,
              hint: context.l10n.cropVarietyExample,
              validator: (value) => value == null || value.trim().isEmpty
                  ? context.l10n.cropVarietyRequired
                  : null,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: context.l10n.farmAreaAcres,
              controller: _areaController,
              prefixIcon: Icons.scale_rounded,
              keyboardType: TextInputType.number,
              hint: context.l10n.enterFarmAreaAcres,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return context.l10n.farmAreaRequired;
                }
                final area = double.tryParse(value);
                return area != null && area > 0
                    ? null
                    : context.l10n.farmAreaMustBePositive;
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    label: context.l10n.plantingDateLabel,
                    controller: _plantingDateController,
                    prefixIcon: Icons.calendar_today_outlined,
                    readOnly: true,
                    onTap: _selectPlantingDate,
                    validator: (_) => _plantingDate == null
                        ? context.l10n.plantingDateRequired
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextField(
                    label: context.l10n.farmHarvestDate,
                    controller: _harvestDateController,
                    prefixIcon: Icons.date_range_outlined,
                    readOnly: true,
                    onTap: _selectHarvestDate,
                    validator: (_) => _harvestDate == null
                        ? context.l10n.expectedHarvestDateRequired
                        : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: context.l10n.farmNotes,
              controller: _notesController,
              prefixIcon: Icons.notes_outlined,
              hint: context.l10n.farmNotesHint,
            ),
            const SizedBox(height: 24),
            AppButton(
              label: isEditing
                  ? context.l10n.saveChanges
                  : context.l10n.createFarm,
              icon: isEditing ? Icons.save_alt_rounded : Icons.add_rounded,
              isLoading: _isSubmitting,
              onPressed: _submit,
            ),
            const SizedBox(height: 12),
            AppButton(
              label: context.l10n.cancel,
              type: AppButtonType.secondary,
              onPressed: _isSubmitting
                  ? null
                  : () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
