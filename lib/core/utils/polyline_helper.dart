import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class PolylineHelper {
  static Future<List<LatLng>> getPolylinePoints({
    required String googleApiKey,
    required LatLng origin,
    required LatLng destination,
  }) async {
    final polylinePoints = PolylinePoints(apiKey: googleApiKey);

    final result = await polylinePoints.getRouteBetweenCoordinates(
     
      request: PolylineRequest(
        origin: PointLatLng(origin.latitude, origin.longitude),
        destination: PointLatLng(destination.latitude, destination.longitude),
        mode: TravelMode.driving,
      ),
    );

    if (result.points.isEmpty) return [];

    return result.points
        .map((point) => LatLng(point.latitude, point.longitude))
        .toList();
  }
}