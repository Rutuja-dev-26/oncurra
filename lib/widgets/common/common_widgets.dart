import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';

// ─── Gradient App Bar ──────────────────────────────────────────────────────────

class GradientAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  final bool showBack;
  final Widget? leading;

  const GradientAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.showBack = false,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppTheme.heroGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Color(0x40004D4D),
            blurRadius: 20,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 16, 16),
          child: Row(
            children: [
              if (showBack)
                IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: Colors.white, size: 16),
                  ),
                  onPressed: () => Navigator.pop(context),
                )
              else
                const SizedBox(width: 8),
              if (leading != null) leading!,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (subtitle != null)
                      Text(
                        subtitle!.toUpperCase(),
                        style: GoogleFonts.nunito(
                          fontSize: 10, fontWeight: FontWeight.w700,
                          color: Colors.white.withOpacity(0.65),
                          letterSpacing: 1.2,
                        ),
                      ),
                    Text(
                      title,
                      style: GoogleFonts.nunito(
                        fontSize: 20, fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              ...?actions,
            ],
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(90);
}

// ─── Status Badge ──────────────────────────────────────────────────────────────

class StatusBadge extends StatelessWidget {
  final PatientStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final config = _config;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: config['bg'] as Color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6, height: 6,
            decoration: BoxDecoration(
              color: config['dot'] as Color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: GoogleFonts.nunito(
              fontSize: 10, fontWeight: FontWeight.w800,
              color: config['text'] as Color,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Map<String, Color> get _config {
    switch (status) {
      case PatientStatus.waiting:
        return {'bg': const Color(0xFFFFF8E1), 'dot': const Color(0xFFF9A825), 'text': const Color(0xFFF57F17)};
      case PatientStatus.vitals:
        return {'bg': const Color(0xFFE3F2FD), 'dot': const Color(0xFF1E88E5), 'text': const Color(0xFF1565C0)};
      case PatientStatus.inConsultation:
        return {'bg': const Color(0xFFE8F5E9), 'dot': const Color(0xFF43A047), 'text': const Color(0xFF2E7D32)};
      case PatientStatus.done:
        return {'bg': const Color(0xFFF5F5F5), 'dot': const Color(0xFF9E9E9E), 'text': const Color(0xFF757575)};
    }
  }
}

// ─── Role Badge ────────────────────────────────────────────────────────────────

class RoleBadge extends StatelessWidget {
  final UserRole role;

  const RoleBadge({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    final Color color = role == UserRole.doctor
        ? AppTheme.doctorColor
        : role == UserRole.nurse
            ? AppTheme.nurseColor
            : AppTheme.receptionColor;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7, height: 7,
            decoration: BoxDecoration(
              color: AppTheme.success,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: AppTheme.success.withOpacity(0.5), blurRadius: 4)],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '${role.icon} ${role.label} · Active',
            style: GoogleFonts.nunito(
              fontSize: 12, fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Patient Avatar ────────────────────────────────────────────────────────────

class PatientAvatar extends StatelessWidget {
  final Patient patient;
  final double size;

  const PatientAvatar({super.key, required this.patient, this.size = 48});

  @override
  Widget build(BuildContext context) {
    final color = patient.gender == Gender.female
        ? const Color(0xFFFCE4EC)
        : const Color(0xFFE3F2FD);
    final textColor = patient.gender == Gender.female
        ? const Color(0xFFAD1457)
        : const Color(0xFF1565C0);

    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(size * 0.3),
        border: Border.all(color: textColor.withOpacity(0.2), width: 1.5),
      ),
      alignment: Alignment.center,
      child: Text(
        patient.initials,
        style: GoogleFonts.nunito(
          fontSize: size * 0.35,
          fontWeight: FontWeight.w900,
          color: textColor,
        ),
      ),
    );
  }
}

// ─── Patient List Tile ─────────────────────────────────────────────────────────

class PatientListTile extends StatelessWidget {
  final Patient patient;
  final VoidCallback? onTap;
  final bool showToken;

  const PatientListTile({
    super.key,
    required this.patient,
    this.onTap,
    this.showToken = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: patient.status == PatientStatus.inConsultation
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
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            if (showToken)
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: patient.status == PatientStatus.inConsultation
                      ? AppTheme.primary
                      : AppTheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  '#${patient.tokenNo}',
                  style: GoogleFonts.nunito(
                    fontSize: 12, fontWeight: FontWeight.w900,
                    color: patient.status == PatientStatus.inConsultation
                        ? Colors.white
                        : AppTheme.primary,
                  ),
                ),
              )
            else
              PatientAvatar(patient: patient, size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          patient.name,
                          style: GoogleFonts.nunito(
                            fontSize: 14, fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      StatusBadge(status: patient.status),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${patient.age}y · ${patient.genderLabel} · ${patient.cancerType}',
                    style: GoogleFonts.nunito(
                      fontSize: 12, color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(Icons.access_time_rounded,
                          size: 12, color: AppTheme.textLight),
                      const SizedBox(width: 4),
                      Text(
                        patient.appointmentTime,
                        style: GoogleFonts.nunito(
                          fontSize: 11, color: AppTheme.textLight,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (patient.latestVitals != null) ...[
                        const SizedBox(width: 10),
                        Icon(Icons.check_circle_rounded,
                            size: 12, color: AppTheme.success),
                        const SizedBox(width: 3),
                        Text('Vitals Done',
                            style: GoogleFonts.nunito(
                              fontSize: 11, color: AppTheme.success,
                              fontWeight: FontWeight.w700,
                            )),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: AppTheme.primaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.chevron_right_rounded,
                  color: AppTheme.primary, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Section Header ────────────────────────────────────────────────────────────

class SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.action,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 4, 0, 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title.toUpperCase(),
              style: GoogleFonts.nunito(
                fontSize: 11, fontWeight: FontWeight.w800,
                color: AppTheme.textSecondary, letterSpacing: 1.2,
              ),
            ),
          ),
          if (action != null)
            GestureDetector(
              onTap: onAction,
              child: Text(
                action!,
                style: GoogleFonts.nunito(
                  fontSize: 12, fontWeight: FontWeight.w800,
                  color: AppTheme.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Gradient Button ──────────────────────────────────────────────────────────

class GradientButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final String? icon;
  final double? width;
  final double? height;
  final bool isLoading;

  const GradientButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.width,
    this.height,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onPressed,
      child: Container(
        width: width ?? double.infinity,
        height: height,
        padding: height == null
            ? const EdgeInsets.symmetric(vertical: 16, horizontal: 24)
            : const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppTheme.primary, AppTheme.accent],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withOpacity(0.4),
              blurRadius: 20, offset: const Offset(0, 6),
            ),
          ],
        ),
        child: isLoading
            ? const Center(
                child: SizedBox(
                  width: 20, height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.nunito(
                      fontSize: 16, fontWeight: FontWeight.w800,
                      color: Colors.white, letterSpacing: 0.3,
                    ),
                  ),
                  if (icon != null) ...[
                    const SizedBox(width: 8),
                    Text(icon!, style: const TextStyle(fontSize: 16)),
                  ],
                ],
              ),
      ),
    );
  }
}
// ─── Vital Mini Card ──────────────────────────────────────────────────────────


class VitalMiniCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final bool isNormal;

  const VitalMiniCard({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    this.isNormal = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withOpacity(0.06),
            blurRadius: 8, offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(label,
              style: GoogleFonts.nunito(
                fontSize: 10, color: AppTheme.textLight,
                fontWeight: FontWeight.w700,
              )),
          const SizedBox(height: 2),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: GoogleFonts.nunito(
                    fontSize: 14, fontWeight: FontWeight.w900,
                    color: isNormal ? AppTheme.textPrimary : AppTheme.accentWarm,
                  ),
                ),
                TextSpan(
                  text: unit,
                  style: GoogleFonts.nunito(
                    fontSize: 9, color: AppTheme.textLight,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Info Row ─────────────────────────────────────────────────────────────────

class InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool last;

  const InfoRow({
    super.key,
    required this.label,
    required this.value,
    this.last = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(label,
                    style: GoogleFonts.nunito(
                      fontSize: 12, color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w600,
                    )),
              ),
              Expanded(
                flex: 3,
                child: Text(value,
                    textAlign: TextAlign.right,
                    style: GoogleFonts.nunito(
                      fontSize: 13, color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w700,
                    )),
              ),
            ],
          ),
        ),
        if (!last)
          const Divider(color: AppTheme.divider, height: 1, thickness: 1),
      ],
    );
  }
}
