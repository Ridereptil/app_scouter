import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración'),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'SCOOTER',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          const Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.speed),
                  title: Text('Velocidad máxima'),
                  trailing: Text('25 km/h'),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.thermostat),
                  title: Text('Alerta de temperatura'),
                  trailing: Text('60°C'),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.battery_alert),
                  title: Text('Alerta de batería'),
                  trailing: Text('15%'),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'APLICACIÓN',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Modo oscuro'),
                  subtitle: const Text('Activar tema oscuro'),
                  secondary: const Icon(Icons.dark_mode),  // Cambia leading por secondary
                  value: false,
                  onChanged: (_) {},
                ),
                const Divider(height: 1),
                const ListTile(
                  leading: Icon(Icons.language),
                  title: Text('Idioma'),
                  trailing: Text('Español'),
                ),
                const Divider(height: 1),
                const ListTile(
                  leading: Icon(Icons.notifications),
                  title: Text('Notificaciones'),
                  trailing: Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'ACERCA DE',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          Card(
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.info),
                  title: Text('Versión'),
                  trailing: Text('1.0.0'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.description),
                  title: const Text('Términos y condiciones'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Términos y condiciones')),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip),
                  title: const Text('Política de privacidad'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Política de privacidad')),
                    );
                  },
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Reiniciar app'),
                      content: const Text('¿Deseas reiniciar la aplicación?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancelar'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Reiniciando...')),
                            );
                          },
                          child: const Text('Reiniciar'),
                        ),
                      ],
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('REINICIAR APLICACIÓN'),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}