import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:mymediator/conts/location_controller.dart';
import 'package:mymediator/conts/page_nation.dart';
import 'package:mymediator/models/auth_models/forgot_password_model.dart';
import 'package:mymediator/models/auth_models/login_model.dart';
import 'package:mymediator/models/auth_models/resgister_model.dart';
import 'package:mymediator/models/auth_models/send_otp_model.dart';
import 'package:mymediator/models/auth_models/verfiy_otp_model.dart';
import 'package:mymediator/models/bike_descripition_model.dart';
import 'package:mymediator/models/bike_edit_model.dart';
import 'package:mymediator/models/bike_enqury_list_model.dart';
import 'package:mymediator/models/bike_fresh_model.dart';
import 'package:mymediator/models/bike_model.dart' show BikeModel;
import 'package:mymediator/models/bike_most_model.dart';
import 'package:mymediator/models/bike_post_details_model.dart';
import 'package:mymediator/models/car_descripition_model.dart';
import 'package:mymediator/models/car_edit_model.dart';
import 'package:mymediator/models/car_enquriy_list_user_model.dart';
import 'package:mymediator/models/car_fresh_model.dart';
import 'package:mymediator/models/car_most_or_recent_model.dart';
import 'package:mymediator/models/car_post_details_model.dart';
import 'package:mymediator/models/carlist_model.dart';
import 'package:mymediator/models/catgories_model.dart';
import 'package:mymediator/models/descripition_property_model.dart';
import 'package:mymediator/models/electronic_post_details%20_model.dart';
import 'package:mymediator/models/electronics_descripition.dart';
import 'package:mymediator/models/electronics_edit_model.dart';
import 'package:mymediator/models/electronics_enquriy_listuser_model.dart';
import 'package:mymediator/models/electronics_model.dart';
import 'package:mymediator/models/electronics_most_recent.dart';
import 'package:mymediator/models/electronics_popular_model.dart';
import 'package:mymediator/models/formporperty_model.dart';
import 'package:mymediator/models/most_recent_model.dart';
import 'package:mymediator/models/notification_model.dart';
import 'package:mymediator/models/packagescreen/package_screen_model.dart';
import 'package:mymediator/models/popluar_list_model.dart';
import 'package:mymediator/models/porperty_lists.dart';
import 'package:mymediator/models/post_detailspro_model.dart';
import 'package:mymediator/models/profile_get_model.dart';
import 'package:mymediator/models/property_edit_model.dart';
import 'package:mymediator/models/property_enquriy_list_model.dart';
import 'package:mymediator/models/property_service_model.dart';
import 'package:mymediator/models/slider_model.dart';
import 'package:mymediator/models/subcatorgies_model.dart';
import 'package:mymediator/models/subcripition_model.dart';
import 'package:mymediator/models/tems_model.dart';
import 'package:mymediator/providers/api_Repository.dart';
import 'package:mymediator/providers/api_conts.dart';
import 'package:mymediator/providers/loctaionvalue.dart';
import 'package:tuple/tuple.dart';

final registerRepositoryProvider = Provider((ref) => ApiRepository());

final registerUserProvider = FutureProvider.family
    .autoDispose<Map<String, dynamic>, RegisterModel>(
        (ref, registerModel) async {
  final repo = ref.read(registerRepositoryProvider);
  return repo.registerUser(ConstsApi.register, registerModel);
});
final forgotPasswordRepositoryProvider = Provider((ref) => ApiRepository());

final forgotPasswordProvider = FutureProvider.family
    .autoDispose<Map<String, dynamic>, ForgotPasswordModel>(
  (ref, model) async {
    final repo = ref.read(forgotPasswordRepositoryProvider);
    return repo.forgotPassword(ConstsApi.forgotpassword, model);
  },
);

final verifyOtpRepositoryProvider = Provider((ref) => ApiRepository());

final verifyOtpProvider =
    FutureProvider.family.autoDispose<Map<String, dynamic>, VerifyOtpModel>(
  (ref, verifyOtpModel) async {
    final repo = ref.read(verifyOtpRepositoryProvider);
    return repo.forgotPasswordVerifyOtp(ConstsApi.verfiyotp, verifyOtpModel);
  },
);

