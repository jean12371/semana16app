// lib/data/services/car_spot_service.dart

// 1. Corregir la importación de configuración
// Antes: import 'package:parking_manager_app/config/constants.dart';
import 'package:cocherajean/config/constants.dart'; 

// 2. Corregir la importación del modelo de datos
// Antes: import 'package:parking_manager_app/data/models/car_spot.dart';
import 'package:cocherajean/data/models/car_spot.dart';

class CarSpotService {
  final _table = 'car_spots';

  // 📊 Obtener todos los cupos (útil para el dashboard de admin)
  Future<List<CarSpot>> getAllSpots() async {
    // La consulta a Supabase es correcta.
    final response = await supabase
        .from(_table)
        .select('*')
        .order('spot_number', ascending: true);

    // Mapeo correcto de la respuesta JSON a la lista de modelos CarSpot.
    return (response as List).map((map) => CarSpot.fromMap(map)).toList();
  }

  // 🔄 Actualizar estado o tarifa (Solo Admin - cubierto por RLS)
  Future<void> updateSpot(int spotId, {String? status, num? hourlyRate}) async {
    final Map<String, dynamic> updates = {};
    if (status != null) updates['status'] = status;
    if (hourlyRate != null) updates['hourly_rate'] = hourlyRate;

    if (updates.isNotEmpty) {
      // Lógica de actualización a Supabase correcta (uso de .update().eq()).
      await supabase.from(_table).update(updates).eq('id', spotId);
    }
  }
}