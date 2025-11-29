// lib/presentation/screens/check_in_out_screen.dart

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

// Importación de constantes que contiene la instancia 'supabase'
import 'package:cocherajean/config/constants.dart'; 
import 'package:cocherajean/data/models/reservation.dart';
import 'package:cocherajean/data/services/reservation_service.dart';


class CheckInOutScreen extends StatefulWidget {
  @override
  _CheckInOutScreenState createState() => _CheckInOutScreenState();
}

class _CheckInOutScreenState extends State<CheckInOutScreen> {
  final _reservationService = ReservationService();
  final _spotNumberController = TextEditingController();
  Reservation? _activeReservation;
  bool _isLoading = false;

  // 1. Buscar la reserva activa por el número de cupo
  Future<void> _searchActiveReservation(String spotNumber) async {
    // Asegurarse de que el número de cupo no esté vacío
    if (spotNumber.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Por favor, ingrese un número de cupo.')),
        );
        return;
    }

    setState(() {
      _isLoading = true;
      _activeReservation = null;
    });

    try {
      // 1. Buscar el ID del cupo por su número (Ej: 'A1')
      final List<Map<String, dynamic>> spotList = await supabase
          .from('car_spots')
          .select('id')
          .eq('spot_number', spotNumber.toUpperCase()); // Usar mayúsculas para consistencia

      if (spotList.isEmpty) {
          throw Exception('El cupo $spotNumber no existe.');
      }
      
      final spotId = spotList.first['id'] as int;

      // 2. Buscar la reserva activa (sin end_time) para ese cupo
      final reservationData = await supabase
          .from('reservations')
          .select('*')
          .eq('spot_id', spotId)
          // Usamos .filter() con 'is' que es la sintaxis más robusta para NULL 
          // si los métodos específicos están faltando en tu versión.
          .filter('end_time', 'is', null) 
          .limit(1)
          .maybeSingle();

      if (reservationData != null) {
        setState(() {
          _activeReservation = Reservation.fromMap(reservationData);
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No hay reserva activa en el cupo $spotNumber.')),
        );
      }
    } on PostgrestException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error Supabase: ${e.message}')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Cupo no encontrado o error: ${e.toString()}')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // ... (El resto de la clase _CheckInOutScreenState, incluyendo _performCheckout, build, etc., se mantiene igual)

  // 2. Realizar Check-out de la reserva activa
  Future<void> _performCheckout() async {
    if (_activeReservation == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final updatedRes = await _reservationService.checkoutSpot(_activeReservation!.id);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Salida exitosa. Costo: \$${updatedRes?.totalCost?.toStringAsFixed(2) ?? 'N/A'}'),
          duration: Duration(seconds: 5),
        ),
      );

      // Limpiar y resetear el estado tras un checkout exitoso
      setState(() {
        _activeReservation = null;
        _spotNumberController.clear();
      });

    } on PostgrestException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error Supabase al finalizar: ${e.message}')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al finalizar la reserva: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Registro de Entrada/Salida (Operador) 🔑')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- Sección de Búsqueda ---
            Text('Buscar Reserva por Número de Cupo:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            TextField(
              controller: _spotNumberController,
              decoration: InputDecoration(
                labelText: 'Ej: A1, B10',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                prefixIcon: Icon(Icons.pin_drop_outlined),
              ),
              textCapitalization: TextCapitalization.characters,
            ),
            SizedBox(height: 15),
            ElevatedButton.icon(
              onPressed: _isLoading ? null : () => _searchActiveReservation(_spotNumberController.text.trim()),
              icon: Icon(Icons.search),
              label: Text('Buscar Reserva Activa'),
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            
            SizedBox(height: 30),
            Divider(),
            
            // --- Sección de Detalles de Reserva Activa ---
            if (_isLoading)
              Center(child: Padding(
                padding: const EdgeInsets.only(top: 40.0),
                child: CircularProgressIndicator(),
              ))
            else if (_activeReservation != null)
              _buildReservationDetails(context)
            else
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Text('Ingrese el número de cupo para gestionar el Check-out.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[600])),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildReservationDetails(BuildContext context) {
    final res = _activeReservation!;
    final DateFormat formatter = DateFormat('dd/MM/yy HH:mm');

    // Calcular duración actual
    final duration = DateTime.now().difference(res.startTime);
    final totalHours = duration.inMinutes / 60.0;
    
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.lightBlue.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.blueAccent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Detalles de la Reserva Activa', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          SizedBox(height: 15),
          _detailRow(context, Icons.receipt, 'Reserva ID:', res.id.toString()),
          _detailRow(context, Icons.timer, 'Hora de Entrada:', formatter.format(res.startTime.toLocal())),
          _detailRow(context, Icons.access_time_filled, 'Tiempo Transcurrido:', '${totalHours.toStringAsFixed(2)} horas'),
          
          SizedBox(height: 30),
          
          ElevatedButton.icon(
            onPressed: _performCheckout,
            icon: Icon(Icons.payment),
            label: Text('FINALIZAR Y FACTURAR CHECK-OUT'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueAccent,
              foregroundColor: Colors.white,
              minimumSize: Size(double.infinity, 55),
              padding: EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(BuildContext context, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).primaryColor, size: 20),
          SizedBox(width: 10),
          Text(label, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          SizedBox(width: 5),
          Expanded(child: Text(value, style: TextStyle(fontSize: 16))),
        ],
      ),
    );
  }
}