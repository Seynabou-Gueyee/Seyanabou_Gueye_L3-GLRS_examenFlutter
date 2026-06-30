import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../../models/bill.dart';

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:8080';
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static Future<void> init() async {
    // Optional initialization hook for secure storage or headers.
  }

  static Future<String?> getStoredPhone() async {
    return _storage.read(key: 'phone');
  }

  static Future<void> savePhone(String phone) async {
    await _storage.write(key: 'phone', value: phone);
  }

  static Future<void> clearPhone() async {
    await _storage.delete(key: 'phone');
  }

  static Future<Map<String, dynamic>> getBalance(String phone) async {
    final response = await http.get(Uri.parse('$baseUrl/api/wallets/$phone/balance'));
    if (response.statusCode == 200) {
      return json.decode(response.body) as Map<String, dynamic>;
    }
    throw Exception('Impossible de charger le solde');
  }

  static Future<List<dynamic>> getTransactions(String phone) async {
    final response = await http.get(Uri.parse('$baseUrl/api/wallets/$phone/transactions'));
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      if (decoded is List) return decoded;
      return [];
    }
    throw Exception('Impossible de charger l’historique');
  }

  static Future<List<Bill>> getBills(String phone) async {
    final response = await http.get(Uri.parse('$baseUrl/api/wallets/$phone/bills'));
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      if (decoded is List) {
        return decoded.map((item) => Bill.fromJson(item as Map<String, dynamic>)).toList();
      }
      return Bill.sampleBills();
    }
    return Bill.sampleBills();
  }

  static Future<Map<String, dynamic>> payBill({required String phone, required String billId, required double amount}) async {
    final uri = Uri.parse('$baseUrl/api/wallets/$phone/pay-bill');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'billId': billId,
        'amount': amount,
      }),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return json.decode(response.body) as Map<String, dynamic>;
    }
    throw Exception('Échec du paiement de la facture');
  }

  static Future<Map<String, dynamic>> transferMoney({required String senderPhone, required String receiverPhone, required double amount}) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/wallets/transfer'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'senderPhone': senderPhone,
        'receiverPhone': receiverPhone,
        'amount': amount,
      }),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return json.decode(response.body) as Map<String, dynamic>;
    }
    throw Exception('Échec du transfert');
  }
}