final sendotpRepositoryProvider = Provider((ref) => ApiRepository());

final sendOtpProvider = FutureProvider.family
    .autoDispose<Map<String, dynamic>, SendOtpModel>((ref, sendOtpModel) async {
  final repo = ref.read(sendotpRepositoryProvider);
  return repo.sendOtp(ConstsApi.sendotp, sendOtpModel);
});

final loginRepositoryProvider = Provider((ref) => ApiRepository());

final loginUserProvider = FutureProvider.family
    .autoDispose<Map<String, dynamic>, LoginModel>((ref, loginModel) async {
  final repo = ref.read(loginRepositoryProvider);
  return repo.loginUser(ConstsApi.login, loginModel);
});

final catgoriesRepositoryProvider = Provider((ref) => ApiRepository());

// Categories Provider - now returns List<CategoryData> instead of List<CategoriesModel>
final catgoriesProvider = FutureProvider<List<CategoryData>>((ref) async {
  final repo = ref.read(catgoriesRepositoryProvider);
  return repo.fetchCategories(ConstsApi.catgories);
});
final subscriptionRepositoryProvider = Provider((ref) => ApiRepository());
final subscriptionProvider =
    FutureProvider<SubscriptionResponseModel>((ref) async {
  final repo = ref.read(subscriptionRepositoryProvider);
  return repo.fetchSubscriptions(ConstsApi.subscription);
});

final subcatgoriesRepositoryProvider = Provider((ref) => ApiRepository());

// Updated provider that takes categoryId as parameter
final subcatgoriesProvider =
    FutureProvider.family<List<SubcategoryData>, int>((ref, categoryId) async {
  final repo = ref.read(subcatgoriesRepositoryProvider);
  return repo.fetchSubCategories(categoryId);
});

final sellcatgoriesRepositoryProvider = Provider((ref) => ApiRepository());

// Categories Provider - now returns List<CategoryData> instead of List<CategoriesModel>
final sellcatgoriesProvider = FutureProvider<List<CategoryData>>((ref) async {
  final repo = ref.read(sellcatgoriesRepositoryProvider);
  return repo.fetchsellCategories(ConstsApi.catgories);
});

final sellsubcatgoriesRepositoryProvider = Provider((ref) => ApiRepository());

// Updated provider that takes categoryId as parameter
final sellsubcatgoriesProvider =
    FutureProvider.family<List<SubcategoryData>, int>((ref, categoryId) async {
  final repo = ref.read(sellsubcatgoriesRepositoryProvider);
  return repo.fetchsellSubCategories(categoryId);
});
final readNotificationProvider =
    FutureProvider.family<bool, int>((ref, notificationId) async {
  final repo = ApiRepository();
  return await repo.readNotification(notificationId);
});

// Repository provider
final propertyListRepositoryProvider = Provider((ref) => ApiRepository());

// Property list provider
final propertyListProvider = FutureProvider<List<PropertyList>>((ref) async {
  final repo = ref.read(propertyListRepositoryProvider);
  return repo.fetchPropertyList(
      ConstsApi.propertieslist); // Replace with your actual URL
});
final subscriptionHistoryRepositoryProvider =
    Provider((ref) => ApiRepository());

final subscriptionHistoryProvider =
    FutureProvider.family<SubscriptionhistoryModel, int>((ref, page) async {
  final repo = ref.read(subscriptionHistoryRepositoryProvider);
  return repo.fetchSubscriptionHistoryWithPagination(
      ConstsApi.subcrifictionhistory, page);
});

final carListRepositoryProvider = Provider((ref) => ApiRepository());

// Car list provider
final carListProvider = FutureProvider<List<CarListModel>>((ref) async {
  final repo = ref.read(carListRepositoryProvider);
  return repo.fetchcarList(ConstsApi.carlist); // Replace with your actual URL
});
final legalRepositoryProvider = Provider((ref) => ApiRepository());
final legalContentProvider =
    FutureProvider.family<LegalContentModel, String>((ref, url) async {
  final repo = ref.read(legalRepositoryProvider);
  return repo.fetchLegalContent(url);
});

