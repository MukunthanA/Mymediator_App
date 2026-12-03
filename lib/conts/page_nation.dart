import 'dart:async';
import 'dart:io';
import 'package:get/get.dart';
import 'package:mymediator/conts/location_controller.dart';
import 'package:mymediator/models/bike_service.dart';
import 'package:mymediator/models/car_service.dart';
import 'package:mymediator/models/electronics_service_model.dart';
import 'package:mymediator/models/property_service_model.dart';
import 'package:mymediator/providers/api_Repository.dart';
import 'package:mymediator/conts/comman_sucess_fail_popup.dart';

class PropertyServiceController extends GetxController {
  final locationController = Get.find<LocationController>();
  var propertyList = <PropertyService>[].obs;
  var isLoading = false.obs;
  var currentPage = 1.obs;
  var lastPage = 1;
  var isMoreLoading = false.obs;
  var currentFilters = <String, String>{}.obs;
  var errorMessage = ''.obs;
  Timer? _debounce;

  @override
  void onInit() {
    fetchInitialProperties();
    super.onInit();
  }

  void fetchInitialProperties({Map<String, String>? filters}) async {
    isLoading.value = true;
    errorMessage.value = '';

    if (filters != null) {
      currentFilters.value = filters;
      currentPage.value = 1;
    }

    try {
      final effectiveLat = (locationController.latitudeStr.isNotEmpty &&
              locationController.latitudeStr != "0.0")
          ? locationController.latitudeStr
          : "13.0827";
      final effectiveLng = (locationController.longitudeStr.isNotEmpty &&
              locationController.longitudeStr != "0.0")
          ? locationController.longitudeStr
          : "80.2707";

      var response = await PropertyServiceApi.fetchProperties(
        currentPage.value,
        filters: currentFilters,
        latitude: effectiveLat,
        longitude: effectiveLng,
      );

      // Fallback: If no properties found within current coordinates (e.g. emulator Mountain View),
      // fetch with Chennai coordinates (13.0827, 80.2707) so the user always sees real listings
      if ((response == null || response.data.data.isEmpty)) {
        final fallback = await PropertyServiceApi.fetchProperties(
          currentPage.value,
          filters: currentFilters,
          latitude: "13.0827",
          longitude: "80.2707",
        );
        if (fallback != null && fallback.data.data.isNotEmpty) {
          response = fallback;
        }
      }

      if (response != null) {
        propertyList.value = response.data.data;
        currentPage.value = response.data.currentPage;
        lastPage = response.data.lastPage;
      }
    } catch (e) {
      errorMessage.value = _getErrorMessage(e);
      if (Get.context != null) {
        showCommonPopup(
          context: Get.context!,
          type: PopupType.failure,
          message: errorMessage.value,
        );
      }
    } finally {
      isLoading.value = false;
    }
  }

  void fetchMoreProperties() async {
    if (currentPage.value >= lastPage || isMoreLoading.value) return;

    isMoreLoading.value = true;

    try {
      final effectiveLat = (locationController.latitudeStr.isNotEmpty &&
              locationController.latitudeStr != "0.0")
          ? locationController.latitudeStr
          : "13.0827";
      final effectiveLng = (locationController.longitudeStr.isNotEmpty &&
              locationController.longitudeStr != "0.0")
          ? locationController.longitudeStr
          : "80.2707";

      var response = await PropertyServiceApi.fetchProperties(
        currentPage.value + 1,
        filters: currentFilters,
        latitude: effectiveLat,
        longitude: effectiveLng,
      );

      if ((response == null || response.data.data.isEmpty)) {
        final fallback = await PropertyServiceApi.fetchProperties(
          currentPage.value + 1,
          filters: currentFilters,
          latitude: "13.0827",
          longitude: "80.2707",
        );
        if (fallback != null && fallback.data.data.isNotEmpty) {
          response = fallback;
        }
      }

      if (response != null) {
        propertyList.addAll(response.data.data);
        currentPage.value = response.data.currentPage;
      }
    } catch (e) {
      errorMessage.value = _getErrorMessage(e);
      if (Get.context != null) {
        showCommonPopup(
          context: Get.context!,
          type: PopupType.failure,
          message: 'Failed to load more properties: ${errorMessage.value}',
        );
      }
    } finally {
      isMoreLoading.value = false;
    }
  }

  void refreshProperties() {
    currentPage.value = 1;
    propertyList.clear();
    errorMessage.value = '';
    fetchInitialProperties();
  }

  void applyFilters(Map<String, String> filters) {
    fetchInitialProperties(filters: filters);
  }

