import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';
import '../../widgets/common/common_widgets.dart';
import '../record/patient_record_screen.dart';

import '../../services/auth_service.dart';
import 'package:fluttertoast/fluttertoast.dart';

// ─── Patient Search Screen ─────────────────────────────────────────────

class PatientSearchScreen extends StatefulWidget {
  final AppUser user;
  const PatientSearchScreen({super.key, required this.user});

  @override
  State<PatientSearchScreen> createState() => _PatientSearchScreenState();
}

class _PatientSearchScreenState extends State<PatientSearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  List<Patient> get _results {
    if (_query.length < 2) return [];
    return SampleData.patients.where((p) =>
        p.name.toLowerCase().contains(_query.toLowerCase()) ||
        p.id.toLowerCase().contains(_query.toLowerCase()) ||
        p.phone.contains(_query)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: 'Search Patient',
        subtitle: 'Patient Directory',
        showBack: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => PatientRegistrationScreen(user: widget.user))),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.add_rounded, color: Colors.white, size: 16),
                    const SizedBox(width: 4),
                    Text('New',
                        style: GoogleFonts.nunito(
                          fontSize: 12, color: Colors.white, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _controller,
                  onChanged: (v) => setState(() => _query = v),
                  autofocus: true,
                  style: GoogleFonts.nunito(
                    fontSize: 15, fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search by name, ID, or mobile number...',
                    hintStyle: GoogleFonts.nunito(color: AppTheme.textLight),
                    prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.primary),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, color: AppTheme.textLight),
                            onPressed: () => setState(() {
                              _controller.clear();
                              _query = '';
                            }),
                          )
                        : null,
                    filled: true,
                    fillColor: AppTheme.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppTheme.primary, width: 2),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppTheme.primary, width: 2),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppTheme.divider),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
                if (_query.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _filterChip('Name'),
                      const SizedBox(width: 8),
                      _filterChip('ID'),
                      const SizedBox(width: 8),
                      _filterChip('Mobile'),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: _query.length < 2
                ? _EmptySearchState(user: widget.user)
                : _results.isEmpty
                    ? _NoResultsState(query: _query)
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                        itemCount: _results.length,
                        itemBuilder: (_, i) => PatientListTile(
                          patient: _results[i],
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PatientRecordScreen(patient: _results[i]),
                            ),
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.primaryContainer,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
        ),
        child: Text(label,
            style: GoogleFonts.nunito(
              fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.primary)),
      );
}

