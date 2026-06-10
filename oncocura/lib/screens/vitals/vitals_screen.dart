import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';
import '../../widgets/common/common_widgets.dart';

class VitalsScreen extends StatefulWidget {
  final Patient patient;
  const VitalsScreen({super.key, required this.patient});

  @override
  State<VitalsScreen> createState() => _VitalsScreenState();
}

class _VitalsScreenState extends State<VitalsScreen> {
  final Map<String, TextEditingController> _controllers = {};

  final List<_VitalField> _fields = [
    _VitalField('Weight', 'kg', '64', Icons.monitor_weight_outlined, false, 'weight'),
    _VitalField('Height', 'cm', '162', Icons.straighten_rounded, false, 'height'),
    _VitalField('Blood Pressure', 'mmHg', '128/82', Icons.favorite_border_rounded, false, 'bp'),
    _VitalField('Pulse Rate', 'bpm', '88', Icons.add, false, 'pulse'),
    _VitalField('Temperature', '°F', '99.1', Icons.thermostat_rounded, true, 'temp'),
    _VitalField('SpO₂', '%', '96', Icons.air_rounded, false, 'spo2'),
    _VitalField('Respiratory Rate', '/min', '18', Icons.air, false, 'rr'),
    _VitalField('ECOG Status', '', '1', Icons.accessibility_new_rounded, false, 'ecog'),
  ];

  bool _saved = false;

  @override
  void initState() {
    super.initState();
    for (var f in _fields) {
      _controllers[f.key] = TextEditingController(text: f.defaultValue);
    }
  }

  @override
  void dispose() {
    for (var c in _controllers.values) c.dispose();
    super.dispose();
  }

  double get _bsa {
    final h = double.tryParse(_controllers['height']?.text ?? '') ?? 162;
    final w = double.tryParse(_controllers['weight']?.text ?? '') ?? 64;
    return (h * w / 3600).clamp(0, 3).toDouble();
  }

