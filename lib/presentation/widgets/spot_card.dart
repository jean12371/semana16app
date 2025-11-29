// lib/presentation/widgets/spot_card.dart

import 'package:flutter/material.dart';
// 1. CORRECCIÓN: Ajustar la ruta del paquete a 'cocherajean'
import 'package:cocherajean/data/models/car_spot.dart';

class SpotCard extends StatelessWidget {
  final CarSpot spot;
  final VoidCallback? onTap;

  const SpotCard({
    Key? key,
    required this.spot,
    this.onTap,
  }) : super(key: key);

  // Determina el color basado en el estado del cupo
  Color _getColorForStatus(SpotStatus status) {
    switch (status) {
      case SpotStatus.available:
        return Colors.green.shade600;
      case SpotStatus.occupied:
        return Colors.red.shade600;
      case SpotStatus.reserved:
        return Colors.orange.shade600;
      default:
        return Colors.grey.shade600;
    }
  }

  // Determina el texto descriptivo
  String _getStatusText(SpotStatus status) {
    switch (status) {
      case SpotStatus.available:
        return 'DISPONIBLE';
      case SpotStatus.occupied:
        return 'OCUPADO';
      case SpotStatus.reserved:
        return 'RESERVADO';
      default:
        return 'DESCONOCIDO';
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColorForStatus(spot.status);
    final statusText = _getStatusText(spot.status);

    return InkWell(
      // Solo permite tap si el cupo está disponible.
      onTap: spot.status == SpotStatus.available ? onTap : null, 
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        // El color del Card ahora envuelve todo el Container
        color: color, 
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            // El BoxShadow se puede aplicar directamente en la Card o simplificarse.
            // Lo dejamos en el Container por si se desea más control visual.
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Número de Cupo Grande
              Text(
                spot.spotNumber,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              // Estado
              Text(
                statusText,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              // Tarifa por hora (informativo)
              Text(
                '\$${spot.hourlyRate.toStringAsFixed(2)} / hr',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}