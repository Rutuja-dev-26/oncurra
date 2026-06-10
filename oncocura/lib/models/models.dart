// ─── User / Auth ───────────────────────────────────────────────────────────────

enum UserRole { doctor, nurse, receptionist }

extension UserRoleExt on UserRole {
  String get label {
    switch (this) {
      case UserRole.doctor: return 'Doctor';
      case UserRole.nurse: return 'Nurse';
      case UserRole.receptionist: return 'Receptionist';
    }
  }

  String get icon {
    switch (this) {
      case UserRole.doctor: return '🩺';
      case UserRole.nurse: return '💉';
      case UserRole.receptionist: return '📋';
    }
  }
}

class AppUser {
  final String name;
  final String mobile;
  final UserRole role;
  final String clinic;

  const AppUser({
    required this.name,
    required this.mobile,
    required this.role,
    required this.clinic,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'mobile': mobile,
      'role': role.index,
      'clinic': clinic,
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      name: map['name'],
      mobile: map['mobile'],
      role: UserRole.values[map['role']],
      clinic: map['clinic'],
    );
  }
}

// ─── Patient ────────────────────────────────────────────────────────────────────

enum Gender { male, female, other }
enum PatientStatus { waiting, vitals, inConsultation, done }

extension PatientStatusExt on PatientStatus {
  String get label {
    switch (this) {
      case PatientStatus.waiting: return 'Waiting';
      case PatientStatus.vitals: return 'Vitals';
      case PatientStatus.inConsultation: return 'In Consultation';
      case PatientStatus.done: return 'Done';
    }
  }
}

class Patient {
  final String id;
  final String name;
  final int age;
  final Gender gender;
  final String phone;
  final String address;
  final String referringDoctor;
  final String cancerType;
  final String cancerStage;
  final int ecog;
  final PatientStatus status;
  final String appointmentTime;
  final String tokenNo;
  final List<Visit> visits;
  final Vitals? latestVitals;

  const Patient({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.phone,
    required this.address,
    required this.referringDoctor,
    required this.cancerType,
    required this.cancerStage,
    required this.ecog,
    required this.status,
    required this.appointmentTime,
    required this.tokenNo,
    this.visits = const [],
    this.latestVitals,
  });

  String get genderLabel => gender == Gender.male ? 'Male' : gender == Gender.female ? 'Female' : 'Other';
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    return parts.take(2).map((e) => e[0]).join().toUpperCase();
  }
}

// ─── Vitals ─────────────────────────────────────────────────────────────────────

class Vitals {
  final double weight;
  final double height;
  final String bloodPressure;
  final int pulse;
  final double temperature;
  final int spo2;
  final int respiratoryRate;
  final int ecog;
  final double bsa;
  final DateTime recordedAt;

  const Vitals({
    required this.weight,
    required this.height,
    required this.bloodPressure,
    required this.pulse,
    required this.temperature,
    required this.spo2,
    required this.respiratoryRate,
    required this.ecog,
    required this.bsa,
    required this.recordedAt,
  });

  bool get isTemperatureNormal => temperature < 99.0;
  bool get isSpo2Normal => spo2 >= 95;
  bool get isPulseNormal => pulse >= 60 && pulse <= 100;
}

// ─── Visit / Consultation ───────────────────────────────────────────────────────

class Visit {
  final String id;
  final DateTime date;
  final String type;
  final String doctor;
  final String summary;
  final String? diagnosis;
  final List<Prescription> prescriptions;

  const Visit({
    required this.id,
    required this.date,
    required this.type,
    required this.doctor,
    required this.summary,
    this.diagnosis,
    this.prescriptions = const [],
  });
}

class Prescription {
  final String drug;
  final String dose;
  final String route;
  final String frequency;
  final String duration;

  const Prescription({
    required this.drug,
    required this.dose,
    required this.route,
    required this.frequency,
    required this.duration,
  });
}

// ─── Appointment ────────────────────────────────────────────────────────────────

class Appointment {
  final String id;
  final Patient patient;
  final String doctorName;
  final DateTime dateTime;
  final String serviceType;
  final PatientStatus status;

  const Appointment({
    required this.id,
    required this.patient,
    required this.doctorName,
    required this.dateTime,
    required this.serviceType,
    required this.status,
  });
}

// ─── Sample Data ────────────────────────────────────────────────────────────────

class SampleData {
  static const AppUser currentDoctor = AppUser(
    name: 'Dr. Anjali Singh',
    mobile: '+91 98765 43210',
    role: UserRole.doctor,
    clinic: 'Medixcel Oncology Centre',
  );

