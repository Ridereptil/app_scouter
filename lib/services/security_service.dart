import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';
import 'bluetooth_service.dart';
import 'test_mode_service.dart';

class SecurityService extends ChangeNotifier {
  static final SecurityService _instance = SecurityService._internal();
  factory SecurityService() => _instance;
  SecurityService._internal();

  // Estados
  bool _isLinked = false;
  bool _isAuthenticated = false;
  String _deviceMac = '';
  String _nfcUid = '';
  String _registeredNfcUid = '';
  String _statusMessage = 'Esperando autenticacion...';

  // Getters
  bool get isLinked => _isLinked;
  bool get isAuthenticated => _isAuthenticated;
  String get deviceMac => _deviceMac;
  String get nfcUid => _nfcUid;
  String get registeredNfcUid => _registeredNfcUid;
  String get statusMessage => _statusMessage;

  SharedPreferences? _prefs;
  final BluetoothService _bluetooth = BluetoothService();
  TestModeService? _testMode;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _isLinked = _prefs?.getBool('scooter_linked') ?? false;
    _deviceMac = _prefs?.getString('device_mac') ?? '';
    _registeredNfcUid = _prefs?.getString('registered_nfc_uid') ?? '';
    notifyListeners();
  }

  void setTestMode(TestModeService testMode) {
    _testMode = testMode;
  }

  // Obtener MAC del dispositivo
  Future<String> _getDeviceMac() async {
    // Si estamos en modo de prueba, usar MAC simulada
    if (_testMode != null && _testMode!.isTestMode) {
      return _testMode!.simulateMac();
    }

    final deviceInfo = DeviceInfoPlugin();
    
    try {
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        return androidInfo.id;
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        return iosInfo.identifierForVendor ?? 'unknown';
      }
    } catch (e) {
      debugPrint('Error obteniendo device info: $e');
    }
    
    return 'web_device_${DateTime.now().millisecondsSinceEpoch}';
  }

  // Leer NFC tag
  Future<String?> _readNfcTag() async {
    // Si estamos en modo de prueba, usar NFC simulada
    if (_testMode != null && _testMode!.isTestMode) {
      return _testMode!.simulateNfcRead();
    }
    
    // Aqui iria la lectura real de NFC
    await Future.delayed(const Duration(seconds: 1));
    return 'SIMULATED_NFC_UID_${DateTime.now().millisecondsSinceEpoch}';
  }

  // FLUJO DE VINCULACION
  Future<Map<String, dynamic>> linkScooter() async {
    _statusMessage = 'Obteniendo MAC del dispositivo...';
    notifyListeners();

    final mac = await _getDeviceMac();
    _deviceMac = mac;
    
    _statusMessage = 'Acerca el telefono al tag NFC del scooter...';
    notifyListeners();

    final nfcUid = await _readNfcTag();
    if (nfcUid == null) {
      _statusMessage = 'Error: No se detecto tag NFC';
      notifyListeners();
      return {'success': false, 'message': 'No se detecto tag NFC'};
    }
    _nfcUid = nfcUid;

    _statusMessage = 'Enviando MAC al ESP32...';
    notifyListeners();

    // Verificar conexion
    if (!_bluetooth.isConnected && _testMode == null) {
      _statusMessage = 'Error: No hay conexion Bluetooth con el ESP32';
      notifyListeners();
      return {'success': false, 'message': 'Conecta el ESP32 via Bluetooth'};
    }

    String command = 'REGISTER_MAC:$mac:$nfcUid';
    
    // Si estamos en modo de prueba, usar el simulador
    if (_testMode != null && _testMode!.isTestMode) {
      final result = await _testMode!.simulator.processCommand(command);
      if (!result['success']) {
        _statusMessage = 'Error: Fallo el registro en ESP32';
        notifyListeners();
        return {'success': false, 'message': result['message']};
      }
    } else {
      // Usar Bluetooth real
      final result = await _bluetooth.sendCommand(command);
      if (!result) {
        _statusMessage = 'Error: Fallo el registro en ESP32';
        notifyListeners();
        return {'success': false, 'message': 'Fallo comunicacion con ESP32'};
      }
    }

    // Guardar localmente
    await _prefs?.setBool('scooter_linked', true);
    await _prefs?.setString('device_mac', mac);
    await _prefs?.setString('registered_nfc_uid', nfcUid);
    _isLinked = true;
    _registeredNfcUid = nfcUid;

    _statusMessage = 'Scooter vinculado con exito';
    notifyListeners();

    return {
      'success': true, 
      'message': 'Scooter vinculado con exito',
      'mac': mac,
      'nfc_uid': nfcUid
    };
  }

  // FLUJO DE AUTENTICACION
  Future<Map<String, dynamic>> authenticate() async {
    if (!_isLinked) {
      _statusMessage = 'Primero debes vincular el scooter';
      notifyListeners();
      return {'success': false, 'message': 'Scooter no vinculado'};
    }

    _statusMessage = 'Verificando MAC del dispositivo...';
    notifyListeners();

    final currentMac = await _getDeviceMac();
    final registeredMac = _prefs?.getString('device_mac');

    if (currentMac != registeredMac) {
      _statusMessage = 'Acceso denegado: MAC no coincide';
      _isAuthenticated = false;
      notifyListeners();
      return {'success': false, 'message': 'MAC no autorizada'};
    }

    _statusMessage = 'Acerca el telefono al tag NFC del scooter...';
    notifyListeners();

    final nfcUid = await _readNfcTag();
    if (nfcUid == null) {
      _statusMessage = 'Error: No se detecto tag NFC';
      notifyListeners();
      return {'success': false, 'message': 'No se detecto tag NFC'};
    }
    _nfcUid = nfcUid;

    _statusMessage = 'Verificando NFC con ESP32...';
    notifyListeners();

    if (!_bluetooth.isConnected && _testMode == null) {
      _statusMessage = 'Error: No hay conexion Bluetooth con el ESP32';
      notifyListeners();
      return {'success': false, 'message': 'Conecta el ESP32 via Bluetooth'};
    }

    String command = 'VERIFY_NFC:$nfcUid';
    bool verificationResult = false;

    // Si estamos en modo de prueba, usar el simulador
    if (_testMode != null && _testMode!.isTestMode) {
      final result = await _testMode!.simulator.processCommand(command);
      verificationResult = result['success'] ?? false;
    } else {
      // Usar Bluetooth real
      verificationResult = await _bluetooth.sendCommand(command);
    }

    if (!verificationResult) {
      _statusMessage = 'Acceso denegado: NFC no coincide';
      _isAuthenticated = false;
      notifyListeners();
      return {'success': false, 'message': 'NFC no autorizado'};
    }

    // Verificar localmente tambien
    final registeredNfc = _prefs?.getString('registered_nfc_uid');
    if (nfcUid != registeredNfc) {
      _statusMessage = 'Acceso denegado: NFC no coincide localmente';
      _isAuthenticated = false;
      notifyListeners();
      return {'success': false, 'message': 'NFC no coincide localmente'};
    }

    _isAuthenticated = true;
    _statusMessage = 'Autenticacion exitosa. Scooter encendido';
    notifyListeners();

    return {
      'success': true, 
      'message': 'Autenticacion exitosa',
      'mac': currentMac,
      'nfc_uid': nfcUid
    };
  }

  // FLUJO DE APAGADO
  Future<void> turnOffScooter() async {
    if (_bluetooth.isConnected) {
      await _bluetooth.sendCommand('TURN_OFF');
    }
    
    // Si estamos en modo de prueba, usar el simulador
    if (_testMode != null && _testMode!.isTestMode) {
      await _testMode!.simulator.processCommand('TURN_OFF');
    }
    
    _isAuthenticated = false;
    _statusMessage = 'Scooter apagado';
    notifyListeners();
  }

  // DESVINCULAR
  Future<void> unlinkScooter() async {
    if (_bluetooth.isConnected) {
      await _bluetooth.sendCommand('UNLINK_DEVICE');
    }
    
    // Si estamos en modo de prueba, usar el simulador
    if (_testMode != null && _testMode!.isTestMode) {
      await _testMode!.simulator.processCommand('UNLINK_DEVICE');
    }
    
    await _prefs?.clear();
    _isLinked = false;
    _isAuthenticated = false;
    _deviceMac = '';
    _nfcUid = '';
    _registeredNfcUid = '';
    _statusMessage = 'Scooter desvinculado';
    notifyListeners();
  }

  void resetStatus() {
    _statusMessage = 'Esperando autenticacion...';
    notifyListeners();
  }

  // Obtener datos del simulador (para modo de prueba)
  Map<String, dynamic>? getSimulatorData() {
    if (_testMode != null && _testMode!.isTestMode) {
      final sim = _testMode!.simulator;
      return {
        'battery': sim.battery,
        'speed': sim.speed,
        'temperature': sim.temperature,
        'isOn': sim.isOn,
        'isConnected': sim.isConnected,
      };
    }
    return null;
  }
}