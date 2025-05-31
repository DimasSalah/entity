// lib/app/modules/admin/controllers/add_location_mixin.dart
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:entity/app/data/models/location_model.dart';
import 'package:entity/app/data/services/auth_service.dart';
import 'package:entity/core/location/location_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

mixin AddLocationMixin on GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService = Get.find<AuthService>();
  final LocationService locationService = LocationService();

  // Map controller
  final mapController = MapController();

  // Controllers for form fields
  final nameController = TextEditingController();
  final addressController = TextEditingController();
  final radiusController = TextEditingController(
    text: '100',
  ); // Default radius 100m

  // Selected location
  final Rx<LatLng?> selectedLocation = Rx<LatLng?>(null);
  final RxString selectedAddress = ''.obs;

  // Loading states
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;

  // List of locations
  final RxList<LocationModel> locations = <LocationModel>[].obs;

  // Geofencing state
  final RxBool isInsideGeofence = false.obs;
  final RxString currentGeofenceName = ''.obs;

  // Selected location for edit/view
  final Rx<LocationModel?> selectedLocationItem = Rx<LocationModel?>(null);

  final Rx<LatLng?> currentLocation = Rx<LatLng?>(null);

  @override
  void onInit() {
    super.onInit();
    fetchLocations();
    initLocationTracking();
    getCurrentLocationAndCenterMap();
  }

  @override
  void onClose() {
    nameController.dispose();
    addressController.dispose();
    radiusController.dispose();
    locationService.subscription?.cancel();
    super.onClose();
  }

  void zoomOutMap() {
    mapController.move(
      mapController.camera.center,
      mapController.camera.zoom - 1,
    );
  }

  void zoomInMap() {
    mapController.move(
      mapController.camera.center,
      mapController.camera.zoom + 1,
    );
  }

  // Initialize location tracking
  Future<void> initLocationTracking() async {
    await locationService.locationPermission(
      onPermissionGranted: () {
        locationService.startListeningLocation();
        // Start checking geofences periodically
        checkGeofencesRegularly();
      },
    );
  }

  // Regularly check geofences
  void checkGeofencesRegularly() {
    // Check every 10 seconds if user is inside a geofence
    Timer.periodic(const Duration(seconds: 10), (timer) {
      checkIfInsideAnyGeofence();
    });
  }

  // Check if user is inside any geofence
  Future<void> checkIfInsideAnyGeofence() async {
    try {
      if (locationService.currentPosition == null || locations.isEmpty) {
        return;
      }

      final currentLat = locationService.currentPosition!.latitude;
      final currentLng = locationService.currentPosition!.longitude;

      bool foundInside = false;
      String insideLocationName = '';

      for (var location in locations) {
        double distance = Geolocator.distanceBetween(
          currentLat,
          currentLng,
          location.latitude,
          location.longitude,
        );

        if (distance <= location.radius) {
          foundInside = true;
          insideLocationName = location.name;
          break;
        }
      }

      isInsideGeofence.value = foundInside;
      currentGeofenceName.value = insideLocationName;
    } catch (e) {
      print('Error checking geofence: $e');
    }
  }

  // Fetch all locations from Firestore
  Future<void> fetchLocations() async {
    try {
      isLoading.value = true;

      final snapshot = await _firestore.collection('locations').get();

      locations.value =
          snapshot.docs.map((doc) => LocationModel.fromFirestore(doc)).toList();

      checkIfInsideAnyGeofence();
    } catch (e) {
      print('Error fetching locations: $e');
      Get.snackbar(
        'Error',
        'Failed to fetch locations',
        backgroundColor: Colors.red.withOpacity(0.7),
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Get current location and center map
  Future<void> getCurrentLocationAndCenterMap() async {
    try {
      await locationService.locationPermission(
        onPermissionGranted: () async {
          Position position = await Geolocator.getCurrentPosition();

          LatLng currentLatLng = LatLng(position.latitude, position.longitude);
          print('Current LatLng: $currentLatLng');

          // Update selected location
          currentLocation.value = currentLatLng;
          selectedLocation.value = currentLatLng;

          // Update map first, lalu move camera
          update(['map']);

          // Berikan sedikit waktu untuk FlutterMap dirender ulang
          await Future.delayed(Duration(milliseconds: 100));

          // Kemudian pindahkan posisi peta
          mapController.move(currentLatLng, 15.0);
          print(
            'Map moved to: ${mapController.camera.center} with zoom: ${mapController.camera.zoom}',
          );

          // Try to get address
          try {
            List<Placemark> placemarks = await placemarkFromCoordinates(
              position.latitude,
              position.longitude,
            );

            if (placemarks.isNotEmpty) {
              Placemark place = placemarks.first;
              String address =
                  "${place.street}, ${place.locality}, ${place.country}";
              selectedAddress.value = address;
              addressController.text = address;
            }
          } catch (e) {
            print('Error getting address: $e');
            selectedAddress.value = 'Selected Location';
            addressController.text = 'Selected Location';
          }
        },
      );
    } catch (e) {
      print('Error getting current location: $e');
    }
  }

  // Update selected location and address
  void updateSelectedLocation(LatLng location, {String? address}) async {
    selectedLocation.value = location;

    if (address != null) {
      selectedAddress.value = address;
      addressController.text = address;
    } else {
      // Try to fetch address from coordinates
      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(
          location.latitude,
          location.longitude,
        );

        if (placemarks.isNotEmpty) {
          Placemark place = placemarks.first;
          String newAddress =
              "${place.street}, ${place.locality}, ${place.country}";
          selectedAddress.value = newAddress;
          addressController.text = newAddress;
        } else {
          selectedAddress.value = 'Selected Location';
          addressController.text = 'Selected Location';
        }
        update(['map']);
      } catch (e) {
        print('Error getting address: $e');
        selectedAddress.value = 'Selected Location';
        addressController.text = 'Selected Location';
      }
    }
  }

  // Save location to Firestore
  Future<void> saveLocation() async {
    // Validate inputs
    if (nameController.text.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter a name for this location',
        backgroundColor: Colors.red.withOpacity(0.7),
        colorText: Colors.white,
      );
      return;
    }

    if (selectedLocation.value == null) {
      Get.snackbar(
        'Error',
        'Please select a location on the map',
        backgroundColor: Colors.red.withOpacity(0.7),
        colorText: Colors.white,
      );
      return;
    }

    final double radius = double.tryParse(radiusController.text) ?? 100;
    if (radius <= 0) {
      Get.snackbar(
        'Error',
        'Please enter a valid radius (greater than 0)',
        backgroundColor: Colors.red.withOpacity(0.7),
        colorText: Colors.white,
      );
      return;
    }

    try {
      isSaving.value = true;

      final String? userId = _authService.getCurrentUserId();
      if (userId == null) {
        Get.snackbar(
          'Error',
          'You must be logged in to add locations',
          backgroundColor: Colors.red.withOpacity(0.7),
          colorText: Colors.white,
        );
        return;
      }

      final locationData = {
        'name': nameController.text.trim(),
        'address': addressController.text.trim(),
        'latitude': selectedLocation.value!.latitude,
        'longitude': selectedLocation.value!.longitude,
        'radius': radius,
        'createdAt': FieldValue.serverTimestamp(),
        'createdBy': userId,
      };

      // Add to Firestore
      await _firestore.collection('locations').add(locationData);

      // Clear form
      clearForm();

      // Refresh locations list
      await fetchLocations();

      Get.snackbar(
        'Success',
        'Location added successfully',
        backgroundColor: Colors.green.withOpacity(0.7),
        colorText: Colors.white,
      );
    } catch (e) {
      print('Error saving location: $e');
      Get.snackbar(
        'Error',
        'Failed to save location',
        backgroundColor: Colors.red.withOpacity(0.7),
        colorText: Colors.white,
      );
    } finally {
      isSaving.value = false;
    }
  }

  // Clear form fields
  void clearForm() {
    nameController.clear();
    addressController.clear();
    radiusController.text = '100';
    selectedLocation.value = null;
    selectedAddress.value = '';
  }

  // Delete a location
  Future<void> deleteLocation(String locationId) async {
    try {
      await _firestore.collection('locations').doc(locationId).delete();
      await fetchLocations();

      Get.snackbar(
        'Success',
        'Location deleted successfully',
        backgroundColor: Colors.green.withOpacity(0.7),
        colorText: Colors.white,
      );
    } catch (e) {
      print('Error deleting location: $e');
      Get.snackbar(
        'Error',
        'Failed to delete location',
        backgroundColor: Colors.red.withOpacity(0.7),
        colorText: Colors.white,
      );
    }
  }

  // Select a location for viewing details
  void selectLocation(LocationModel location) {
    selectedLocationItem.value = location;
    mapController.move(LatLng(location.latitude, location.longitude), 15.0);
  }

  // Check if user is allowed to detect music
  bool canDetectMusic() {
    return isInsideGeofence.value;
  }
}
