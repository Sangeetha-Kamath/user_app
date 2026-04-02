class DeliveryLocation {
  final double lat;
  final double lng;
  final String timestamp;
  final bool isTracking;

  const DeliveryLocation({
    required this.lat,
    required this.lng,
    required this.timestamp,
    required this.isTracking,
  });
}