import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  bool _isAuthenticated = false;
  bool _isLinked = false;
  String _deviceId = '';

  bool get isAuthenticated => _isAuthenticated;
  bool get isLinked => _isLinked;
  String get deviceId => _deviceId;

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _isLinked = _prefs?.getBool('scooter_linked') ?? false;  // Usar ?.
    _deviceId = _prefs?.getString('device_id') ?? '';        // Usar ?.
    notifyListeners();
  }

  // Vincular scooter (primer uso)
  Future<bool> linkScooter() async {
    // Simular lectura NFC
    String? nfcUid = await _simulateNFCRead();
    if (nfcUid == null) return false;

    // Guardar en preferencias
    await _prefs?.setBool('scooter_linked', true);
    await _prefs?.setString('device_id', 'device_${DateTime.now().millisecondsSinceEpoch}');
    await _prefs?.setString('nfc_uid', nfcUid);

    _isLinked = true;
    notifyListeners();
    return true;
  }

  // Autenticar
  Future<bool> authenticate() async {
    if (!_isLinked) return false;

    // Simular lectura NFC
    String? nfcUid = await _simulateNFCRead();
    if (nfcUid == null) return false;

    String? savedNfc = _prefs?.getString('nfc_uid');
    _isAuthenticated = (nfcUid == savedNfc);
    notifyListeners();
    return _isAuthenticated;
  }

  // Simular lectura NFC
  Future<String?> _simulateNFCRead() async {
    // Simular tiempo de lectura
    await Future.delayed(const Duration(seconds: 1));
    return 'SIMULATED_NFC_TAG_12345';
  }

  // Cerrar sesión
  Future<void> logout() async {
    await _prefs?.clear();
    _isAuthenticated = false;
    _isLinked = false;
    notifyListeners();
  }
}