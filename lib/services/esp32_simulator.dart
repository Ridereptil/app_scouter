import 'dart:async';
import 'package:flutter/material.dart';

class ESP32Simulator extends ChangeNotifier {
  static final ESP32Simulator _instance = ESP32Simulator._internal();
  factory ESP32Simulator() => _instance;
  ESP32Simulator._internal();

  // Estado simulado del ESP32
  bool _isConnected = false;
  bool _isOn = false;
  String _registeredMac = '';
  String _registeredNfcUid = '';
  
  // Datos de sensores simulados
  double _battery = 85.0;
  double _speed = 0.0;
  double _temperature = 28.0;
  
  // Getters
  bool get isConnected => _isConnected;
  bool get isOn => _isOn;
  double get battery => _battery;
  double get speed => _speed;
  double get temperature => _temperature;
  String get registeredMac => _registeredMac;
  String get registeredNfcUid => _registeredNfcUid;

  Timer? _dataTimer;

  // Conectar al ESP32 simulado
  void connect() {
    _isConnected = true;
    notifyListeners();
    _startSimulation();
  }

  // Desconectar del ESP32 simulado
  void disconnect() {
    _isConnected = false;
    _isOn = false;
    _dataTimer?.cancel();
    notifyListeners();
  }

  // Procesar comandos como lo haria el ESP32 real
  Future<Map<String, dynamic>> processCommand(String command) async {
    if (!_isConnected) {
      return {'success': false, 'message': 'ESP32 no conectado'};
    }

    // Simular tiempo de procesamiento
    await Future.delayed(const Duration(milliseconds: 300));

    if (command.startsWith('REGISTER_MAC:')) {
      // Formato: REGISTER_MAC:MAC_ADDRESS:NFC_UID
      final parts = command.split(':');
      if (parts.length >= 3) {
        _registeredMac = parts[1];
        _registeredNfcUid = parts[2];
        return {'success': true, 'message': 'MAC registrada en ESP32'};
      }
      return {'success': false, 'message': 'Formato de registro invalido'};
    }

    if (command.startsWith('VERIFY_NFC:')) {
      // Formato: VERIFY_NFC:NFC_UID
      final parts = command.split(':');
      if (parts.length >= 2) {
        final nfcUid = parts[1];
        if (nfcUid == _registeredNfcUid) {
          _isOn = true;
          return {'success': true, 'message': 'NFC verificado. Scooter encendido'};
        }
        return {'success': false, 'message': 'NFC no coincide'};
      }
      return {'success': false, 'message': 'Formato de verificacion invalido'};
    }

    if (command == 'TURN_OFF') {
      _isOn = false;
      _speed = 0;
      return {'success': true, 'message': 'Scooter apagado'};
    }

    if (command == 'UNLINK_DEVICE') {
      _registeredMac = '';
      _registeredNfcUid = '';
      _isOn = false;
      _speed = 0;
      return {'success': true, 'message': 'Dispositivo desvinculado'};
    }

    if (command == 'GET_DATA') {
      return {
        'success': true,
        'data': {
          'battery': _battery,
          'speed': _speed,
          'temperature': _temperature,
          'state': _isOn ? 1 : 0
        }
      };
    }

    return {'success': false, 'message': 'Comando desconocido'};
  }

  // Simular datos de sensores
  void _startSimulation() {
    _dataTimer?.cancel();
    _dataTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (!_isConnected) {
        timer.cancel();
        return;
      }

      if (_isOn) {
        // Velocidad varia entre 5 y 35 km/h
        _speed = 5 + (DateTime.now().second % 30).toDouble();
        // Temperatura aumenta con la velocidad
        _temperature = 28 + (_speed / 10);
        // Bateria baja lentamente
        _battery -= 0.05;
        if (_battery < 0) _battery = 0;
      } else {
        _speed = 0;
        _temperature = 28;
      }

      notifyListeners();
    });
  }

  // Resetear el simulador
  void reset() {
    _isConnected = false;
    _isOn = false;
    _registeredMac = '';
    _registeredNfcUid = '';
    _battery = 85.0;
    _speed = 0.0;
    _temperature = 28.0;
    _dataTimer?.cancel();
    notifyListeners();
  }

  void dispose() {
    _dataTimer?.cancel();
    super.dispose();
  }
}