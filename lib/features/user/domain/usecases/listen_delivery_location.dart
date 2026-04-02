import '../entities/delivery_location.dart';
import '../repositories/tracking_repository.dart';

class ListenDeliveryLocation {
  final TrackingRepository repository;

  ListenDeliveryLocation(this.repository);

  Stream<DeliveryLocation?> call(String driverId) {
    return repository.listenDriverLocation(driverId);
  }
}