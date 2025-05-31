import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../utils/toast/toast_notification.dart';

class LocationService {
  Position? currentPosition;
  StreamSubscription? subscription;

  locationPermission({VoidCallback? onPermissionGranted}) async {
    bool servicesEnabled;
    LocationPermission permission;

    servicesEnabled = await Geolocator.isLocationServiceEnabled();
    if (!servicesEnabled) {
      await Geolocator.openLocationSettings();
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      await Geolocator.openAppSettings();
    }

    if (permission == LocationPermission.deniedForever) {
      await Geolocator.openAppSettings();
      GToast.error(content: 'Location permission denied forever');
      return Future.error('Location permission denied forever');
    }

    {
      onPermissionGranted?.call();
    }
  }

  void startListeningLocation() {
    locationPermission(
      onPermissionGranted: () async {
        subscription = Geolocator.getPositionStream(
          locationSettings: Platform.isAndroid
          ? AndroidSettings(
            foregroundNotificationConfig: const ForegroundNotificationConfig(
              notificationTitle: 'Location Service',
              notificationText: 'Location Service is running',
              enableWakeLock: true,
            )
          ) : AppleSettings(
            accuracy: LocationAccuracy.high,
            activityType: ActivityType.fitness,
            pauseLocationUpdatesAutomatically: true,
            showBackgroundLocationIndicator: false,
          )
        ).listen((Position position) async {
          currentPosition = position;
          log('Current Position: ${currentPosition?.latitude} ${currentPosition?.longitude}');
        });
      },
    );
  }
}
