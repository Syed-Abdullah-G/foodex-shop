import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class AppUtils {
  // Dialog helper
  static void showLocationDialog({
    required BuildContext context,
    required String message,
    required VoidCallback onPressed,
    required String buttonText,
  }) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Location Access Needed"),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                onPressed();
              },
              child: Text(buttonText),
            ),
          ],
        );
      },
    );
  }

  // Location access logic
  static Future<Position?> getCurrentLocation(BuildContext context) async {
    // Check global location services
    if (!await Geolocator.isLocationServiceEnabled()) {
      showLocationDialog(
        context: context,
        message: "Please turn on location services from your device settings.",
        onPressed: () async => await Geolocator.openLocationSettings(),
        buttonText: "Open Settings",
      );
      return null;
    }

    // Check and request app permission
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        showLocationDialog(
          context: context,
          message: "Location permission is required to continue.",
          onPressed: () async => await Geolocator.openAppSettings(),
          buttonText: "Grant Permission",
        );
        return null;
      }
    }

    // Permanently denied
    if (permission == LocationPermission.deniedForever) {
      showLocationDialog(
        context: context,
        message: "Location permission is permanently denied. Please enable it in app settings.",
        onPressed: () async => await Geolocator.openAppSettings(),
        buttonText: "Open App Settings",
      );
      return null;
    }

    // All good — fetch location
    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 100,
      ),
    );
  }
}
