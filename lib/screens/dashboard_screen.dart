import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/bluetooth_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final bluetooth = Provider.of<BluetoothService>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          // Indicador de conexión Bluetooth
          Container(
            margin: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                Icon(
                  bluetooth.isConnected ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
                  color: bluetooth.isConnected ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 8),
                Text(
                  bluetooth.isConnected ? 'Conectado' : 'Desconectado',
                  style: TextStyle(
                    fontSize: 12,
                    color: bluetooth.isConnected ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: bluetooth.isConnected
          ? _buildDashboard(bluetooth)
          : _buildConnectionScreen(),
    );
  }

  Widget _buildConnectionScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bluetooth_disabled,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 20),
          const Text(
            'No conectado al scooter',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          const Text(
            'Ve a la sección de conexión para vincular tu scooter',
            style: TextStyle(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            onPressed: () {
              // Navegar a pantalla de conexión
              final bottomNav = context.findAncestorWidgetOfExactType<NavigationBar>();
              // Cambiar al índice de configuración
            },
            icon: const Icon(Icons.bluetooth_searching),
            label: const Text('Buscar dispositivos'),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboard(BluetoothService bluetooth) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Estado del scooter
          _buildStatusCard(bluetooth),
          const SizedBox(height: 16),
          
          // Batería
          _buildBatteryCard(bluetooth),
          const SizedBox(height: 16),
          
          // Velocidad y Temperatura
          _buildMetricsRow(bluetooth),
          const SizedBox(height: 16),
          
          // Botón de encendido
          _buildPowerButton(bluetooth),
        ],
      ),
    );
  }

  Widget _buildStatusCard(BluetoothService bluetooth) {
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
                  bluetooth.isOn ? Icons.power_settings_new : Icons.power_off,
                  color: bluetooth.isOn ? Colors.green : Colors.red,
                  size: 30,
                ),
                const SizedBox(width: 10),
                Text(
                  bluetooth.isOn ? 'SCOOTER ENCENDIDO' : 'SCOOTER APAGADO',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: bluetooth.isOn ? Colors.green : Colors.red,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: bluetooth.isOn ? Colors.green.shade100 : Colors.red.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    bluetooth.isOn ? 'ON' : 'OFF',
                    style: TextStyle(
                      color: bluetooth.isOn ? Colors.green.shade800 : Colors.red.shade800,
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
              color: bluetooth.isOn ? Colors.green : Colors.grey,
            ),
            const SizedBox(height: 8),
            Text(
              'Dispositivo: ${bluetooth.deviceName}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBatteryCard(BluetoothService bluetooth) {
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
                  '${bluetooth.battery.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: bluetooth.battery > 20 ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: bluetooth.battery / 100,
              minHeight: 12,
              backgroundColor: Colors.grey.shade200,
              color: bluetooth.battery > 50 
                  ? Colors.green 
                  : bluetooth.battery > 20 
                      ? Colors.orange 
                      : Colors.red,
              borderRadius: BorderRadius.circular(10),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsRow(BluetoothService bluetooth) {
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
                    '${bluetooth.speed.toStringAsFixed(1)}',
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
                    '${bluetooth.temperature.toStringAsFixed(1)}°',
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

  Widget _buildPowerButton(BluetoothService bluetooth) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () async {
          await bluetooth.togglePower();
          setState(() {});
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: bluetooth.isOn ? Colors.red : Colors.green,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(bluetooth.isOn ? Icons.power_settings_new : Icons.play_arrow),
            const SizedBox(width: 10),
            Text(
              bluetooth.isOn ? 'APAGAR SCOOTER' : 'ENCENDER SCOOTER',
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
}