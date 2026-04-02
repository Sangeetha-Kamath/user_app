import '../entities/delivery_location.dart';

abstract class TrackingRepository {
  Stream<DeliveryLocation?> listenDriverLocation(String driverId);
}