final electronicsListRepositoryProvider = Provider((ref) => ApiRepository());

// Electronics list provider
final elecronicsListProvider =
    FutureProvider<List<ElectronicsModel>>((ref) async {
  final repo = ref.read(electronicsListRepositoryProvider);
  return repo.fetchelectronicsList(
      ConstsApi.electronicslist); // Replace with your actual URL
});
final bikeListRepositoryProvider = Provider((ref) => ApiRepository());
final bikeListProvider = FutureProvider<List<BikeModel>>((ref) async {
  final repo = ref.read(bikeListRepositoryProvider);
  return repo.fetchbikeList(ConstsApi.bikelist); // Replace with your actual URL
});
final propertyEditRepositoryProvider = Provider((ref) => ApiRepository());
final propertyEditProvider =
    FutureProvider.family<PropertyEditModel, int>((ref, id) async {
  final repo = ref.read(propertyEditRepositoryProvider);
  return repo.fetchPropertyEdit(id);
});

final carRepositoryProvider = Provider((ref) => ApiRepository());
final carEditProvider =
    FutureProvider.family<CarEditModel, int>((ref, id) async {
  final repo = ref.read(carRepositoryProvider);
  return repo.fetchcarEdit(id);
});

final electronicRepositoryProvider = Provider((ref) => ApiRepository());
final electronicEditProvider =
    FutureProvider.family<ElectronicsEditModel, int>((ref, id) async {
  final repo = ref.read(electronicRepositoryProvider);
  return repo.fetchelectronicsEdit(id);
});

final bikeRepositoryProvider = Provider((ref) => ApiRepository());
final bikeEditProvider =
    FutureProvider.family<BikeEditModel, int>((ref, id) async {
  final repo = ref.read(bikeRepositoryProvider);
  return repo.fetchelBikeEdit(id);
});

//homepage

final propertyPopularRepositoryProvider = Provider((ref) => ApiRepository());

final propertyPopularProvider =
    FutureProvider.family<PopularListModel, int>((ref, id) async {
  final repo = ref.read(propertyPopularRepositoryProvider);
  final location = ref.watch(locationProvider);

  final lat = (location.latitude.isNotEmpty && location.latitude != '0.0')
      ? location.latitude
      : '13.0827';
  final lng = (location.longitude.isNotEmpty && location.longitude != '0.0')
      ? location.longitude
      : '80.2707';

  return repo.fetchPopularPropertyList(
    id,
    latitude: lat,
    longitude: lng,
  );
});

final mostorrecentRepositoryProvider = Provider((ref) => ApiRepository());

final mostorrecentProvider = FutureProvider<List<MostRecentData>>((ref) async {
  final repo = ref.read(mostorrecentRepositoryProvider);
  final location = ref.watch(locationProvider);

  final lat = (location.latitude.isNotEmpty && location.latitude != '0.0')
      ? location.latitude
      : '13.0827';
  final lng = (location.longitude.isNotEmpty && location.longitude != '0.0')
      ? location.longitude
      : '80.2707';

  return repo.fetchMostorrecentList(
    latitude: lat,
    longitude: lng,
  );
});

final carfreshRepositoryProvider = Provider((ref) => ApiRepository());

final carfreshProvider =
    FutureProvider.family<List<CarFreshModel>, int>((ref, id) async {
  final repo = ref.read(carfreshRepositoryProvider);
  final location = ref.watch(locationProvider);

  final lat = (location.latitude.isNotEmpty && location.latitude != '0.0')
      ? location.latitude
      : '13.0827';
  final lng = (location.longitude.isNotEmpty && location.longitude != '0.0')
      ? location.longitude
      : '80.2707';

  return repo.fetchCarFreshList(
    id,
    latitude: lat,
    longitude: lng,
  );
});

