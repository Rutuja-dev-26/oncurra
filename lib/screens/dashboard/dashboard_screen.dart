import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';
import '../../widgets/common/common_widgets.dart';
import '../queue/patient_queue_screen.dart';
import '../patient/patient_search_screen.dart';
import '../patient/patient_registration_screen.dart';
import '../record/patient_record_screen.dart';
import '../appointment/schedule_appointment_screen.dart';
import '../appointment/patient_selection_for_appointment_screen.dart';
import '../settings/settings_screen.dart';

class DashboardScreen extends StatefulWidget {
  final AppUser user;
  const DashboardScreen({super.key, required this.user});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _navIndex = 0;

  List<_QuickAction> get _quickActions {
    switch (widget.user.role) {
      case UserRole.doctor:
        return [
          _QuickAction('🔍', 'Search\nPatient', AppTheme.info),
          _QuickAction('📋', 'Patient\nQueue', AppTheme.primary),
          _QuickAction('📄', 'My\nOPD List', AppTheme.success),
          _QuickAction('⚙️', 'Settings', AppTheme.textSecondary),
        ];
      case UserRole.nurse:
        return [
          _QuickAction('📋', 'Patient\nQueue', AppTheme.primary),
          _QuickAction('🩺', 'Record\nVitals', AppTheme.accentWarm),
          _QuickAction('✍️', 'Consent\nForms', AppTheme.success),
          _QuickAction('📁', 'Upload\nDocs', AppTheme.info),
        ];
      case UserRole.receptionist:
        return [
          _QuickAction('➕', 'Register\nPatient', AppTheme.primary),
          _QuickAction('📅', 'Schedule\nAppt.', AppTheme.success),
          _QuickAction('🔍', 'Search\nPatient', AppTheme.info),
          _QuickAction('🧾', 'Billing', AppTheme.accentWarm),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final stats = SampleData.dashboardStats;

    return Scaffold(
      body: Column(
        children: [
          _DashboardHero(user: widget.user, stats: stats),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'Quick Actions'),
                  _QuickActionsGrid(actions: _quickActions, user: widget.user),
                  const SizedBox(height: 20),
                  SectionHeader(
                    title: widget.user.role == UserRole.doctor
                        ? "Today's OPD"
                        : "Patient Queue",
                    action: 'View All →',
                    onAction: () => Navigator.push(context,
                        MaterialPageRoute(
                          builder: (_) => PatientQueueScreen(user: widget.user),
                        )),
                  ),
                  ...SampleData.patients.take(3).map((p) => PatientListTile(
                        patient: p,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PatientRecordScreen(patient: p),
                          ),
                        ),
                      )),
                  const SizedBox(height: 20),
                  const SectionHeader(title: 'Recent Activity'),
                  _RecentActivity(),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _BottomNav(index: _navIndex, onTap: (i) {
        setState(() => _navIndex = i);
        if (i == 1) {
          Navigator.push(context, MaterialPageRoute(
              builder: (_) => PatientQueueScreen(user: widget.user)));
        } else if (i == 2) {
          Navigator.push(context, MaterialPageRoute(
              builder: (_) => PatientSearchScreen(user: widget.user)));
        } else if (i == 4) {
          Navigator.push(context, MaterialPageRoute(
              builder: (_) => SettingsScreen(user: widget.user)));
        }
      }, role: widget.user.role),
    );
  }
}
// ─── Dashboard Hero ───────────

class _DashboardHero extends StatelessWidget {
  final AppUser user;
  final Map<String, int> stats;
  const _DashboardHero({required this.user, required this.stats});

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppTheme.heroGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Color(0x44004D4D), blurRadius: 24, offset: Offset(0, 8)),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_greeting,
                            style: GoogleFonts.nunito(
                              fontSize: 13, color: Colors.white.withOpacity(0.7),
                              fontWeight: FontWeight.w600,
                            )),
                        Text(user.name,
                            style: GoogleFonts.nunito(
                              fontSize: 22, fontWeight: FontWeight.w900,
                              color: Colors.white,
                            )),
                        const SizedBox(height: 6),
                        RoleBadge(role: user.role),
                      ],
                    ),
                  ),
                  GestureDetector(
                    child: Container(
                      width: 48, height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2)),
                      ),
                      child: Stack(
                        children: [
                          const Center(
                            child: Icon(Icons.notifications_outlined,
                                color: Colors.white, size: 24)),
                          Positioned(
                            top: 10, right: 10,
                            child: Container(
                              width: 8, height: 8,
                              decoration: BoxDecoration(
                                color: AppTheme.accentWarm,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppTheme.primaryDark, width: 1.5)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  _statCard('Total OPD', '${stats['total']}', '📋', Colors.white.withOpacity(0.13)),
                  const SizedBox(width: 10),
                  _statCard('Completed', '${stats['completed']}', '✅', AppTheme.success.withOpacity(0.2)),
                  const SizedBox(width: 10),
                  _statCard('Waiting', '${stats['waiting']}', '⏳', AppTheme.warning.withOpacity(0.2)),
                  const SizedBox(width: 10),
                  _statCard('Vitals', '${stats['vitals']}', '🩺', AppTheme.info.withOpacity(0.2)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statCard(String label, String value, String icon, Color bg) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.12)),
        ),
        child: Column(
          children: [
            Text(icon, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 4),
            Text(value,
                style: GoogleFonts.nunito(
                  fontSize: 22, fontWeight: FontWeight.w900,
                  color: Colors.white,
                )),
            Text(label,
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                  fontSize: 9, color: Colors.white.withOpacity(0.7),
                  fontWeight: FontWeight.w700, height: 1.2,
                )),
          ],
        ),
      ),
    );
  }
}

