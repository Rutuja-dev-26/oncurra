import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';
import '../../widgets/common/common_widgets.dart';
import '../../services/auth_service.dart';


// ─── Doctor Model ─────────────────────────────────────────────────────────────

class Doctor {
  final int id;
  final String name;
  final String specialty;
  final String avatarInitials;
  final Color avatarColor;

  const Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.avatarInitials,
    required this.avatarColor,
  });
}

// ─── Screen ───────────────────────────────────────────────────────────────────

class ScheduleAppointmentScreen extends StatefulWidget {
  final Patient? patient;
  const ScheduleAppointmentScreen({super.key, this.patient});

  @override
  State<ScheduleAppointmentScreen> createState() =>
      _ScheduleAppointmentScreenState();
}

class _ScheduleAppointmentScreenState
    extends State<ScheduleAppointmentScreen> {
  final AuthService _authService = AuthService();
  bool _isLoadingDoctors = true;
  bool _isSubmitting = false;
  List<Doctor> _doctors = [];

  // ── State ────────────────────────────────────────────────────────────────
  DateTime _selectedDate = DateTime.now();
  Doctor?  _selectedDoctor;
  String?  _selectedSlot;
  String   _serviceType = 'General Consultation';
  String?  _mode;

  // ── Doctor search overlay ────────────────────────────────────────────────
  bool   _doctorDropdownOpen = false;
  String _doctorQuery        = '';
  final  FocusNode _doctorFocus = FocusNode();
  final  TextEditingController _doctorSearchCtrl = TextEditingController();

  // ── Other controllers ────────────────────────────────────────────────────
  final TextEditingController _descriptionCtrl = TextEditingController();
  final TextEditingController _notesCtrl       = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchDoctors();
    _doctorFocus.addListener(() {
      if (!_doctorFocus.hasFocus && _doctorDropdownOpen) {
        // small delay so tap on item registers before close
        Future.delayed(const Duration(milliseconds: 150), () {
          if (mounted) setState(() => _doctorDropdownOpen = false);
        });
      }
    });
  }

  Future<void> _fetchDoctors() async {
    setState(() => _isLoadingDoctors = true);
    final results = await _authService.getDoctorDetails();
    if (mounted) {
      final List<Color> colors = [
        const Color(0xFF6C63FF), const Color(0xFF00B4D8), const Color(0xFFFF6B6B),
        const Color(0xFF2ECC71), const Color(0xFFF39C12), const Color(0xFF8E44AD),
        const Color(0xFFE84393), const Color(0xFF16A085), const Color(0xFFE74C3C),
        const Color(0xFF1ABC9C)
      ];
      
      setState(() {
        _doctors = results.asMap().entries.map((e) {
          final data = e.value;
          final name = data['name'] ?? 'Unknown';
          final initials = name.toString().split(' ').map((s) => s.isNotEmpty ? s[0] : '').take(2).join().toUpperCase();
          return Doctor(
            id: data['user_id'] ?? 0,
            name: name,
            specialty: data['specialization'] ?? 'General Physician',
            avatarInitials: initials.isEmpty ? '?' : initials,
            avatarColor: colors[e.key % colors.length],
          );
        }).toList();
        _isLoadingDoctors = false;
      });
    }
  }

  @override
  void dispose() {
    _doctorFocus.dispose();
    _doctorSearchCtrl.dispose();
    _descriptionCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  // ── Data ─────────────────────────────────────────────────────────────────

  static const List<String> _serviceTypes = [
    'General Consultation', 'Follow-up', 'Video Consultation',
    'Emergency', 'Specialist Consultation (Oncology)',
  ];
  static const List<String> _modes = ['In-person', 'Online (Video/Call)'];

  List<Doctor> get _filteredDoctors {
    final q = _doctorQuery.toLowerCase();
    if (q.isEmpty) return _doctors;
    return _doctors.where((d) =>
    d.name.toLowerCase().contains(q) ||
        d.specialty.toLowerCase().contains(q)).toList();
  }

  static const List<String> _morningSlots   = ['09:00 AM','09:30 AM','10:00 AM','10:30 AM','11:00 AM','11:30 AM'];
  static const List<String> _afternoonSlots = ['12:00 PM','12:30 PM','01:00 PM','01:30 PM','02:00 PM','02:30 PM','03:00 PM','03:30 PM'];
  static const List<String> _eveningSlots   = ['04:00 PM','04:30 PM','05:00 PM','05:30 PM','06:00 PM'];
  final Set<String> _bookedSlots = {'09:30 AM','10:30 AM','02:00 PM','05:00 PM'};

  // ── Computed ──────────────────────────────────────────────────────────────

  int get _durationMinutes => (_serviceType == 'Emergency' || _serviceType == 'Specialist Consultation (Oncology)') ? 60 : 30;
  int get _fees            => (_serviceType == 'Emergency' || _serviceType == 'Specialist Consultation (Oncology)') ? 1000 : 500;

  List<DateTime> _getNext7Days() => List.generate(7, (i) => DateTime.now().add(Duration(days: i)));
  String _dayLabel(DateTime d)   => const ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'][d.weekday - 1];
  bool   _isSameDay(DateTime a, DateTime b) => a.year==b.year && a.month==b.month && a.day==b.day;

  // ── Submit ────────────────────────────────────────────────────────────────

  Future<void> _submit() async {
    if (_selectedDoctor == null || _selectedSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Row(children: [
          const Icon(Icons.warning_rounded, color: Colors.white),
          const SizedBox(width: 10),
          Text('Please select a doctor and time slot.',
              style: GoogleFonts.nunito(fontWeight: FontWeight.w700)),
        ]),
        backgroundColor: AppTheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ));
      return;
    }

    if (widget.patient == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('No patient selected.', style: GoogleFonts.nunito(fontWeight: FontWeight.w700)),
        backgroundColor: AppTheme.error,
      ));
      return;
    }

    setState(() => _isSubmitting = true);

    final appointmentDate = "${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}";
    
    final result = await _authService.bookAppointment(
      patientId: int.tryParse(widget.patient!.id) ?? 0,
      fullName: widget.patient!.name,
      gender: widget.patient!.genderLabel,
      age: widget.patient!.age.toString(),
      doctorName: _selectedDoctor!.name,
      appointmentDate: appointmentDate,
      timeSlot: _selectedSlot!,
      serviceType: _serviceType,
      mode: _mode ?? 'In-person',
      duration: _durationMinutes.toString(),
      fees: _fees.toString(),
      description: _descriptionCtrl.text.trim(),
      symptoms: _notesCtrl.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result['status']?.toString().toLowerCase() == 'success') {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Row(children: [
          const Icon(Icons.check_circle_rounded, color: Colors.white),
          const SizedBox(width: 10),
          Expanded(child: Text(
            result['message'] ?? 'Appointment booked successfully!',
            style: GoogleFonts.nunito(fontWeight: FontWeight.w700),
          )),
        ]),
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(result['message'] ?? 'Failed to book appointment', style: GoogleFonts.nunito(fontWeight: FontWeight.w700)),
        backgroundColor: AppTheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ));
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // Close dropdown on tap outside
      onTap: () {
        if (_doctorDropdownOpen) {
          setState(() => _doctorDropdownOpen = false);
          _doctorFocus.unfocus();
        }
      },
      behavior: HitTestBehavior.translucent,
      child: Scaffold(
        appBar: const GradientAppBar(
          title: 'Schedule Appointment',
          subtitle: 'Reception',
          showBack: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Patient card ──────────────────────────────────────────
              if (widget.patient != null) ...[
                _buildPatientCard(),
                const SizedBox(height: 20),
              ],

              // ── STEP 2 · Doctor ───────────────────────────────────────
              _stepHeader('2', 'Select Doctor', 'Search by name or specialty'),
              const SizedBox(height: 14),
              _isLoadingDoctors
                  ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
                  : _buildDoctorSearchField(),

              const SizedBox(height: 24),
              _divider(),
              const SizedBox(height: 24),

              // ── STEP 1 · Date ─────────────────────────────────────────
              _stepHeader('1', 'Select Date', 'Pick an available date'),
              const SizedBox(height: 14),
              _buildDateStrip(),

              const SizedBox(height: 24),
              _divider(),
              const SizedBox(height: 24),


              // ── STEP 3 · Time Slot ────────────────────────────────────
              _stepHeader('3', 'Select Time Slot', 'Available slots for chosen date'),
              const SizedBox(height: 8),
              _buildSlotLegend(),
              const SizedBox(height: 14),
              _buildSlotSection('🌤  Morning',   _morningSlots),
              const SizedBox(height: 14),
              _buildSlotSection('☀️  Afternoon', _afternoonSlots),
              const SizedBox(height: 14),
              _buildSlotSection('🌆  Evening',   _eveningSlots),

              const SizedBox(height: 24),
              _divider(),
              const SizedBox(height: 24),

              // ── STEP 4 · Service Details ──────────────────────────────
              _stepHeader('4', 'Service Details', 'Fill appointment information'),
              const SizedBox(height: 16),

              _label('Service Type'),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: _serviceType,
                items: _serviceTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                onChanged: (v) { if (v != null) setState(() => _serviceType = v); },
              ),

              const SizedBox(height: 12),
              _label('Mode (Optional)'),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: _mode,
                hint: Text('Select mode', style: GoogleFonts.nunito(color: AppTheme.textLight)),
                items: _modes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                onChanged: (v) => setState(() => _mode = v),
              ),

              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: _readOnlyField('Duration (Auto)', '$_durationMinutes min')),
                const SizedBox(width: 12),
                Expanded(child: _readOnlyField('Fees (Auto)', '₹$_fees')),
              ]),

              const SizedBox(height: 12),
              _label('Description (Optional)'),
              const SizedBox(height: 6),
              TextField(
                controller: _descriptionCtrl,
                style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                decoration: const InputDecoration(hintText: 'Short info about service'),
              ),

              const SizedBox(height: 12),
              _label('Symptoms / Notes'),
              const SizedBox(height: 6),
              TextField(
                controller: _notesCtrl,
                minLines: 3, maxLines: 5,
                style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                decoration: const InputDecoration(hintText: 'Enter symptoms / notes'),
              ),
            ],
          ),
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
            child: GradientButton(
              label: 'Schedule Appointment',
              icon: '✓',
              height: 54,
              isLoading: _isSubmitting,
              onPressed: _submit,
            ),
          ),
        ),
      ),
    );
  }

  // ── Doctor search-as-you-type field ───────────────────────────────────────

  Widget _buildDoctorSearchField() {
    final filtered = _filteredDoctors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The input tile
        GestureDetector(
          onTap: () {
            if (!_doctorDropdownOpen) {
              setState(() => _doctorDropdownOpen = true);
              _doctorFocus.requestFocus();
            }
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 0), // Reduced vertical padding
            decoration: BoxDecoration(
              color: _doctorDropdownOpen
                  ? AppTheme.primary.withOpacity(0.04)
                  : AppTheme.surface,
              borderRadius: _doctorDropdownOpen
                  ? const BorderRadius.vertical(top: Radius.circular(16))
                  : BorderRadius.circular(16),
              border: Border.all(
                color: _doctorDropdownOpen || _selectedDoctor != null
                    ? AppTheme.primary
                    : AppTheme.divider,
                width: _doctorDropdownOpen || _selectedDoctor != null ? 1.6 : 1,
              ),
            ),
            child: Row(
              children: [
                _selectedDoctor != null && !_doctorDropdownOpen
                    ? CircleAvatar(
                  radius: 16,
                  backgroundColor: _selectedDoctor!.avatarColor.withOpacity(0.15),
                  child: Text(
                    _selectedDoctor!.avatarInitials,
                    style: GoogleFonts.nunito(
                        fontSize: 11, fontWeight: FontWeight.w900,
                        color: _selectedDoctor!.avatarColor),
                  ),
                )
                    : Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: _doctorDropdownOpen ? AppTheme.primary : AppTheme.textLight,
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: _doctorDropdownOpen
                      ? TextField(
                    controller: _doctorSearchCtrl,
                    focusNode: _doctorFocus,
                    onChanged: (v) => setState(() => _doctorQuery = v),
                    style: GoogleFonts.nunito(
                        fontSize: 14, fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Search by name or specialty…',
                      hintStyle: GoogleFonts.nunito(color: AppTheme.textLight, fontSize: 13),
                      // CRITICAL FIX: Remove all internal borders
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  )
                      : Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Text(
                      _selectedDoctor != null
                          ? _selectedDoctor!.name
                          : 'Search or select a doctor',
                      style: GoogleFonts.nunito(
                        fontSize: 14,
                        fontWeight: _selectedDoctor != null
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: _selectedDoctor != null
                            ? AppTheme.textPrimary
                            : AppTheme.textLight,
                      ),
                    ),
                  ),
                ),

                if (_selectedDoctor != null && !_doctorDropdownOpen)
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedDoctor = null;
                        _doctorQuery = '';
                        _doctorDropdownOpen = true;
                      });
                      _doctorSearchCtrl.clear();
                      _doctorFocus.requestFocus();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text('Change',
                          style: GoogleFonts.nunito(
                              fontSize: 11, fontWeight: FontWeight.w800,
                              color: AppTheme.primary)),
                    ),
                  )
                else
                  Icon(
                      _doctorDropdownOpen ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                      size: 20,
                      color: _doctorDropdownOpen ? AppTheme.primary : AppTheme.textSecondary
                  ),
              ],
            ),
          ),
        ),

        // ── Inline dropdown panel ──────────────────────────────────────
        if (_doctorDropdownOpen)
          Container(
            constraints: const BoxConstraints(maxHeight: 260),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
              border: Border(
                left:   BorderSide(color: AppTheme.primary, width: 1.6),
                right:  BorderSide(color: AppTheme.primary, width: 1.6),
                bottom: BorderSide(color: AppTheme.primary, width: 1.6),
                // No top border here to prevent the "double line" between search and list
              ),
            ),
            child: filtered.isEmpty
                ? Padding(
              padding: const EdgeInsets.all(20),
              child: Text('No doctors found',
                  style: GoogleFonts.nunito(fontSize: 13, color: AppTheme.textLight)),
            )
                : ListView.separated(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              itemCount: filtered.length,
              separatorBuilder: (_, __) => Divider(height: 1, color: AppTheme.divider.withOpacity(0.5)),
              itemBuilder: (_, i) {
                final doc = filtered[i];
                return ListTile(
                  leading: CircleAvatar(
                    radius: 14,
                    backgroundColor: doc.avatarColor.withOpacity(0.1),
                    child: Text(doc.avatarInitials, style: TextStyle(color: doc.avatarColor, fontSize: 10)),
                  ),
                  title: Text(doc.name, style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w700)),
                  subtitle: Text(doc.specialty, style: GoogleFonts.nunito(fontSize: 11)),
                  onTap: () {
                    setState(() {
                      _selectedDoctor = doc;
                      _doctorDropdownOpen = false;
                    });
                    _doctorFocus.unfocus();
                  },
                );
              },
            ),
          ),
      ],
    );
  }

  // ── Sub-widgets ───────────────────────────────────────────────────────────

  Widget _buildPatientCard() {
    return Container(
      decoration: AppTheme.cardDecoration,
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        PatientAvatar(patient: widget.patient!, size: 44),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.patient!.name,
                style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w900, color: AppTheme.textPrimary)),
            const SizedBox(height: 2),
            Text('${widget.patient!.id} · ${widget.patient!.age}y · ${widget.patient!.genderLabel}',
                style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
          ],
        )),
      ]),
    );
  }

  Widget _buildDateStrip() {
    final days = _getNext7Days();
    return SizedBox(
      height: 74,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: days.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final day        = days[i];
          final isSelected = _isSameDay(day, _selectedDate);
          final isToday    = _isSameDay(day, DateTime.now());

          return GestureDetector(
            onTap: () => setState(() { _selectedDate = day; _selectedSlot = null; }),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 54,
              decoration: BoxDecoration(
                gradient: isSelected
                    ? LinearGradient(
                    colors: [AppTheme.primary, AppTheme.primaryDark],
                    begin: Alignment.topLeft, end: Alignment.bottomRight)
                    : null,
                color: isSelected ? null : AppTheme.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: isSelected ? Colors.transparent : AppTheme.divider),
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(_dayLabel(day),
                    style: GoogleFonts.nunito(
                        fontSize: 11, fontWeight: FontWeight.w700,
                        color: isSelected ? Colors.white.withOpacity(0.85) : AppTheme.textSecondary)),
                const SizedBox(height: 4),
                Text('${day.day}',
                    style: GoogleFonts.nunito(
                        fontSize: 18, fontWeight: FontWeight.w900,
                        color: isSelected ? Colors.white : AppTheme.textPrimary)),
                if (isToday)
                  Container(
                    margin: const EdgeInsets.only(top: 3),
                    width: 5, height: 5,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected ? Colors.white : AppTheme.primary),
                  ),
              ]),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSlotSection(String title, List<String> slots) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.textSecondary)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8, runSpacing: 8,
          children: slots.map((slot) {
            final isBooked   = _bookedSlots.contains(slot);
            final isSelected = _selectedSlot == slot;

            return GestureDetector(
              onTap: isBooked ? null : () => setState(() => _selectedSlot = slot),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? LinearGradient(
                      colors: [AppTheme.primary, AppTheme.primaryDark],
                      begin: Alignment.topLeft, end: Alignment.bottomRight)
                      : null,
                  color: isSelected ? null : isBooked ? AppTheme.divider.withOpacity(0.5) : AppTheme.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: isSelected ? Colors.transparent : AppTheme.divider,
                      width: isSelected ? 0 : 1),
                  boxShadow: isSelected
                      ? [BoxShadow(color: AppTheme.primary.withOpacity(0.25), blurRadius: 6, offset: const Offset(0, 2))]
                      : [],
                ),
                child: Text(slot,
                    style: GoogleFonts.nunito(
                        fontSize: 12, fontWeight: FontWeight.w700,
                        color: isSelected ? Colors.white : isBooked ? AppTheme.textLight : AppTheme.textPrimary,
                        decoration: isBooked ? TextDecoration.lineThrough : TextDecoration.none)),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSlotLegend() => Row(children: [
    _legendDot(AppTheme.primary,     'Available'),
    const SizedBox(width: 16),
    _legendDot(AppTheme.divider,     'Booked'),
    const SizedBox(width: 16),
    _legendDot(AppTheme.primaryDark, 'Selected'),
  ]);

  Widget _legendDot(Color color, String label) => Row(children: [
    Container(width: 10, height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
    const SizedBox(width: 5),
    Text(label,
        style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
  ]);

  /// Step header with numbered badge
  Widget _stepHeader(String step, String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 28, height: 28,
          decoration: BoxDecoration(
            gradient: LinearGradient(
                colors: [AppTheme.primary, AppTheme.primaryDark],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(step,
              style: GoogleFonts.nunito(
                  fontSize: 13, fontWeight: FontWeight.w900, color: Colors.white)),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: GoogleFonts.nunito(
                    fontSize: 18, fontWeight: FontWeight.w900, color: AppTheme.textPrimary)),
            Text(subtitle,
                style: GoogleFonts.nunito(fontSize: 12, color: AppTheme.textSecondary)),
          ],
        ),
      ],
    );
  }

  Widget _divider() => Container(height: 1, color: AppTheme.divider.withOpacity(0.6));

  Widget _label(String text) => Text(text,
      style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textSecondary));

  Widget _readOnlyField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        const SizedBox(height: 6),
        Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.divider),
          ),
          alignment: Alignment.centerLeft,
          child: Text(value,
              style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
        ),
      ],
    );
  }
}