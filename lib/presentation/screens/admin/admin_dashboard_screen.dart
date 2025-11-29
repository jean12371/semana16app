// lib/presentation/screens/admin/admin_dashboard_screen.dart

import 'package:flutter/material.dart';
// 1. CORRECCIÓN: Ajustar las rutas del paquete a 'cocherajean'
import 'package:cocherajean/config/constants.dart';
import 'package:cocherajean/data/models/car_spot.dart';
import 'package:cocherajean/data/services/car_spot_service.dart';
import 'package:cocherajean/data/services/auth_service.dart'; 
import 'package:cocherajean/presentation/screens/admin/reports_screen.dart'; 
// 2. Importamos la pantalla de Check-in/out para operadores
import 'package:cocherajean/presentation/screens/check_in_out_screen.dart';


class AdminDashboardScreen extends StatelessWidget {
  final CarSpotService _spotService = CarSpotService();
  final AuthService _authService = AuthService(); 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Panel de Administración ⚙️'),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () async {
              await _authService.signOut();
            },
            tooltip: 'Cerrar Sesión',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text('Gestión de Cupos y Ocupación', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: StreamBuilder(
              stream: supabase
                  .from('car_spots')
                  .stream(primaryKey: ['id']).order('spot_number', ascending: true),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting || !snapshot.hasData) {
                  return Center(child: CircularProgressIndicator());
                }

                // Manejo de la conversión de datos
                final spots = (snapshot.data as List).map((map) => CarSpot.fromMap(map)).toList();

                return ListView.builder(
                  itemCount: spots.length,
                  itemBuilder: (context, index) {
                    final spot = spots[index];
                    return ListTile(
                      title: Text('Cupo: ${spot.spotNumber}'),
                      subtitle: Text('Tarifa: \$${spot.hourlyRate.toStringAsFixed(2)} | Estado: ${spot.status.name}'),
                      trailing: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: spot.status == SpotStatus.available ? Colors.green.shade700 : Colors.red.shade700,
                        ),
                        onPressed: () => _toggleSpotStatus(context, spot),
                        child: Text(spot.status == SpotStatus.available ? 'Ocupar' : 'Liberar'),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Divider(),
          
          // Sección de Navegación Rápida
          
          // 3. Añadimos la navegación a la pantalla de Check-in/out
          ListTile(
            title: Text('Registro Rápido de Entrada/Salida 🏎️'),
            trailing: Icon(Icons.access_time_filled),
            onTap: () {
              Navigator.of(context).push(MaterialPageRoute(builder: (context) => CheckInOutScreen()));
            },
          ),
          
          // Navegación a la pantalla de Reportes
          ListTile(
            title: Text('Facturación y Reportes 🧾'),
            trailing: Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.of(context).push(MaterialPageRoute(builder: (context) => ReportsScreen()));
            },
          ),
          // Espacio extra al final
          SizedBox(height: 10),
        ],
      ),
    );
  }

  void _toggleSpotStatus(BuildContext context, CarSpot spot) async {
    final newStatus = spot.status == SpotStatus.available ? 'occupied' : 'available'; 
    try {
      await _spotService.updateSpot(spot.id, status: newStatus);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Cupo ${spot.spotNumber} actualizado a $newStatus')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al actualizar: Asegúrese de tener permisos de Admin.')),
      );
    }
  }
}