import '../../domain/entities/delivery_location.dart';

class DeliveryLocationModel extends DeliveryLocation {
  const DeliveryLocationModel({
    required super.lat,
    required super.lng,
    required super.timestamp,
    required super.isTracking,
  });

  factory DeliveryLocationModel.fromMap(Map<dynamic, dynamic> map) {
    return DeliveryLocationModel(
       lat: (map['lat'] ?? 0).toDouble(),
      lng: (map['lng'] ?? 0).toDouble(),
      timestamp: map['timestamp']?.toString() ?? '',
      isTracking: map['isTracking'] ?? false,
    );
  }
}