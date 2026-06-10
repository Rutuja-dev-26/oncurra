import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';
import '../../widgets/common/common_widgets.dart';
import '../vitals/vitals_screen.dart';
import '../consultation/consultation_screen.dart';
import '../record/patient_record_screen.dart';
import '../appointment/schedule_appointment_screen.dart';
import '../../services/auth_service.dart';

class PatientQueueScreen extends StatefulWidget {
  final AppUser user;
  const PatientQueueScreen({
    super.key,
    required this.user,
  });

  @override
  State<PatientQueueScreen> createState() => _PatientQueueScreenState();
}

class _PatientQueueScreenState extends State<PatientQueueScreen>
    with SingleTickerProviderStateMixin {
  final AuthService _authService = AuthService();
  late TabController _tabController;
  final _search = TextEditingController();
  String _filter = '';
  List<Map<String, dynamic>> _appointments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _fetchAppointments();
  }

  Future<void> _fetchAppointments() async {
    setState(() => _isLoading = true);
    final appointments = await _authService.getAllAppointments();
    if (mounted) {
      setState(() {
        _appointments = appointments;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _search.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _getFilteredAppointments(String status) {
    List<Map<String, dynamic>> filtered = _appointments;

    if (status != 'All') {
      filtered = filtered.where((a) {
        final currentStatus = a['status']?.toString().toLowerCase() ?? '';
        if (status == 'Waiting') return currentStatus == 'booked';
        if (status == 'Active') return currentStatus == 'active';
        if (status == 'Done') return currentStatus == 'done';
        return false;
      }).toList();
    }

    if (_filter.isNotEmpty) {
      filtered = filtered.where((a) {
        final name = a['full_name']?.toString().toLowerCase() ?? '';
        final id = a['patient_id']?.toString().toLowerCase() ?? '';
        return name.contains(_filter.toLowerCase()) || id.contains(_filter.toLowerCase());
      }).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final all = _getFilteredAppointments('All');
    final waiting = _getFilteredAppointments('Waiting');
    final active = _getFilteredAppointments('Active');
    final done = _getFilteredAppointments('Done');

    return Scaffold(
      appBar: GradientAppBar(
        title: 'Patient Queue',
        subtitle: 'Today · 10 March 2026',
        showBack: true,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.filter_list_rounded, color: Colors.white),
              onPressed: () {},
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _QueueSummaryBar(
            total: _appointments.length,
            done: _appointments.where((a) => a['status']?.toString().toLowerCase() == 'done').length,
            waiting: _appointments.where((a) => a['status']?.toString().toLowerCase() == 'booked').length,
            active: _appointments.where((a) => a['status']?.toString().toLowerCase() == 'active').length,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              children: [
                _SearchBar(
                  controller: _search,
                  onChanged: (v) => setState(() => _filter = v),
                ),
                const SizedBox(height: 12),
                _StatusTabs(controller: _tabController),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
                : TabBarView(
              controller: _tabController,
              children: [
                _QueueList(
                  appointments: all,
                  user: widget.user,
                ),
                _QueueList(
                  appointments: waiting,
                  user: widget.user,
                ),
                _QueueList(
                  appointments: active,
                  user: widget.user,
                ),
                _QueueList(
                  appointments: done,
                  user: widget.user,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Summary Bar ─────────────────────────

class _QueueSummaryBar extends StatelessWidget {
  final int total;
  final int done;
  final int waiting;
  final int active;

  const _QueueSummaryBar({
    required this.total,
    required this.done,
    required this.waiting,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: AppTheme.cardDecoration,
      child: Row(
        children: [
          _bar('$total', 'Total', AppTheme.primary),
          _divider(),
          _bar('$done', 'Done', AppTheme.success),
          _divider(),
          _bar('$waiting', 'Waiting', AppTheme.warning),
          _divider(),
          _bar('$active', 'Active', AppTheme.accentWarm),
        ],
      ),
    );
  }

  Widget _bar(String val, String label, Color color) => Expanded(
        child: Column(
          children: [
            Text(val,
                style: GoogleFonts.nunito(
                  fontSize: 20, fontWeight: FontWeight.w900, color: color,
                )),
            Text(label,
                style: GoogleFonts.nunito(
                  fontSize: 10, color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w700,
                )),
          ],
        ),
      );

  Widget _divider() => Container(
        height: 32, width: 1, color: AppTheme.divider,
      );
}

// ─── Search Bar ──────────────────────────────

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _SearchBar({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppTheme.cardDecoration,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: GoogleFonts.nunito(
          fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: 'Search by name, ID, or phone...',
          hintStyle: GoogleFonts.nunito(color: AppTheme.textLight),
          prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.primary),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, color: AppTheme.textLight),
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                )
              : const Icon(Icons.tune_rounded, color: AppTheme.textLight),
          filled: true,
          fillColor: AppTheme.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}

// ─── Status Tabs ───────────────────────────────

class _StatusTabs extends StatelessWidget {
  final TabController controller;
  const _StatusTabs({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.primaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.all(4),
      child: TabBar(
        controller: controller,
        indicator: BoxDecoration(
          color: AppTheme.primary,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withOpacity(0.3),
              blurRadius: 8, offset: const Offset(0, 2),
            ),
          ],
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelStyle: GoogleFonts.nunito(
          fontSize: 11, fontWeight: FontWeight.w800),
        labelColor: Colors.white,
        unselectedLabelColor: AppTheme.textSecondary,
        tabs: const [
          Tab(text: 'All'),
          Tab(text: 'Waiting'),
          Tab(text: 'Active'),
          Tab(text: 'Done'),
        ],
      ),
    );
  }
}

// ─── Queue List ─────────────────────────────────

class _QueueList extends StatelessWidget {
  final List<Map<String, dynamic>> appointments;
  final AppUser user;

  const _QueueList({
    required this.appointments,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    if (appointments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🏥', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text('No patients here',
                style: GoogleFonts.nunito(
                  fontSize: 16, fontWeight: FontWeight.w700,
                  color: AppTheme.textSecondary,
                )),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
      itemCount: appointments.length,
      itemBuilder: (ctx, i) => _QueueCard(
        appointment: appointments[i],
        user: user,
        onTap: () => _handleTap(ctx, appointments[i]),
      ),
    );
  }

  void _handleTap(BuildContext context, Map<String, dynamic> appointment) {
    // Map API data back to Patient model for the next screen
    final patient = Patient(
      id: appointment['patient_id']?.toString() ?? '0',
      name: appointment['full_name'] ?? 'Unknown',
      age: int.tryParse(appointment['age']?.toString() ?? '0') ?? 0,
      gender: (appointment['gender']?.toString().toLowerCase() == 'male') 
          ? Gender.male 
          : Gender.female,
      phone: '',
      address: '',
      referringDoctor: '',
      cancerType: 'Not Specified',
      cancerStage: 'Not Specified',
      ecog: 0,
      status: PatientStatus.waiting,
      appointmentTime: appointment['time_slot'] ?? '',
      tokenNo: appointment['appointment_id']?.toString() ?? '0',
    );

    if (user.role == UserRole.nurse) {
      Navigator.push(context, MaterialPageRoute(
          builder: (_) => VitalsScreen(patient: patient)));
    } else if (user.role == UserRole.doctor) {
      Navigator.push(context, MaterialPageRoute(
          builder: (_) => ConsultationScreen(patient: patient, doctor: user)));
    } else {
      Navigator.push(context, MaterialPageRoute(
          builder: (_) => PatientRecordScreen(patient: patient)));
    }
  }
}


class _QueueCard extends StatelessWidget {
  final Map<String, dynamic> appointment;
  final AppUser user;
  final VoidCallback onTap;

  const _QueueCard({
    required this.appointment,
    required this.user,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final statusStr = appointment['status']?.toString().toLowerCase() ?? '';
    final isActive = statusStr == 'active';
    
    PatientStatus pStatus = PatientStatus.waiting;
    if (statusStr == 'active') pStatus = PatientStatus.inConsultation;
    if (statusStr == 'done') pStatus = PatientStatus.done;

    final name = appointment['full_name'] ?? 'Unknown';
    final age = appointment['age'] ?? 'N/A';
    final gender = appointment['gender'] ?? 'N/A';
    final tokenNo = appointment['appointment_id']?.toString() ?? '0';
    final timeSlot = appointment['time_slot'] ?? '';
    final doctorName = appointment['doctor_name'] ?? '';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: isActive
            ? BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.accent, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.accent.withOpacity(0.2),
                    blurRadius: 20, offset: const Offset(0, 6),
                  ),
                ],
              )
            : AppTheme.cardDecoration,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  // Token
                  Container(
                    width: 42, height: 42,
                    decoration: BoxDecoration(
                      gradient: isActive
                          ? const LinearGradient(
                              colors: [AppTheme.primary, AppTheme.accent],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      color: isActive ? null : AppTheme.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '#$tokenNo',
                      style: GoogleFonts.nunito(
                        fontSize: 13, fontWeight: FontWeight.w900,
                        color: isActive ? Colors.white : AppTheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(name,
                                  style: GoogleFonts.nunito(
                                    fontSize: 15, fontWeight: FontWeight.w800,
                                    color: AppTheme.textPrimary,
                                  )),
                            ),
                            StatusBadge(status: pStatus),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${age}y · $gender',
                          style: GoogleFonts.nunito(
                            fontSize: 12, color: AppTheme.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            _chip(Icons.access_time_rounded,
                                timeSlot, AppTheme.textLight),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (isActive)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: const BoxDecoration(
                  color: AppTheme.primaryContainer,
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.radio_button_checked,
                        color: AppTheme.success, size: 14),
                    const SizedBox(width: 6),
                    Text('Currently in consultation with $doctorName',
                        style: GoogleFonts.nunito(
                          fontSize: 11, color: AppTheme.primary,
                          fontWeight: FontWeight.w700,
                        )),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _chip(IconData icon, String label, Color color) => Row(
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 3),
          Text(label,
              style: GoogleFonts.nunito(
                fontSize: 10, color: color, fontWeight: FontWeight.w700,
              )),
        ],
      );

  Widget _ecogChip(int ecog) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: AppTheme.primaryContainer,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text('ECOG $ecog',
            style: GoogleFonts.nunito(
              fontSize: 9, color: AppTheme.primary, fontWeight: FontWeight.w800,
            )),
      );
}
