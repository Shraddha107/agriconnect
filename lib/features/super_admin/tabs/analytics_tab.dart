import 'package:flutter/material.dart';
import '../super_admin_theme.dart';

class AnalyticsTab extends StatelessWidget {
  final String? municipalityName;
  final Map<String, dynamic> overview;
  final int heldCount;
  final int inviteCount;
  final int auditCount;

  const AnalyticsTab({
    super.key,
    required this.municipalityName,
    required this.overview,
    required this.heldCount,
    required this.inviteCount,
    required this.auditCount,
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

    final rows = [
      ('Farmers', '$farmers'),
      ('Shops', '$shops'),
      ('Prices updated', '$activePriceAdmins'),
      ('Held prices', '$held'),
      ('Price admin invites', '$inviteCount'),
      ('Audit log entries', '$auditCount'),
    ];

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: [
        buildSuperAdminHeader(
          eyebrow: 'MUNICIPALITY INSIGHTS',
          title: 'Analytics',
          subtitle: municipalityName ?? 'Live backend summary',
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: SuperAdminColors.card,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: rows.asMap().entries.map((e) {
              final idx = e.key;
              final (label, val) = e.value;
              return Column(
                children: [
                  if (idx > 0)
                    const Divider(height: 20, color: SuperAdminColors.borderLight),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          color: SuperAdminColors.textMuted,
                          fontSize: 13.5,
                        ),
                      ),
                      Text(
                        val,
                        style: const TextStyle(
                          color: SuperAdminColors.textDark,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}