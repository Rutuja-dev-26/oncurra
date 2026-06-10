import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';
import '../../widgets/common/common_widgets.dart';
import '../../services/auth_service.dart';
import 'schedule_appointment_screen.dart';

class PatientSelectionForAppointmentScreen extends StatefulWidget {
  final AppUser user;
  const PatientSelectionForAppointmentScreen({super.key, required this.user});

  @override
  State<PatientSelectionForAppointmentScreen> createState() => _PatientSelectionForAppointmentScreenState();
}

class _PatientSelectionForAppointmentScreenState extends State<PatientSelectionForAppointmentScreen> {
  final _authService = AuthService();
  final _controller = TextEditingController();
  String _query = '';
  List<Map<String, dynamic>> _allPatients = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchPatients();
  }

  Future<void> _fetchPatients() async {
    setState(() => _isLoading = true);
    final patients = await _authService.getAllPatients();
    if (mounted) {
      setState(() {
        _allPatients = patients;
        _isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> get _results {
    if (_query.isEmpty) return _allPatients;
    return _allPatients.where((p) {
      final name = p['full_name']?.toString().toLowerCase() ?? '';
      final mobile = p['mobile_number']?.toString() ?? '';
      final q = _query.toLowerCase();
      return name.contains(q) || mobile.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: 'Select Patient',
        subtitle: 'Schedule Appointment',
        showBack: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controller,
              onChanged: (v) => setState(() => _query = v),
              style: GoogleFonts.nunito(
                fontSize: 15, fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'Search by name or mobile...',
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
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
                : _results.isEmpty
                    ? _NoResultsState(query: _query)
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                        itemCount: _results.length,
                        itemBuilder: (_, i) => _PatientApiListTile(
                          data: _results[i],
                          onTap: () {
                            // Map API data back to Patient model for the next screen
                            final p = _results[i];
                            final patient = Patient(
                              id: p['patient_id']?.toString() ?? '0',
                              name: p['full_name'] ?? 'Unknown',
                              age: p['age'] ?? 0,
                              gender: (p['gender']?.toString().toLowerCase() == 'male') 
                                  ? Gender.male 
                                  : Gender.female,
                              phone: p['mobile_number'] ?? '',
                              address: p['address'] ?? '',
                              referringDoctor: p['referring_doctor'] ?? '',
                              cancerType: 'Not Specified',
                              cancerStage: 'Not Specified',
                              ecog: 0,
                              status: PatientStatus.waiting,
                              appointmentTime: '',
                              tokenNo: '',
                            );
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ScheduleAppointmentScreen(patient: patient),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _fetchPatients,
        backgroundColor: AppTheme.primary,
        child: const Icon(Icons.refresh_rounded, color: Colors.white),
      ),
    );
  }
}

class _PatientApiListTile extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback onTap;

  const _PatientApiListTile({required this.data, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final name = data['full_name'] ?? 'Unknown';
    final age = data['age'] ?? 'N/A';
    final gender = data['gender'] ?? 'N/A';
    final mobile = data['mobile_number'] ?? 'N/A';
    final address = data['address'] ?? 'N/A';
    final isFemale = gender.toString().toLowerCase() == 'female';

    final avatarBg = isFemale ? const Color(0xFFFCE4EC) : const Color(0xFFE3F2FD);
    final avatarFg = isFemale ? const Color(0xFFAD1457) : const Color(0xFF1565C0);
    final genderBg = isFemale ? const Color(0xFFFCE4EC) : const Color(0xFFE3F2FD);
    final genderFg = isFemale ? const Color(0xFFAD1457) : const Color(0xFF1565C0);
    final genderIcon = isFemale ? Icons.female_rounded : Icons.male_rounded;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: AppTheme.cardDecoration,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: avatarBg,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Text(
                name.toString().isNotEmpty
                    ? name.toString()[0].toUpperCase()
                    : '?',
                style: GoogleFonts.nunito(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: avatarFg,
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name
                  Text(
                    name,
                    style: GoogleFonts.nunito(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Age + Gender chips
                  Row(
                    children: [
                      // Age chip
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.divider),
                        ),
                        child: Text(
                          '$age yrs',
                          style: GoogleFonts.nunito(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),

                      // Gender chip
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: genderBg,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(genderIcon, size: 13, color: genderFg),
                            const SizedBox(width: 3),
                            Text(
                              gender,
                              style: GoogleFonts.nunito(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: genderFg,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Phone + Address row
                  Row(
                    children: [
                      // Phone
                      const Icon(Icons.phone_android_rounded,
                          size: 13, color: AppTheme.textLight),
                      const SizedBox(width: 4),
                      Text(
                        mobile,
                        style: GoogleFonts.nunito(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textLight,
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Address
                      const Icon(Icons.location_on_rounded,
                          size: 13, color: AppTheme.textLight),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          address,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.nunito(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const Icon(Icons.chevron_right_rounded, color: AppTheme.textLight),
          ],
        ),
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
          const Text('😕', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          Text(query.isEmpty ? 'No patients found' : 'No patient found for "$query"',
              style: GoogleFonts.nunito(
                fontSize: 16, fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary)),
          const SizedBox(height: 8),
          Text('Try searching with a different name or mobile',
              style: GoogleFonts.nunito(
                fontSize: 13, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }
}
