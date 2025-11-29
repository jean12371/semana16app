// lib/data/models/reservation.dart

import 'package:intl/intl.dart'; // Asegúrate de tener esta dependencia en pubspec.yaml

class Reservation {
  final int id;
  final int spotId;
  final String userId; // UUID
  final DateTime startTime;
  final DateTime? endTime; // Puede ser NULL para reservas activas
  final double? totalTimeHours; // Puede ser NULL
  final double? totalCost;     // Puede ser NULL
  final bool isPaid;
  final DateTime createdAt;

  Reservation({
    required this.id,
    required this.spotId,
    required this.userId,
    required this.startTime,
    this.endTime,
    this.totalTimeHours,
    this.totalCost,
    required this.isPaid,
    required this.createdAt,
  });

  factory Reservation.fromMap(Map<String, dynamic> map) {
    return Reservation(
      id: map['id'] as int,
      spotId: map['spot_id'] as int,
      userId: map['user_id'] as String,
      // Los timestamps de Supabase están en ISO 8601 (UTC). Usamos .toLocal() para la interfaz de usuario.
      startTime: DateTime.parse(map['start_time'] as String).toLocal(),
      endTime: map['end_time'] != null 
          ? DateTime.parse(map['end_time'] as String).toLocal() 
          : null,
      
      // Convertir numeric a double, puede ser null
      totalTimeHours: map['total_time_hours'] != null 
          ? (map['total_time_hours'] as num).toDouble() 
          : null,
      totalCost: map['total_cost'] != null 
          ? (map['total_cost'] as num).toDouble() 
          : null,
          
      isPaid: map['is_paid'] as bool,
      createdAt: DateTime.parse(map['created_at'] as String).toLocal(),
    );
  }

  // Método auxiliar para formatear la hora de entrada
  String get formattedStartTime {
    final formatter = DateFormat('dd/MM/yy HH:mm');
    return formatter.format(startTime);
  }
  
  // Método auxiliar para formatear la hora de salida (si existe)
  String get formattedEndTime {
    if (endTime == null) return 'Activa';
    final formatter = DateFormat('dd/MM/yy HH:mm');
    return formatter.format(endTime!);
  }
}