// lib/presentation/screens/user/history_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cocherajean/config/constants.dart';
import 'package:cocherajean/data/models/reservation.dart';
import 'package:cocherajean/data/services/reservation_service.dart';


// ❌ CORRECCIÓN 1: Convertir a StatefulWidget
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final ReservationService _reservationService = ReservationService();
  final DateFormat formatter = DateFormat('dd/MM/yy HH:mm');
  
  // ❌ CORRECCIÓN 2: Variable Future para la recarga
  late Future<List<Reservation>> _historyFuture;
  late final String currentUserId;

  @override
  void initState() {
    super.initState();
    // Es seguro usar `!` aquí porque esta pantalla solo se accede post-login.
    currentUserId = supabase.auth.currentUser!.id; 
    _historyFuture = _reservationService.getHistory(currentUserId);
  }

  // Método para forzar la recarga
  void _loadHistory() {
    setState(() {
      _historyFuture = _reservationService.getHistory(currentUserId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis Reservas y Historial 📜')),
      body: FutureBuilder<List<Reservation>>(
        // ❌ CORRECCIÓN 3: Usar la variable _historyFuture
        future: _historyFuture, 
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error al cargar el historial: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No tienes reservas registradas.'));
          }

          final reservations = snapshot.data!;

          return ListView.builder(
            itemCount: reservations.length,
            itemBuilder: (context, index) {
              final res = reservations[index];
              final isActive = res.endTime == null; // Reserva activa si no tiene hora de fin
              
              // Se usa .toLocal() en el modelo, por lo que solo usamos el objeto DateTime
              final startTimeFormatted = formatter.format(res.startTime);
              final endTimeFormatted = isActive ? 'Pendiente' : formatter.format(res.endTime!);
              
              final cardColor = isActive 
                  ? Colors.yellow.shade100 // Activa
                  : (res.isPaid ? Colors.green.shade50 : Colors.red.shade50); // Finalizada

              return Card(
                color: cardColor,
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: ListTile(
                  title: Text(isActive ? 'RESERVA ACTIVA ⏳' : 'Finalizada'),
                  subtitle: Text(
                    'Entrada: $startTimeFormatted\n'
                    'Salida: $endTimeFormatted\n'
                    'Costo: \$${res.totalCost?.toStringAsFixed(2) ?? 'Calculando...'}',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  isThreeLine: true,
                  trailing: isActive
                      ? ElevatedButton.icon(
                          icon: const Icon(Icons.exit_to_app, size: 18),
                          label: const Text('Check-out'),
                          onPressed: () => _showCheckoutDialog(context, res.id),
                        )
                      : res.isPaid
                          ? const Icon(Icons.paid, color: Colors.green, size: 30)
                          : const Icon(Icons.money_off, color: Colors.red, size: 30),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showCheckoutDialog(BuildContext context, int reservationId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmar Check-out'),
          content: const Text('¿Está seguro de que desea finalizar su reserva ahora? Se calculará el costo total.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              child: const Text('Confirmar Salida'),
              onPressed: () {
                Navigator.of(context).pop();
                _performCheckout(context, reservationId);
              },
            ),
          ],
        );
      },
    );
  }

  void _performCheckout(BuildContext context, int reservationId) async {
    try {
      final updatedRes = await _reservationService.checkoutSpot(reservationId);
      
      if (!mounted) return; // Asegurar que el widget aún existe

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Salida registrada. Costo total: \$${updatedRes?.totalCost?.toStringAsFixed(2) ?? 'Error'}'),
          duration: const Duration(seconds: 5),
        ),
      );
      
      // ❌ CORRECCIÓN 4: Forzar la recarga del FutureBuilder usando _loadHistory()
      _loadHistory();
      
    } on PostgrestException catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content: Text('Error de Supabase: ${e.message}')),
       );
    } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al procesar el check-out: $e')),
        );
    }
  }
}