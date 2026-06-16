import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/bluetooth_service.dart';

class ConnectScreen extends StatefulWidget {
  const ConnectScreen({super.key});

  @override
  State<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends State<ConnectScreen> {
  @override
  Widget build(BuildContext context) {
    final bluetooth = Provider.of<BluetoothService>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Conectar Scouter'),
        actions: [
          IconButton(
            icon: Icon(bluetooth.isScanning ? Icons.stop : Icons.search),
            onPressed: () => _toggleScan(bluetooth),
          ),
        ],
      ),
      body: Column(
        children: [
          // Estado de conexión
          Container(
            padding: const EdgeInsets.all(16),
            color: bluetooth.isConnected ? Colors.green.shade50 : Colors.grey.shade50,
            child: Row(
              children: [
                Icon(
                  bluetooth.isConnected ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
                  color: bluetooth.isConnected ? Colors.green : Colors.red,
                  size: 30,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bluetooth.isConnected ? 'Conectado' : 'Desconectado',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: bluetooth.isConnected ? Colors.green : Colors.red,
                        ),
                      ),
                      if (bluetooth.isConnected) ...[
                        Text('Dispositivo: ${bluetooth.deviceName}'),
                        Text('MAC: ${bluetooth.deviceAddress}'),
                      ],
                    ],
                  ),
                ),
                if (bluetooth.isConnected)
                  ElevatedButton(
                    onPressed: () => bluetooth.disconnect(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    child: const Text('DESCONECTAR'),
                  ),
              ],
            ),
          ),
          
          // Lista de dispositivos
          Expanded(
            child: bluetooth.isScanning
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: bluetooth.discoveredDevices.length,
                    itemBuilder: (context, index) {
                      final device = bluetooth.discoveredDevices[index];
                      return ListTile(
                        leading: const Icon(Icons.bluetooth),
                        title: Text(device.name.isNotEmpty ? device.name : 'Dispositivo desconocido'),
                        subtitle: Text(device.remoteId.toString()),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _connectDevice(bluetooth, device),
                      );
                    },
                  ),
          ),
          
          if (!bluetooth.isScanning && bluetooth.discoveredDevices.isEmpty && !bluetooth.isConnected)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Icon(Icons.bluetooth_searching, size: 80, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  const Text(
                    'No se encontraron dispositivos',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: () => _toggleScan(bluetooth),
                    icon: const Icon(Icons.search),
                    label: const Text('Buscar dispositivos'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _toggleScan(BluetoothService bluetooth) {
    if (bluetooth.isScanning) {
      bluetooth.stopScan();
    } else {
      bluetooth.startScan();
    }
  }

  void _connectDevice(BluetoothService bluetooth, device) async {
    final success = await bluetooth.connectToDevice(device);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Conectado al scooter')),
      );
      // Cambiar al dashboard
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error al conectar')),
      );
    }
  }
}