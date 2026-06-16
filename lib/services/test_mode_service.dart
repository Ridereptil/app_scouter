import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'esp32_simulator.dart';

class TestModeService extends ChangeNotifier {
  static final TestModeService _instance = TestModeService._internal();
  factory TestModeService() => _instance;
  TestModeService._internal();

  bool _isTestMode = false;
  bool get isTestMode => _isTestMode;

  final ESP32Simulator _simulator = ESP32Simulator();

  Future<void> toggleTestMode() async {
    _isTestMode = !_isTestMode;
    if (!_isTestMode) {
      _simulator.reset();
    } else {
      _simulator.connect();
    }
    notifyListeners();
  }

  ESP32Simulator get simulator => _simulator;

  // Generar un NFC UID de prueba
  String generateTestNfcUid() {
    return 'TEST_NFC_UID_${DateTime.now().millisecondsSinceEpoch}';
  }

  // Simular lectura de NFC
  Future<String?> simulateNfcRead() async {
    await Future.delayed(const Duration(seconds: 1));
    return generateTestNfcUid();
  }

  // Simular obtener MAC
  String simulateMac() {
    return 'TEST_MAC_${DateTime.now().millisecondsSinceEpoch}';
  }

  void dispose() {
    _simulator.dispose();
    super.dispose();
  }
}