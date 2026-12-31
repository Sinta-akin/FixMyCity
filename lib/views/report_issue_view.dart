// FixMyStreet — Report Issue View (progressive disclosure form)
// ponytail: thin view, reactive to ReportIssueViewModel

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:fixmycity/viewmodels/report_issue_viewmodel.dart';
import 'package:fixmycity/core/di.dart';
import 'package:fixmycity/data/models/issue_report.dart';
import 'package:fixmycity/core/l10n/app_localizations.dart';
import 'package:fixmycity/widgets/primary_button.dart';
import 'package:fixmycity/widgets/ward_selector_pill.dart';
import 'package:go_router/go_router.dart';

class ReportIssueView extends StatefulWidget {
  const ReportIssueView({super.key});

  @override
  State<ReportIssueView> createState() => _ReportIssueViewState();
}

class _ReportIssueViewState extends State<ReportIssueView> {
  late final ReportIssueViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = ReportIssueViewModel(
      AppDI.instance.issueRepository,
      AppDI.instance.locationRepository,
    );
    _vm.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _vm.removeListener(() => setState(() {}));
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF0D0D0F),
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, size: 24),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n.s('report_issue'),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.25,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Step indicator
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  _StepChip(
                    label: l10n.s('take_photo'),
                    active: _vm.step == 0,
                    done: _vm.step > 0,
                  ),
                  const SizedBox(width: 8),
                  _StepChip(
                    label: l10n.s('location'),
                    active: _vm.step == 1,
                    done: _vm.step > 1,
                  ),
                  const SizedBox(width: 8),
                  _StepChip(
                    label: l10n.s('select_category'),
                    active: _vm.step == 2,
                    done: _vm.step > 2,
                  ),
                ],
              ),
            ),
            Expanded(
              child: _vm.step == 0
                  ? _photoStep(l10n: l10n)
                  : _vm.step == 1
                  ? _locationStep(l10n: l10n)
                  : _categoryStep(l10n: l10n),
            ),
            if (_vm.step < 2)
              Container(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Row(
                  children: [
                    if (_vm.step > 0)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _vm.previousStep,
                          child: Text(l10n.s('back')),
                        ),
                      ),
                    if (_vm.step > 0) const SizedBox(width: 12),
                    Expanded(
                      child: PrimaryButton(
                        label: l10n.s('next'),
                        onPressed: _vm.nextStep,
                        enabled: _vm.canAdvanceStep,
                      ),
                    ),
                  ],
                ),
              ),
            // Submit bar (always visible on last step)
            if (_vm.step == 2)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: const Border(
                    top: BorderSide(color: Color(0x0D000000), width: 0.5),
                  ),
                ),
                child: PrimaryButton(
                  label: l10n.s('submit_report'),
                  onPressed: () {
                    if (!_vm.canSubmit) return;
                    _submit().then((_) {});
                  },
                  enabled: _vm.canSubmit,
                  fullWidth: true,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _photoStep({required AppLocalizations l10n}) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.s('take_photo'),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _vm.pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt),
                  label: Text(l10n.s('take_photo')),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _vm.pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: Text(l10n.s('gallery')),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_vm.photoPath != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(_vm.photoPath!),
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          if (_vm.photoPath != null) const SizedBox(height: 12),
          TextField(
            decoration: InputDecoration(
              labelText: l10n.s('describe_optional'),
              hintText: l10n.s('describe_optional'),
            ),
            maxLines: 3,
            onChanged: _vm.setDescription,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _vm.toggleVoiceRecording,
                  icon: Icon(
                    _vm.isRecording ? Icons.stop : Icons.mic,
                    color: _vm.isRecording ? const Color(0xFFFF3B30) : null,
                  ),
                  label: Text(
                    _vm.isRecording
                        ? l10n.s('recording')
                        : l10n.s('voice_note'),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _locationStep({required AppLocalizations l10n}) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.s('location'),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          if (_vm.locationLoading)
            const Center(child: CircularProgressIndicator())
          else ...[
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: 'Use My Location',
                    onPressed: _vm.loadLocation,
                    fullWidth: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_vm.latitude != null) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F2F7),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0x0D000000),
                    width: 0.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.my_location,
                          size: 16,
                          color: Color(0xFF007AFF),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _vm.address ?? 'Location captured',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _vm.latitude != null && _vm.longitude != null
                          ? '${_vm.latitude!.toStringAsFixed(4)}, ${_vm.longitude!.toStringAsFixed(4)}'
                          : 'Location not available',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6E6E73),
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: InputDecoration(
                  labelText: l10n.s('landmark'),
                  hintText: 'e.g., near Bhatbhateni, Temple, School',
                ),
                onChanged: _vm.setLandmark,
              ),
              const SizedBox(height: 12),
              WardSelectorPill(ward: _vm.ward),
              const SizedBox(height: 12),
              Text(
                l10n.s('change_location'),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF007AFF),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _categoryStep({required AppLocalizations l10n}) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.s('select_category'),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: IssueCategory.values.map((c) {
              final selected = _vm.category == c;
              return GestureDetector(
                onTap: () => _vm.setCategory(c),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? const Color(0xFFE5F1FF) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected
                          ? const Color(0xFF007AFF)
                          : const Color(0x0D000000),
                      width: 0.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _iconFor(c),
                        size: 16,
                        color: selected
                            ? const Color(0xFF007AFF)
                            : const Color(0xFF6E6E73),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        c.labelEn,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: selected
                              ? const Color(0xFF007AFF)
                              : const Color(0xFF0D0D0F),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          SeverityPreview(category: _vm.category, l10n: l10n),
        ],
      ),
    );
  }

  IconData _iconFor(IssueCategory c) => switch (c) {
    IssueCategory.roadFootpath => Icons.report_outlined,
    IssueCategory.waste => Icons.delete_outlined,
    IssueCategory.drainage => Icons.water_drop_outlined,
    IssueCategory.water => Icons.local_drink,
    IssueCategory.electricity => Icons.lightbulb_outline,
    IssueCategory.safetyParks => Icons.park,
    IssueCategory.other => Icons.help_outline,
  };

  Future<void> _submit() async {
    await _vm.submit();
    if (!mounted) return;
    if (_vm.errorMessage == null && _vm.successMessage != null) {
      // Ticket id is generated inside submit; read from latest issue.
      final issues = AppDI.instance.issueRepository.getIssues();
      final ticketId = issues.isNotEmpty ? issues.first.ticketId : 'FMS-0000';
      context.pushReplacement('/ticket-confirmed/$ticketId');
    }
  }
}