  void search(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      final filters = Map<String, String>.from(currentFilters);
      if (query.isEmpty) {
        filters.remove('search');
      } else {
        filters['search'] = query;
      }
      applyFilters(filters);
    });
  }

  String _getErrorMessage(dynamic error) {
    if (error is TimeoutException) {
      return 'Request timed out. Please check your internet connection and try again.';
    } else if (error is SocketException) {
      return 'No internet connection. Please check your network settings.';
    } else if (error.toString().contains('401')) {
      return 'Session expired. Please login again.';
    } else if (error.toString().contains('500')) {
      return 'Server error. Please try again later.';
    } else {
      return 'Something went wrong. Please try again.';
    }
  }
}

class ElectronicsServiceController extends GetxController {
  final locationController = Get.find<LocationController>();
  var electronicsList = <ElectronicsService>[].obs;
  var isLoading = false.obs;
  var currentPage = 1.obs;
  var lastPage = 1;
  var isMoreLoading = false.obs;
  var currentFilters = <String, String>{}.obs;
  var errorMessage = ''.obs;
  Timer? _debounce;

  @override
  void onInit() {
    fetchInitialElectronics();
    super.onInit();
  }

  void fetchInitialElectronics({Map<String, String>? filters}) async {
    isLoading.value = true;
    errorMessage.value = '';

    if (filters != null) {
      currentFilters.value = filters;
      currentPage.value = 1; // Reset page if filters applied
    }

    try {
      final effectiveLat = (locationController.latitudeStr.isNotEmpty &&
              locationController.latitudeStr != "0.0")
          ? locationController.latitudeStr
          : "13.0827";
      final effectiveLng = (locationController.longitudeStr.isNotEmpty &&
              locationController.longitudeStr != "0.0")
          ? locationController.longitudeStr
          : "80.2707";

      var response = await ElectronicsServiceApi.fetchElectronics(
        currentPage.value,
        filters: currentFilters,
        latitude: effectiveLat,
        longitude: effectiveLng,
      );

      if (response == null || response.data.data.isEmpty) {
        final fallback = await ElectronicsServiceApi.fetchElectronics(
          currentPage.value,
          filters: currentFilters,
          latitude: "13.0827",
          longitude: "80.2707",
        );
        if (fallback != null && fallback.data.data.isNotEmpty) {
          response = fallback;
        }
      }

      if (response != null) {
        electronicsList.value = response.data.data;
        currentPage.value = response.data.currentPage;
        lastPage = response.data.lastPage;
      }
    } catch (e) {
      errorMessage.value = _getErrorMessage(e);
      if (Get.context != null) {
        showCommonPopup(
          context: Get.context!,
          type: PopupType.failure,
          message: errorMessage.value,
        );
      }
    } finally {
      isLoading.value = false;
    }
  }

  void fetchMoreElectronics() async {
    if (currentPage.value >= lastPage || isMoreLoading.value) return;

    isMoreLoading.value = true;

    try {
      final effectiveLat = (locationController.latitudeStr.isNotEmpty &&
              locationController.latitudeStr != "0.0")
          ? locationController.latitudeStr
          : "13.0827";
      final effectiveLng = (locationController.longitudeStr.isNotEmpty &&
              locationController.longitudeStr != "0.0")
          ? locationController.longitudeStr
          : "80.2707";

      var response = await ElectronicsServiceApi.fetchElectronics(
        currentPage.value + 1,
        filters: currentFilters,
        latitude: effectiveLat,
        longitude: effectiveLng,
      );

      if (response == null || response.data.data.isEmpty) {
        final fallback = await ElectronicsServiceApi.fetchElectronics(
          currentPage.value + 1,
          filters: currentFilters,
          latitude: "13.0827",
          longitude: "80.2707",
        );
        if (fallback != null && fallback.data.data.isNotEmpty) {
          response = fallback;
        }
      }
    } catch (e) {
      errorMessage.value = _getErrorMessage(e);
      if (Get.context != null) {
        showCommonPopup(
          context: Get.context!,
          type: PopupType.failure,
          message: 'Failed to load more electronics: ${errorMessage.value}',
        );
      }
    } finally {
      isMoreLoading.value = false;
    }
  }

  void refreshElectronics() {
    currentPage.value = 1;
    electronicsList.clear();
    errorMessage.value = '';
    fetchInitialElectronics();
  }

  void applyFilters(Map<String, String> filters) {
    fetchInitialElectronics(filters: filters);
  }

