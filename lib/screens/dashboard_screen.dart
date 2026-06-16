import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isOn = false;
  double _battery = 85.0;
  double _speed = 0.0;
  double _temperature = 28.0;
  double _distance = 0.0;
  int _trips = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Notificaciones')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Estado del scooter
            _buildStatusCard(),
            const SizedBox(height: 16),
            
            // Batería
            _buildBatteryCard(),
            const SizedBox(height: 16),
            
            // Velocidad y Temperatura
            _buildMetricsRow(),
            const SizedBox(height: 16),
            
            // Estadísticas
            _buildStatsRow(),
            const SizedBox(height: 16),
            
            // Botón de encendido
            _buildPowerButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard() {
    return Card(
      elevation: 4,
      child: Container(
        padding: const EdgeInsets.all(16),
        width: double.infinity,
        child: Column(
          children: [
            Row(
              children: [
                Icon(
                  _isOn ? Icons.power_settings_new : Icons.power_off,
                  color: _isOn ? Colors.green : Colors.red,
                  size: 30,
                ),
                const SizedBox(width: 10),
                Text(
                  _isOn ? 'SCOOTER ENCENDIDO' : 'SCOOTER APAGADO',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _isOn ? Colors.green : Colors.red,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: _isOn ? Colors.green.shade100 : Colors.red.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _isOn ? 'ON' : 'OFF',
                    style: TextStyle(
                      color: _isOn ? Colors.green.shade800 : Colors.red.shade800,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: 1.0,
              backgroundColor: Colors.grey.shade200,
              color: _isOn ? Colors.green : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBatteryCard() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.battery_std, size: 30),
                const SizedBox(width: 10),
                Text(
                  'Batería',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  '${_battery.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: _battery > 20 ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: _battery / 100,
              minHeight: 12,
              backgroundColor: Colors.grey.shade200,
              color: _battery > 50 
                  ? Colors.green 
                  : _battery > 20 
                      ? Colors.orange 
                      : Colors.red,
              borderRadius: BorderRadius.circular(10),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsRow() {
    return Row(
      children: [
        Expanded(
          child: Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Icon(Icons.speed, size: 40, color: Colors.blue.shade700),
                  const SizedBox(height: 5),
                  Text(
                    '${_speed.toStringAsFixed(1)}',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text('km/h', style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Icon(Icons.thermostat, size: 40, color: Colors.red.shade700),
                  const SizedBox(height: 5),
                  Text(
                    '${_temperature.toStringAsFixed(1)}°',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text('Temperatura', style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child: Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Icon(Icons.route, size: 30, color: Colors.purple.shade700),
                  Text(
                    '${_distance.toStringAsFixed(1)} km',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text('Distancia', style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Icon(Icons.timer, size: 30, color: Colors.orange.shade700),
                  Text(
                    '$_trips',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text('Viajes', style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPowerButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          setState(() {
            _isOn = !_isOn;
            if (_isOn) {
              _simulateData();
            } else {
              _speed = 0;
            }
          });
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: _isOn ? Colors.red : Colors.green,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(_isOn ? Icons.power_settings_new : Icons.play_arrow),
            const SizedBox(width: 10),
            Text(
              _isOn ? 'APAGAR SCOOTER' : 'ENCENDER SCOOTER',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _simulateData() {
    Future.delayed(const Duration(seconds: 2), () {
      if (_isOn && mounted) {
        setState(() {
          _speed = 15 + (DateTime.now().second % 20).toDouble();
          _temperature = 28 + (_speed / 10);
          _battery -= 0.1;
          _distance += 0.1;
          if (_battery < 0) _battery = 0;
          if (_speed > 5 && _trips < 1) _trips = 1;
        });
        _simulateData();
      }
    });
  }
}