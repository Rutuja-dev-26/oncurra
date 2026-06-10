# 🧬 OncoCura — Flutter Clinical Management App

**Medixcel OncoCura** is a beautiful, production-ready Flutter application for oncology practices.  
Built with Material Design 3 and a custom deep-teal medical theme.

---

## 🗂️ Project Structure

```
lib/
├── main.dart                          # App entry point
├── theme/
│   └── app_theme.dart                 # Full Material 3 theme, colors, gradients, decorations
├── models/
│   └── models.dart                    # All data models + sample data
├── widgets/
│   └── common/
│       └── common_widgets.dart        # Reusable widgets (AppBar, Badges, Cards, Buttons)
└── screens/
    ├── auth/
    │   └── login_screen.dart          # Role selector + OTP login flow
    ├── dashboard/
    │   └── dashboard_screen.dart      # Role-specific dashboard + bottom nav
    ├── queue/
    │   └── patient_queue_screen.dart  # Live patient queue with status tabs
    ├── vitals/
    │   └── vitals_screen.dart         # Vitals recording with BSA auto-calc
    ├── consultation/
    │   └── consultation_screen.dart   # Full clinical consultation + voice-to-text
    ├── patient/
    │   └── patient_search_screen.dart # Search + 3-step registration flow
    └── record/
        └── patient_record_screen.dart # Unified patient record (collapsing header)
```

---

## 🎨 Design System

### Color Palette
| Token | Value | Usage |
|-------|-------|-------|
| Primary | `#006A6A` | Main brand, buttons, highlights |
| Primary Dark | `#004D4D` | App bars, headers |
| Accent | `#00BFA5` | Gradients, success actions |
| Accent Warm | `#FF6B6B` | Abnormal vitals, alerts |
| Background | `#F0F7F7` | Screen backgrounds |
| Surface | `#FFFFFF` | Cards, sheets |

### Typography
**Nunito** — Bold, rounded, readable at all sizes. 9 weights used across the app.

### UI Patterns
- **Gradient App Bars** — Deep teal hero with layered depth
- **Glassmorphism stat cards** on dashboard hero
- **Left-bordered vital cards** (green = normal, red = abnormal)
- **Animated tab indicators** with pill highlight
- **Collapsing SliverAppBar** on patient record

---

## 📱 Screens & Features

### 1. 🔐 Login Screen
- Role selector (Doctor / Nurse / Receptionist) with animated cards
- Mobile + OTP 2-step flow
- Branded gradient hero with decorative circles
- Security compliance note

### 2. 🏠 Dashboard
- Role-specific greeting + stats grid (glassmorphism)
- Quick Actions grid (role-aware)
- Today's OPD list with patient status badges
- Recent activity feed
- Material 3 bottom navigation bar

### 3. 📋 Patient Queue
- Summary bar (Total / Done / Waiting / Active / Vitals)
- Live search with filter chips
- 4-tab status filter (All / Waiting / Active / Done)
- Token-numbered queue cards
- Active consultation highlight with green border

### 4. 🩺 Vitals Recording
- Patient banner with ECOG badge
- 2-column grid of editable vital cards
- Color-coded: red for abnormal values
- Auto BSA calculation (Mosteller formula)
- ECOG Performance Status reference guide

### 5. 💊 Consultation Screen
- Live vitals mini-bar from nurse entry
- 5-tab workflow: History → Examination → Diagnosis → Rx → Notes
- Rich text editing in each section
- Prescription card list with drug details
- Voice-to-text widget with animated recording indicator
- Follow-up date picker
- Save confirmation dialog

### 6. 👤 Patient Record
- Collapsing SliverAppBar with patient hero
- 5 tabs: Overview / Visits / Vitals / Documents / Billing
- Scrollable visit history with prescriptions
- Vitals grid with normal/abnormal coloring
- Document list with upload button
- Billing summary with status indicators
- FAB to start new consultation

### 7. 🔍 Patient Search
- Live search with debounce
- Filter by name / ID / mobile
- Empty state with register prompt
- 3-step patient registration:
  - Step 1: Personal info (name, age, gender, address, phone)
  - Step 2: Clinical info (cancer type, stage)
  - Step 3: Appointment scheduling with slot picker

---

## 🚀 Setup & Run

### Prerequisites
- Flutter SDK ≥ 3.0.0
- Dart SDK ≥ 3.0.0
- Android Studio / VS Code with Flutter plugin

### Installation

```bash
# Clone the project
git clone <repo-url>
cd oncocura

# Install dependencies
flutter pub get

# Run on device/emulator
flutter run

# Build release APK
flutter build apk --release

# Build iOS
flutter build ipa --release
```

### Dependencies
```yaml
google_fonts: ^6.1.0      # Nunito typography
fl_chart: ^0.68.0         # Vitals trend charts (future)
flutter_animate: ^4.5.0   # Smooth animations
iconsax: ^0.0.8           # Medical-style icons
intl: ^0.19.0             # Date formatting
smooth_page_indicator      # Onboarding indicators
```

---

## 🔒 User Roles & Access

| Screen | Doctor | Nurse | Receptionist |
|--------|--------|-------|--------------|
| Dashboard | ✅ OPD-focused | ✅ Queue-focused | ✅ Appt-focused |
| Patient Queue | ✅ View + Consult | ✅ View + Vitals | ✅ View only |
| Vitals Recording | 👁️ View | ✅ Record | ❌ |
| Consultation | ✅ Full access | ❌ | ❌ |
| Patient Search | ✅ | ✅ | ✅ |
| Registration | ✅ | ✅ | ✅ |
| Patient Record | ✅ Full | ✅ Limited | ✅ Demographics |
| Billing | 👁️ | ❌ | ✅ Generate |

---

## 📋 Out of Scope (v1.0)
- Lab/diagnostic integrations
- Insurance/payer workflows  
- Telemedicine/video consultations
- Patient-facing app
- IPD workflow
- Treatment planning module

---

## 🏗️ Next Steps (v1.1+)
- [ ] Backend API integration (Node.js / Django)
- [ ] Push notifications for queue updates
- [ ] Offline mode with local SQLite
- [ ] Biometric authentication
- [ ] PDF prescription generation
- [ ] Vitals trend charts (fl_chart)
- [ ] Dark mode support

---

*OncoCura v1.0 · Medixcel · February 2026 · Confidential*