final carmostorrecentRepositoryProvider = Provider((ref) => ApiRepository());

final carmostorrecentProvider =
    FutureProvider<List<CarDatarecent>>((ref) async {
  final repo = ref.read(carmostorrecentRepositoryProvider);
  final location = ref.watch(locationProvider);

  final lat = (location.latitude.isNotEmpty && location.latitude != '0.0')
      ? location.latitude
      : '13.0827';
  final lng = (location.longitude.isNotEmpty && location.longitude != '0.0')
      ? location.longitude
      : '80.2707';

  return repo.fetchCarmostorrecentList(
    latitude: lat,
    longitude: lng,
  );
});

final electronicsPopularRepositoryProvider = Provider((ref) => ApiRepository());

final electronicsPopularProvider =
    FutureProvider.family<ElectronicsPopularModel, int>((ref, id) async {
  final repo = ref.read(electronicsPopularRepositoryProvider);
  final location = ref.watch(locationProvider);

  final lat = (location.latitude.isNotEmpty && location.latitude != '0.0')
      ? location.latitude
      : '13.0827';
  final lng = (location.longitude.isNotEmpty && location.longitude != '0.0')
      ? location.longitude
      : '80.2707';

  return repo.fetchPopularElectronicsList(
    id,
    latitude: lat,
    longitude: lng,
  );
});

final electronicsMostRecentRepositoryProvider =
    Provider((ref) => ApiRepository());

final electronicsMostRecentProvider =
    FutureProvider<List<ElectronicsDatamost>>((ref) async {
  final repo = ref.read(electronicsMostRecentRepositoryProvider);
  final location = ref.watch(locationProvider);

  final lat = (location.latitude.isNotEmpty && location.latitude != '0.0')
      ? location.latitude
      : '13.0827';
  final lng = (location.longitude.isNotEmpty && location.longitude != '0.0')
      ? location.longitude
      : '80.2707';

  return repo.fetchElectronicsMostRecentList(
    latitude: lat,
    longitude: lng,
  );
});
final bikefreshRepositoryProvider = Provider((ref) => ApiRepository());

final bikefreshProvider =
    FutureProvider.family<List<BikeFreshData>, int>((ref, id) async {
  final repo = ref.read(bikefreshRepositoryProvider);
  final location = ref.watch(locationProvider);

  final lat = (location.latitude.isNotEmpty && location.latitude != '0.0')
      ? location.latitude
      : '13.0827';
  final lng = (location.longitude.isNotEmpty && location.longitude != '0.0')
      ? location.longitude
      : '80.2707';

  return repo.fetchbikeFreshList(
    id,
    latitude: lat,
    longitude: lng,
  );
});

final bikemostorrecentRepositoryProvider = Provider((ref) => ApiRepository());

final bikemostorrecentProvider =
    FutureProvider<List<BikeMostData>>((ref) async {
  final repo = ref.read(bikemostorrecentRepositoryProvider);
  final location = ref.watch(locationProvider);

  final lat = (location.latitude.isNotEmpty && location.latitude != '0.0')
      ? location.latitude
      : '13.0827';
  final lng = (location.longitude.isNotEmpty && location.longitude != '0.0')
      ? location.longitude
      : '80.2707';

  return repo.fetchBikemostorrecentList(
    latitude: lat,
    longitude: lng,
  );
});

final sliderRepositoryProvider = Provider((ref) => ApiRepository());

final sliderProvider = FutureProvider<List<SliderData>>((ref) async {
  final repo = ref.read(sliderRepositoryProvider);
  return repo.fetchSliderList();
});

final sliderByCategoryProvider =
    FutureProvider.family<List<SliderData>, int>((ref, categoryId) async {
  final repo = ref.read(sliderRepositoryProvider);
  return repo.fetchSliderList(categoryId: categoryId);
});

final descriptionRepositoryProvider = Provider((ref) => ApiRepository());

final descriptionProvider = FutureProvider.family<
    List<DescripitionPropertyModel>,
    Tuple2<String, String>>((ref, params) async {
  final repo = ref.read(descriptionRepositoryProvider);
  return await repo.fetchDescriptionData(params.item1, params.item2);
});

