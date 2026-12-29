import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../screens/login_screen.dart';
import 'super_admin_theme.dart';
import 'tabs/overview_tab.dart';
import 'tabs/approvals_tab.dart';
import 'tabs/held_prices_tab.dart';
import 'tabs/analytics_tab.dart';
import 'tabs/more_tab.dart';
import 'views/price_admins_view.dart';
import 'views/add_price_admin_view.dart';
import 'views/audit_log_view.dart';

enum _SubView { none, priceAdmins, addPriceAdmin, auditLog }

class SuperAdminScreen extends StatefulWidget {
  const SuperAdminScreen({super.key});

  @override
  State<SuperAdminScreen> createState() => _SuperAdminScreenState();
}

class _SuperAdminScreenState extends State<SuperAdminScreen> {
  int _tabIndex = 0;
  _SubView _subView = _SubView.none;

  bool _loading = true;
  String? _error;

  Map<String, dynamic> _overview = {};
  List<dynamic> _accounts = [];
  String _accountFilter = 'PENDING';
  String? _approvedBannerName;

  List<dynamic> _heldPrices = [];
  Map<String, dynamic>? _clearedPrice;

  List<dynamic> _invites = [];
  List<dynamic> _auditLogs = [];
  String _auditFilter = 'All';

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _muniIdCtrl = TextEditingController(text: '1');
  bool _submittingInvite = false;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _muniIdCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait<dynamic>([
        ApiService.instance.getOverview(),
        ApiService.instance.getPendingAccounts(status: _accountFilter),
        ApiService.instance.getHeldPrices(),
        ApiService.instance.getPriceAdminInvites(),
        ApiService.instance.getAuditLogs(),
      ]);
      if (!mounted) return;
      final overviewMap = Map<String, dynamic>.from(results[0] as Map);
      setState(() {
        _overview = overviewMap;
        _accounts = List<dynamic>.from(results[1] as List);
        _heldPrices = List<dynamic>.from(results[2] as List);
        _invites = List<dynamic>.from(results[3] as List);
        _auditLogs = List<dynamic>.from(results[4] as List);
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

  Future<void> _changeAccountFilter(String status) async {
    setState(() {
      _accountFilter = status;
      _approvedBannerName = null;
      _loading = true;
    });
    try {
      final list = await ApiService.instance.getPendingAccounts(status: status);
      if (!mounted) return;
      setState(() {
        _accounts = list;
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

  Future<void> _reviewAccount(Map<String, dynamic> user, String decision) async {
    try {
      await ApiService.instance.reviewAccount(
        userId: user['id'] as int,
        decision: decision,
      );
      if (!mounted) return;
      if (decision == 'APPROVE') {
        final name = '${user['first_name'] ?? ''} ${user['last_name'] ?? ''}'.trim();
        setState(() {
          _accountFilter = 'APPROVED';
          _approvedBannerName =
              name.isNotEmpty ? name : (user['username'] ?? 'User').toString();
        });
      }
      await _loadAll();
    } catch (e) {
      _snack(e.toString().replaceFirst('Exception: ', ''), error: true);
    }
  }

  Future<void> _reviewHeldPrice(Map<String, dynamic> entry, String decision) async {
    try {
      await ApiService.instance.reviewHeldPrice(
        priceId: entry['id'] as int,
        decision: decision,
      );
      if (!mounted) return;
      if (decision == 'PUBLISHED' || decision == 'APPROVED') {
        setState(() => _clearedPrice = Map<String, dynamic>.from(entry));
      }
      await _loadAll();
    } catch (e) {
      _snack(e.toString().replaceFirst('Exception: ', ''), error: true);
    }
  }

  Future<void> _sendInvite() async {
    final muniId = int.tryParse(_muniIdCtrl.text.trim());
    if (_nameCtrl.text.trim().isEmpty ||
        _emailCtrl.text.trim().isEmpty ||
        muniId == null) {
      _snack('Enter full name, email, and a valid municipality ID.', error: true);
      return;
    }
    setState(() => _submittingInvite = true);
    try {
      await ApiService.instance.invitePriceAdmin(
        fullName: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        phoneNumber: _phoneCtrl.text.trim(),
        municipalityId: muniId,
      );
      if (!mounted) return;
      _nameCtrl.clear();
      _emailCtrl.clear();
      _phoneCtrl.clear();
      setState(() {
        _submittingInvite = false;
        _subView = _SubView.priceAdmins;
      });
      _snack('Invitation sent.');
      await _loadAll();
    } catch (e) {
      if (!mounted) return;
      setState(() => _submittingInvite = false);
      _snack(e.toString().replaceFirst('Exception: ', ''), error: true);
    }
  }

  void _logout() {
    ApiService.instance.logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  void _snack(String msg, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: error ? SuperAdminColors.redBorder : SuperAdminColors.primaryGreen,
      ),
    );
  }

  String? _municipalityName() {
    final v = _overview['municipality_name'] ??
        _overview['municipality'] ??
        ApiService.instance.currentUser?['municipality_name'] ??
        ApiService.instance.currentUser?['municipality'];
    if (v == null || v.toString().trim().isEmpty) return null;
    return v.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SuperAdminColors.bg,
      body: SafeArea(
        child: _error != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_error!, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      ElevatedButton(onPressed: _loadAll, child: const Text('Retry')),
                    ],
                  ),
                ),
              )
            : RefreshIndicator(
                color: SuperAdminColors.primaryGreen,
                onRefresh: _loadAll,
                child: _buildBody(),
              ),
      ),
      bottomNavigationBar: _buildNav(),
    );
  }