class _EmptySearchState extends StatelessWidget {
  final AppUser user;
  const _EmptySearchState({required this.user});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🔍', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 16),
          Text('Search for a patient',
              style: GoogleFonts.nunito(
                fontSize: 18, fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary)),
          const SizedBox(height: 8),
          Text('Enter at least 2 characters to search',
              style: GoogleFonts.nunito(
                fontSize: 13, color: AppTheme.textSecondary)),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => PatientRegistrationScreen(user: user))),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: AppTheme.primaryContainer,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.person_add_rounded, color: AppTheme.primary),
                  const SizedBox(width: 8),
                  Text('Register New Patient',
                      style: GoogleFonts.nunito(
                        fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.primary)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoResultsState extends StatelessWidget {
  final String query;
  const _NoResultsState({required this.query});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🤔', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 16),
          Text('No patient found',
              style: GoogleFonts.nunito(
                fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
          const SizedBox(height: 8),
          Text('No results for "$query"',
              style: GoogleFonts.nunito(
                fontSize: 13, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }
}

// ─── Patient Registration Screen ─────────────────────────────────────────────

class PatientRegistrationScreen extends StatefulWidget {
  final AppUser user;
  const PatientRegistrationScreen({super.key, required this.user});

  @override
  State<PatientRegistrationScreen> createState() =>
      _PatientRegistrationScreenState();
}

class _PatientRegistrationScreenState extends State<PatientRegistrationScreen> {
  final AuthService _authService = AuthService();
  bool _isLoading = false;
  Gender _gender = Gender.female;
  final ScrollController _scrollController = ScrollController();

  final Map<String, TextEditingController> _c = {
    'name': TextEditingController(),
    'age': TextEditingController(),
    'phone': TextEditingController(),
    'address': TextEditingController(),
    'refDoctor': TextEditingController(),
  };

  @override
  void dispose() {
    for (var c in _c.values) c.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _registerPatient() async {
    final name = _c['name']!.text.trim();
    final ageStr = _c['age']!.text.trim();
    final phone = _c['phone']!.text.trim();
    final address = _c['address']!.text.trim();
    final refDoctor = _c['refDoctor']!.text.trim();

    if (name.isEmpty || ageStr.isEmpty || phone.isEmpty) {
      Fluttertoast.showToast(
        msg: "Please fill in all required fields",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    setState(() => _isLoading = true);

    final result = await _authService.insertPatient(
      fullName: name,
      age: int.tryParse(ageStr) ?? 0,
      gender: _gender == Gender.male ? 'Male' : 'Female',
      mobileNumber: phone,
      address: address,
      referringDoctor: refDoctor,
      insertedBy: widget.user.name,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['status'] == 'SUCCESS') {
      Fluttertoast.showToast(
        msg: result['message'] ?? "Patient registered successfully!",
        backgroundColor: AppTheme.success,
        textColor: Colors.white,
      );
      Navigator.pop(context);
    } else {
      Fluttertoast.showToast(
        msg: result['message'] ?? "Failed to register patient",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const double _bottomActionHeight = 54;
    return Scaffold(
      appBar: GradientAppBar(
        title: 'Register Patient',
        subtitle: 'New Patient',
        showBack: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              child: _StepPersonal(
                  controllers: _c,
                  gender: _gender,
                  onGenderChanged: (g) => setState(() => _gender = g)),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          constraints: const BoxConstraints(maxHeight: 120),
          decoration: const BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              Expanded(
                flex: 1,
                child: GradientButton(
                  label: 'Register Patient',
                  icon: '✓',
                  height: _bottomActionHeight,
                  isLoading: _isLoading,
                  onPressed: _registerPatient,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  final int current, total;
  const _StepIndicator({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: List.generate(total, (i) {
          final active = i + 1 <= current;
          return Expanded(
            child: Row(
              children: [
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: 4,
                    decoration: BoxDecoration(
                      color: active ? AppTheme.primary : AppTheme.divider,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                if (i < total - 1) const SizedBox(width: 6),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _StepPersonal extends StatelessWidget {
  final Map<String, TextEditingController> controllers;
  final Gender gender;
  final ValueChanged<Gender> onGenderChanged;

  const _StepPersonal({
    required this.controllers,
    required this.gender,
    required this.onGenderChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Personal Information',
            style: GoogleFonts.nunito(
              fontSize: 20, fontWeight: FontWeight.w900, color: AppTheme.textPrimary)),
        const SizedBox(height: 4),
        Text('Basic patient demographics',
            style: GoogleFonts.nunito(fontSize: 13, color: AppTheme.textSecondary)),
        const SizedBox(height: 20),
        _field('Full Name', '🧑', controllers['name']!, TextInputType.name),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _field('Age', '🎂', controllers['age']!, TextInputType.number)),
          const SizedBox(width: 12),
          Expanded(child: _genderSelector(gender, onGenderChanged)),
        ]),
        const SizedBox(height: 12),
        _field('Mobile Number', '📱', controllers['phone']!, TextInputType.phone),
        const SizedBox(height: 12),
        _field('Address', '📍', controllers['address']!, TextInputType.streetAddress, minLines: 2),
        const SizedBox(height: 12),
        _field('Referring Doctor', '👨‍⚕️', controllers['refDoctor']!, TextInputType.name),
      ],
    );
  }

  Widget _genderSelector(Gender g, ValueChanged<Gender> onChange) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Gender', style: GoogleFonts.nunito(
          fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(child: _gChip(Gender.male, '♂', g, onChange)),
          const SizedBox(width: 6),
          Expanded(child: _gChip(Gender.female, '♀', g, onChange)),
        ]),
      ],
    );
  }

  Widget _gChip(Gender val, String icon, Gender sel, ValueChanged<Gender> onC) =>
      GestureDetector(
        onTap: () => onC(val),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: sel == val ? AppTheme.primaryContainer : AppTheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: sel == val ? AppTheme.primary : AppTheme.divider, width: 2),
          ),
          child: Center(
            child: Text(icon,
                style: GoogleFonts.nunito(
                  fontSize: 18, color: sel == val ? AppTheme.primary : AppTheme.textLight)),
          ),
        ),
      );

  Widget _field(String label, String icon, TextEditingController c,
      TextInputType type, {int minLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.nunito(
          fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
        const SizedBox(height: 6),
        TextField(
          controller: c,
          keyboardType: type,
          minLines: minLines, maxLines: minLines == 1 ? 1 : null,
          style: GoogleFonts.nunito(
            fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
          decoration: InputDecoration(
            prefixText: '$icon  ',
            prefixStyle: const TextStyle(fontSize: 14),
          ),
        ),
      ],
    );
  }
}

class _StepClinical extends StatelessWidget {
  final Map<String, TextEditingController> controllers;
  final int ecog;
  final ValueChanged<int> onEcogChanged;

  const _StepClinical({
    required this.controllers,
    required this.ecog,
    required this.onEcogChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Clinical Information',
            style: GoogleFonts.nunito(
              fontSize: 20, fontWeight: FontWeight.w900, color: AppTheme.textPrimary)),
        const SizedBox(height: 4),
        Text('Optional — can be added later',
            style: GoogleFonts.nunito(fontSize: 13, color: AppTheme.textSecondary)),
        const SizedBox(height: 20),
        _field('Cancer Type', '🎗️', controllers['cancer']!),
        const SizedBox(height: 12),
        _field('Cancer Stage', '📊', controllers['stage']!),
        const SizedBox(height: 16),
        Text('ECOG Performance Status',
            style: GoogleFonts.nunito(
                fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(5, (i) => _ecogChip(i)),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.primaryContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline_rounded, color: AppTheme.primary, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Clinical details can also be added or updated during the consultation.',
                  style: GoogleFonts.nunito(
                    fontSize: 12, color: AppTheme.primary, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _ecogChip(int value) => GestureDetector(
        onTap: () => onEcogChanged(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: ecog == value ? AppTheme.primary : AppTheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: ecog == value ? AppTheme.primary : AppTheme.divider,
              width: 2,
            ),
            boxShadow: ecog == value
                ? [BoxShadow(color: AppTheme.primary.withOpacity(0.3), blurRadius: 8)]
                : null,
          ),
          child: Center(
            child: Text(
              value.toString(),
              style: GoogleFonts.nunito(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: ecog == value ? Colors.white : AppTheme.textPrimary,
              ),
            ),
          ),
        ),
      );

  Widget _field(String label, String icon, TextEditingController c) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: GoogleFonts.nunito(
        fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
      const SizedBox(height: 6),
      TextField(
        controller: c,
        style: GoogleFonts.nunito(
          fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
        decoration: InputDecoration(
          prefixText: '$icon  ',
          prefixStyle: const TextStyle(fontSize: 14),
        ),
      ),
    ],
  );
}

class _StepAppointment extends StatelessWidget {
  final String selectedDoctor;
  final String selectedSlot;
  final ValueChanged<String> onDoctorChanged;
  final ValueChanged<String> onSlotChanged;

  const _StepAppointment({
    required this.selectedDoctor,
    required this.selectedSlot,
    required this.onDoctorChanged,
    required this.onSlotChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Schedule Appointment',
            style: GoogleFonts.nunito(
              fontSize: 20, fontWeight: FontWeight.w900, color: AppTheme.textPrimary)),
        const SizedBox(height: 4),
        Text('Book first visit for this patient',
            style: GoogleFonts.nunito(fontSize: 13, color: AppTheme.textSecondary)),
        const SizedBox(height: 20),
        ...['Dr. Anjali Singh – Oncologist', 'Dr. Raj Sharma – Surgical Oncology']
            .map((d) => GestureDetector(
              onTap: () => onDoctorChanged(d),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: selectedDoctor == d
                    ? BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppTheme.primary, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primary.withOpacity(0.1),
                            blurRadius: 12, offset: const Offset(0, 4),
                          ),
                        ],
                      )
                    : AppTheme.cardDecoration,
                child: Row(
                  children: [
                    Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: selectedDoctor == d ? AppTheme.primary : AppTheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12)),
                      child: Center(
                        child: Text(
                          d.contains('Anjali') ? '👩‍⚕️' : '👨‍⚕️',
                          style: const TextStyle(fontSize: 20))),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(d, style: GoogleFonts.nunito(
                        fontSize: 13, fontWeight: FontWeight.w700,
                        color: selectedDoctor == d ? AppTheme.primary : AppTheme.textPrimary)),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      selectedDoctor == d ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                      color: selectedDoctor == d ? AppTheme.primary : AppTheme.textLight,
                    ),
                  ],
                ),
              ),
            )),
        const SizedBox(height: 16),
        Text('Available Slots',
            style: GoogleFonts.nunito(
              fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.textSecondary)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8, runSpacing: 8,
          children: ['9:00 AM', '9:30 AM', '10:00 AM', '10:30 AM', '11:00 AM', '2:00 PM']
              .map((t) => GestureDetector(
                onTap: () => onSlotChanged(t),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: selectedSlot == t ? AppTheme.primary : AppTheme.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: selectedSlot == t ? AppTheme.primary : AppTheme.divider),
                    boxShadow: [BoxShadow(
                      color: AppTheme.primary.withOpacity(0.06),
                      blurRadius: 6)],
                  ),
                  child: Text(t,
                      style: GoogleFonts.nunito(
                        fontSize: 12, fontWeight: FontWeight.w800,
                        color: selectedSlot == t ? Colors.white : AppTheme.textSecondary)),
                ),
              )).toList(),
        ),
      ],
    );
  }
}