final bikedescriptionRepositoryProvider = Provider((ref) => ApiRepository());

final bikedescriptionProvider =
    FutureProvider.family<List<BikeDescripitionModel>, Tuple2<String, String>>(
        (ref, params) async {
  final repo = ref.read(bikedescriptionRepositoryProvider);
  return await repo.fetchbikedescripitionData(params.item1, params.item2);
});

final cardescriptionRepositoryProvider = Provider((ref) => ApiRepository());

final cardescriptionProvider =
    FutureProvider.family<List<CarDescriptionModel>, Tuple2<String, String>>(
        (ref, params) async {
  final repo = ref.read(cardescriptionRepositoryProvider);
  return await repo.fetchcardescripitionData(params.item1, params.item2);
});

final electronnicsdescriptionRepositoryProvider =
    Provider((ref) => ApiRepository());

final electronnicsdescriptionProvider = FutureProvider.family<
    List<ElectronicsDescriptionModel>,
    Tuple2<String, String>>((ref, params) async {
  final repo = ref.read(electronnicsdescriptionRepositoryProvider);
  return await repo.fetchelectrionsdescripitionData(params.item1, params.item2);
});

//enquriylist
final enquiryListUserPropertyRepositoryProvider =
    Provider((ref) => ApiRepository());

// FutureProvider with correct type and parameter
final enquiryListUserPropertyProvider =
    FutureProvider.family<List<PropertyEnquiryListModel>, String>(
        (ref, type) async {
  final repo = ref.read(enquiryListUserPropertyRepositoryProvider);
  return await repo.fetchPropertyEnquiryList(type); // <-- Your API call method
});

final enquiryListvendorPropertyRepositoryProvider =
    Provider((ref) => ApiRepository());

// FutureProvider with correct type and parameter
final enquiryListvendorPropertyProvider =
    FutureProvider.family<List<PropertyEnquiryListModel>, String>(
        (ref, type) async {
  final repo = ref.read(enquiryListvendorPropertyRepositoryProvider);
  return await repo
      .fetchPropertyvendorEnquiryList(type); // <-- Your API call method
});

final enquiryListUserelectronicsRepositoryProvider =
    Provider((ref) => ApiRepository());

// FutureProvider with correct type and parameter
final enquiryListUserelectronicProvider =
    FutureProvider.family<List<ElectronicsEnquiryListUserModel>, String>(
        (ref, type) async {
  final repo = ref.read(enquiryListUserelectronicsRepositoryProvider);
  return await repo
      .fetchelectronicEnquiryList(type); // <-- Your API call method
});

final enquiryListUsercarRepositoryProvider = Provider((ref) => ApiRepository());

// FutureProvider with correct type and parameter
final enquiryListUsercarProvider =
    FutureProvider.family<List<CarEnquiryListUserModel>, String>(
        (ref, type) async {
  final repo = ref.read(enquiryListUsercarRepositoryProvider);
  return await repo.fetchcarEnquiryList(type); // <-- Your API call method
});
final enquiryListvendorcarRepositoryProvider =
    Provider((ref) => ApiRepository());

// FutureProvider with correct type and parameter
final enquiryListvendorcarProvider =
    FutureProvider.family<List<CarEnquiryListUserModel>, String>(
        (ref, type) async {
  final repo = ref.read(enquiryListvendorcarRepositoryProvider);
  return await repo.fetchcarvendorEnquiryList(type); // <-- Your API call method
});

final enquiryListUserbikeRepositoryProvider =
    Provider((ref) => ApiRepository());

// FutureProvider with correct type and parameter
final enquiryListUserbikeProvider =
    FutureProvider.family<List<BikeEnquryListModel>, String>((ref, type) async {
  final repo = ref.read(enquiryListUserbikeRepositoryProvider);
  return await repo.fetchbikeEnquiryList(type); // <-- Your API call method
});

final enquiryListvendorbikeRepositoryProvider =
    Provider((ref) => ApiRepository());