// ─── Quick Actions Grid ──────────

class _QuickAction {
  final String icon;
  final String label;
  final Color color;
  const _QuickAction(this.icon, this.label, this.color);
}

class _QuickActionsGrid extends StatelessWidget {
  final List<_QuickAction> actions;
  final AppUser user;
  const _QuickActionsGrid({required this.actions, required this.user});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      children: actions.map((a) => GestureDetector(
        onTap: () {
          if (a.label.contains('Patient\nQueue') || a.label.contains('OPD')) {
            Navigator.push(context, MaterialPageRoute(
                builder: (_) => PatientQueueScreen(user: user)));
          } else if (a.label.contains('Register') || a.label.contains('Search')) {
            Navigator.push(context, MaterialPageRoute(
                builder: (_) => PatientSearchScreen(user: user)));
          } else if (a.label.contains('Schedule')) {
            Navigator.push(context, MaterialPageRoute(
                builder: (_) => PatientSelectionForAppointmentScreen(user: user)));
          } else if (a.label.contains('Settings')) {
            Navigator.push(context, MaterialPageRoute(
                builder: (_) => SettingsScreen(user: user)));
          }
        },
        child: Container(
          decoration: AppTheme.cardDecoration,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: a.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(a.icon, style: const TextStyle(fontSize: 20)),
                ),
              ),
              const SizedBox(height: 6),
              Text(a.label,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunito(
                    fontSize: 9, fontWeight: FontWeight.w800,
                    color: AppTheme.textSecondary, height: 1.3,
                  )),
            ],
          ),
        ),
      )).toList(),
    );
  }
}

// ─── Recent Activity ─────────

class _RecentActivity extends StatelessWidget {
  final List<Map<String, String>> _activities = const [
    {'icon': '📝', 'text': 'Consultation saved for Rekha Sharma', 'time': '10 mins ago'},
    {'icon': '🩺', 'text': 'Vitals recorded for Anil Gupta', 'time': '35 mins ago'},
    {'icon': '📅', 'text': 'Appointment scheduled for Priya Nair', 'time': '1 hr ago'},
    {'icon': '✅', 'text': 'Consent collected for Ramesh Patel', 'time': '2 hrs ago'},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppTheme.cardDecoration,
      child: Column(
        children: _activities.asMap().entries.map((e) {
          final a = e.value;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(child: Text(a['icon']!, style: const TextStyle(fontSize: 16))),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a['text']!, style: GoogleFonts.nunito(
                            fontSize: 12, fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          )),
                          Text(a['time']!, style: GoogleFonts.nunito(
                            fontSize: 11, color: AppTheme.textLight,
                          )),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (e.key < _activities.length - 1)
                const Divider(height: 1, indent: 64, color: AppTheme.divider),
            ],
          );
        }).toList(),
      ),
    );
  }
}

// ─── Bottom Nav ───────
class _BottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  final UserRole role;
  const _BottomNav({required this.index, required this.onTap, required this.role});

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
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(Icons.home_rounded, 'Home', 0),
              _navItem(Icons.people_rounded, 'Queue', 1),
              _navItem(Icons.search_rounded, 'Search', 2),
              _navItem(Icons.folder_rounded, 'Records', 3),
              _navItem(Icons.settings_rounded, 'Settings', 4),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(IconData icon, String label, int idx) {
    final selected = index == idx;
    return GestureDetector(
      onTap: () => onTap(idx),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryContainer : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                color: selected ? AppTheme.primary : AppTheme.textLight,
                size: 22),
            const SizedBox(height: 2),
            Text(label,
                style: GoogleFonts.nunito(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: selected ? AppTheme.primary : AppTheme.textLight,
                )),
          ],
        ),
      ),
    );
  }
}
