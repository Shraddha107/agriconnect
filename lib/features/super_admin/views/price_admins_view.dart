import 'package:flutter/material.dart';
import '../super_admin_theme.dart';

class PriceAdminsView extends StatelessWidget {
  final bool loading;
  final String? municipalityName;
  final List<dynamic> invites;
  final VoidCallback onAddPressed;
  final VoidCallback onBack;

  const PriceAdminsView({
    super.key,
    required this.loading,
    required this.municipalityName,
    required this.invites,
    required this.onAddPressed,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: [
        buildSuperAdminHeader(
          eyebrow: 'ADMIN ACCESS',
          title: 'Price Admins',
          subtitle: 'Manage who can publish local prices',
          onBack: onBack,
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: onAddPressed,
          icon: const Icon(Icons.add_rounded, size: 20),
          label: const Text(
            'Add Price Admin',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: SuperAdminColors.primaryGreen,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(48),
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          (municipalityName ?? 'INVITATIONS').toUpperCase(),
          style: const TextStyle(
            color: SuperAdminColors.primaryGreen,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.7,
          ),
        ),
        const SizedBox(height: 10),
        if (loading)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (invites.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: SuperAdminColors.card,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              'No Price Admin invites.',
              style: TextStyle(color: SuperAdminColors.textMuted),
            ),
          )
        else
          ...invites.map((raw) {
            final inv = raw as Map<String, dynamic>;
            final name = (inv['full_name'] ?? '').toString();
            final email = (inv['email'] ?? '').toString();
            final muni = (inv['municipality_name'] ?? municipalityName ?? '').toString();
            final status = (inv['status'] ?? '').toString();

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: SuperAdminColors.card,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: SuperAdminColors.softGreenBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.person_outline_rounded,
                      color: SuperAdminColors.primaryGreen,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name.isNotEmpty ? name : email,
                          style: const TextStyle(
                            color: SuperAdminColors.textDark,
                            fontWeight: FontWeight.w700,
                            fontSize: 14.5,
                          ),
                        ),
                        if (muni.isNotEmpty || email.isNotEmpty)
                          Text(
                            [muni, email].where((s) => s.isNotEmpty).join(' · '),
                            style: const TextStyle(
                              color: SuperAdminColors.textMuted,
                              fontSize: 12.5,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (status.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: SuperAdminColors.softGreenBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        status,
                        style: const TextStyle(
                          color: SuperAdminColors.softGreenText,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            );
          }),
      ],
    );
  }
}