// FutureProvider with correct type and parameter
final enquiryListvendorbikeProvider =
    FutureProvider.family<List<BikeEnquryListModel>, String>((ref, type) async {
  final repo = ref.read(enquiryListvendorbikeRepositoryProvider);
  return await repo
      .fetchbikevendorEnquiryList(type); // <-- Your API call method
});

final enquiryListvendorelectronicsRepositoryProvider =
    Provider((ref) => ApiRepository());

// FutureProvider with correct type and parameter
final enquiryListvendorelectronicProvider =
    FutureProvider.family<List<ElectronicsEnquiryListUserModel>, String>(
        (ref, type) async {
  final repo = ref.read(enquiryListvendorelectronicsRepositoryProvider);
  return await repo
      .fetchelectronicvendorEnquiryList(type); // <-- Your API call method
});

final postDetailsRepositoryProvider = Provider((ref) => ApiRepository());

// State for pagination
class PaginationState {
  final List<PropertyItem> properties;
  final int currentPage;
  final bool isLoading;
  final bool hasMore;
  final VendorData? vendor;
  final String? error;

  PaginationState({
    required this.properties,
    required this.currentPage,
    required this.isLoading,
    required this.hasMore,
    this.vendor,
    this.error,
  });

  PaginationState copyWith({
    List<PropertyItem>? properties,
    int? currentPage,
    bool? isLoading,
    bool? hasMore,
    VendorData? vendor,
    String? error,
  }) {
    return PaginationState(
      properties: properties ?? this.properties,
      currentPage: currentPage ?? this.currentPage,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      vendor: vendor ?? this.vendor,
      error: error ?? this.error,
    );
  }
}

// StateNotifier for pagination
class PropertiesPaginationNotifier extends StateNotifier<PaginationState> {
  final ApiRepository _repository;
  final int vendorId;

  PropertiesPaginationNotifier(this._repository, this.vendorId)
      : super(PaginationState(
          properties: [],
          currentPage: 0,
          isLoading: false,
          hasMore: true,
        ));

  Future<void> loadInitialData() async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await _repository.fetchPostDetails(1, vendorId);

