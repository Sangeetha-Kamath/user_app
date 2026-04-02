import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:user_app/core/theme/app_theme.dart';

import 'features/user/data/datasource/tracking_remote_datasource.dart';
import 'features/user/data/repository/tracking_repository_impl.dart';
import 'features/user/domain/usecases/listen_delivery_location.dart';
import 'features/user/presentation/controller/live_tracking_controller.dart';
import 'features/user/presentation/screens/live_tracking_screen.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final firebaseDatabase = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL:
        'https://driver-app-3d44c-default-rtdb.asia-southeast1.firebasedatabase.app/',
  );

  final trackingRemoteDataSource = TrackingRemoteDataSource(
    firebaseDatabase: firebaseDatabase,
  );

  final repository = TrackingRepositoryImpl(
    remoteDataSource: trackingRemoteDataSource,
  );

  runApp(
    ChangeNotifierProvider(
      create: (_) => LiveTrackingController(
        listenDeliveryLocation: ListenDeliveryLocation(repository),
      ),
      child: const MyApp(),
    ),
  );
}



class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
     home: const LiveTrackingScreen(
        driverId: 'driver1',
      ),
    );
  }
}

