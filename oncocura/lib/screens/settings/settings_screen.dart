import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';
import '../../services/database_service.dart';
import '../auth/login_screen.dart';

class SettingsScreen extends StatelessWidget {
  final AppUser user;

  const SettingsScreen({super.key, required this.user});

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Logout',
            style: GoogleFonts.nunito(fontWeight: FontWeight.w900)),
        content: Text('Are you sure you want to log out?',
            style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('No',
                style: GoogleFonts.nunito(
                    color: AppTheme.textSecondary, fontWeight: FontWeight.w700)),
          ),
          TextButton(
            onPressed: () async {
              await DatabaseService().clearUser();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            child: Text('Yes, Logout',
                style: GoogleFonts.nunito(
                    color: AppTheme.error, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: AppTheme.primaryDark,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ProfileHeader(user: user),
            const SizedBox(height: 32),
            _SectionHeader(title: 'Account Settings'),
            const SizedBox(height: 12),
            _SettingTile(
              icon: Icons.person_outline_rounded,
              title: 'Personal Information',
              subtitle: 'Update your profile and contact details',
              onTap: () {},
            ),
            _SettingTile(
              icon: Icons.business_outlined,
              title: 'Clinic Profile',
              subtitle: 'Manage clinic information and hours',
              onTap: () {},
            ),
            _SettingTile(
              icon: Icons.security_outlined,
              title: 'Security',
              subtitle: 'Change password and 2FA settings',
              onTap: () {},
            ),
            const SizedBox(height: 24),
            _SectionHeader(title: 'Preferences'),
            const SizedBox(height: 12),
            _SettingTile(
              icon: Icons.notifications_outlined,
              title: 'Notifications',
              subtitle: 'Manage alert and reminder settings',
              onTap: () {},
            ),
            _SettingTile(
              icon: Icons.language_outlined,
              title: 'Language',
              subtitle: 'Change app language (English)',
              onTap: () {},
            ),
            const SizedBox(height: 24),
            _SectionHeader(title: 'Support'),
            const SizedBox(height: 12),
            _SettingTile(
              icon: Icons.help_outline_rounded,
              title: 'Help & Support',
              subtitle: 'FAQs and contact support',
              onTap: () {},
            ),
            _SettingTile(
              icon: Icons.info_outline_rounded,
              title: 'About OncoCura',
              subtitle: 'Version 1.0.0 (Build 124)',
              onTap: () {},
            ),
            const SizedBox(height: 32),
            _LogoutButton(onTap: () => _showLogoutDialog(context)),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final AppUser user;
  const _ProfileHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.cardDecoration,
      child: Row(
        children: [
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(
              color: AppTheme.primaryContainer,
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.primary.withOpacity(0.1), width: 2),
            ),
            child: Center(
              child: Text(
                user.role.icon,
                style: const TextStyle(fontSize: 32),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: GoogleFonts.nunito(
                    fontSize: 20, fontWeight: FontWeight.w900,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  user.role.label,
                  style: GoogleFonts.nunito(
                    fontSize: 14, fontWeight: FontWeight.w700,
                    color: AppTheme.primary,
                  ),
                ),
                Text(
                  user.clinic,
                  style: GoogleFonts.nunito(
                    fontSize: 12, color: AppTheme.textSecondary,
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

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: GoogleFonts.nunito(
        fontSize: 12, fontWeight: FontWeight.w800,
        color: AppTheme.textLight,
        letterSpacing: 1.2,
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: AppTheme.cardDecoration,
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: AppTheme.primaryContainer.withOpacity(0.5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppTheme.primary, size: 22),
        ),
        title: Text(
          title,
          style: GoogleFonts.nunito(
            fontSize: 15, fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.nunito(
            fontSize: 12, color: AppTheme.textSecondary,
          ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, color: AppTheme.textLight),
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  final VoidCallback onTap;
  const _LogoutButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppTheme.error.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.error.withOpacity(0.12)),
        ),
        child: Center(
          child: Text(
            'Logout Account',
            style: GoogleFonts.nunito(
              fontSize: 16, fontWeight: FontWeight.w800,
              color: AppTheme.error,
            ),
          ),
        ),
      ),
    );
  }
}
