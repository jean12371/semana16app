// lib/presentation/screens/user/home_screen.dart

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// 1. CORRECCIÓN: Ajustar las rutas del paquete a 'cocherajean'
import 'package:cocherajean/config/constants.dart';
import 'package:cocherajean/data/services/reservation_service.dart';
import 'package:cocherajean/presentation/screens/user/history_screen.dart';
import 'package:cocherajean/presentation/screens/user/settings_screen.dart';

// Importar los nuevos componentes y modelos necesarios:
import 'package:cocherajean/data/models/car_spot.dart'; 
import 'package:cocherajean/presentation/widgets/spot_card.dart'; 


class HomeScreen extends StatelessWidget {
  final ReservationService _reservationService = ReservationService();

  @override
  Widget build(BuildContext context) {
    final userEmail = supabase.auth.currentUser?.email ?? 'Usuario';

    return Scaffold(
      appBar: AppBar(title: Text('🚗 Disponibilidad de Cochera')),
      // Menú Lateral (Drawer) para Navegación (Correcto)
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: Text('Bienvenido Cliente'),
              accountEmail: Text(userEmail),
              currentAccountPicture: CircleAvatar(
                child: Icon(Icons.person, size: 40),
              ),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
              ),
            ),
            ListTile(
              leading: Icon(Icons.history),
              title: Text('Mis Reservas (Historial)'),
              onTap: () {
                Navigator.pop(context); 
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => HistoryScreen()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.settings),
              title: Text('Configuración'),
              onTap: () {
                Navigator.pop(context); 
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => SettingsScreen()),
                );
              },
            ),
          ],
        ),
      ),
      
      // Panel de Ocupación
      body: StreamBuilder(
        stream: supabase
            .from('car_spots')
            .stream(primaryKey: ['id']).order('spot_number', ascending: true),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final spots = snapshot.data as List<dynamic>? ?? [];

          return GridView.builder(
            padding: const EdgeInsets.all(10),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.5,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: spots.length,
            itemBuilder: (context, index) {
              // 2. CORRECCIÓN: Usar el modelo CarSpot y el widget SpotCard
              
              // 2.1 Convertir el mapa de Supabase al modelo CarSpot
              final spotMap = spots[index] as Map<String, dynamic>;
              final spot = CarSpot.fromMap(spotMap);

              // 2.2 Definir la acción de reserva solo si está disponible
              final VoidCallback? onTapAction = spot.status == SpotStatus.available
                  ? () async {
                      await _confirmAndBook(context, spot.id, spot.spotNumber);
                    }
                  : null; // Null si no está disponible, desactiva el InkWell

              // 2.3 Retornar el widget modular SpotCard
              return SpotCard(
                spot: spot,
                onTap: onTapAction,
              );
            },
          );
        },
      ),
    );
  }

  // Función para confirmar la reserva (Mantiene la lógica de negocio)
  Future<void> _confirmAndBook(BuildContext context, int spotId, String spotNumber) async {
    final bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Confirmar Reserva'),
        content: Text('¿Desea reservar el Cupo $spotNumber y registrar la entrada ahora?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Cancelar')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: Text('Reservar')),
        ],
      ),
    ) ?? false;

    if (confirm) {
      try {
        await _reservationService.bookSpot(spotId);
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('✅ Cupo $spotNumber reservado. ¡Check-in exitoso!')));
        // Se sugiere navegar al historial para que el cliente haga check-out
        Navigator.of(context).push(MaterialPageRoute(builder: (context) => HistoryScreen()));
      } on PostgrestException catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error Supabase: ${e.message}')));
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al reservar: $e')));
      }
    }
  }
}