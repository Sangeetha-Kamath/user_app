import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:user_app/core/constants/app_constant.dart';

import '../model/delivery_location_model.dart';

class TrackingRemoteDataSource {
  final FirebaseDatabase firebaseDatabase;

  TrackingRemoteDataSource({required this.firebaseDatabase});

  Stream<DeliveryLocationModel?> listenDriverLocation(String driverId) {
    debugPrint('Listening to driver location for driverId: $driverId');
    final ref = firebaseDatabase.ref('${AppConstants.drivers}/$driverId');

    return ref.onValue.map((event) {
      debugPrint('Received data: ${event.snapshot.value}');
      final data = event.snapshot.value;

      if (data == null) return null;

      final map = Map<dynamic, dynamic>.from(data as Map);
      return DeliveryLocationModel.fromMap(map);
    });
  }
}