  Widget _buildBody() {
    final muni = _municipalityName();
    switch (_subView) {
      case _SubView.priceAdmins:
        return PriceAdminsView(
          loading: _loading,
          municipalityName: muni,
          invites: _invites,
          onAddPressed: () => setState(() => _subView = _SubView.addPriceAdmin),
          onBack: () => setState(() => _subView = _SubView.none),
        );
      case _SubView.addPriceAdmin:
        return AddPriceAdminView(
          nameController: _nameCtrl,
          emailController: _emailCtrl,
          phoneController: _phoneCtrl,
          municipalityIdController: _muniIdCtrl,
          submitting: _submittingInvite,
          onSubmit: _sendInvite,
          onBack: () => setState(() => _subView = _SubView.priceAdmins),
        );
      case _SubView.auditLog:
        return AuditLogView(
          loading: _loading,
          municipalityName: muni,
          filter: _auditFilter,
          logs: _auditLogs,
          onSelectFilter: (f) => setState(() => _auditFilter = f),
          onBack: () => setState(() => _subView = _SubView.none),
        );
      case _SubView.none:
        switch (_tabIndex) {
          case 0:
            return OverviewTab(
              loading: _loading,
              municipalityName: muni,
              overview: _overview,
              heldCount: _heldPrices.length,
              recentLogs: _auditLogs,
              onOpenApprovals: () => setState(() => _tabIndex = 1),
              onOpenHeldPrices: () => setState(() => _tabIndex = 2),
              onOpenPriceAdmins: () => setState(() => _subView = _SubView.priceAdmins),
              onOpenAuditLog: () => setState(() => _subView = _SubView.auditLog),
            );
          case 1:
            return ApprovalsTab(
              loading: _loading,
              statusFilter: _accountFilter,
              approvedBannerName: _approvedBannerName,
              accounts: _accounts,
              onSelectFilter: _changeAccountFilter,
              onReview: _reviewAccount,
              onBack: () => setState(() => _tabIndex = 0),
            );
          case 2:
            return HeldPricesTab(
              loading: _loading,
              heldPrices: _heldPrices,
              clearedPrice: _clearedPrice,
              onReview: _reviewHeldPrice,
              onClearBannerAndBack: () => setState(() {
                _clearedPrice = null;
                _tabIndex = 0;
              }),
            );
          case 3:
            return AnalyticsTab(
              municipalityName: muni,
              overview: _overview,
              heldCount: _heldPrices.length,
              inviteCount: _invites.length,
              auditCount: _auditLogs.length,
            );
          case 4:
          default:
            return MoreTab(
              onOpenPriceAdmins: () => setState(() => _subView = _SubView.priceAdmins),
              onOpenAuditLog: () => setState(() => _subView = _SubView.auditLog),
              onLogout: _logout,
            );
        }
    }
  }

  Widget _buildNav() {
    final items = [
      (Icons.grid_view_rounded, 'Overview'),
      (Icons.assignment_turned_in_outlined, 'Approvals'),
      (Icons.trending_up_rounded, 'Prices'),
      (Icons.bar_chart_rounded, 'Analytics'),
      (Icons.menu_rounded, 'More'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: SuperAdminColors.card,
        border: Border(top: BorderSide(color: SuperAdminColors.borderLight)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: items.asMap().entries.map((entry) {
          final idx = entry.key;
          final (icon, label) = entry.value;
          final selected = _subView == _SubView.none && _tabIndex == idx;

          return GestureDetector(
            onTap: () => setState(() {
              _subView = _SubView.none;
              _tabIndex = idx;
            }),
            behavior: HitTestBehavior.opaque,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: selected ? SuperAdminColors.softGreenBg : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    icon,
                    size: 20,
                    color: selected
                        ? SuperAdminColors.primaryGreen
                        : SuperAdminColors.textMuted,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? SuperAdminColors.primaryGreen
                        : SuperAdminColors.textMuted,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}