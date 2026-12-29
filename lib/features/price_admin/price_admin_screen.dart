import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../screens/login_screen.dart';
import '../../services/api_service.dart';

enum _BannerState { none, published, held }

class PriceAdminScreen extends StatefulWidget {
  const PriceAdminScreen({super.key});

  @override
  State<PriceAdminScreen> createState() => _PriceAdminScreenState();
}

class _PriceAdminScreenState extends State<PriceAdminScreen> {
  static const _bg = Color(0xFFF4F7F3);
  static const _ink = Color(0xFF14291E);
  static const _muted = Color(0xFF63736A);
  static const _green = Color(0xFF2E7D32);
  static const _greenBg = Color(0xFFE6F2E6);
  static const _amberBg = Color(0xFFFFF1D6);
  static const _amberInk = Color(0xFF8A5A00);
  static const _border = Color(0xFFE2E8E3);

  bool _loading = true;
  String? _error;
  List<dynamic> _crops = [];
  _BannerState _banner = _BannerState.none;
  String _bannerMessage = '';

  @override
  void initState() {
    super.initState();
    _loadCrops();
  }

  Future<void> _loadCrops() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final crops = await ApiService.instance.getPriceAdminCrops();
      if (!mounted) return;
      setState(() {
        _crops = crops;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  void _logout() {
    ApiService.instance.logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  String _formatRs(dynamic value) {
    final numVal = num.tryParse('$value') ?? 0;
    final intVal = numVal.round();
    final s = intVal.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return 'Rs. $buf';
  }

  num _currentPrice(Map<String, dynamic> crop) {
    return num.tryParse(
          '${crop['current_price'] ?? crop['price_per_quintal'] ?? crop['latest_price'] ?? 0}',
        ) ??
        0;
  }

  InputDecoration _fieldDecoration() {
    return InputDecoration(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _green, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _green, width: 1.6),
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: _ink,
        ),
      ),
    );
  }

