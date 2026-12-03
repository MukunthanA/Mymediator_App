import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:mymediator/conts/location_controller.dart';

final locationProvider = StateNotifierProvider<LocationNotifier, LocationState>((ref) {
  return LocationNotifier();
});

class LocationState {
  final String latitude;
  final String longitude;
  final String address;
  final bool isLoading;

  LocationState({
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.isLoading,
  });

  LocationState copyWith({
    String? latitude,
    String? longitude,
    String? address,
    bool? isLoading,
  }) {
    return LocationState(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LocationState &&
        other.latitude == latitude &&
        other.longitude == longitude &&
        other.address == address &&
        other.isLoading == isLoading;
  }

  @override
  int get hashCode {
    return latitude.hashCode ^
        longitude.hashCode ^
        address.hashCode ^
        isLoading.hashCode;
  }
}

class LocationNotifier extends StateNotifier<LocationState> {
  LocationNotifier() : super(LocationState(
    latitude: '0.0',
    longitude: '0.0',
    address: '',
    isLoading: false,
  )) {
    _initializeLocationListener();
  }

  void _initializeLocationListener() {
    // Initialize with current location if available
    if (Get.isRegistered<LocationController>()) {
      final locationController = Get.find<LocationController>();
      _updateFromController(locationController);
      
      // Listen to location changes using GetX's ever() method
      ever(locationController.latitude, (_) => _updateFromController(locationController));
      ever(locationController.longitude, (_) => _updateFromController(locationController));
      ever(locationController.currentAddress, (_) => _updateFromController(locationController));
      ever(locationController.isLoadingLocation, (_) => _updateFromController(locationController));
    }
  }

  void _updateFromController(LocationController controller) {
    state = LocationState(
      latitude: controller.latitudeStr,
      longitude: controller.longitudeStr,
      address: controller.formattedAddress,
      isLoading: controller.isLoadingLocation.value,
    );
  }

  void refreshLocation() {
    if (Get.isRegistered<LocationController>()) {
      Get.find<LocationController>().refreshLocation();
    }
  }
}