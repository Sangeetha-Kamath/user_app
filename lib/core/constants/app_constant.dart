import 'package:google_maps_flutter/google_maps_flutter.dart';

class AppConstants {
  static const String googleApiKey = "AIzaSyDKrtd-WrIxDDcsNJCOwxho4VTg6pM70vw";
  static const String driverId = 'driver1';
  static const String drivers = 'drivers';
  static const String firebaseDriverPath = 'drivers/$driverId';

  // User / customer location (delivery destination)
  static const LatLng destination = LatLng(13.2128, 74.9988);

  static const String destinationTitle = 'Karkala bus stand';
}