  static const AppUser currentNurse = AppUser(
    name: 'Nurse Priya Mehra',
    mobile: '+91 98123 45678',
    role: UserRole.nurse,
    clinic: 'Medixcel Oncology Centre',
  );

  static const AppUser currentReceptionist = AppUser(
    name: 'Reception Desk',
    mobile: '+91 98989 98989',
    role: UserRole.receptionist,
    clinic: 'Medixcel Oncology Centre',
  );

  static final List<Patient> patients = [
    Patient(
      id: 'OC-2024',
      name: 'Rekha Sharma',
      age: 52,
      gender: Gender.female,
      phone: '+91 98765 11111',
      address: 'Andheri West, Mumbai',
      referringDoctor: 'Dr. Mehta (City Hospital)',
      cancerType: 'Breast Cancer',
      cancerStage: 'Stage IIA (T2N0M0)',
      ecog: 1,
      status: PatientStatus.inConsultation,
      appointmentTime: '10:00 AM',
      tokenNo: '01',
      latestVitals: Vitals(
        weight: 64, height: 162,
        bloodPressure: '128/82', pulse: 88,
        temperature: 99.1, spo2: 96,
        respiratoryRate: 18, ecog: 1,
        bsa: 1.68, recordedAt: DateTime.now(),
      ),
      visits: [
        Visit(
          id: 'V001',
          date: DateTime(2026, 3, 5),
          type: 'Oncology OPD',
          doctor: 'Dr. Anjali Singh',
          summary: 'Cycle 3 assessment. Good tolerance. No major side effects.',
          diagnosis: 'IDC - Right Breast, Stage IIA',
          prescriptions: [
            Prescription(drug: 'Doxorubicin', dose: '60 mg/m²', route: 'IV', frequency: 'Day 1, Q21d', duration: '6 cycles'),
            Prescription(drug: 'Cyclophosphamide', dose: '600 mg/m²', route: 'IV', frequency: 'Day 1, Q21d', duration: '6 cycles'),
            Prescription(drug: 'Ondansetron', dose: '8 mg', route: 'PO', frequency: 'TDS × 3 days', duration: 'PRN'),
          ],
        ),
        Visit(
          id: 'V002',
          date: DateTime(2026, 2, 12),
          type: 'Oncology OPD',
          doctor: 'Dr. Anjali Singh',
          summary: 'Post Cycle 2 review. Nausea managed with antiemetics.',
          diagnosis: 'IDC - Right Breast, Stage IIA',
        ),
      ],
    ),
    Patient(
      id: 'OC-2031',
      name: 'Ramesh Patel',
      age: 67,
      gender: Gender.male,
      phone: '+91 98765 22222',
      address: 'Borivali East, Mumbai',
      referringDoctor: 'Dr. Shah (Apex Hospital)',
      cancerType: 'Lung Cancer',
      cancerStage: 'Stage IIIB (T3N2M0)',
      ecog: 2,
      status: PatientStatus.waiting,
      appointmentTime: '10:30 AM',
      tokenNo: '02',
    ),
    Patient(
      id: 'OC-2038',
      name: 'Sunita Verma',
      age: 44,
      gender: Gender.female,
      phone: '+91 98765 33333',
      address: 'Thane West, Mumbai',
      referringDoctor: 'Dr. Kulkarni (Lilavati)',
      cancerType: 'Ovarian Cancer',
      cancerStage: 'Stage IC (T1cN0M0)',
      ecog: 1,
      status: PatientStatus.vitals,
      appointmentTime: '11:00 AM',
      tokenNo: '03',
    ),
     Patient(
      id: 'OC-2045',
      name: 'Anil Gupta',
      age: 71,
      gender: Gender.male,
      phone: '+91 98765 44444',
      address: 'Mulund West, Mumbai',
      referringDoctor: 'Dr. Joshi (KEM)',
      cancerType: 'Colorectal Cancer',
      cancerStage: 'Stage II (T3N0M0)',
      ecog: 2,
      status: PatientStatus.waiting,
      appointmentTime: '11:30 AM',
      tokenNo: '04',
    ),
    Patient(
      id: 'OC-2052',
      name: 'Priya Nair',
      age: 38,
      gender: Gender.female,
      phone: '+91 98765 55555',
      address: 'Dadar, Mumbai',
      referringDoctor: 'Dr. Rao (Hinduja)',
      cancerType: 'Cervical Cancer',
      cancerStage: 'Stage IB2',
      ecog: 0,
      status: PatientStatus.done,
      appointmentTime: '09:00 AM',
      tokenNo: '05',
    ),
  ];

  static Map<String, int> get dashboardStats => {
        'total': 24,
        'completed': 11,
        'waiting': 8,
        'vitals': 3,
      };
}
