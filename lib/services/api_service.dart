import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  // For USB adb reverse or Windows/Chrome: http://127.0.0.1:8000
  // For Android Emulator: http://10.0.2.2:8000
  String baseUrl = 'http://127.0.0.1:8000';
  String? _accessToken;
  String? _refreshToken;
  Map<String, dynamic>? currentUser;

  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;

  Map<String, String> _headers({bool auth = true}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
    };
    if (auth && _accessToken != null) {
      headers['Authorization'] = 'Bearer $_accessToken';
    }
    return headers;
  }

  Future<dynamic> login({
    required String username,
    required String password,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/auth/login/'),
      headers: _headers(auth: false),
      body: jsonEncode({'username': username, 'password': password}),
    );
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode >= 200 && res.statusCode < 300) {
      _accessToken = data['access'] as String?;
      _refreshToken = data['refresh'] as String?;
      currentUser = data['user'] as Map<String, dynamic>?;
      return currentUser ?? {};
    }
    throw Exception(data['detail'] ?? 'Login failed (${res.statusCode})');
  }

  void logout() {
    _accessToken = null;
    _refreshToken = null;
    currentUser = null;
  }

  Future<dynamic> getOverview() async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/super-admin/overview/'),
      headers: _headers(),
    );
    return _decodeMap(res);
  }

  Future<List<dynamic>> getPendingAccounts({String status = 'PENDING'}) async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/super-admin/accounts/?status=$status'),
      headers: _headers(),
    );
    return _decodeList(res);
  }

  Future<void> reviewAccount({
    required int userId,
    required String decision,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/super-admin/accounts/$userId/review/'),
      headers: _headers(),
      body: jsonEncode({'decision': decision}),
    );
    _decodeMap(res);
  }

  Future<List<dynamic>> getHeldPrices() async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/super-admin/held-prices/'),
      headers: _headers(),
    );
    return _decodeList(res);
  }

  Future<void> reviewHeldPrice({
    required int priceId,
    required String decision,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/super-admin/held-prices/$priceId/review/'),
      headers: _headers(),
      body: jsonEncode({'decision': decision}),
    );
    _decodeMap(res);
  }

  Future<List<dynamic>> getPriceAdminInvites() async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/super-admin/price-admin-invites/'),
      headers: _headers(),
    );
    return _decodeList(res);
  }

  Future<void> invitePriceAdmin({
    required String fullName,
    required String email,
    required String phoneNumber,
    required int municipalityId,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/super-admin/price-admin-invites/'),
      headers: _headers(),
      body: jsonEncode({
        'full_name': fullName,
        'email': email,
        'phone_number': phoneNumber,
        'municipality': municipalityId,
      }),
    );
    _decodeMap(res);
  }

  Future<List<dynamic>> getAuditLogs() async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/super-admin/audit-logs/'),
      headers: _headers(),
    );
    return _decodeList(res);
  }

  Future<List<dynamic>> getPriceAdminCrops() async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/price-admin/crops/'),
      headers: _headers(),
    );
    final decoded = jsonDecode(res.body);
    if (res.statusCode >= 200 && res.statusCode < 300) {
      if (decoded is List) return decoded;
      if (decoded is Map && decoded['results'] is List) {
        return decoded['results'] as List<dynamic>;
      }
      if (decoded is Map && decoded['crops'] is List) {
        return decoded['crops'] as List<dynamic>;
      }
    }
    throw Exception('Failed to load crops (${res.statusCode})');
  }

  Future<Map<String, dynamic>> submitCropPrice({
    required int cropId,
    required num pricePerQuintal,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/price-admin/prices/'),
      headers: _headers(),
      body: jsonEncode({
        'crop_id': cropId,
        'new_price': pricePerQuintal,
      }),
    );
    return _decodeMap(res);
  }

    Future<void> createCrop({
    required String name,
    String nepaliName = '',
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/price-admin/crops/'),
      headers: _headers(),
      body: jsonEncode({'name': name, 'nepali_name': nepaliName}),
    );
    _decodeMap(res);
  }

  Future<void> updateCrop({
    required int cropId,
    required String name,
    String nepaliName = '',
  }) async {
    final res = await http.patch(
      Uri.parse('$baseUrl/api/price-admin/crops/$cropId/'),
      headers: _headers(),
      body: jsonEncode({'name': name, 'nepali_name': nepaliName}),
    );
    _decodeMap(res);
  }

  Map<String, dynamic> _decodeMap(http.Response res) {
    final decoded = jsonDecode(res.body);
    if (res.statusCode >= 200 &&
        res.statusCode < 300 &&
        decoded is Map<String, dynamic>) {
      return decoded;
    }
    throw Exception(
      decoded is Map && decoded['detail'] != null
          ? decoded['detail'].toString()
          : 'Request failed (${res.statusCode})',
    );
  }

  List<dynamic> _decodeList(http.Response res) {
    final decoded = jsonDecode(res.body);
    if (res.statusCode >= 200 && res.statusCode < 300 && decoded is List) {
      return decoded;
    }
    throw Exception('Failed to load list (${res.statusCode})');
  }
}

