import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';
import '../../widgets/common/common_widgets.dart';
import '../consultation/consultation_screen.dart';

class PatientRecordScreen extends StatefulWidget {
  final Patient patient;
  const PatientRecordScreen({super.key, required this.patient});

  @override
  State<PatientRecordScreen> createState() => _PatientRecordScreenState();
}

class _PatientRecordScreenState extends State<PatientRecordScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() { _tabController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final p = widget.patient;
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (ctx, _) => [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: AppTheme.primaryDark,
            flexibleSpace: FlexibleSpaceBar(
              background: _PatientHero(patient: p),
            ),
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: Colors.white, size: 16),
              ),
              onPressed: () => Navigator.pop(ctx),
            ),
            actions: [
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.edit_rounded,
                      color: Colors.white, size: 18),
                ),
                onPressed: () {},
              ),
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.share_rounded,
                      color: Colors.white, size: 18),
                ),
                onPressed: () {},
              ),
            ],
          ),
          SliverPersistentHeader(
            delegate: _TabBarDelegate(
              TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                indicator: const UnderlineTabIndicator(
                  borderSide: BorderSide(color: AppTheme.primary, width: 3),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(3)),
                ),
                dividerColor: AppTheme.divider,
                labelStyle: GoogleFonts.nunito(
                  fontSize: 13, fontWeight: FontWeight.w800),
                labelColor: AppTheme.primary,
                unselectedLabelColor: AppTheme.textLight,
                tabs: const [
                  Tab(text: 'Overview'),
                  Tab(text: 'Visits'),
                  Tab(text: 'Vitals'),
                  Tab(text: 'Documents'),
                  Tab(text: 'Billing'),
                ],
              ),
            ),
            pinned: true,
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _OverviewTab(patient: p),
            _VisitsTab(patient: p),
            _VitalsTab(patient: p),
            _DocumentsTab(),
            _BillingTab(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ConsultationScreen(
              patient: widget.patient,
              doctor: SampleData.currentDoctor,
            ),
          ),
        ),
        backgroundColor: AppTheme.primary,
        label: Text('Start Consultation',
            style: GoogleFonts.nunito(fontWeight: FontWeight.w800, color: Colors.white)),
        icon: const Icon(Icons.medical_services_rounded, color: Colors.white),
      ),
    );
  }
}

// ─── Patient Hero ─────────────────────────────────────────────────────────────

class _PatientHero extends StatelessWidget {
  final Patient patient;
  const _PatientHero({required this.patient});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppTheme.heroGradient),
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 56, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 64, height: 64,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
                ),
                alignment: Alignment.center,
                child: Text(patient.initials,
                    style: GoogleFonts.nunito(
                      fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white,
                    )),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(patient.name,
                        style: GoogleFonts.nunito(
                          fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white,
                        )),
                    Text('${patient.age}y · ${patient.genderLabel} · ${patient.id}',
                        style: GoogleFonts.nunito(
                          fontSize: 12, color: Colors.white.withOpacity(0.75),
                          fontWeight: FontWeight.w600,
                        )),
                  ],
                ),
              ),
              StatusBadge(status: patient.status),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _tag(patient.cancerType),
              _tag(patient.cancerStage),
              _tag('ECOG ${patient.ecog}'),
              _tag('📞 ${patient.phone}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tag(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Text(text,
            style: GoogleFonts.nunito(
              fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white,
            )),
      );
}

// ─── Tab Bar Delegate ─────────────────────────────────────────────────────────

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  const _TabBarDelegate(this.tabBar);

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(color: AppTheme.surface, child: tabBar);
  }
  @override
  double get maxExtent => tabBar.preferredSize.height;
  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) => false;
}

// ─── Overview Tab ─────────────────────────────────────────────────────────────