  void _saveVitals() {
    setState(() => _saved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white),
            const SizedBox(width: 10),
            Text('Vitals saved successfully!',
                style: GoogleFonts.nunito(fontWeight: FontWeight.w700)),
          ],
        ),
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
    Future.delayed(const Duration(seconds: 1), () => Navigator.pop(context));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: 'Record Vitals',
        subtitle: 'Nurse Station',
        showBack: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Patient card
            _PatientBanner(patient: widget.patient),
            const SizedBox(height: 20),

            const SectionHeader(title: 'Vitals Entry'),

            // Grid of vitals
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.7,
              children: _fields.map((f) => _VitalCard(
                    field: f,
                    controller: _controllers[f.key]!,
                    onChanged: (_) => setState(() {}),
                  )).toList(),
            ),

            const SizedBox(height: 16),

            // BSA calculated card
            _BsaCard(bsa: _bsa),

            const SizedBox(height: 16),

            // ECOG guide
            _EcogGuide(),

            const SizedBox(height: 24),

            GradientButton(
              label: 'Save Vitals',
              icon: '→',
              onPressed: _saveVitals,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Patient Banner ───────────────────────────────────────────────────────────

class _PatientBanner extends StatelessWidget {
  final Patient patient;
  const _PatientBanner({required this.patient});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppTheme.cardDecoration,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          PatientAvatar(patient: patient, size: 52),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(patient.name,
                    style: GoogleFonts.nunito(
                      fontSize: 16, fontWeight: FontWeight.w900,
                      color: AppTheme.textPrimary,
                    )),
                Text('${patient.age}y · ${patient.genderLabel} · ${patient.id}',
                    style: GoogleFonts.nunito(
                      fontSize: 12, color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w600,
                    )),
                const SizedBox(height: 4),
                Chip(
                  label: Text(patient.cancerType),
                  backgroundColor: AppTheme.primaryContainer,
                  labelStyle: GoogleFonts.nunito(
                    fontSize: 10, fontWeight: FontWeight.w800,
                    color: AppTheme.primary,
                  ),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.success.withOpacity(0.3)),
            ),
            child: Column(
              children: [
                Text('ECOG', style: GoogleFonts.nunito(
                  fontSize: 9, color: AppTheme.success, fontWeight: FontWeight.w800)),
                Text('${patient.ecog}', style: GoogleFonts.nunito(
                  fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.success)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Vital Field Model ────────────────────────────────────────────────────────

class _VitalField {
  final String label;
  final String unit;
  final String defaultValue;
  final IconData icon;
  final bool isAbnormal;
  final String key;

  const _VitalField(this.label, this.unit, this.defaultValue,
      this.icon, this.isAbnormal, this.key);
}

// ─── Vital Card ───────────────────────────────────────────────────────────────

class _VitalCard extends StatelessWidget {
  final _VitalField field;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _VitalCard({
    required this.field,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final color = field.isAbnormal ? AppTheme.accentWarm : AppTheme.primary;

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border(left: BorderSide(color: color, width: 4)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withOpacity(0.07),
            blurRadius: 12, offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(field.icon, size: 14, color: color),
              const SizedBox(width: 5),
              Expanded(
                child: Text(field.label,
                    style: GoogleFonts.nunito(
                      fontSize: 10, fontWeight: FontWeight.w700,
                      color: AppTheme.textSecondary,
                    )),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  keyboardType: TextInputType.number,
                  style: GoogleFonts.nunito(
                    fontSize: 22, fontWeight: FontWeight.w900,
                    color: field.isAbnormal ? AppTheme.accentWarm : AppTheme.textPrimary,
                  ),
                  decoration: const InputDecoration(
                    filled: false, border: InputBorder.none,
                    contentPadding: EdgeInsets.zero, isDense: true,
                  ),
                ),
              ),
              if (field.unit.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(field.unit,
                      style: GoogleFonts.nunito(
                        fontSize: 10, color: AppTheme.textLight,
                        fontWeight: FontWeight.w600,
                      )),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── BSA Card ─────────────────────────────────────────────────────────────────

class _BsaCard extends StatelessWidget {
  final double bsa;
  const _BsaCard({required this.bsa});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppTheme.cardDecoration,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primary, AppTheme.accent],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.calculate_rounded, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Body Surface Area (Auto-Calculated)',
                    style: GoogleFonts.nunito(
                      fontSize: 11, fontWeight: FontWeight.w700,
                      color: AppTheme.textSecondary,
                    )),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(bsa.toStringAsFixed(2),
                        style: GoogleFonts.nunito(
                          fontSize: 32, fontWeight: FontWeight.w900,
                          color: AppTheme.primary,
                        )),
                    const SizedBox(width: 4),
                    Text('m²', style: GoogleFonts.nunito(
                      fontSize: 14, color: AppTheme.textSecondary)),
                  ],
                ),
                Text('Mosteller formula · Normal range: 1.5–2.0 m²',
                    style: GoogleFonts.nunito(
                      fontSize: 10, color: AppTheme.textLight)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppTheme.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text('Normal',
                style: GoogleFonts.nunito(
                  fontSize: 11, fontWeight: FontWeight.w800,
                  color: AppTheme.primary,
                )),
          ),
        ],
      ),
    );
  }
}

// ─── ECOG Guide ───────────────────────────────────────────────────────────────

class _EcogGuide extends StatelessWidget {
  final List<Map<String, String>> _ecog = const [
    {'score': '0', 'desc': 'Fully active, no restrictions'},
    {'score': '1', 'desc': 'Restricted in strenuous activity, ambulatory'},
    {'score': '2', 'desc': 'Ambulatory, capable of self-care, up >50% of waking'},
    {'score': '3', 'desc': 'Limited self-care, confined to bed/chair >50%'},
    {'score': '4', 'desc': 'Completely disabled, no self-care, totally confined'},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppTheme.cardDecoration,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ECOG Performance Status Guide',
              style: GoogleFonts.nunito(
                fontSize: 12, fontWeight: FontWeight.w800,
                color: AppTheme.primary,
              )),
          const SizedBox(height: 10),
          ..._ecog.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 24, height: 24,
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      alignment: Alignment.center,
                      child: Text(e['score']!,
                          style: GoogleFonts.nunito(
                            fontSize: 12, fontWeight: FontWeight.w900,
                            color: AppTheme.primary,
                          )),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(e['desc']!,
                          style: GoogleFonts.nunito(
                            fontSize: 11, color: AppTheme.textSecondary,
                            fontWeight: FontWeight.w600,
                          )),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
