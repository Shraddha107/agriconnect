import 'package:flutter/material.dart';

import '../super_admin_theme.dart';

class ApprovalsTab extends StatelessWidget {
  final bool loading;
  final String statusFilter;
  final String? approvedBannerName;
  final List<dynamic> accounts;
  final ValueChanged<String> onSelectFilter;
  final void Function(Map<String, dynamic> user, String decision) onReview;
  final VoidCallback onBack;

  const ApprovalsTab({
    super.key,
    required this.loading,
    required this.statusFilter,
    required this.approvedBannerName,
    required this.accounts,
    required this.onSelectFilter,
    required this.onReview,
    required this.onBack,
  });

  String _userName(Map<String, dynamic> u) {
    final first = (u['first_name'] ?? '').toString().trim();
    final last = (u['last_name'] ?? '').toString().trim();
    final full = '$first $last'.trim();
    return full.isNotEmpty
        ? full
        : (u['full_name'] ?? u['username'] ?? 'User #${u['id'] ?? ''}')
              .toString();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: [
        buildSuperAdminHeader(
          eyebrow: 'ACCOUNT REVIEW',
          title: 'Pending accounts',
          subtitle: 'Review user applications',
          onBack: onBack,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _pill('Pending', 'PENDING'),
            const SizedBox(width: 8),
            _pill('Approved', 'APPROVED'),
            const SizedBox(width: 8),
            _pill('Rejected', 'REJECTED'),
          ],
        ),
        const SizedBox(height: 16),
        if (approvedBannerName != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: SuperAdminColors.softGreenBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.check_rounded,
                  size: 18,
                  color: SuperAdminColors.softGreenText,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Account approved for $approvedBannerName.',
                    style: const TextStyle(
                      color: SuperAdminColors.softGreenText,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        Text(
          '${accounts.length} ${statusFilter.toLowerCase()}',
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
        else if (accounts.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: SuperAdminColors.card,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              'No ${statusFilter.toLowerCase()} accounts.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: SuperAdminColors.textMuted),
            ),
          )
        else
          ...accounts.map((raw) {
            final user = raw as Map<String, dynamic>;
            final name = _userName(user);
            final role = (user['role'] ?? '').toString();
            final muni = (user['municipality_name'] ?? '').toString();
            final status = (user['approval_status'] ?? statusFilter).toString();
            final isPending = status == 'PENDING';
            final meta = [role, muni].where((s) => s.isNotEmpty).join(' · ');

            return Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: SuperAdminColors.card,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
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
                              name,
                              style: const TextStyle(
                                color: SuperAdminColors.textDark,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (meta.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                meta,
                                style: const TextStyle(
                                  color: SuperAdminColors.textMuted,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isPending
                              ? SuperAdminColors.amberBg
                              : status == 'APPROVED'
                              ? SuperAdminColors.softGreenBg
                              : SuperAdminColors.redBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            color: isPending
                                ? SuperAdminColors.amberText
                                : status == 'APPROVED'
                                ? SuperAdminColors.softGreenText
                                : SuperAdminColors.redText,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (isPending) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => onReview(user, 'APPROVE'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: SuperAdminColors.primaryGreen,
                            foregroundColor: Colors.white,
                            minimumSize: const Size.fromHeight(46),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Approve',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => onReview(user, 'REJECT'),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: SuperAdminColors.card,
                            foregroundColor: SuperAdminColors.redText,
                            minimumSize: const Size.fromHeight(46),
                            side: const BorderSide(
                              color: SuperAdminColors.redBorder,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Reject',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: SuperAdminColors.blueBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: SuperAdminColors.blueText,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Approval allows the Shop Owner to publish stock availability.',
                            style: TextStyle(
                              color: SuperAdminColors.blueText,
                              fontSize: 12,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (status == 'APPROVED') ...[
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => onReview(user, 'SUSPEND'),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: SuperAdminColors.card,
                      foregroundColor: SuperAdminColors.redText,
                      minimumSize: const Size.fromHeight(46),
                      side: const BorderSide(color: SuperAdminColors.redBorder),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Suspend account',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 14),
              ],
            );
          }),
      ],
    );
  }

  Widget _pill(String label, String value) {
    final selected = statusFilter == value;
    return GestureDetector(
      onTap: () => onSelectFilter(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
          label,
          style: TextStyle(
            color: selected ? Colors.white : SuperAdminColors.textMuted,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