  void search(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      final filters = Map<String, String>.from(currentFilters);
      if (query.isEmpty) {
        filters.remove('search');
      } else {
        filters['search'] = query;
      }
      applyFilters(filters);
    });
  }

  String _getErrorMessage(dynamic error) {
    if (error is TimeoutException) {
      return 'Request timed out. Please check your internet connection and try again.';
    } else if (error is SocketException) {
      return 'No internet connection. Please check your network settings.';
    } else if (error.toString().contains('401')) {
      return 'Session expired. Please login again.';
    } else if (error.toString().contains('500')) {
      return 'Server error. Please try again later.';
    } else {
      return 'Something went wrong. Please try again.';
    }
  }
}

class CarServiceController extends GetxController {
  final locationController = Get.find<LocationController>();
  var carList = <CarService>[].obs;
  var isLoading = false.obs;
  var currentPage = 1.obs;
  var lastPage = 1;
  var isMoreLoading = false.obs;
  var currentFilters = <String, String>{}.obs;
  var errorMessage = ''.obs;
  Timer? _debounce;

  @override
  void onInit() {
    fetchInitialCars();
    super.onInit();
  }

  void fetchInitialCars({Map<String, String>? filters}) async {
    isLoading.value = true;
    errorMessage.value = '';

    if (filters != null) {
      currentFilters.value = filters;
      currentPage.value = 1;
    }

    try {
      final effectiveLat = (locationController.latitudeStr.isNotEmpty &&
              locationController.latitudeStr != "0.0")
          ? locationController.latitudeStr
          : "13.0827";
      final effectiveLng = (locationController.longitudeStr.isNotEmpty &&
              locationController.longitudeStr != "0.0")
          ? locationController.longitudeStr
          : "80.2707";

      var response = await CarServiceApi.fetchCars(
        currentPage.value,
        filters: currentFilters,
        latitude: effectiveLat,
        longitude: effectiveLng,
      );

      if (response == null || response.data.data.isEmpty) {
        final fallback = await CarServiceApi.fetchCars(
          currentPage.value,
          filters: currentFilters,
          latitude: "13.0827",
          longitude: "80.2707",
        );
        if (fallback != null && fallback.data.data.isNotEmpty) {
          response = fallback;
        }
      }

      if (response != null) {
        carList.value = response.data.data;
        currentPage.value = response.data.currentPage;
        lastPage = response.data.lastPage;
      }
    } catch (e) {
      errorMessage.value = _getErrorMessage(e);
      if (Get.context != null) {
        showCommonPopup(
          context: Get.context!,
          type: PopupType.failure,
          message: errorMessage.value,
        );
      }
    } finally {
      isLoading.value = false;
    }
  }

  void fetchMoreCars() async {
    if (currentPage.value >= lastPage || isMoreLoading.value) return;

    isMoreLoading.value = true;

    try {
      final effectiveLat = (locationController.latitudeStr.isNotEmpty &&
              locationController.latitudeStr != "0.0")
          ? locationController.latitudeStr
          : "13.0827";
      final effectiveLng = (locationController.longitudeStr.isNotEmpty &&
              locationController.longitudeStr != "0.0")
          ? locationController.longitudeStr
          : "80.2707";

      var response = await CarServiceApi.fetchCars(
        currentPage.value + 1,
        filters: currentFilters,
        latitude: effectiveLat,
        longitude: effectiveLng,
      );

      if (response == null || response.data.data.isEmpty) {
        final fallback = await CarServiceApi.fetchCars(
          currentPage.value + 1,
          filters: currentFilters,
          latitude: "13.0827",
          longitude: "80.2707",
        );
        if (fallback != null && fallback.data.data.isNotEmpty) {
          response = fallback;
        }
      }
    } catch (e) {
      errorMessage.value = _getErrorMessage(e);
      if (Get.context != null) {
        showCommonPopup(
          context: Get.context!,
          type: PopupType.failure,
          message: 'Failed to load more cars: ${errorMessage.value}',
        );
      }
    } finally {
      isMoreLoading.value = false;
    }
  }

  void refreshCars() {
    currentPage.value = 1;
    carList.clear();
    errorMessage.value = '';
    fetchInitialCars();
  }

  void applyFilters(Map<String, String> filters) {
    fetchInitialCars(filters: filters);
  }

  void search(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      final filters = Map<String, String>.from(currentFilters);
      if (query.isEmpty) {
        filters.remove('search');
      } else {
        filters['search'] = query;
      }
      applyFilters(filters);
    });
  }

  String _getErrorMessage(dynamic error) {
    if (error is TimeoutException) {
      return 'Request timed out. Please check your internet connection and try again.';
    } else if (error is SocketException) {
      return 'No internet connection. Please check your network settings.';
    } else if (error.toString().contains('401')) {
      return 'Session expired. Please login again.';
    } else if (error.toString().contains('500')) {
      return 'Server error. Please try again later.';
    } else {
      return 'Something went wrong. Please try again.';
    }
  }
}

