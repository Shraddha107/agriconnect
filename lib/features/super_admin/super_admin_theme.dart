import 'package:flutter/material.dart';

class SuperAdminColors {
  static const Color bg = Color(0xFFF5F7F4);
  static const Color card = Color(0xFFFFFFFF);
  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color darkGreenPill = Color(0xFF1B3B28);
  static const Color softGreenBg = Color(0xFFE3F1E5);
  static const Color softGreenText = Color(0xFF236627);
  static const Color backBtnBg = Color(0xFFE9EEEA);
  static const Color textDark = Color(0xFF141E17);
  static const Color textMuted = Color(0xFF6B7770);
  static const Color borderLight = Color(0xFFE4EAE5);

  static const Color amberBg = Color(0xFFFEF3C7);
  static const Color amberText = Color(0xFFB45309);

  static const Color blueBg = Color(0xFFE7F0FD);
  static const Color blueText = Color(0xFF1D4ED8);

  static const Color redText = Color(0xFFB91C1C);
  static const Color redBg = Color(0xFFFEE2E2);
  static const Color redBorder = Color(0xFFDC2626);
}

Widget buildSuperAdminHeader({
  required String eyebrow,
  required String title,
  required String subtitle,
  VoidCallback? onBack,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            eyebrow.toUpperCase(),
            style: const TextStyle(
              color: SuperAdminColors.primaryGreen,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: SuperAdminColors.softGreenBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Super Admin',
              style: TextStyle(
                color: SuperAdminColors.softGreenText,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 10),
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (onBack != null) ...[
            InkWell(
              onTap: onBack,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: SuperAdminColors.backBtnBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  size: 18,
                  color: SuperAdminColors.textDark,
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: SuperAdminColors.textDark,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: SuperAdminColors.textMuted,
                    fontSize: 13.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ],
  );
}

String formatAuditAction(String rawAction) {
  final cleaned = rawAction.trim().toUpperCase();
  const labels = {
    'PRICE_ADMIN_INVITED': 'Price Admin invited',
    'HELD_PRICE_APPROVED': 'Held price approved',
    'HELD_PRICE_REJECTED': 'Held price rejected',
    'ACCOUNT_APPROVED': 'Account approved',
    'ACCOUNT_REJECTED': 'Account rejected',
    'ACCOUNT_SUSPENDED': 'Account suspended',
    'SEEDED_TEST_DATA': 'Seeded test data',
  };
  if (labels.containsKey(cleaned)) return labels[cleaned]!;
  if (cleaned.isEmpty) return 'Activity';

  final words = cleaned.replaceAll('_', ' ').toLowerCase().split(' ');
  words[0] = words[0][0].toUpperCase() + words[0].substring(1);
  return words.join(' ');
}

String _formatActorRole(String rawRole) {
  switch (rawRole.trim().toUpperCase()) {
    case 'SUPER_ADMIN':
      return 'Super Admin';
    case 'PRICE_ADMIN':
      return 'Price Admin';
    case 'SHOP_OWNER':
      return 'Shop Owner';
    case 'FARMER':
      return 'Farmer';
    default:
      if (rawRole.trim().isEmpty) return '';
      final words = rawRole.replaceAll('_', ' ').toLowerCase().split(' ');
      return words
          .where((w) => w.isNotEmpty)
          .map((w) => w[0].toUpperCase() + w.substring(1))
          .join(' ');
  }
}

String _formatAuditTimestamp(String raw) {
  if (raw.trim().isEmpty) return '';
  final dt = DateTime.tryParse(raw)?.toLocal();
  if (dt == null) return '';

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final logDay = DateTime(dt.year, dt.month, dt.day);
  final diffDays = today.difference(logDay).inDays;

  final hh = dt.hour.toString().padLeft(2, '0');
  final mm = dt.minute.toString().padLeft(2, '0');
  final time = '$hh:$mm';

  if (diffDays == 0) return 'Today, $time';
  if (diffDays == 1) return 'Yesterday, $time';

  const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final dayName = weekdays[dt.weekday - 1];
  final monthName = months[dt.month - 1];
  return '$dayName, ${dt.day} $monthName · $time';
}

Widget buildAuditLogTile(Map<String, dynamic> log) {
  final rawAction = (log['action'] ?? '').toString();
  final action = formatAuditAction(rawAction);
  final details = (log['details'] ?? '').toString().trim();
  final actorRole = _formatActorRole((log['actor_role'] ?? '').toString());
  final actorName = (log['actor_name'] ?? '').toString().trim();
  final targetType = (log['target_type'] ?? '').toString().toLowerCase();
  final timestamp = _formatAuditTimestamp((log['created_at'] ?? '').toString());

  IconData icon = Icons.trending_up_rounded;
  Color bg = SuperAdminColors.softGreenBg;
  Color fg = SuperAdminColors.primaryGreen;

  final upperAction = rawAction.toUpperCase();
  if (upperAction.contains('SUSPEND') || upperAction.contains('REJECT')) {
    icon = Icons.block_rounded;
    bg = SuperAdminColors.redBg;
    fg = SuperAdminColors.redText;
  } else if (upperAction.contains('HELD') || upperAction.contains('REVIEW')) {
    icon = Icons.warning_amber_rounded;
    bg = SuperAdminColors.amberBg;
    fg = SuperAdminColors.amberText;
  } else if (upperAction.contains('INVITE')) {
    icon = Icons.assignment_ind_outlined;
    bg = SuperAdminColors.blueBg;
    fg = SuperAdminColors.blueText;
  } else if (targetType.contains('user')) {
    icon = Icons.person_outline_rounded;
    bg = SuperAdminColors.blueBg;
    fg = SuperAdminColors.blueText;
  }

  final who = actorRole.isNotEmpty ? actorRole : actorName;
  final metaLine = [timestamp, who].where((s) => s.isNotEmpty).join(' · ');

  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 19, color: fg),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                action.isNotEmpty ? action : 'Log #${log['id'] ?? ''}',
                style: const TextStyle(
                  color: SuperAdminColors.textDark,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (metaLine.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  metaLine,
                  style: const TextStyle(
                    color: SuperAdminColors.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              if (details.isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(
                  details,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: SuperAdminColors.textMuted,
                    fontSize: 11.5,
                    height: 1.3,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}