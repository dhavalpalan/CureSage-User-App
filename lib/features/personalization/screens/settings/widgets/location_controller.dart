import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';

class GeolocationController extends GetxController {
  final box = GetStorage();
  var isGeolocationEnabled = false.obs;
  var userAddress = "".obs;

  @override
  void onInit() {
    _loadGeolocationPreference();
    super.onInit();
  }

  void toggleGeolocation(bool value, BuildContext context) async {
    if (value) {
      bool permissionGranted = await _requestLocationPermission(context);
      if (permissionGranted) {
        isGeolocationEnabled.value = true;
        _saveGeolocationPreference(true);
        _getUserLocation(); // Fetch the location
      } else {
        isGeolocationEnabled.value = false;
        _saveGeolocationPreference(false);
      }
    } else {
      isGeolocationEnabled.value = false;
      _saveGeolocationPreference(false);
    }
  }

  Future<bool> _requestLocationPermission(BuildContext context) async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false; // User denied permission
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _showPermissionDialog(context);
      return false; // User permanently denied permission
    }

    return true; // Permission granted
  }

  void _getUserLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      debugPrint("User's Location: ${position.latitude}, ${position.longitude}");

      // ✅ Ensure geocoding plugin is ready before calling the method
      await Future.delayed(Duration(milliseconds: 500));

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        userAddress.value = "${place.street}, ${place.locality}, ${place.country}";
      }

    } catch (e) {
      debugPrint("Error getting location: $e");
    }
  }

  void _showPermissionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Location Permission Required"),
        content: const Text(
            "Please enable location permissions from settings to use this feature."),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  // Save geolocation preference using GetStorage
  void _saveGeolocationPreference(bool isEnabled) {
    box.write('geolocation_enabled', isEnabled);
  }

  // Load geolocation preference using GetStorage
  void _loadGeolocationPreference() {
    isGeolocationEnabled.value = box.read('geolocation_enabled') ?? false;

    // If geolocation is enabled, fetch the address again
    if (isGeolocationEnabled.value) {
      _getUserLocation();
    }
  }
}