  void _openEditSheet(Map<String, dynamic> crop) {
    final name = '${crop['name'] ?? crop['name_en'] ?? 'Crop'}';
    final nameNe = '${crop['name_ne'] ?? crop['nepali_name'] ?? ''}';
    final current = _currentPrice(crop);
    final nameCtrl = TextEditingController(text: name);
    final neCtrl = TextEditingController(text: nameNe);
    final priceCtrl = TextEditingController(
      text: current > 0 ? current.round().toString() : '',
    );
    bool submitting = false;
    String? sheetError;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                20,
                12,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD0D7D2),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Edit $name',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: _ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    current > 0
                        ? 'Current price: ${_formatRs(current)} per quintal'
                        : 'No price yet',
                    style: const TextStyle(fontSize: 13, color: _muted),
                  ),
                  _fieldLabel('Crop name'),
                  TextField(
                    controller: nameCtrl,
                    decoration: _fieldDecoration(),
                  ),
                  _fieldLabel('Nepali name (optional)'),
                  TextField(controller: neCtrl, decoration: _fieldDecoration()),
                  _fieldLabel('New price · Rs. per quintal'),
                  TextField(
                    controller: priceCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: _fieldDecoration(),
                  ),
                  if (sheetError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      sheetError!,
                      style: const TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _green,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: submitting
                          ? null
                          : () async {
                              final newName = nameCtrl.text.trim();
                              final newNe = neCtrl.text.trim();
                              final priceText = priceCtrl.text.trim();
                              final parsed = num.tryParse(priceText);

                              if (newName.isEmpty) {
                                setSheetState(() {
                                  sheetError = 'Crop name cannot be empty.';
                                });
                                return;
                              }
                              if (priceText.isNotEmpty &&
                                  (parsed == null || parsed <= 0)) {
                                setSheetState(() {
                                  sheetError =
                                      'Enter a valid price greater than 0.';
                                });
                                return;
                              }
                              final nameChanged =
                                  newName != name || newNe != nameNe;
                              final priceChanged =
                                  parsed != null && parsed != current;
                              if (!nameChanged && !priceChanged) {
                                setSheetState(() {
                                  sheetError = 'Nothing has changed.';
                                });
                                return;
                              }

                              setSheetState(() {
                                submitting = true;
                                sheetError = null;
                              });
                              try {
                                final cropId = crop['id'] as int;
                                if (nameChanged) {
                                  await ApiService.instance.updateCrop(
                                    cropId: cropId,
                                    name: newName,
                                    nepaliName: newNe,
                                  );
                                }
                                Map<String, dynamic>? result;
                                if (priceChanged) {
                                  result = await ApiService.instance
                                      .submitCropPrice(
                                        cropId: cropId,
                                        pricePerQuintal: parsed!,
                                      );
                                }
                                if (!ctx.mounted) return;
                                Navigator.pop(ctx);

                                await _loadCrops();
                                if (!mounted) return;
                                final isHeld =
                                    result != null &&
                                    '${result['status'] ?? ''}'.toUpperCase() ==
                                        'HELD';
                                setState(() {
                                  _banner = isHeld
                                      ? _BannerState.held
                                      : _BannerState.published;
                                  _bannerMessage = isHeld
                                      ? 'Held for confirmation: more than 30% different from the last price'
                                      : (priceChanged
                                            ? 'Price published'
                                            : 'Crop updated');
                                });
                              } catch (e) {
                                setSheetState(() {
                                  submitting = false;
                                  sheetError = e.toString().replaceFirst(
                                    'Exception: ',
                                    '',
                                  );
                                });
                              }
                            },
                      child: submitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Save',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 46,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _green,
                        side: const BorderSide(color: _border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: submitting ? null : () => Navigator.pop(ctx),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openAddSheet() {
    final nameCtrl = TextEditingController();
    final neCtrl = TextEditingController();
    bool submitting = false;
    String? sheetError;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                20,
                12,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD0D7D2),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Add crop',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: _ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'After adding it, tap Edit to set its first price.',
                    style: TextStyle(fontSize: 13, color: _muted),
                  ),
                  _fieldLabel('Crop name'),
                  TextField(
                    controller: nameCtrl,
                    decoration: _fieldDecoration(),
                  ),
                  _fieldLabel('Nepali name (optional)'),
                  TextField(controller: neCtrl, decoration: _fieldDecoration()),
                  if (sheetError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      sheetError!,
                      style: const TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _green,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: submitting
                          ? null
                          : () async {
                              final newName = nameCtrl.text.trim();
                              if (newName.isEmpty) {
                                setSheetState(() {
                                  sheetError = 'Enter a crop name.';
                                });
                                return;
                              }
                              setSheetState(() {
                                submitting = true;
                                sheetError = null;
                              });
                              try {
                                await ApiService.instance.createCrop(
                                  name: newName,
                                  nepaliName: neCtrl.text.trim(),
                                );
                                if (!ctx.mounted) return;
                                Navigator.pop(ctx);
                                await _loadCrops();
                                if (!mounted) return;
                                setState(() {
                                  _banner = _BannerState.published;
                                  _bannerMessage = 'Crop added';
                                });
                              } catch (e) {
                                setSheetState(() {
                                  submitting = false;
                                  sheetError = e.toString().replaceFirst(
                                    'Exception: ',
                                    '',
                                  );
                                });
                              }
                            },
                      child: submitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Add crop',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 46,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _green,
                        side: const BorderSide(color: _border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: submitting ? null : () => Navigator.pop(ctx),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildBanner() {
    if (_banner == _BannerState.none) return const SizedBox.shrink();
    final isHeld = _banner == _BannerState.held;
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isHeld ? _amberBg : _greenBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            isHeld ? Icons.warning_amber_rounded : Icons.check_rounded,
            size: 18,
            color: isHeld ? _amberInk : _green,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _bannerMessage,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: isHeld ? _amberInk : _green,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final municipality =
        ApiService.instance.currentUser?['municipality_name'] ??
        ApiService.instance.currentUser?['municipality'] ??
        'Pilot Municipality';

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadCrops,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'PRICE ADMIN',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: _green,
                    ),
                  ),
                  InkWell(
                    onTap: _logout,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: _border),
                      ),
                      child: const Icon(
                        Icons.logout_rounded,
                        size: 17,
                        color: _ink,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                'Manage prices',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$municipality · Rs. per quintal',
                style: const TextStyle(fontSize: 13, color: _muted),
              ),
              const SizedBox(height: 16),
              _buildBanner(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Current crop prices',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _ink,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _openAddSheet,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add crop'),
                    style: TextButton.styleFrom(foregroundColor: _green),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: CircularProgressIndicator(color: _green),
                  ),
                )
              else if (_error != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _border),
                  ),
                  child: Column(
                    children: [
                      Text(_error!, style: const TextStyle(color: Colors.red)),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: _loadCrops,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _border),
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _crops.length,
                    separatorBuilder: (_, __) => const Divider(
                      height: 1,
                      color: _border,
                      indent: 16,
                      endIndent: 16,
                    ),
                    itemBuilder: (_, i) {
                      final crop = _crops[i];
                      final isGreenBadge = i.isEven;
                      final name = '${crop['name'] ?? crop['name_en'] ?? ''}';
                      final nameNe =
                          '${crop['name_ne'] ?? crop['nepali_name'] ?? ''}';
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: isGreenBadge ? _greenBg : _amberBg,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.eco_outlined,
                                size: 18,
                                color: isGreenBadge ? _green : _amberInk,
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
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: _ink,
                                    ),
                                  ),
                                  if (nameNe.isNotEmpty)
                                    Text(
                                      nameNe,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: _muted,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Text(
                              _currentPrice(crop) > 0
                                  ? _formatRs(_currentPrice(crop))
                                  : 'No price yet',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: _ink,
                              ),
                            ),
                            const SizedBox(width: 10),
                            InkWell(
                              onTap: () => _openEditSheet(crop),
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(color: _border),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'Edit',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: _ink,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 18),
              if (_banner == _BannerState.none)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Price review',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                    Text(
                      'Held example',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _green.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                )
              else
                SizedBox(
                  height: 46,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: _green,
                      side: const BorderSide(color: _border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () =>
                        setState(() => _banner = _BannerState.none),
                    child: const Text(
                      'Back to manage prices',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
