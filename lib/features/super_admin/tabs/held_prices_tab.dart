import 'package:flutter/material.dart';
import '../super_admin_theme.dart';

class HeldPricesTab extends StatelessWidget {
  final bool loading;
  final List<dynamic> heldPrices;
  final Map<String, dynamic>? clearedPrice;
  final void Function(Map<String, dynamic> entry, String decision) onReview;
  final VoidCallback onClearBannerAndBack;

  const HeldPricesTab({
    super.key,
    required this.loading,
    required this.heldPrices,
    required this.clearedPrice,
    required this.onReview,
    required this.onClearBannerAndBack,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: [
        buildSuperAdminHeader(
          eyebrow: 'PRICE REVIEW',
          title: 'Held prices',
          subtitle: 'Review flagged changes before publishing',
          onBack: onClearBannerAndBack,
        ),
        const SizedBox(height: 16),
        if (clearedPrice != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: SuperAdminColors.softGreenBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_rounded,
                    size: 18, color: SuperAdminColors.softGreenText),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Held price approved at Rs. ${clearedPrice!['price'] ?? ''}.',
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
          _PriceEntryCard(entry: clearedPrice!, cleared: true, onReview: onReview),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: onClearBannerAndBack,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              backgroundColor: SuperAdminColors.card,
              side: const BorderSide(color: SuperAdminColors.borderLight),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: const Text(
              'Back to overview',
              style: TextStyle(
                color: SuperAdminColors.primaryGreen,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ] else ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: SuperAdminColors.amberBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Icon(Icons.warning_amber_rounded,
                    size: 18, color: SuperAdminColors.amberText),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Changes of more than 30% need confirmation.',
                    style: TextStyle(
                      color: SuperAdminColors.amberText,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (loading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (heldPrices.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: SuperAdminColors.card,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Text(
                'No held prices.',
                textAlign: TextAlign.center,
                style: TextStyle(color: SuperAdminColors.textMuted),
              ),
            )
          else
            ...heldPrices.map(
              (p) => _PriceEntryCard(
                entry: p as Map<String, dynamic>,
                cleared: false,
                onReview: onReview,
              ),
            ),
        ],
      ],
    );
  }
}

class _PriceEntryCard extends StatelessWidget {
  final Map<String, dynamic> entry;
  final bool cleared;
  final void Function(Map<String, dynamic> entry, String decision) onReview;

  const _PriceEntryCard({
    required this.entry,
    required this.cleared,
    required this.onReview,
  });

  @override
  Widget build(BuildContext context) {
    final cropEn = (entry['crop_name'] ?? entry['crop']?['name_en'] ?? '').toString();
    final cropNe = (entry['crop_name_ne'] ?? entry['crop']?['name_ne'] ?? '').toString();
    final title = [cropEn, cropNe].where((s) => s.isNotEmpty).join(' · ');

    final price = double.tryParse(entry['price']?.toString() ?? '');
    final prevPrice = double.tryParse(entry['previous_price']?.toString() ?? '');
    final pct = (price != null && prevPrice != null && prevPrice > 0)
        ? (((price - prevPrice) / prevPrice) * 100).round()
        : null;

    final enteredBy = (entry['entered_by_name'] ?? '').toString();
    final muni = (entry['municipality_name'] ?? '').toString();

    String priceText = '';
    if (prevPrice != null && price != null) {
      priceText = 'Rs. ${prevPrice.toStringAsFixed(0)} to Rs. ${price.toStringAsFixed(0)}';
    } else if (price != null) {
      priceText = 'Rs. ${price.toStringAsFixed(0)}';
    }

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
                  color: cleared
                      ? SuperAdminColors.softGreenBg
                      : SuperAdminColors.amberBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.trending_up_rounded,
                  color: cleared
                      ? SuperAdminColors.primaryGreen
                      : SuperAdminColors.amberText,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title.isNotEmpty ? title : 'Entry #${entry['id'] ?? ''}',
                      style: const TextStyle(
                        color: SuperAdminColors.textDark,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (priceText.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        priceText,
                        style: const TextStyle(
                          color: SuperAdminColors.textMuted,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                    if (enteredBy.isNotEmpty || muni.isNotEmpty)
                      Text(
                        [
                          if (enteredBy.isNotEmpty) 'Entered by $enteredBy',
                          if (muni.isNotEmpty) muni,
                        ].join(' · '),
                        style: const TextStyle(
                          color: SuperAdminColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: cleared
                      ? SuperAdminColors.softGreenBg
                      : SuperAdminColors.amberBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  cleared ? 'Cleared' : (entry['status'] ?? 'HELD').toString(),
                  style: TextStyle(
                    color: cleared
                        ? SuperAdminColors.softGreenText
                        : SuperAdminColors.amberText,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (pct != null) ...[
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Change from last published price',
                style: TextStyle(color: SuperAdminColors.textMuted, fontSize: 13),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: SuperAdminColors.redBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${pct >= 0 ? '+' : ''}$pct%',
                  style: const TextStyle(
                    color: SuperAdminColors.redText,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
        if (!cleared) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => onReview(entry, 'PUBLISHED'),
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
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => onReview(entry, 'REJECTED'),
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
                    'Reject',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 16),
      ],
    );
  }
}