class _OverviewTab extends StatelessWidget {
  final Patient patient;
  const _OverviewTab({required this.patient});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        _CardSection(
          title: 'Demographics',
          icon: '👤',
          children: [
            InfoRow(label: 'Address', value: patient.address),
            InfoRow(label: 'Phone', value: patient.phone),
            InfoRow(label: 'Gender', value: patient.genderLabel),
            InfoRow(label: 'Referring Dr.', value: patient.referringDoctor, last: true),
          ],
        ),
        const SizedBox(height: 12),
        _CardSection(
          title: 'Clinical Summary',
          icon: '🏥',
          children: [
            InfoRow(label: 'Diagnosis', value: patient.cancerType),
            InfoRow(label: 'Stage', value: patient.cancerStage),
            InfoRow(label: 'ECOG', value: '${patient.ecog} (${_ecogDesc(patient.ecog)})'),
            InfoRow(label: 'Total Visits', value: '${patient.visits.length}'),
            InfoRow(
              label: 'Last Visit',
              value: patient.visits.isNotEmpty
                  ? '${patient.visits.first.date.day} ${_month(patient.visits.first.date.month)} ${patient.visits.first.date.year}'
                  : 'N/A',
              last: true,
            ),
          ],
        ),
        if (patient.latestVitals != null) ...[
          const SizedBox(height: 12),
          _CardSection(
            title: 'Latest Vitals',
            icon: '🩺',
            children: [
              InfoRow(label: 'Weight', value: '${patient.latestVitals!.weight} kg'),
              InfoRow(label: 'Height', value: '${patient.latestVitals!.height} cm'),
              InfoRow(label: 'BSA', value: '${patient.latestVitals!.bsa.toStringAsFixed(2)} m²'),
              InfoRow(label: 'BP', value: patient.latestVitals!.bloodPressure),
              InfoRow(label: 'SpO₂', value: '${patient.latestVitals!.spo2}%', last: true),
            ],
          ),
        ],
      ],
    );
  }

  String _ecogDesc(int e) => ['Fully active', 'Restricted strenuous', 'Ambulatory', 'Limited self-care', 'Bedridden'][e.clamp(0, 4)];
  String _month(int m) => ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][m-1];
}

// ─── Visits Tab ───────────────────────────────────────────────────────────────

class _VisitsTab extends StatelessWidget {
  final Patient patient;
  const _VisitsTab({required this.patient});

  @override
  Widget build(BuildContext context) {
    if (patient.visits.isEmpty) {
      return const Center(child: Text('No visits recorded yet'));
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: patient.visits.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final v = patient.visits[i];
        return Container(
          decoration: AppTheme.cardDecoration,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [AppTheme.primary, AppTheme.accent]),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${v.date.day} ${_month(v.date.month)} ${v.date.year}',
                      style: GoogleFonts.nunito(
                        fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(v.type,
                        style: GoogleFonts.nunito(
                          fontSize: 11, fontWeight: FontWeight.w800,
                          color: AppTheme.primary,
                        )),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(v.doctor,
                  style: GoogleFonts.nunito(
                    fontSize: 14, fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  )),
              if (v.diagnosis != null) ...[
                const SizedBox(height: 4),
                Text(v.diagnosis!,
                    style: GoogleFonts.nunito(
                      fontSize: 12, color: AppTheme.primary, fontWeight: FontWeight.w700)),
              ],
              const SizedBox(height: 6),
              Text(v.summary,
                  style: GoogleFonts.nunito(
                    fontSize: 13, color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w600, height: 1.5,
                  )),
              if (v.prescriptions.isNotEmpty) ...[
                const SizedBox(height: 10),
                const Divider(color: AppTheme.divider),
                const SizedBox(height: 6),
                Text('${v.prescriptions.length} medications prescribed',
                    style: GoogleFonts.nunito(
                      fontSize: 11, color: AppTheme.primary, fontWeight: FontWeight.w700)),
              ],
            ],
          ),
        );
      },
    );
  }

  String _month(int m) => ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][m-1];
}

// ─── Vitals Tab ───────────────────────────────────────────────────────────────

class _VitalsTab extends StatelessWidget {
  final Patient patient;
  const _VitalsTab({required this.patient});

