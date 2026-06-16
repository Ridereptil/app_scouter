import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/security_service.dart';
import '../services/bluetooth_service.dart';
import '../services/test_mode_service.dart';
import 'dashboard_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    final security = Provider.of<SecurityService>(context);
    final bluetooth = Provider.of<BluetoothService>(context);
    final testMode = Provider.of<TestModeService>(context);

    // Conectar el modo de prueba al security service
    security.setTestMode(testMode);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.shade700,
              Colors.blue.shade100,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icono
                Icon(
                  security.isLinked 
                    ? Icons.electric_scooter 
                    : Icons.electric_scooter_outlined,
                  size: 80,
                  color: Colors.white,
                ),
                const SizedBox(height: 20),
                
                // Titulo
                Text(
                  security.isLinked 
                    ? 'Scouter App' 
                    : 'Configurar Scouter',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                
                // Subtitulo
                Text(
                  security.isLinked 
                    ? 'Autenticacion requerida' 
                    : 'Primera configuracion',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 30),
                
                // Estado de Bluetooth
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: bluetooth.isConnected 
                      ? Colors.green.withOpacity(0.3) 
                      : Colors.red.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        bluetooth.isConnected 
                          ? Icons.bluetooth_connected 
                          : Icons.bluetooth_disabled,
                        color: bluetooth.isConnected ? Colors.green : Colors.red,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        bluetooth.isConnected 
                          ? 'ESP32 Conectado' 
                          : 'ESP32 Desconectado',
                        style: TextStyle(
                          color: bluetooth.isConnected ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                
                // Status message
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      _getStatusIcon(security.statusMessage),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          security.statusMessage,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                
                // Boton principal
                if (!security.isLinked)
                  _buildLinkButton(security, bluetooth)
                else if (!security.isAuthenticated)
                  _buildAuthButton(security, bluetooth)
                else
                  _buildAlreadyAuthenticated(security),

                const SizedBox(height: 16),
                
                // Informacion del dispositivo
                if (security.isLinked) ...[
                  const Divider(color: Colors.white24),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.tag, color: Colors.white70, size: 16),
                            const SizedBox(width: 8),
                            Text(
                              'NFC: ${security.registeredNfcUid.isNotEmpty ? security.registeredNfcUid.substring(0, 16) + '...' : 'No registrado'}',
                              style: const TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.smartphone, color: Colors.white70, size: 16),
                            const SizedBox(width: 8),
                            Text(
                              'MAC: ${security.deviceMac.isNotEmpty ? security.deviceMac.substring(0, 12) + '...' : 'No registrada'}',
                              style: const TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                
                const SizedBox(height: 20),
                
                // Modo de prueba (switch)
                if (!security.isLinked && !security.isAuthenticated) ...[
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Switch(
                        value: testMode.isTestMode,
                        onChanged: (value) {
                          testMode.toggleTestMode();
                          if (value) {
                            testMode.simulator.connect();
                          } else {
                            testMode.simulator.disconnect();
                            security.resetStatus();
                          }
                        },
                      ),
                      const SizedBox(width: 8),
                      Text(
                        testMode.isTestMode ? 'MODO PRUEBA ACTIVADO' : 'MODO PRUEBA',
                        style: TextStyle(
                          color: testMode.isTestMode ? Colors.green : Colors.white70,
                          fontWeight: testMode.isTestMode ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'En modo prueba se simula el ESP32 sin hardware real',
                    style: TextStyle(fontSize: 12, color: Colors.white54),
                  ),
                  const SizedBox(height: 16),
                ],
                
                // Boton de desvincular (solo si esta vinculado)
                if (security.isLinked)
                  TextButton(
                    onPressed: _isProcessing ? null : () => _showUnlinkDialog(security),
                    child: const Text(
                      'Desvincular scooter',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _getStatusIcon(String message) {
    if (message.contains('exito') || message.contains('Autenticacion exitosa')) {
      return const Icon(Icons.check_circle, color: Colors.green, size: 24);
    } else if (message.contains('Error') || message.contains('denegado')) {
      return const Icon(Icons.error, color: Colors.red, size: 24);
    } else if (message.contains('Primero')) {
      return const Icon(Icons.warning, color: Colors.orange, size: 24);
    } else {
      return const Icon(Icons.info, color: Colors.blue, size: 24);
    }
  }

  Widget _buildLinkButton(SecurityService security, BluetoothService bluetooth) {
    final testMode = Provider.of<TestModeService>(context, listen: false);
    bool isConnected = bluetooth.isConnected || testMode.isTestMode;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isProcessing || !isConnected ? null : () async {
          setState(() => _isProcessing = true);
          
          final result = await security.linkScooter();
          
          setState(() => _isProcessing = false);
          
          if (result['success'] && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Scooter vinculado con exito'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const DashboardScreen()),
            );
          } else if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: ${result['message']}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: isConnected ? Colors.green : Colors.grey,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isProcessing
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.nfc),
                const SizedBox(width: 10),
                Text(
                  isConnected 
                    ? 'VINCULAR SCOOTER (NFC)' 
                    : 'CONECTA ESP32 PRIMERO',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
      ),
    );
  }

  Widget _buildAuthButton(SecurityService security, BluetoothService bluetooth) {
    final testMode = Provider.of<TestModeService>(context, listen: false);
    bool isConnected = bluetooth.isConnected || testMode.isTestMode;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isProcessing || !isConnected ? null : () async {
          setState(() => _isProcessing = true);
          
          final result = await security.authenticate();
          
          setState(() => _isProcessing = false);
          
          if (result['success'] && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Autenticacion exitosa'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const DashboardScreen()),
            );
          } else if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: ${result['message']}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: isConnected ? Colors.blue : Colors.grey,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isProcessing
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.nfc),
                const SizedBox(width: 10),
                Text(
                  isConnected 
                    ? 'AUTENTICAR CON NFC' 
                    : 'CONECTA ESP32 PRIMERO',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
      ),
    );
  }

  Widget _buildAlreadyAuthenticated(SecurityService security) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.3),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 10),
              Text(
                'Sesion activa',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const DashboardScreen()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'IR AL DASHBOARD',
              style: TextStyle(fontSize: 16),
            ),
          ),
        ),
      ],
    );
  }

  void _showUnlinkDialog(SecurityService security) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Desvincular scooter'),
        content: const Text(
          'Esta seguro? Esto eliminara la vinculacion y '
          'tendra que configurar el scooter nuevamente.'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await security.unlinkScooter();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Scooter desvinculado'),
                    backgroundColor: Colors.orange,
                  ),
                );
              }
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Desvincular'),
          ),
        ],
      ),
    );
  }
}