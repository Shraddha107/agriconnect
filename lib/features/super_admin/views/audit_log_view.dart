import 'package:flutter/material.dart';
import '../super_admin_theme.dart';

class AuditLogView extends StatelessWidget {
  final bool loading;
  final String? municipalityName;
  final String filter;
  final List<dynamic> logs;
  final ValueChanged<String> onSelectFilter;
  final VoidCallback onBack;

  const AuditLogView({
    super.key,
    required this.loading,
    required this.municipalityName,
    required this.filter,
    required this.logs,
    required this.onSelectFilter,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    const filters = ['All', 'Prices', 'Accounts', 'Stock'];
    final filtered = logs.where((raw) {
      if (filter == 'All') return true;
      final log = raw as Map<String, dynamic>;
      final target = (log['target_type'] ?? '').toString().toLowerCase();
      if (filter == 'Prices') return target.contains('price');
      if (filter == 'Accounts') {
        return target.contains('user') || target.contains('invite');
      }
      if (filter == 'Stock') return target.contains('stock');
      return true;
    }).toList();

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: [
        buildSuperAdminHeader(
          eyebrow: 'ADMIN OVERSIGHT',
          title: 'Audit log',
          subtitle: municipalityName != null
              ? 'A record of activity in $municipalityName'
              : 'A record of activity',
          onBack: onBack,
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: filters.map((f) {
              final selected = filter == f;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => onSelectFilter(f),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: selected
                          ? SuperAdminColors.darkGreenPill
                          : SuperAdminColors.card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected
                            ? SuperAdminColors.darkGreenPill
                            : SuperAdminColors.borderLight,
                      ),
                    ),
                    child: Text(
                      f,
                      style: TextStyle(
                        color: selected ? Colors.white : SuperAdminColors.textMuted,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'RECENT ACTIVITY',
          style: TextStyle(
            color: SuperAdminColors.primaryGreen,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.7,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: SuperAdminColors.card,
            borderRadius: BorderRadius.circular(18),
          ),
          child: loading
              ? const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(child: CircularProgressIndicator()),
                )
              : filtered.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'No log entries.',
                        style: TextStyle(color: SuperAdminColors.textMuted),
                      ),
                    )
                  : Column(
                      children: filtered.asMap().entries.map((e) {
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