      state = state.copyWith(
        properties: result.properties,
        currentPage: 1,
        isLoading: false,
        hasMore: result.data.nextPageUrl != null,
        vendor: result.vendor,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> loadNextPage() async {
    if (state.isLoading || !state.hasMore) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final nextPage = state.currentPage + 1;
      final result = await _repository.fetchPostDetails(nextPage, vendorId);

      final updatedProperties = [...state.properties, ...result.properties];

      state = state.copyWith(
        properties: updatedProperties,
        currentPage: nextPage,
        isLoading: false,
        hasMore: result.data.nextPageUrl != null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void reset() {
    state = PaginationState(
      properties: [],
      currentPage: 0,
      isLoading: false,
      hasMore: true,
    );
  }
}

// Provider for the pagination notifier
final propertiesPaginationProvider = StateNotifierProvider.family<
    PropertiesPaginationNotifier, PaginationState, int>((ref, vendorId) {
  final repository = ref.watch(postDetailsRepositoryProvider);
  return PropertiesPaginationNotifier(repository, vendorId);
});

// State for pagination
class electronicPaginationState {
  final List<ElectronicsItem> electronics;
  final int currentPage;
  final bool isLoading;
  final bool hasMore;
  final electronicVendorData? vendor;
  final String? error;

  electronicPaginationState({
    required this.electronics,
    required this.currentPage,
    required this.isLoading,
    required this.hasMore,
    this.vendor,
    this.error,
  });

  electronicPaginationState copyWith({
    List<ElectronicsItem>? electronics,
    int? currentPage,
    bool? isLoading,
    bool? hasMore,
    electronicVendorData? vendor,
    String? error,
  }) {
    return electronicPaginationState(
      electronics: electronics ?? this.electronics,
      currentPage: currentPage ?? this.currentPage,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      vendor: vendor ?? this.vendor,
      error: error ?? this.error,
    );
  }
}

// StateNotifier for pagination
class ElectronicsPaginationNotifier
    extends StateNotifier<electronicPaginationState> {
  final ApiRepository _repository;
  final int vendorId;

  ElectronicsPaginationNotifier(this._repository, this.vendorId)
      : super(electronicPaginationState(
          electronics: [],
          currentPage: 0,
          isLoading: false,
          hasMore: true,
        ));

  Future<void> loadInitialData() async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await _repository.fetchelectronicspostDetails(1, vendorId);

      state = state.copyWith(
        electronics: result.electronics,
        currentPage: 1,
        isLoading: false,
        hasMore: result.data.nextPageUrl != null,
        vendor: result.vendor,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> loadNextPage() async {
    if (state.isLoading || !state.hasMore) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final nextPage = state.currentPage + 1;
      final result =
          await _repository.fetchelectronicspostDetails(nextPage, vendorId);

      final existingIds = state.electronics.map((e) => e.id).toSet();
      final newItems = result.electronics
          .where((e) => !existingIds.contains(e.id))
          .toList();
      final updatedElectronics = [...state.electronics, ...newItems];

      state = state.copyWith(
        electronics: updatedElectronics,
        currentPage: nextPage,
        isLoading: false,
        hasMore: result.data.nextPageUrl != null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void reset() {
    state = electronicPaginationState(
      electronics: [],
      currentPage: 0,
      isLoading: false,
      hasMore: true,
    );
  }
}

// Provider for the pagination notifier
final electronicsPaginationProvider = StateNotifierProvider.family<
    ElectronicsPaginationNotifier,
    electronicPaginationState,
    int>((ref, vendorId) {
  final repository = ref.watch(postDetailsRepositoryProvider);
  return ElectronicsPaginationNotifier(repository, vendorId);
});

class BikePaginationState {
  final List<BikeItem> bikes;
  final int currentPage;
  final bool isLoading;
  final bool hasMore;
  final BikeVendorData? vendor;
  final String? error;

  BikePaginationState({
    required this.bikes,
    required this.currentPage,
    required this.isLoading,
    required this.hasMore,
    this.vendor,
    this.error,
  });

  BikePaginationState copyWith({
    List<BikeItem>? bikes,
    int? currentPage,
    bool? isLoading,
    bool? hasMore,
    BikeVendorData? vendor,
    String? error,
  }) {
    return BikePaginationState(
      bikes: bikes ?? this.bikes,
      currentPage: currentPage ?? this.currentPage,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      vendor: vendor ?? this.vendor,
      error: error ?? this.error,
    );
  }
}

class BikePaginationNotifier extends StateNotifier<BikePaginationState> {
  final ApiRepository _repository;
  final int vendorId;

  BikePaginationNotifier(this._repository, this.vendorId)
      : super(BikePaginationState(
          bikes: [],
          currentPage: 0,
          isLoading: false,
          hasMore: true,
        ));

  Future<void> loadInitialData() async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await _repository.fetchBikePostDetails(1, vendorId);

      state = state.copyWith(
        bikes: result.allBikes,
        currentPage: 1,
        isLoading: false,
        hasMore: result.data.nextPageUrl != null,
        vendor: result.vendor,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> loadNextPage() async {
    if (state.isLoading || !state.hasMore) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final nextPage = state.currentPage + 1;
      final result = await _repository.fetchBikePostDetails(nextPage, vendorId);

      final updatedBikes = [...state.bikes, ...result.allBikes];

      state = state.copyWith(
        bikes: updatedBikes,
        currentPage: nextPage,
        isLoading: false,
        hasMore: result.data.nextPageUrl != null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void reset() {
    state = BikePaginationState(
      bikes: [],
      currentPage: 0,
      isLoading: false,
      hasMore: true,
    );
  }
}

final bikePaginationProvider = StateNotifierProvider.family<
    BikePaginationNotifier, BikePaginationState, int>((ref, vendorId) {
  final repository = ref.watch(postDetailsRepositoryProvider);
  return BikePaginationNotifier(repository, vendorId);
});

// State class
class CarPaginationState {
  final List<CarItem> cars;
  final int currentPage;
  final bool isLoading;
  final bool hasMore;
  final CarVendorData? vendor;
  final String? error;

  CarPaginationState({
    required this.cars,
    required this.currentPage,
    required this.isLoading,
    required this.hasMore,
    this.vendor,
    this.error,
  });

  CarPaginationState copyWith({
    List<CarItem>? cars,
    int? currentPage,
    bool? isLoading,
    bool? hasMore,
    CarVendorData? vendor,
    String? error,
  }) {
    return CarPaginationState(
      cars: cars ?? this.cars,
      currentPage: currentPage ?? this.currentPage,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      vendor: vendor ?? this.vendor,
      error: error ?? this.error,
    );
  }
}

// Notifier
class CarPaginationNotifier extends StateNotifier<CarPaginationState> {
  final ApiRepository _repository;
  final int vendorId;

  CarPaginationNotifier(this._repository, this.vendorId)
      : super(CarPaginationState(
          cars: [],
          currentPage: 0,
          isLoading: false,
          hasMore: true,
        ));

  Future<void> loadInitialData() async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await _repository.fetchCarPostDetails(1, vendorId);
      state = state.copyWith(
        cars: result.allCars,
        currentPage: 1,
        isLoading: false,
        hasMore: result.data.nextPageUrl != null,
        vendor: result.vendor,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadNextPage() async {
    if (state.isLoading || !state.hasMore) return;

    state = state.copyWith(isLoading: true, error: null);
    final nextPage = state.currentPage + 1;

    try {
      final result = await _repository.fetchCarPostDetails(nextPage, vendorId);
      state = state.copyWith(
        cars: [...state.cars, ...result.allCars],
        currentPage: nextPage,
        isLoading: false,
        hasMore: result.data.nextPageUrl != null,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void reset() {
    state = CarPaginationState(
      cars: [],
      currentPage: 0,
      isLoading: false,
      hasMore: true,
    );
  }
}

// Provider
final carPaginationProvider = StateNotifierProvider.family<
    CarPaginationNotifier, CarPaginationState, int>((ref, vendorId) {
  final repository = ref.watch(postDetailsRepositoryProvider);
  return CarPaginationNotifier(repository, vendorId);
});

final profileRepositoryProvider = Provider((ref) => ApiRepository());

final profileProvider = FutureProvider<ProfileGetModel>((ref) async {
  final repo = ref.read(profileRepositoryProvider);
  return repo.fetchProfileData();
});
// Repository Provider
final notificationRepositoryProvider = Provider((ref) => ApiRepository());

// Notifications FutureProvider
final notificationProvider = FutureProvider<NotificationResponse>((ref) async {
  final repo = ref.read(notificationRepositoryProvider);
  return repo.fetchNotifications();
});

// Unread Chat Messages Count Provider
final unreadChatCountProvider = FutureProvider<int>((ref) async {
  try {
    final profile = await ref.watch(profileProvider.future);
    final userId = profile.id;
    if (userId == 0) return 0;
    final conversations = await ApiRepository().fetchChatConversations(userId);
    return conversations.fold<int>(0, (sum, item) => sum + item.unreadCount);
  } catch (e) {
    return 0;
  }
});

/// Invalidate and reset all user session and profile providers across the app
void invalidateUserSessionProviders(WidgetRef ref) {
  ref.invalidate(profileProvider);
  ref.invalidate(notificationProvider);
  ref.invalidate(unreadChatCountProvider);
  ref.invalidate(enquiryListUserPropertyProvider);
  ref.invalidate(enquiryListvendorPropertyProvider);
  ref.invalidate(enquiryListUserelectronicProvider);
  ref.invalidate(enquiryListvendorelectronicProvider);
  ref.invalidate(enquiryListUsercarProvider);
  ref.invalidate(enquiryListvendorcarProvider);
  ref.invalidate(enquiryListUserbikeProvider);
  ref.invalidate(enquiryListvendorbikeProvider);
}