class BikeServiceController extends GetxController {
  final locationController = Get.find<LocationController>();
  var bikeList = <BikeService>[].obs;
  var isLoading = false.obs;
  var currentPage = 1.obs;
  var lastPage = 1;
  var isMoreLoading = false.obs;
  var currentFilters = <String, String>{}.obs;
  var errorMessage = ''.obs;
  Timer? _debounce;

  @override
  void onInit() {
    fetchInitialBikes();
    super.onInit();
  }

  void fetchInitialBikes({Map<String, String>? filters}) async {
    isLoading.value = true;
    errorMessage.value = '';

    if (filters != null) {
      currentFilters.value = filters;
      currentPage.value = 1;
    }

    try {
      final effectiveLat = (locationController.latitudeStr.isNotEmpty &&
              locationController.latitudeStr != "0.0")
          ? locationController.latitudeStr
          : "13.0827";
      final effectiveLng = (locationController.longitudeStr.isNotEmpty &&
              locationController.longitudeStr != "0.0")
          ? locationController.longitudeStr
          : "80.2707";

      var response = await BikeServiceApi.fetchBikes(
        currentPage.value,
        filters: currentFilters,
        latitude: effectiveLat,
        longitude: effectiveLng,
      );

      if (response == null || response.data.data.isEmpty) {
        final fallback = await BikeServiceApi.fetchBikes(
          currentPage.value,
          filters: currentFilters,
          latitude: "13.0827",
          longitude: "80.2707",
        );
        if (fallback != null && fallback.data.data.isNotEmpty) {
          response = fallback;
        }
      }

      if (response != null) {
        bikeList.value = response.data.data;
        currentPage.value = response.data.currentPage;
        lastPage = response.data.lastPage;
      }
    } catch (e) {
      errorMessage.value = _getErrorMessage(e);
      if (Get.context != null) {
        showCommonPopup(
          context: Get.context!,
          type: PopupType.failure,
          message: errorMessage.value,
        );
      }
    } finally {
      isLoading.value = false;
    }
  }

  void fetchMoreBikes() async {
    if (currentPage.value >= lastPage || isMoreLoading.value) return;

    isMoreLoading.value = true;

    try {
      final effectiveLat = (locationController.latitudeStr.isNotEmpty &&
              locationController.latitudeStr != "0.0")
          ? locationController.latitudeStr
          : "13.0827";
      final effectiveLng = (locationController.longitudeStr.isNotEmpty &&
              locationController.longitudeStr != "0.0")
          ? locationController.longitudeStr
          : "80.2707";

      var response = await BikeServiceApi.fetchBikes(
        currentPage.value + 1,
        filters: currentFilters,
        latitude: effectiveLat,
        longitude: effectiveLng,
      );

      if (response == null || response.data.data.isEmpty) {
        final fallback = await BikeServiceApi.fetchBikes(
          currentPage.value + 1,
          filters: currentFilters,
          latitude: "13.0827",
          longitude: "80.2707",
        );
        if (fallback != null && fallback.data.data.isNotEmpty) {
          response = fallback;
        }
      }
    } catch (e) {
      errorMessage.value = _getErrorMessage(e);
      if (Get.context != null) {
        showCommonPopup(
          context: Get.context!,
          type: PopupType.failure,
          message: 'Failed to load more bikes: ${errorMessage.value}',
        );
      }
    } finally {
      isMoreLoading.value = false;
    }
  }

  void refreshBikes() {
    currentPage.value = 1;
    bikeList.clear();
    errorMessage.value = '';
    fetchInitialBikes();
  }

  void applyFilters(Map<String, String> filters) {
    fetchInitialBikes(filters: filters);
  }

  void search(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      final filters = Map<String, String>.from(currentFilters);
      if (query.isEmpty) {
        filters.remove('search');
      } else {
        filters['search'] = query;
      }
      applyFilters(filters);
    });
  }

  String _getErrorMessage(dynamic error) {
    if (error is TimeoutException) {
      return 'Request timed out. Please check your internet connection and try again.';
    } else if (error is SocketException) {
      return 'No internet connection. Please check your network settings.';
    } else if (error.toString().contains('401')) {
      return 'Session expired. Please login again.';
    } else if (error.toString().contains('500')) {
      return 'Server error. Please try again later.';
    } else {
      return 'Something went wrong. Please try again.';
    }
  }
}
