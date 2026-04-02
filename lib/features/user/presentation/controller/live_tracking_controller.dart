import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/constants/app_constant.dart';
import '../../../../core/utils/polyline_helper.dart';
import '../../domain/entities/delivery_location.dart';
import '../../domain/usecases/listen_delivery_location.dart';

class LiveTrackingController extends ChangeNotifier {
  final ListenDeliveryLocation listenDeliveryLocation;

  LiveTrackingController({
    required this.listenDeliveryLocation,
  });

  GoogleMapController? mapController;
  StreamSubscription<DeliveryLocation?>? _locationSubscription;

  DeliveryLocation? currentLocation;
  bool isLoading = true;
  bool isTracking = false;
  String status = 'Waiting for driver location...';

  final LatLng destination = AppConstants.destination;

  Marker? driverMarker;
  Marker? destinationMarker;

  Set<Polyline> polylines = {};

  double? distanceToDestination;

  LatLng? _lastPolylineUpdatePosition;
  LatLng? _lastCameraUpdatePosition;
  LatLng? _lastPolylineOrigin;

  DateTime? _lastPolylineUpdateTime;
  DateTime? _lastCameraUpdateTime;

  bool _isLoadingRoute = false;
  bool _shouldShowAlmostReachedPopup = false;
  bool _hasTriggeredAlmostReached = false;

  static const double _polylineUpdateDistanceThreshold = 10;
  static const double _cameraUpdateDistanceThreshold = 10;
  static const double _almostReachedDistanceThreshold = 100;

  bool get shouldShowAlmostReachedPopup => _shouldShowAlmostReachedPopup;

  void resetAlmostReachedPopupFlag() {
    _shouldShowAlmostReachedPopup = false;
  }

  void setMapController(GoogleMapController controller) {
    mapController = controller;
  }

  Future<void> startListening(String driverId) async {
    debugPrint('Starting to listen for driver location with driverId: $driverId');

    destinationMarker = Marker(
      markerId: const MarkerId('destination_marker'),
      position: destination,
      infoWindow: const InfoWindow(title: AppConstants.destinationTitle),
    );

    notifyListeners();

    await _locationSubscription?.cancel();

    _locationSubscription = listenDeliveryLocation(driverId).listen(
      (location) async {
        debugPrint(
          'Received driver location update: ${location?.lat}, ${location?.lng}, isTracking: ${location?.isTracking}',
        );

        if (location == null) {
          status = 'Driver location not available';
          isLoading = false;
          notifyListeners();
          return;
        }

        currentLocation = location;
        isTracking = location.isTracking;
        isLoading = false;

        final driverLatLng = LatLng(location.lat, location.lng);

        status = isTracking ? 'Driver is on the way' : 'Tracking stopped';

        // Always update marker immediately so it stays aligned visually
        _updateDriverMarker(driverLatLng);

        if (_shouldUpdatePolyline(driverLatLng)) {
          await _updatePolyline(driverLatLng);
          _lastPolylineUpdatePosition = driverLatLng;
          _lastPolylineUpdateTime = DateTime.now();
        }

        if (_shouldMoveCamera(driverLatLng)) {
          await _moveCamera(driverLatLng);
          _lastCameraUpdatePosition = driverLatLng;
          _lastCameraUpdateTime = DateTime.now();
        }

        _checkAlmostReached(driverLatLng);

        notifyListeners();
      },
      onError: (error) {
        debugPrint('Error listening to location: $error');
        isLoading = false;
        status = 'Error listening to location';
        notifyListeners();
      },
    );
  }

  void _updateDriverMarker(LatLng driverLatLng) {
    driverMarker = Marker(
      markerId: const MarkerId('driver_marker'),
      position: driverLatLng,
      infoWindow: const InfoWindow(title: 'Delivery Agent'),
    );
  }

  bool _shouldUpdatePolyline(LatLng currentLatLng) {
    if (_lastPolylineUpdatePosition == null ||
        _lastPolylineUpdateTime == null) {
      return true;
    }

    final distance = _calculateDistanceInMeters(
      _lastPolylineUpdatePosition!,
      currentLatLng,
    );

    return distance >= _polylineUpdateDistanceThreshold;
  }

  bool _shouldMoveCamera(LatLng currentLatLng) {
    if (_lastCameraUpdatePosition == null || _lastCameraUpdateTime == null) {
      return true;
    }

    final distance = _calculateDistanceInMeters(
      _lastCameraUpdatePosition!,
      currentLatLng,
    );

    return distance >= _cameraUpdateDistanceThreshold;
  }

  Future<void> _updatePolyline(LatLng origin) async {
    if (_isLoadingRoute) return;

    if (_lastPolylineOrigin != null) {
      final distanceFromLastRouteOrigin = _calculateDistanceInMeters(
        _lastPolylineOrigin!,
        origin,
      );

      if (distanceFromLastRouteOrigin < 3) {
        return;
      }
    }

    _isLoadingRoute = true;

    try {
      final points = await PolylineHelper.getPolylinePoints(
        googleApiKey: AppConstants.googleApiKey,
        origin: origin,
        destination: destination,
      );

      final routePoints = <LatLng>[origin];

      if (points.isNotEmpty) {
        routePoints.addAll(points);
      }

      routePoints.add(destination);

      polylines = {
        Polyline(
          polylineId: const PolylineId('route_polyline'),
          points: routePoints,
          width: 6,
          color: Colors.deepPurple, // changed polyline color
        ),
      };

      _lastPolylineOrigin = origin;
    } catch (e) {
      debugPrint('Polyline error: $e');

      polylines = {
        Polyline(
          polylineId: const PolylineId('route_polyline'),
          points: [origin, destination],
          width: 6,
          color: Colors.deepPurple, // changed polyline color
        ),
      };

      _lastPolylineOrigin = origin;
    } finally {
      _isLoadingRoute = false;
    }
  }

  Future<void> _moveCamera(LatLng driverLatLng) async {
    if (mapController == null) return;

    await mapController!.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: driverLatLng,
          zoom: 16,
        ),
      ),
    );
  }

  void _checkAlmostReached(LatLng driverLatLng) {
    distanceToDestination = _calculateDistanceInMeters(
      driverLatLng,
      destination,
    );

    debugPrint('Distance to destination: $distanceToDestination');

    if (_hasTriggeredAlmostReached) return;

    if (distanceToDestination! <= _almostReachedDistanceThreshold) {
      _hasTriggeredAlmostReached = true;
      _shouldShowAlmostReachedPopup = true;
    }
  }

  double _calculateDistanceInMeters(LatLng start, LatLng end) {
    const double earthRadius = 6371000;

    final dLat = _toRadians(end.latitude - start.latitude);
    final dLng = _toRadians(end.longitude - start.longitude);

    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(start.latitude)) *
            cos(_toRadians(end.latitude)) *
            sin(dLng / 2) *
            sin(dLng / 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c;
  }

  double _toRadians(double degree) {
    return degree * pi / 180;
  }

  Set<Marker> get markers {
    final Set<Marker> markerSet = {};

    if (driverMarker != null) {
      markerSet.add(driverMarker!);
    }

    if (destinationMarker != null) {
      markerSet.add(destinationMarker!);
    }

    return markerSet;
  }

  @override
  void dispose() {
    _locationSubscription?.cancel();
    mapController?.dispose();
    super.dispose();
  }
}