class _StepChip extends StatelessWidget {
  const _StepChip({
    required this.label,
    required this.active,
    required this.done,
  });
  final String label;
  final bool active;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: active ? const Color(0xFFE5F1FF) : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: active ? const Color(0xFF007AFF) : const Color(0xFFE5E5EA),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (done)
            const Icon(Icons.check_circle, size: 12, color: Color(0xFF34C759)),
          if (done) const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: active ? const Color(0xFF007AFF) : const Color(0xFF8E8E93),
            ),
          ),
        ],
      ),
    );
  }
}

class SeverityPreview extends StatelessWidget {
  const SeverityPreview({
    super.key,
    required this.category,
    required this.l10n,
  });
  final IssueCategory category;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final level = _severityFor(category);
    final color = level.colorEn;
    final label = l10n.locale.languageCode == 'ne'
        ? _neLabel(level)
        : level.labelEn;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.30), width: 0.5),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.s('severity_estimate'),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF6E6E73),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$label • ${_scoreFor(category)}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  SeverityLevel _severityFor(IssueCategory c) {
    final s = c.baseSeverityScore + 15;
    return SeverityLevel.values.firstWhere(
      (l) => s >= _thresholdFor(l),
      orElse: () => SeverityLevel.low,
    );
  }

  int _thresholdFor(SeverityLevel l) => switch (l) {
    SeverityLevel.critical => 80,
    SeverityLevel.high => 60,
    SeverityLevel.medium => 40,
    SeverityLevel.low => 0,
  };

  int _scoreFor(IssueCategory c) => c.baseSeverityScore + 15;

  String _neLabel(SeverityLevel l) => switch (l) {
    SeverityLevel.critical => 'गम्भीर',
    SeverityLevel.high => 'उच्च',
    SeverityLevel.medium => 'मध्यम',
    SeverityLevel.low => 'कम',
  };
}
