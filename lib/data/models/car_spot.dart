// lib/data/models/car_spot.dart

enum SpotStatus { available, occupied, reserved }

class CarSpot {
  final int id;
  final String spotNumber;
  final SpotStatus status;
  final num hourlyRate;

  CarSpot({
    required this.id,
    required this.spotNumber,
    required this.status,
    required this.hourlyRate,
  });

  factory CarSpot.fromMap(Map<String, dynamic> map) {
    SpotStatus status;
    switch (map['status']) {
      case 'occupied':
        status = SpotStatus.occupied;
        break;
      case 'reserved':
        status = SpotStatus.reserved;
        break;
      case 'available':
      default:
        status = SpotStatus.available;
        break;
    }

    return CarSpot(
      id: map['id'] as int,
      spotNumber: map['spot_number'] as String,
      status: status,
      hourlyRate: map['hourly_rate'] as num,
    );
  }
}