import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';
import '../../widgets/common/common_widgets.dart';

class ConsultationScreen extends StatefulWidget {
  final Patient patient;
  final AppUser doctor;

  const ConsultationScreen({
    super.key, required this.patient, required this.doctor,
  });

  @override
  State<ConsultationScreen> createState() => _ConsultationScreenState();
}

class _ConsultationScreenState extends State<ConsultationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isRecording = false;
  bool _saved = false;

  final Map<String, TextEditingController> _controllers = {
    'complaint': TextEditingController(text: 'Lump in right breast, noticed 3 months ago. No pain. Mild fatigue.'),
    'comorbidities': TextEditingController(text: 'Type 2 Diabetes (on Metformin), Hypertension'),
    'family': TextEditingController(text: 'Mother had breast cancer at age 60'),
    'general': TextEditingController(),
    'systemic': TextEditingController(),
    'local': TextEditingController(),
    'diagnosis': TextEditingController(text: 'IDC - Right Breast, Stage IIA (T2N0M0)'),
    'icd': TextEditingController(text: 'C50.911'),
    'recommendations': TextEditingController(text: '1. Neo-adjuvant chemotherapy (AC-T)\n2. Surgical review in 3 weeks\n3. PET Scan before next cycle\n4. Oncology dietitian referral'),
    'notes': TextEditingController(),
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    for (var c in _controllers.values) c.dispose();
    super.dispose();
  }

  void _toggleRecording() => setState(() => _isRecording = !_isRecording);

  void _save() {
    setState(() => _saved = true);
    showDialog(
      context: context,
      builder: (_) => _SaveDialog(patient: widget.patient),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: 'Consultation',
        subtitle: '${widget.doctor.name}',
        showBack: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () {},
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.preview_rounded, color: Colors.white, size: 14),
                    const SizedBox(width: 4),
                    Text('Preview',
                        style: GoogleFonts.nunito(
                          fontSize: 12, color: Colors.white, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Patient header + vitals mini
          _ConsultationHeader(patient: widget.patient),

          // Tabs
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: _ConsultTabs(controller: _tabController),
          ),

          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _HistoryTab(controllers: _controllers),
                _ExaminationTab(controllers: _controllers),
                _DiagnosisTab(controllers: _controllers),
                _PrescriptionTab(patient: widget.patient),
                _NotesTab(
                  controller: _controllers['notes']!,
                  isRecording: _isRecording,
                  onToggleRecord: _toggleRecording,
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _ConsultBottomBar(
        isRecording: _isRecording,
        onRecord: _toggleRecording,
        onSave: _save,
      ),
    );
  }
}

// ─── Consultation Header ──────────────────────────────────────────────────────

class _ConsultationHeader extends StatelessWidget {
  final Patient patient;
  const _ConsultationHeader({required this.patient});

