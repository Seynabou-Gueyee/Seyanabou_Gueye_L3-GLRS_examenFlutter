import 'package:flutter/material.dart';
import '../../../core/services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  String? _phone;
  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _error;

  String? get phone => _phone;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get error => _error;

  AuthProvider() {
    _loadStoredSession();
  }

  Future<void> _loadStoredSession() async {
    _isLoading = true;
    notifyListeners();

    try {
      final savedPhone = await ApiService.getStoredPhone();
      if (savedPhone != null && savedPhone.isNotEmpty) {
        _phone = savedPhone;
        _isAuthenticated = true;
      }
    } catch (e) {
      _error = 'Impossible de récupérer la session';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> login(String phone) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await ApiService.savePhone(phone);
      _phone = phone;
      _isAuthenticated = true;
    } catch (e) {
      _error = 'Connexion impossible';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await ApiService.clearPhone();
    _isAuthenticated = false;
    _phone = null;
    _error = null;
    notifyListeners();
  }
}
