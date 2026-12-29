import 'package:flutter/material.dart';
import '../super_admin_theme.dart';

class OverviewTab extends StatelessWidget {
  final bool loading;
  final String? municipalityName;
  final Map<String, dynamic> overview;
  final int heldCount;
  final List<dynamic> recentLogs;
  final VoidCallback onOpenApprovals;
  final VoidCallback onOpenHeldPrices;
  final VoidCallback onOpenPriceAdmins;
  final VoidCallback onOpenAuditLog;

  const OverviewTab({
    super.key,
    required this.loading,
    required this.municipalityName,
    required this.overview,
    required this.heldCount,
    required this.recentLogs,
    required this.onOpenApprovals,
    required this.onOpenHeldPrices,
    required this.onOpenPriceAdmins,
    required this.onOpenAuditLog,
  });

  int _stat(List<String> keys, {int fallback = 0}) {
    for (final k in keys) {
      final v = overview[k];
      if (v is int) return v;
      if (v != null) {
        final parsed = int.tryParse(v.toString());
        if (parsed != null) return parsed;
      }
    }
    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    final farmers = _stat(['farmers_count', 'farmers']);
    final shops = _stat(['approved_shops_count', 'shops_count', 'shops']);
    final activePriceAdmins = _stat([
      'active_price_admins_count',
      'prices_updated_this_week',
      'published_prices_count',
      'prices_count',
    ]);
    final held = _stat(['held_prices_count', 'held_count'], fallback: heldCount);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: [
        buildSuperAdminHeader(
          eyebrow: 'SUPER ADMIN CONSOLE',
          title: 'Good morning',
          subtitle: municipalityName != null
              ? '$municipalityName administration'
              : 'Administration',
        ),
        if (municipalityName != null) ...[
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: SuperAdminColors.darkGreenPill,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  municipalityName!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 20),
        const Text(
          'At a glance',
          style: TextStyle(
            color: SuperAdminColors.textDark,
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.person_outline_rounded,
                iconBg: SuperAdminColors.softGreenBg,
                iconColor: SuperAdminColors.primaryGreen,
                value: '$farmers',
                label: 'Farmers',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.storefront_outlined,
                iconBg: SuperAdminColors.blueBg,
                iconColor: SuperAdminColors.blueText,
                value: '$shops',
                label: 'Shops',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.admin_panel_settings_outlined,
                iconBg: SuperAdminColors.softGreenBg,
                iconColor: SuperAdminColors.primaryGreen,
                value: '$activePriceAdmins',
                label: 'Active Price Admins',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.warning_amber_rounded,
                iconBg: SuperAdminColors.amberBg,
                iconColor: SuperAdminColors.amberText,
                value: '$held',
                label: 'Held price',
                onTap: onOpenHeldPrices,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        const Text(
          'Quick actions',
          style: TextStyle(
            color: SuperAdminColors.textDark,
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _QuickAction(
                icon: Icons.assignment_ind_outlined,
                iconBg: SuperAdminColors.blueBg,
                iconColor: SuperAdminColors.blueText,
                label: 'Pending\naccounts',
                onTap: onOpenApprovals,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickAction(
                icon: Icons.warning_amber_rounded,
                iconBg: SuperAdminColors.amberBg,
                iconColor: SuperAdminColors.amberText,
                label: 'Held\nprices',
                onTap: onOpenHeldPrices,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickAction(
                icon: Icons.manage_accounts_outlined,
                iconBg: SuperAdminColors.softGreenBg,
                iconColor: SuperAdminColors.primaryGreen,
                label: 'Price\nAdmins',
                onTap: onOpenPriceAdmins,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickAction(
                icon: Icons.history_rounded,
                iconBg: SuperAdminColors.backBtnBg,
                iconColor: SuperAdminColors.textDark,
                label: 'Audit\nlog',
                onTap: onOpenAuditLog,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent activity',
              style: TextStyle(
                color: SuperAdminColors.textDark,
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            GestureDetector(
              onTap: onOpenAuditLog,
              child: const Text(
                'Audit log',
                style: TextStyle(
                  color: SuperAdminColors.primaryGreen,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: SuperAdminColors.card,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: loading
              ? const Padding(
                  padding: EdgeInsets.all(18),
                  child: Center(child: CircularProgressIndicator()),
                )
              : recentLogs.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(18),
                      child: Text(
                        'No activity recorded yet.',
                        style: TextStyle(color: SuperAdminColors.textMuted, fontSize: 13),
                      ),
                    )
                  : Column(
                      children: recentLogs.take(3).toList().asMap().entries.map((e) {
                        final idx = e.key;
                        final log = e.value as Map<String, dynamic>;
                        return Column(
                          children: [
                            if (idx > 0)
                              const Divider(height: 1, color: SuperAdminColors.borderLight),
                            buildAuditLogTile(log),
                          ],
                        );
                      }).toList(),
                    ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String value;
  final String label;
  final VoidCallback? onTap;

  const _StatCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.value,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: SuperAdminColors.card,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 18, color: iconColor),
                ),
                const SizedBox(width: 12),
                Text(
                  value,
                  style: const TextStyle(
                    color: SuperAdminColors.textDark,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: SuperAdminColors.textMuted,
                fontSize: 12.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        decoration: BoxDecoration(
          color: SuperAdminColors.card,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: SuperAdminColors.textDark,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}