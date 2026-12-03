import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mymediator/conts/page_nation.dart';
import 'package:mymediator/providers/api_controller.dart';
import 'package:mymediator/conts/comman_sucess_fail_popup.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

class LocationController extends GetxController with WidgetsBindingObserver {
  final _storage = const FlutterSecureStorage();

  static const double defaultLat = 13.0827;
  static const double defaultLng = 80.2707;
  static const String defaultAddress = "Chennai, Tamil Nadu";

  RxString currentAddress = defaultAddress.obs;
  RxDouble latitude = defaultLat.obs;
  RxDouble longitude = defaultLng.obs;
  RxBool isLocationEnabled = false.obs;
  RxBool isPermissionGranted = false.obs;
  RxBool isLoadingLocation = false.obs;

  bool hasUserSavedLocation = false;
  bool _isLocationRequestInProgress = false;
  final Completer<void> _initCompleter = Completer<void>();
  Future<void> get isInitialized => _initCompleter.future;

  bool _isPositionInIndia(double lat, double lng) {
    return lat >= 6.0 && lat <= 38.0 && lng >= 68.0 && lng <= 98.0;
  }

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _initializeLocation();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      checkLocationStatus();
    }
  }

  Future<void> _initializeLocation() async {
    try {
      await _loadStoredLocation();
      await checkLocationStatus();
    } catch (e) {
      debugPrint("Error initializing location: $e");
    } finally {
      if (!_initCompleter.isCompleted) {
        _initCompleter.complete();
      }
    }
    // If user has never selected/saved a location, automatically trigger fetch
    if (!hasUserSavedLocation) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        fetchCurrentLocation(isUserAction: false);
      });
    }
  }

  Future<void> _loadStoredLocation() async {
    try {
      String? lat = await _storage.read(key: 'latitude');
      String? lng = await _storage.read(key: 'longitude');
      String? address = await _storage.read(key: 'address');
      String? savedFlag = await _storage.read(key: 'user_has_saved_location');

      debugPrint("🔍 Stored location check: savedFlag=$savedFlag, address=$address, lat=$lat, lng=$lng");

      // 1. If user explicitly selected or searched location previously in this login session
      if (savedFlag == 'true' &&
          address != null &&
          address.trim().isNotEmpty) {
        final parsedLat = double.tryParse(lat ?? '0.0') ?? 0.0;
        final parsedLng = double.tryParse(lng ?? '0.0') ?? 0.0;

        latitude.value = (parsedLat != 0.0 && _isPositionInIndia(parsedLat, parsedLng))
            ? parsedLat
            : defaultLat;
        longitude.value = (parsedLng != 0.0 && _isPositionInIndia(parsedLat, parsedLng))
            ? parsedLng
            : defaultLng;
        currentAddress.value = address;
        hasUserSavedLocation = true;
        _refreshControllers();
        debugPrint("✅ Stored location restored: $address (${latitude.value}, ${longitude.value})");
        return;
      }

      // 2. Fallback check for any valid stored location
      if (lat != null && lng != null && address != null && address.trim().isNotEmpty) {
        final parsedLat = double.tryParse(lat) ?? 0.0;
        final parsedLng = double.tryParse(lng) ?? 0.0;
        final isDefaultChennai = address.trim().isEmpty ||
            address.trim() == defaultAddress ||
            address.trim().toLowerCase() == "chennai, tamil nadu" ||
            (parsedLat == defaultLat && parsedLng == defaultLng);

        if (!isDefaultChennai &&
            _isPositionInIndia(parsedLat, parsedLng) &&
            !address.toLowerCase().contains("mountain view") &&
            !address.toLowerCase().contains("california") &&
            !address.toLowerCase().contains("united states")) {
          latitude.value = parsedLat;
          longitude.value = parsedLng;
          currentAddress.value = address;
          hasUserSavedLocation = true;
          _refreshControllers();
          return;
        }
      }
    } catch (e) {
      debugPrint("⚠️ Error reading stored location: $e");
    }

    hasUserSavedLocation = false;
    latitude.value = defaultLat;
    longitude.value = defaultLng;
    currentAddress.value = defaultAddress;
  }

  Future<void> _saveLocation(double lat, double lng, String address) async {
    hasUserSavedLocation = true;
    try {
      await _storage.write(key: 'latitude', value: lat.toString());
      await _storage.write(key: 'longitude', value: lng.toString());
      await _storage.write(key: 'address', value: address);
      await _storage.write(key: 'user_has_saved_location', value: 'true');
      debugPrint("💾 Saved location to storage: $address ($lat, $lng)");
    } catch (e) {
      debugPrint("❌ Failed saving location: $e");
    }
  }

  Future<void> clearLocationOnLogout() async {
    hasUserSavedLocation = false;
    latitude.value = defaultLat;
    longitude.value = defaultLng;
    currentAddress.value = defaultAddress;
    try {
      await _storage.delete(key: 'latitude');
      await _storage.delete(key: 'longitude');
      await _storage.delete(key: 'address');
      await _storage.delete(key: 'user_has_saved_location');
    } catch (_) {}
    _refreshControllers();
  }

  Future<void> checkLocationStatus() async {
    isLocationEnabled.value = await Geolocator.isLocationServiceEnabled();
    LocationPermission permission = await Geolocator.checkPermission();
    isPermissionGranted.value = (permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always);
  }

  Future<void> openPermissionSettings() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.deniedForever ||
            permission == LocationPermission.denied) {
          await ph.openAppSettings();
        }
      } else {
        await ph.openAppSettings();
      }
      await checkLocationStatus();
    } catch (e) {
      debugPrint("Error opening permission settings: $e");
      try {
        await ph.openAppSettings();
      } catch (_) {}
    }
  }

  Future<void> openLocationSettings() async {
    try {
      await Geolocator.openLocationSettings();
      await checkLocationStatus();
    } catch (e) {
      debugPrint("Error opening location settings: $e");
    }
  }

  Future<bool> _handleLocationPermission({bool isUserAction = false}) async {
    // 1. Check if location services (GPS) are enabled on the device
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      isLocationEnabled.value = false;
      if (isUserAction) {
        _showLocationServiceDialog();
      }
      return false;
    }
    isLocationEnabled.value = true;

    // 2. Check and request location permission using Geolocator
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        isPermissionGranted.value = false;
        if (isUserAction) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (Get.context != null) {
              showCommonPopup(
                context: Get.context!,
                type: PopupType.failure,
                message: 'Location permissions are denied',
              );
            }
          });
        }
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      isPermissionGranted.value = false;
      if (isUserAction) {
        _showPermissionDeniedDialog();
      }
      return false;
    }

    isPermissionGranted.value = true;
    return true;
  }

  void _showLocationServiceDialog() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.context != null && Get.isDialogOpen != true) {
        Get.dialog(
          AlertDialog(
            title: const Text("Location Services Disabled"),
            content: const Text(
                "Please enable location services (GPS) to find your location."),
            actions: [
              TextButton(onPressed: () => Get.back(), child: const Text("Cancel")),
              TextButton(
                onPressed: () async {
                  Get.back();
                  await Geolocator.openLocationSettings();
                  // Try to fetch location again after a delay
                  Future.delayed(const Duration(seconds: 2), () {
                    fetchCurrentLocation();
                  });
                },
                child: const Text("Open Settings"),
              ),
            ],
          ),
          barrierDismissible: false,
        );
      }
    });
  }

  void _showPermissionDeniedDialog() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.context != null && Get.isDialogOpen != true) {
        Get.dialog(
          AlertDialog(
            title: const Text("Location Permission Required"),
            content:
                const Text("Please enable location permission from app settings."),
            actions: [
              TextButton(onPressed: () => Get.back(), child: const Text("Cancel")),
              TextButton(
                onPressed: () async {
                  Get.back();
                  await ph.openAppSettings();
                },
                child: const Text("Open Settings"),
              ),
            ],
          ),
          barrierDismissible: false,
        );
      }
    });
  }

  Future<void> fetchCurrentLocation({bool isUserAction = false}) async {
    // 1. Wait for local storage loading to complete
    if (!_initCompleter.isCompleted) {
      await _initCompleter.future;
    }

    // 2. If the user already saved their location and this is not a user-initiated action
    // (e.g. background check, tab switch, app resume), preserve the saved location until logout!
    if (!isUserAction && hasUserSavedLocation) {
      debugPrint("📍 User has saved location (${currentAddress.value}). Skipping passive GPS fetch.");
      await checkLocationStatus();
      return;
    }

    if (_isLocationRequestInProgress) return;

    _isLocationRequestInProgress = true;
    isLoadingLocation.value = true;
    
    // Set loading indicator if user has not yet saved a specific custom location
    if (!hasUserSavedLocation ||
        currentAddress.value.isEmpty ||
        currentAddress.value == defaultAddress ||
        currentAddress.value == "Location access denied" ||
        currentAddress.value == "Failed to get location" ||
        currentAddress.value == "Unable to get address" ||
        currentAddress.value == "Select location manually" ||
        currentAddress.value == "Location services disabled") {
      currentAddress.value = "Getting your location...";
    }

    try {
      bool hasPermission = await _handleLocationPermission(isUserAction: isUserAction);
      if (!hasPermission) {
        if (currentAddress.value == "Getting your location...") {
          if (!isPermissionGranted.value) {
            currentAddress.value = "Location access denied";
          } else if (!isLocationEnabled.value) {
            currentAddress.value = "Location services disabled";
          } else {
            currentAddress.value = "Location access denied";
          }
        }
        return;
      }

      // 1. Try cached/last known position for instant response
      Position? position;
      try {
        position = await Geolocator.getLastKnownPosition();
        if (position != null && _isPositionInIndia(position.latitude, position.longitude)) {
          if (!isUserAction && hasUserSavedLocation) return;
          latitude.value = position.latitude;
          longitude.value = position.longitude;
          await _resolveAddress(position, isUserAction: isUserAction);
        }
      } catch (_) {}

      // 2. Fetch fresh position with high accuracy & 8s timeout
      try {
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 8),
        );
        if (_isPositionInIndia(position.latitude, position.longitude)) {
          if (!isUserAction && hasUserSavedLocation) return;
          latitude.value = position.latitude;
          longitude.value = position.longitude;
          await _resolveAddress(position, isUserAction: isUserAction);
        }
      } catch (_) {
        // Fallback to low/balanced accuracy if high accuracy timed out (e.g. indoors)
        try {
          position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.low,
            timeLimit: const Duration(seconds: 5),
          );
          if (_isPositionInIndia(position.latitude, position.longitude)) {
            if (!isUserAction && hasUserSavedLocation) return;
            latitude.value = position.latitude;
            longitude.value = position.longitude;
            await _resolveAddress(position, isUserAction: isUserAction);
          }
        } catch (_) {}
      }

      if (currentAddress.value.isEmpty ||
          currentAddress.value == "Getting your location...") {
        currentAddress.value = defaultAddress;
      } else if (isUserAction) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (Get.context != null) {
            showCommonPopup(
              context: Get.context!,
              type: PopupType.success,
              message: 'Successfully got your current location',
            );
          }
        });
      }
    } catch (e) {
      if (currentAddress.value.isEmpty ||
          currentAddress.value == "Getting your location...") {
        currentAddress.value = defaultAddress;
      }
      if (isUserAction) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (Get.context != null) {
            showCommonPopup(
              context: Get.context!,
              type: PopupType.failure,
              message: 'Failed to get location: ${e.toString()}',
            );
          }
        });
      }
    } finally {
      isLoadingLocation.value = false;
      _isLocationRequestInProgress = false;
      _refreshControllers();
    }
  }

  Future<void> _resolveAddress(Position position, {bool isUserAction = false}) async {
    if (!isUserAction && hasUserSavedLocation) return;
    String resolved = "";

    // 1. Try native placemark geocoding
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      ).timeout(const Duration(seconds: 4));

      if (placemarks.isNotEmpty) {
        resolved = _formatAddress(placemarks.first);
      }
    } catch (e) {
      debugPrint("Native geocoding error: $e");
    }

    // 2. Fallback to Google Maps Reverse Geocoding API if native geocoding failed
    if (resolved.isEmpty || resolved == "Unknown location") {
      try {
        final url = Uri.parse(
          "https://maps.googleapis.com/maps/api/geocode/json?latlng=${position.latitude},${position.longitude}&key=AIzaSyDpAwWixX0RpZRLKOibcQmEVS65XVVM_mY",
        );
        final res = await http.get(url).timeout(const Duration(seconds: 4));
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body);
          if (data['results'] != null && (data['results'] as List).isNotEmpty) {
            final components = data['results'][0]['address_components'] as List;
            String? subLocality;
            String? locality;
            for (var c in components) {
              final types = c['types'] as List;
              if (types.contains('sublocality') || types.contains('sublocality_level_1')) {
                subLocality = c['long_name'];
              } else if (types.contains('locality')) {
                locality = c['long_name'];
              }
            }
            if (subLocality != null && locality != null) {
              resolved = "$subLocality, $locality";
            } else if (locality != null) {
              resolved = locality;
            } else if (subLocality != null) {
              resolved = subLocality;
            }
          }
        }
      } catch (e) {
        debugPrint("Google reverse geocoding fallback error: $e");
      }
    }

    if (resolved.isNotEmpty && resolved != "Unknown location") {
      currentAddress.value = resolved;
      hasUserSavedLocation = true;
      await _saveLocation(position.latitude, position.longitude, resolved);
    } else {
      final fallback = "${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}";
      currentAddress.value = fallback;
      hasUserSavedLocation = true;
      await _saveLocation(position.latitude, position.longitude, fallback);
    }
  }

  /// ⭐ FINAL UPDATED ADDRESS FORMAT (State + District removed)
  String _formatAddress(Placemark place) {
    List<String> addressParts = [];

    if (place.subLocality?.isNotEmpty == true) {
      addressParts.add(place.subLocality!);
    }

    if (place.locality?.isNotEmpty == true) {
      addressParts.add(place.locality!);
    }

    // ❌ NO DISTRICT
    // if (place.subAdministrativeArea?.isNotEmpty == true) {
    //   addressParts.add(place.subAdministrativeArea!);
    // }

    // ❌ NO STATE
    // if (place.administrativeArea?.isNotEmpty == true) {
    //   addressParts.add(place.administrativeArea!);
    // }

    return addressParts.isNotEmpty
        ? addressParts.join(', ')
        : "Unknown location";
  }

  Future<void> updateLocationManually({
    required String address,
    required double lat,
    required double lng,
  }) async {
    double finalLat = lat;
    double finalLng = lng;

    if (finalLat == 0.0 || finalLng == 0.0) {
      try {
        final locations = await locationFromAddress(address);
        if (locations.isNotEmpty) {
          finalLat = locations.first.latitude;
          finalLng = locations.first.longitude;
        }
      } catch (e) {
        debugPrint("Geocoding failed for manual address: $e");
      }
    }

    if (finalLat == 0.0 && finalLng == 0.0) {
      finalLat = defaultLat;
      finalLng = defaultLng;
    }

    latitude.value = finalLat;
    longitude.value = finalLng;
    currentAddress.value = address;
    hasUserSavedLocation = true;
    await _saveLocation(finalLat, finalLng, address);

    _refreshControllers();
  }

  void _refreshControllers() {
    try {
      if (Get.isRegistered<PropertyServiceController>()) {
        Get.find<PropertyServiceController>().refreshProperties();
      }
    } catch (_) {}
    try {
      if (Get.isRegistered<ElectronicsServiceController>()) {
        Get.find<ElectronicsServiceController>().refreshElectronics();
      }
    } catch (_) {}
    try {
      if (Get.isRegistered<CarServiceController>()) {
        Get.find<CarServiceController>().refreshCars();
      }
    } catch (_) {}
    try {
      if (Get.isRegistered<BikeServiceController>()) {
        Get.find<BikeServiceController>().refreshBikes();
      }
    } catch (_) {}
  }

  Future<void> refreshLocation() async {
    await fetchCurrentLocation();
  }

  Future<bool> isLocationAvailable() async {
    await checkLocationStatus();
    return isLocationEnabled.value && isPermissionGranted.value;
  }

  void refreshAllProviders(WidgetRef ref) {
    ref.invalidate(propertyPopularProvider);
    ref.invalidate(mostorrecentProvider);
    ref.invalidate(carfreshProvider);
    ref.invalidate(carmostorrecentProvider);
    ref.invalidate(electronicsPopularProvider);
    ref.invalidate(electronicsMostRecentProvider);
    ref.invalidate(bikefreshProvider);
    ref.invalidate(bikemostorrecentProvider);
  }

  String get formattedAddress =>
      currentAddress.value.isNotEmpty ? currentAddress.value : defaultAddress;
  String get latitudeStr {
    if (latitude.value != 0.0 &&
        _isPositionInIndia(latitude.value, longitude.value)) {
      return latitude.value.toString();
    }
    return defaultLat.toString();
  }

  String get longitudeStr {
    if (longitude.value != 0.0 &&
        _isPositionInIndia(latitude.value, longitude.value)) {
      return longitude.value.toString();
    }
    return defaultLng.toString();
  }
}