  @override
  Widget build(BuildContext context) {
    final v = patient.latestVitals;
    if (v == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('📊', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text('No vitals recorded',
                style: GoogleFonts.nunito(
                  fontSize: 16, fontWeight: FontWeight.w700,
                  color: AppTheme.textSecondary)),
          ],
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 2,
          children: [
            _VGrid('⚖️', 'Weight', '${v.weight} kg', true),
            _VGrid('📏', 'Height', '${v.height} cm', true),
            _VGrid('❤️', 'Blood Pressure', v.bloodPressure, true),
            _VGrid('💓', 'Pulse', '${v.pulse} bpm', v.isPulseNormal),
            _VGrid('🌡️', 'Temperature', '${v.temperature}°F', v.isTemperatureNormal),
            _VGrid('🫁', 'SpO₂', '${v.spo2}%', v.isSpo2Normal),
            _VGrid('🫀', 'Resp. Rate', '${v.respiratoryRate}/min', true),
            _VGrid('📊', 'ECOG', '${v.ecog}', true),
          ],
        ),
        const SizedBox(height: 12),
        _VGrid('🧮', 'BSA (Mosteller)', '${v.bsa.toStringAsFixed(2)} m²', true),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: AppTheme.cardDecoration,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Vitals Trend (Coming Soon)',
                  style: GoogleFonts.nunito(
                    fontSize: 13, fontWeight: FontWeight.w800,
                    color: AppTheme.primary,
                  )),
              const SizedBox(height: 8),
              Container(
                height: 100,
                decoration: BoxDecoration(
                  color: AppTheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text('📈 Charts will appear here',
                      style: GoogleFonts.nunito(color: AppTheme.textLight)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _VGrid(String icon, String label, String value, bool normal) => Container(
    decoration: BoxDecoration(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(14),
      border: Border(left: BorderSide(
        color: normal ? AppTheme.primary : AppTheme.accentWarm, width: 3)),
      boxShadow: [BoxShadow(
        color: AppTheme.primary.withOpacity(0.06),
        blurRadius: 10, offset: const Offset(0, 3))],
    ),
    padding: const EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(children: [
          Text(icon, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 5),
          Expanded(child: Text(label, style: GoogleFonts.nunito(
            fontSize: 10, color: AppTheme.textSecondary, fontWeight: FontWeight.w700))),
        ]),
        Text(value, style: GoogleFonts.nunito(
          fontSize: 16, fontWeight: FontWeight.w900,
          color: normal ? AppTheme.textPrimary : AppTheme.accentWarm)),
      ],
    ),
  );
}

// ─── Documents Tab ────────────────────────────────────────────────────────────

class _DocumentsTab extends StatelessWidget {
  final List<Map<String, String>> _docs = const [
    {'name': 'Biopsy Report', 'date': '20 Jan 2026', 'type': 'PDF', 'icon': '📄'},
    {'name': 'PET-CT Scan', 'date': '18 Jan 2026', 'type': 'DICOM', 'icon': '🖼️'},
    {'name': 'CBC Report', 'date': '05 Mar 2026', 'type': 'PDF', 'icon': '📋'},
    {'name': 'Pathology Report', 'date': '22 Jan 2026', 'type': 'PDF', 'icon': '🔬'},
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        GestureDetector(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [AppTheme.primary, AppTheme.accent]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.upload_rounded, color: Colors.white, size: 24),
                const SizedBox(width: 10),
                Text('Upload Document',
                    style: GoogleFonts.nunito(
                      fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        ..._docs.map((d) => Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: AppTheme.cardDecoration,
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: AppTheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12)),
                child: Center(child: Text(d['icon']!, style: const TextStyle(fontSize: 22))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(d['name']!, style: GoogleFonts.nunito(
                      fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
                    Text('${d['type']} · ${d['date']}', style: GoogleFonts.nunito(
                      fontSize: 12, color: AppTheme.textSecondary)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppTheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8)),
                child: Text('View', style: GoogleFonts.nunito(
                  fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.primary)),
              ),
            ],
          ),
        )),
      ],
    );
  }
}

// ─── Billing Tab ──────────────────────────────────────────────────────────────

class _BillingTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final bills = [
      {'date': '05 Mar 2026', 'desc': 'OPD Consultation', 'amount': '₹1,500', 'status': 'Paid'},
      {'date': '12 Feb 2026', 'desc': 'Chemotherapy Cycle 2', 'amount': '₹45,000', 'status': 'Paid'},
      {'date': '20 Jan 2026', 'desc': 'Initial Consultation + Biopsy', 'amount': '₹8,500', 'status': 'Paid'},
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        Container(
          decoration: AppTheme.elevatedCardDecoration,
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total Billed',
                        style: GoogleFonts.nunito(
                          fontSize: 13, color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
                    Text('₹55,000',
                        style: GoogleFonts.nunito(
                          fontSize: 32, fontWeight: FontWeight.w900, color: AppTheme.primary)),
                    Text('3 invoices · All paid',
                        style: GoogleFonts.nunito(
                          fontSize: 12, color: AppTheme.success, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppTheme.primary, AppTheme.accent]),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.receipt_long_rounded, color: Colors.white, size: 28),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ...bills.map((b) => Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: AppTheme.cardDecoration,
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(b['desc']!, style: GoogleFonts.nunito(
                      fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
                    Text(b['date']!, style: GoogleFonts.nunito(
                      fontSize: 12, color: AppTheme.textSecondary)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(b['amount']!, style: GoogleFonts.nunito(
                    fontSize: 15, fontWeight: FontWeight.w900, color: AppTheme.textPrimary)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.success.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6)),
                    child: Text(b['status']!, style: GoogleFonts.nunito(
                      fontSize: 10, color: AppTheme.success, fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
            ],
          ),
        )),
      ],
    );
  }
}

// ─── Card Section ─────────────────────────────────────────────────────────────

class _CardSection extends StatelessWidget {
  final String title;
  final String icon;
  final List<Widget> children;

  const _CardSection({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppTheme.cardDecoration,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 8),
              Text(title.toUpperCase(),
                  style: GoogleFonts.nunito(
                    fontSize: 11, fontWeight: FontWeight.w800,
                    color: AppTheme.primary, letterSpacing: 0.8,
                  )),
            ],
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}
