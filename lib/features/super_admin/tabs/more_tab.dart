import 'package:flutter/material.dart';
import '../super_admin_theme.dart';

class MoreTab extends StatelessWidget {
  final VoidCallback onOpenPriceAdmins;
  final VoidCallback onOpenAuditLog;
  final VoidCallback onLogout;

  const MoreTab({
    super.key,
    required this.onOpenPriceAdmins,
    required this.onOpenAuditLog,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: [
        buildSuperAdminHeader(
          eyebrow: 'SUPER ADMIN CONSOLE',
          title: 'More',
          subtitle: 'Administration and account settings',
        ),
        const SizedBox(height: 18),
        Container(
          decoration: BoxDecoration(
            color: SuperAdminColors.card,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              ListTile(
                onTap: onOpenPriceAdmins,
                leading: _iconBox(Icons.manage_accounts_outlined,
                    SuperAdminColors.softGreenBg, SuperAdminColors.primaryGreen),
                title: const Text('Price Admins',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                subtitle: const Text('Invite or view Price Admins',
                    style: TextStyle(color: SuperAdminColors.textMuted, fontSize: 12.5)),
                trailing: const Icon(Icons.chevron_right_rounded,
                    color: SuperAdminColors.textMuted),
              ),
              const Divider(height: 1, color: SuperAdminColors.borderLight),
              ListTile(
                onTap: onOpenAuditLog,
                leading: _iconBox(Icons.history_rounded,
                    SuperAdminColors.blueBg, SuperAdminColors.blueText),
                title: const Text('Audit log',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                subtitle: const Text('View recorded activity',
                    style: TextStyle(color: SuperAdminColors.textMuted, fontSize: 12.5)),
                trailing: const Icon(Icons.chevron_right_rounded,
                    color: SuperAdminColors.textMuted),
              ),
              const Divider(height: 1, color: SuperAdminColors.borderLight),
              ListTile(
                onTap: onLogout,
                leading: _iconBox(Icons.logout_rounded,
                    SuperAdminColors.backBtnBg, SuperAdminColors.textDark),
                title: const Text('Log out',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                subtitle: const Text('Return to the sign-in screen',
                    style: TextStyle(color: SuperAdminColors.textMuted, fontSize: 12.5)),
                trailing: const Icon(Icons.chevron_right_rounded,
                    color: SuperAdminColors.textMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _iconBox(IconData icon, Color bg, Color fg) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Icon(icon, color: fg, size: 20),
    );
  }
}