  @override
  Widget build(BuildContext context) {
    final v = patient.latestVitals;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      decoration: AppTheme.cardDecoration,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                PatientAvatar(patient: patient, size: 46),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${patient.name}, ${patient.age}${patient.genderLabel[0]}',
                          style: GoogleFonts.nunito(
                            fontSize: 15, fontWeight: FontWeight.w900,
                            color: AppTheme.textPrimary,
                          )),
                      Text('${patient.cancerType} · ${patient.cancerStage}',
                          style: GoogleFonts.nunito(
                            fontSize: 11, color: AppTheme.textSecondary,
                            fontWeight: FontWeight.w600,
                          )),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.success.withOpacity(0.3)),
                  ),
                  child: Column(
                    children: [
                      Text('ECOG ${patient.ecog}',
                          style: GoogleFonts.nunito(
                            fontSize: 13, fontWeight: FontWeight.w900,
                            color: AppTheme.success,
                          )),
                      Text('PS',
                          style: GoogleFonts.nunito(
                            fontSize: 9, color: AppTheme.textLight,
                            fontWeight: FontWeight.w700,
                          )),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (v != null) ...[
            Container(height: 1, color: AppTheme.divider),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  VitalMiniCard(label: 'BP', value: v.bloodPressure, unit: ''),
                  VitalMiniCard(label: 'HR', value: '${v.pulse}', unit: 'bpm'),
                  VitalMiniCard(label: 'Temp', value: '${v.temperature}', unit: '°F', isNormal: v.isTemperatureNormal),
                  VitalMiniCard(label: 'SpO₂', value: '${v.spo2}', unit: '%', isNormal: v.isSpo2Normal),
                  VitalMiniCard(label: 'BSA', value: v.bsa.toStringAsFixed(2), unit: 'm²'),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Consult Tabs ─────────────────────────────────────────────────────────────

class _ConsultTabs extends StatelessWidget {
  final TabController controller;
  const _ConsultTabs({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      decoration: BoxDecoration(
        color: AppTheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(3),
      child: TabBar(
        controller: controller,
        indicator: BoxDecoration(
          color: AppTheme.primary,
          borderRadius: BorderRadius.circular(9),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withOpacity(0.3),
              blurRadius: 6, offset: const Offset(0, 2),
            ),
          ],
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelStyle: GoogleFonts.nunito(fontSize: 10, fontWeight: FontWeight.w800),
        labelColor: Colors.white,
        unselectedLabelColor: AppTheme.textSecondary,
        tabs: const [
          Tab(text: 'History'),
          Tab(text: 'Examine'),
          Tab(text: 'Diagnosis'),
          Tab(text: 'Rx'),
          Tab(text: 'Notes'),
        ],
      ),
    );
  }
}

// ─── History Tab ──────────────────────────────────────────────────────────────

class _HistoryTab extends StatelessWidget {
  final Map<String, TextEditingController> controllers;
  const _HistoryTab({required this.controllers});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        _FormCard(label: 'Chief Complaint', icon: '🗣️',
            controller: controllers['complaint']!, minLines: 2),
        const SizedBox(height: 10),
        _FormCard(label: 'Comorbidities', icon: '💊',
            controller: controllers['comorbidities']!, minLines: 2),
        const SizedBox(height: 10),
        _FormCard(label: 'Family History', icon: '👨‍👩‍👧',
            controller: controllers['family']!, minLines: 2),
      ],
    );
  }
}

// ─── Examination Tab ──────────────────────────────────────────────────────────

class _ExaminationTab extends StatelessWidget {
  final Map<String, TextEditingController> controllers;
  const _ExaminationTab({required this.controllers});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        _FormCard(label: 'General Examination', icon: '🔍',
            hint: 'General condition, pallor, icterus, lymphadenopathy...',
            controller: controllers['general']!, minLines: 3),
        const SizedBox(height: 10),
        _FormCard(label: 'Systemic Examination', icon: '🫀',
            hint: 'CVS, RS, CNS, Abdomen findings...',
            controller: controllers['systemic']!, minLines: 3),
        const SizedBox(height: 10),
        _FormCard(label: 'Local Examination', icon: '🔬',
            hint: 'Site-specific examination findings...',
            controller: controllers['local']!, minLines: 3),
      ],
    );
  }
}

// ─── Diagnosis Tab ────────────────────────────────────────────────────────────

class _DiagnosisTab extends StatelessWidget {
  final Map<String, TextEditingController> controllers;
  const _DiagnosisTab({required this.controllers});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        Container(
          decoration: AppTheme.cardDecoration,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('🏥', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 8),
                  Text('Primary Diagnosis',
                      style: GoogleFonts.nunito(
                        fontSize: 11, fontWeight: FontWeight.w800,
                        color: AppTheme.primary, letterSpacing: 0.5,
                      )),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  controller: controllers['diagnosis'],
                  style: GoogleFonts.nunito(
                    fontSize: 14, fontWeight: FontWeight.w800,
                    color: AppTheme.primaryDark,
                  ),
                  decoration: const InputDecoration(
                    filled: false, border: InputBorder.none,
                    isDense: true, contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ICD-10 Code', style: GoogleFonts.nunito(
                          fontSize: 10, color: AppTheme.textSecondary, fontWeight: FontWeight.w700)),
                        TextField(
                          controller: controllers['icd'],
                          style: GoogleFonts.nunito(
                            fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                          decoration: const InputDecoration(
                            filled: false, border: InputBorder.none,
                            isDense: true, contentPadding: EdgeInsets.zero),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppTheme.success.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('Confirmed · Biopsy',
                        style: GoogleFonts.nunito(
                          fontSize: 10, color: AppTheme.success, fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _FormCard(label: 'Recommendations', icon: '📋',
            controller: controllers['recommendations']!, minLines: 4),
        const SizedBox(height: 10),
        _FollowUpPicker(),
      ],
    );
  }
}

// ─── Prescription Tab ─────────────────────────────────────────────────────────

class _PrescriptionTab extends StatelessWidget {
  final Patient patient;
  const _PrescriptionTab({required this.patient});

