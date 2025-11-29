// lib/data/services/reservation_service.dart

import 'package:cocherajean/config/constants.dart';
import 'package:cocherajean/data/models/reservation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ReservationService {

  // =================================================================
  // 1. FUNCIÓN: Finalizar la Reserva y Calcular el Costo (Check-out)
  // Requiere la función RPC 'finish_reservation' en Supabase.
  // =================================================================
  Future<Reservation?> checkoutSpot(int reservationId) async {
    try {
      // Llama a la función RPC que establece end_time, calcula horas y costo.
      final List<dynamic> response = await supabase.rpc(
        'finish_reservation', 
        params: {
          'reservation_id_input': reservationId,
        }
      );

      // Si el RPC devuelve la fila actualizada
      if (response.isNotEmpty && response.first is Map) {
        return Reservation.fromMap(response.first as Map<String, dynamic>);
      }
      
      // Fallback: Si el RPC no devuelve datos (menos común)
      final updatedData = await supabase
          .from('reservations')
          .select('*')
          .eq('id', reservationId)
          .single();
          
      return Reservation.fromMap(updatedData);

    } on PostgrestException catch (e) {
      throw Exception('Fallo la operación de Check-out. Error: ${e.message}');
    } catch (e) {
      throw Exception('Error desconocido al finalizar la reserva: ${e.toString()}');
    }
  }

  // =================================================================
  // 2. FUNCIÓN: Obtener Historial de Reservas (getHistory)
  // NECESARIA PARA HistoryScreen
  // =================================================================
  Future<List<Reservation>> getHistory(String userId) async {
    try {
      final List<Map<String, dynamic>> response = await supabase
          .from('reservations')
          .select('*')
          .eq('user_id', userId)
          .order('start_time', ascending: false); // Las más recientes primero

      return response.map((map) => Reservation.fromMap(map)).toList();
      
    } on PostgrestException catch (e) {
      throw Exception('Fallo al cargar el historial. Error: ${e.message}');
    }
  }
  
  // =================================================================
  // 3. FUNCIÓN: Crear nueva reserva (Check-in)
  // ❌ CORRECCIÓN: Renombrada a bookSpot y obtiene userId internamente.
  // =================================================================
  Future<void> bookSpot(int spotId) async {
    // Obtiene el ID del usuario actualmente autenticado.
    final userId = supabase.auth.currentUser!.id; 

    try {
      await supabase.from('reservations').insert({
        'spot_id': spotId,
        'user_id': userId,
        'start_time': DateTime.now().toIso8601String(),
        'is_paid': false,
      });
    } on PostgrestException catch (e) {
      throw Exception('Fallo la operación de Check-in. Error: ${e.message}');
    }
  }
}