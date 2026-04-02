import '../../domain/entities/delivery_location.dart';
import '../../domain/repositories/tracking_repository.dart';
import '../datasource/tracking_remote_datasource.dart';

class TrackingRepositoryImpl implements TrackingRepository {
  final TrackingRemoteDataSource remoteDataSource;

  TrackingRepositoryImpl({required this.remoteDataSource});

  @override
  Stream<DeliveryLocation?> listenDriverLocation(String driverId) {
    return remoteDataSource.listenDriverLocation(driverId);
  }
}