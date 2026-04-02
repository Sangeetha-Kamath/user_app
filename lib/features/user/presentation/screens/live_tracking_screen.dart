import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

import '../controller/live_tracking_controller.dart';

class LiveTrackingScreen extends StatefulWidget {
  final String driverId;

  const LiveTrackingScreen({
    super.key,
    required this.driverId,
  });

  @override
  State<LiveTrackingScreen> createState() => _LiveTrackingScreenState();
}

class _LiveTrackingScreenState extends State<LiveTrackingScreen> {
  bool _popupShown = false;

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      if (!mounted) return;
      context.read<LiveTrackingController>().startListening(widget.driverId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LiveTrackingController>(
      builder: (context, controller, child) {
        if (controller.shouldShowAlmostReachedPopup && !_popupShown) {
          _popupShown = true;

          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            _showAlmostReachedDialog(controller);
          });
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Track Delivery'),
          ),
          body: Stack(
            children: [
              GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: controller.destination,
                  zoom: 14,
                ),
                myLocationEnabled: false,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                markers: controller.markers,
                polylines: controller.polylines,
                onMapCreated: controller.setMapController,
              ),
              Positioned(
                left: 16,
                right: 16,
                top: 16,
                child: Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: controller.isLoading
                        ? const Row(
                            children: [
                              SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                              SizedBox(width: 12),
                              Text('Loading live tracking...'),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                controller.status,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 6),
                              if (controller.currentLocation != null)
                                Text(
                                  'Driver: ${controller.currentLocation!.lat}, ${controller.currentLocation!.lng}',
                                ),
                              const SizedBox(height: 4),
                              Text(
                                'Tracking: ${controller.isTracking ? "Active" : "Stopped"}',
                              ),
                              if (controller.distanceToDestination != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  'Distance: ${controller.distanceToDestination!.toStringAsFixed(0)} m',
                                ),
                              ],
                            ],
                          ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAlmostReachedDialog(LiveTrackingController controller) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Driver is almost there'),
          content: const Text(
            'Your delivery agent is almost at your location.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                controller.resetAlmostReachedPopupFlag();
                Navigator.of(dialogContext).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}