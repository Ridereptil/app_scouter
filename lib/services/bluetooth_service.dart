import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BluetoothService extends ChangeNotifier {
  // Singleton
  static final BluetoothService _instance = BluetoothService._internal();
  factory BluetoothService() => _instance;
  BluetoothService._internal();

  // Estado
  bool _isScanning = false;
  bool _isConnected = false;
  String _deviceName = '';
  String _deviceAddress = '';
  
  // Datos del scooter
  double _battery = 0;
  double _speed = 0;
  double _temperature = 0;
  bool _isOn = false;

  // Getters
  bool get isScanning => _isScanning;
  bool get isConnected => _isConnected;
  String get deviceName => _deviceName;
  String get deviceAddress => _deviceAddress;
  double get battery => _battery;
  double get speed => _speed;
  double get temperature => _temperature;
  bool get isOn => _isOn;

  // Bluetooth
  BluetoothDevice? _connectedDevice;
  List<BluetoothDevice> _discoveredDevices = [];
  List<BluetoothDevice> get discoveredDevices => _discoveredDevices;
  
  // Stream subscriptions
  StreamSubscription? _scanResultsSubscription;
  StreamSubscription? _scanStoppedSubscription;

  // Escanear dispositivos
  Future<void> startScan() async {
    if (_isScanning) return;
    
    _discoveredDevices.clear();
    _isScanning = true;
    notifyListeners();

    try {
      // Asegurar que Bluetooth esté encendido
      await FlutterBluePlus.turnOn();

      // Escuchar resultados
      _scanResultsSubscription = FlutterBluePlus.onScanResults.listen((results) {
        for (var result in results) {
          if (result.device.name.isNotEmpty && 
              !_discoveredDevices.contains(result.device)) {
            _discoveredDevices.add(result.device);
            notifyListeners();
          }
        }
      });

      // Escuchar fin del escaneo
      _scanStoppedSubscription = FlutterBluePlus.isScanning.listen((isScanning) {
        if (!isScanning) {
          _isScanning = false;
          notifyListeners();
        }
      });

      // Iniciar escaneo
      await FlutterBluePlus.startScan(
        timeout: const Duration(seconds: 10),
      );

    } catch (e) {
      _isScanning = false;
      notifyListeners();
      debugPrint('Error al escanear: $e');
    }
  }

  Future<void> stopScan() async {
    await FlutterBluePlus.stopScan();
    _isScanning = false;
    _scanResultsSubscription?.cancel();
    _scanStoppedSubscription?.cancel();
    notifyListeners();
  }

  // Conectar a dispositivo
  Future<bool> connectToDevice(BluetoothDevice device) async {
    try {
      _isConnected = false;
      notifyListeners();

      // Conectar
      await device.connect();
      _connectedDevice = device;
      _deviceName = device.name;
      _deviceAddress = device.remoteId.toString();
      _isConnected = true;
      notifyListeners();

      // Descubrir servicios
      await device.discoverServices();

      // Escuchar datos (simulado por ahora)
      _startDataSimulation();

      return true;
    } catch (e) {
      debugPrint('Error al conectar: $e');
      _isConnected = false;
      notifyListeners();
      return false;
    }
  }

  // Desconectar
  Future<void> disconnect() async {
    try {
      await _connectedDevice?.disconnect();
    } catch (e) {
      debugPrint('Error al desconectar: $e');
    }
    _isConnected = false;
    _deviceName = '';
    _deviceAddress = '';
    _connectedDevice = null;
    notifyListeners();
  }

  // Simular datos (reemplazar con datos reales)
  Timer? _dataTimer;
  
  void _startDataSimulation() {
    // Simular que el scooter está apagado inicialmente
    _isOn = false;
    _battery = 85;
    _speed = 0;
    _temperature = 28;
    notifyListeners();

    // Cancelar timer anterior si existe
    _dataTimer?.cancel();

    // Simular datos en tiempo real
    _dataTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (!_isConnected) {
        timer.cancel();
        return;
      }

      if (_isOn) {
        _speed = 15 + (DateTime.now().second % 20).toDouble();
        _temperature = 28 + (_speed / 10);
        _battery -= 0.1;
        if (_battery < 0) _battery = 0;
      } else {
        _speed = 0;
        _temperature = 28;
      }
      notifyListeners();
    });
  }

  // Encender/Apagar scooter
  Future<bool> togglePower() async {
    if (!_isConnected) return false;
    
    _isOn = !_isOn;
    if (!_isOn) {
      _speed = 0;
    }
    notifyListeners();
    return true;
  }

  // Enviar comando al ESP32 (simulado)
  Future<bool> sendCommand(String command) async {
    if (!_isConnected) return false;
    
    debugPrint('Comando enviado: $command');
    // Aquí iría la comunicación real con el ESP32
    return true;
  }

  // Cambiar nombre del dispositivo
  void setDeviceName(String name) {
    _deviceName = name;
    notifyListeners();
  }

  // Liberar recursos
  void dispose() {
    _scanResultsSubscription?.cancel();
    _scanStoppedSubscription?.cancel();
    _dataTimer?.cancel();
    super.dispose();
  }
}