  @override
  Widget build(BuildContext context) {
    final rxList = patient.visits.isNotEmpty
        ? patient.visits.first.prescriptions
        : <Prescription>[];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        ...rxList.asMap().entries.map((e) => _RxCard(
              rx: e.value,
              index: e.key,
            )),
        const SizedBox(height: 12),
        GestureDetector(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.primaryContainer,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppTheme.primary.withOpacity(0.3),
                style: BorderStyle.solid,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.add_circle_outline_rounded,
                    color: AppTheme.primary),
                const SizedBox(width: 8),
                Text('Add Prescription',
                    style: GoogleFonts.nunito(
                      fontSize: 14, fontWeight: FontWeight.w800,
                      color: AppTheme.primary,
                    )),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _RxCard extends StatelessWidget {
  final Prescription rx;
  final int index;

  const _RxCard({required this.rx, required this.index});

  static const _colors = [
    Color(0xFFE8F5E9), Color(0xFFE3F2FD),
    Color(0xFFFFF3E0), Color(0xFFFCE4EC),
  ];

  @override
  Widget build(BuildContext context) {
    final bg = _colors[index % _colors.length];

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: AppTheme.cardDecoration,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: bg, borderRadius: BorderRadius.circular(14)),
            child: const Center(
              child: Text('💊', style: TextStyle(fontSize: 22))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(rx.drug,
                    style: GoogleFonts.nunito(
                      fontSize: 14, fontWeight: FontWeight.w900,
                      color: AppTheme.textPrimary,
                    )),
                const SizedBox(height: 2),
                Text('${rx.dose} · ${rx.route} · ${rx.frequency}',
                    style: GoogleFonts.nunito(
                      fontSize: 12, color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w600,
                    )),
                Text(rx.duration,
                    style: GoogleFonts.nunito(
                      fontSize: 11, color: AppTheme.textLight)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined,
                color: AppTheme.textLight, size: 18),
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}

// ─── Notes Tab ────────────────────────────────────────────────────────────────

class _NotesTab extends StatelessWidget {
  final TextEditingController controller;
  final bool isRecording;
  final VoidCallback onToggleRecord;

  const _NotesTab({
    required this.controller,
    required this.isRecording,
    required this.onToggleRecord,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        // Voice to text widget
        GestureDetector(
          onTap: onToggleRecord,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: isRecording
                  ? const LinearGradient(
                      colors: [Color(0xFFFF6B6B), Color(0xFFFF8E8E)],
                    )
                  : const LinearGradient(
                      colors: [AppTheme.primary, AppTheme.accent],
                    ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: (isRecording ? AppTheme.accentWarm : AppTheme.primary)
                      .withOpacity(0.35),
                  blurRadius: 20, offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                    color: Colors.white, size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isRecording ? '🔴 Recording...' : 'Voice to Text',
                        style: GoogleFonts.nunito(
                          fontSize: 16, fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        isRecording
                            ? 'Tap to stop and transcribe'
                            : 'Tap to start recording medical notes',
                        style: GoogleFonts.nunito(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
                if (isRecording)
                  _PulsingDot(),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        _FormCard(
          label: 'Assessment Notes',
          icon: '📝',
          hint: 'Voice transcription appears here. You can also type directly...',
          controller: controller,
          minLines: 8,
        ),
      ],
    );
  }
}

class _PulsingDot extends StatefulWidget {
  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))
      ..repeat(reverse: true);
  }
  @override
  void dispose() { _c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) => Container(
        width: 12, height: 12,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.5 + _c.value * 0.5),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

// ─── Follow Up Picker ─────────────────────────────────────────────────────────

class _FollowUpPicker extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppTheme.cardDecoration,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              color: AppTheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.event_rounded,
                color: AppTheme.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Follow-up Date',
                    style: GoogleFonts.nunito(
                      fontSize: 11, fontWeight: FontWeight.w800,
                      color: AppTheme.textSecondary,
                    )),
                Text('31 March 2026 · 10:30 AM',
                    style: GoogleFonts.nunito(
                      fontSize: 15, fontWeight: FontWeight.w900,
                      color: AppTheme.textPrimary,
                    )),
              ],
            ),
          ),
          TextButton(
            onPressed: () {},
            child: Text('Change',
                style: GoogleFonts.nunito(
                  fontSize: 12, fontWeight: FontWeight.w800,
                  color: AppTheme.primary,
                )),
          ),
        ],
      ),
    );
  }
}

// ─── Form Card ────────────────────────────────────────────────────────────────

class _FormCard extends StatelessWidget {
  final String label;
  final String icon;
  final TextEditingController controller;
  final String? hint;
  final int minLines;

  const _FormCard({
    required this.label,
    required this.icon,
    required this.controller,
    this.hint,
    this.minLines = 2,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppTheme.cardDecoration,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 14)),
              const SizedBox(width: 7),
              Text(label.toUpperCase(),
                  style: GoogleFonts.nunito(
                    fontSize: 10, fontWeight: FontWeight.w800,
                    color: AppTheme.primary, letterSpacing: 0.8,
                  )),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            minLines: minLines,
            maxLines: null,
            style: GoogleFonts.nunito(
              fontSize: 13, color: AppTheme.textPrimary,
              fontWeight: FontWeight.w600, height: 1.6,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.nunito(
                color: AppTheme.textLight, fontSize: 13),
              filled: true,
              fillColor: AppTheme.surfaceVariant,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Bottom Bar ───────────────────────────────────────────────────────────────

class _ConsultBottomBar extends StatelessWidget {
  final bool isRecording;
  final VoidCallback onRecord;
  final VoidCallback onSave;

  const _ConsultBottomBar({
    required this.isRecording,
    required this.onRecord,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withOpacity(0.1),
            blurRadius: 20, offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(16, 12, 16,
          MediaQuery.of(context).padding.bottom + 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: onRecord,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: isRecording
                    ? AppTheme.accentWarm.withOpacity(0.1)
                    : AppTheme.primaryContainer,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isRecording ? AppTheme.accentWarm : AppTheme.primary,
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                    color: isRecording ? AppTheme.accentWarm : AppTheme.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isRecording ? 'Stop' : 'Voice',
                    style: GoogleFonts.nunito(
                      fontSize: 13, fontWeight: FontWeight.w800,
                      color: isRecording ? AppTheme.accentWarm : AppTheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GradientButton(
              label: 'Save Consultation',
              icon: '✓',
              onPressed: onSave,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Save Dialog ──────────────────────────────────────────────────────────────

class _SaveDialog extends StatelessWidget {
  final Patient patient;
  const _SaveDialog({required this.patient});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72, height: 72,
              decoration: BoxDecoration(
                color: AppTheme.success.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_rounded,
                  color: AppTheme.success, size: 40),
            ),
            const SizedBox(height: 16),
            Text('Consultation Saved!',
                style: GoogleFonts.nunito(
                  fontSize: 20, fontWeight: FontWeight.w900,
                  color: AppTheme.textPrimary,
                )),
            const SizedBox(height: 8),
            Text(
              'Consultation for ${patient.name} has been saved successfully.',
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                fontSize: 13, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 20),
            GradientButton(
              label: 'Done',
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
