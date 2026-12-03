// drop_down_api_controller.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mymediator/models/brand_bike_flitter.dart';
import 'package:mymediator/models/drop_down_models/bathroom.dart';
import 'package:mymediator/models/drop_down_models/bedrooms.dart';
import 'package:mymediator/models/drop_down_models/bhk.dart';
import 'package:mymediator/models/drop_down_models/brand.dart';
import 'package:mymediator/models/drop_down_models/brand_car_flitter.dart';
import 'package:mymediator/models/drop_down_models/brand_filtter.dart';
import 'package:mymediator/models/drop_down_models/building_direction.dart';
import 'package:mymediator/models/drop_down_models/city.dart';
import 'package:mymediator/models/drop_down_models/constructionstatus.dart';
import 'package:mymediator/models/drop_down_models/district.dart';
import 'package:mymediator/models/drop_down_models/flitter_model.dart';
import 'package:mymediator/models/drop_down_models/fueltype.dart';
import 'package:mymediator/models/drop_down_models/furnished.dart';
import 'package:mymediator/models/drop_down_models/listedby.dart';
import 'package:mymediator/models/drop_down_models/maintance.dart';
import 'package:mymediator/models/drop_down_models/model.dart';
import 'package:mymediator/models/drop_down_models/noofowners.dart';
import 'package:mymediator/models/drop_down_models/price.dart';
import 'package:mymediator/models/drop_down_models/property_subdropdown.dart';
import 'package:mymediator/models/drop_down_models/states.dart';
import 'package:mymediator/models/drop_down_models/transmission.dart';
import 'package:mymediator/models/drop_down_models/yaer_model.dart';
import 'package:mymediator/providers/api_conts.dart';
import 'package:mymediator/providers/drop_down_api/drop_down_api_repository.dart';

// Repository Provider
final statesRepositoryProvider = Provider((ref) => DropDownApiRepository());

// States Provider - Keep alive to avoid unnecessary API calls
final fetchStatesProvider = FutureProvider<List<States>>((ref) async {
  final repo = ref.read(statesRepositoryProvider);
  try {
    final states = await repo.fetchStates(ConstsApi.dropdownstate);
    // Keep this provider alive until manually disposed
    ref.keepAlive();
    return states;
  } catch (e) {
    print('❌ Error in fetchStatesProvider: $e');
    throw e;
  }
});

// Districts Provider - Depends on state ID
final fetchDistrictProvider =
    FutureProvider.family<List<District>, int>((ref, stateId) async {
  final repo = ref.read(statesRepositoryProvider);

  if (stateId <= 0) {
    print('⚠️ Invalid state ID: $stateId');
    return <District>[];
  }

  try {
    print('🔄 Fetching districts for state ID: $stateId');
    final districts =
        await repo.fetchDistrict(ConstsApi.dropdowndistrict, stateId);
    return districts;
  } catch (e) {
    print('❌ Error in fetchDistrictProvider for state $stateId: $e');
    throw e;
  }
});

// Cities Provider - Depends on district ID
final fetchCityProvider =
    FutureProvider.family<List<City>, int>((ref, districtId) async {
  final repo = ref.read(statesRepositoryProvider);

  if (districtId <= 0) {
    print('⚠️ Invalid district ID: $districtId');
    return <City>[];
  }

  try {
    print('🔄 Fetching cities for district ID: $districtId');
    final cities = await repo.fetchCities(ConstsApi.dropdowncity, districtId);
    return cities;
  } catch (e) {
    print('❌ Error in fetchCityProvider for district $districtId: $e');
    throw e;
  }
});

// Optional: Provider to track selected values across the app
final selectedLocationProvider =
    StateNotifierProvider<SelectedLocationNotifier, SelectedLocation>((ref) {
  return SelectedLocationNotifier();
});

class SelectedLocation {
  final States? state;
  final District? district;
  final City? city;

  SelectedLocation({
    this.state,
    this.district,
    this.city,
  });

  SelectedLocation copyWith({
    States? state,
    District? district,
    City? city,
    bool clearDistrict = false,
    bool clearCity = false,
  }) {
    return SelectedLocation(
      state: state ?? this.state,
      district: clearDistrict ? null : (district ?? this.district),
      city: clearCity ? null : (city ?? this.city),
    );
  }
}

class SelectedLocationNotifier extends StateNotifier<SelectedLocation> {
  SelectedLocationNotifier() : super(SelectedLocation());

  void selectState(States? selectedState) {
    // When state changes, clear district and city
    state = SelectedLocation(
      state: selectedState,
      district: null,
      city: null,
    );
  }

  void selectDistrict(District? district) {
    // When district changes, clear city
    state = state.copyWith(
      district: district,
      clearCity: true,
    );
  }

  void selectCity(City? city) {
    state = state.copyWith(city: city);
  }

  void reset() {
    state = SelectedLocation();
  }
}

final furnishedRepositoryProvider = Provider((ref) => DropDownApiRepository());

final furnishedProvider = FutureProvider<List<FurnishedData>>((ref) async {
  final repo =
      ref.read(furnishedRepositoryProvider); // ✅ Valid usage inside function
  return await repo.fetchFurnished(ConstsApi.dropdownfurunished);
});

final listedRepositoryProvider = Provider((ref) => DropDownApiRepository());

final listedProvider = FutureProvider<List<ListedBy>>((ref) async {
  final repo = ref.read(listedRepositoryProvider);
  return await repo.fetchListedBy(
      ConstsApi.dropdownlistedby); // ✅ Use correct function and URL
});

final buildingRepositoryProvider = Provider((ref) => DropDownApiRepository());

final buildingDirectionProvider =
    FutureProvider<List<BuildingDirection>>((ref) async {
  final repo = ref.read(buildingRepositoryProvider);
  return await repo
      .fetchBuildingDirection(ConstsApi.dropdownbuildingdirections);
});

final propertySubDropdownRepositoryProvider =
    Provider<DropDownApiRepository>((ref) {
  return DropDownApiRepository();
});

final propertySubDropdownProvider =
    FutureProvider<List<PropertySubdropdown>>((ref) async {
  final repository = ref.read(propertySubDropdownRepositoryProvider);
  return await repository
      .fetchPropertySubDropdown(ConstsApi.dropdownPropertySubcategories);
});

final bedroomsRepositoryProvider = Provider((ref) => DropDownApiRepository());

final bedroomsProvider = FutureProvider<List<Bedrooms>>((ref) async {
  final repo = ref.read(bedroomsRepositoryProvider);
  return await repo.fetchBedrooms(ConstsApi.dropdownbedrooms);
});
final priceRepositoryProvider = Provider((ref) => DropDownApiRepository());

final priceProvider = FutureProvider<List<Price>>((ref) async {
  final repo = ref.read(priceRepositoryProvider);
  return await repo.fetchprice(ConstsApi.dropdowngetprice);
});
final flitterpriceRepositoryProvider =
    Provider((ref) => DropDownApiRepository());

final flitterpriceProvider = FutureProvider<List<Price>>((ref) async {
  final repo = ref.read(flitterpriceRepositoryProvider);
  return await repo.fetchprice(ConstsApi.dropdowngetelectronicsprice);
});
final flitterpricecarRepositoryProvider =
    Provider((ref) => DropDownApiRepository());

final flitterpricecarProvider = FutureProvider<List<Price>>((ref) async {
  final repo = ref.read(flitterpricecarRepositoryProvider);
  return await repo.fetchprice(ConstsApi.dropdowngetcarprice);
});
final flitterPriceBikeRepositoryProvider =
    Provider((ref) => DropDownApiRepository());
final flitterPriceBikeProvider = FutureProvider<List<Price>>((ref) async {
  final repo = ref.read(flitterPriceBikeRepositoryProvider);
  return await repo.fetchprice(ConstsApi.dropdowngetbikeprice);
});

final flitterelectronicyearRepositoryProvider =
    Provider((ref) => DropDownApiRepository());

final flitterelectrociyearProvider =
    FutureProvider<List<YearModel>>((ref) async {
  final repo = ref.read(flitterelectronicyearRepositoryProvider);
  return await repo.fetchyear(ConstsApi.dropdowngetelectronicsyear);
});
final flittercaryearRepositoryProvider =
    Provider((ref) => DropDownApiRepository());

final flittercaryearProvider = FutureProvider<List<YearModel>>((ref) async {
  final repo = ref.read(flittercaryearRepositoryProvider);
  return await repo.fetchyear(ConstsApi.dropdowngetcaryear);
});

final flitterBikeYearRepositoryProvider =
    Provider((ref) => DropDownApiRepository());

final flitterBikeYearProvider = FutureProvider<List<YearModel>>((ref) async {
  final repo = ref.read(flitterBikeYearRepositoryProvider);
  return await repo.fetchyear(ConstsApi.dropdowngetbikeyear);
});

final bathroomRepositoryProvider = Provider((ref) => DropDownApiRepository());

final bathroomProvider = FutureProvider<List<Bathroom>>((ref) async {
  final repo = ref.read(bathroomRepositoryProvider);
  return await repo.fetchbathroom(ConstsApi.dropdownbathroom);
});
final bhkRepositoryProvider = Provider((ref) => DropDownApiRepository());

final bhkProvider = FutureProvider<List<Bhk>>((ref) async {
  final repo = ref.read(bhkRepositoryProvider);
  return await repo.fetchBhk(ConstsApi.dropdownbhk);
});

final constructionRepositoryProvider =
    Provider((ref) => DropDownApiRepository());

final constructionStatusProvider =
    FutureProvider<List<ConstructionStatus>>((ref) async {
  final repo = ref.read(constructionRepositoryProvider);
  return await repo
      .fetchConstructionStatus(ConstsApi.dropdownconstructionstatus);
});

final maintenanceRepositoryProvider =
    Provider((ref) => DropDownApiRepository());

final maintenanceProvider = FutureProvider<List<Maintenance>>((ref) async {
  final repo = ref.read(maintenanceRepositoryProvider);
  return await repo.fetchMaintenance(ConstsApi.dropdownmaintenance);
});

final dropDownRepositoryProvider = Provider((ref) => DropDownApiRepository());

// car Brand provider
final fetchBrandProvider = FutureProvider<List<Brand>>((ref) async {
  final repo = ref.read(dropDownRepositoryProvider);
  try {
    final brands = await repo.fetchBrands(ConstsApi.dropdowndbrand);
    return brands;
  } catch (e) {
    print('❌ Error in fetchBrandProvider: $e');
    throw e;
  }
});
// electronis  Brand provider
final fetchelectroicsBrandProvider =
    FutureProvider.family<List<Brand>, int>((ref, subcatId) async {
  final repo = ref.read(dropDownRepositoryProvider);
  try {
    final url =
        '${ConstsApi.dropdowndelectroicsbrand}?subcategory_id=$subcatId';
    final response = await repo.fetchBrands(url);

    // Add explicit type checking
    if (response is List<Brand>) {
      return response;
    } else {
      throw Exception('Unexpected response type: Expected List<Brand>');
    }
  } catch (e) {
    print('❌ Error in fetchBrandProvider: $e');
    throw e;
  }
});

final fetchflitterelectroicsBrandProvider =
    FutureProvider.family<List<BrandFilter>, String>((ref, subcatIds) async {
  final repo = ref.read(dropDownRepositoryProvider);

  try {
    final url = subcatIds.trim().isNotEmpty
        ? '${ConstsApi.dropdowndelectroincbrand}?subcategory_id=$subcatIds'
        : ConstsApi.dropdowndelectroincbrand;

    final response = await repo.fetchflitterBrands(url);
    return response;
  } catch (e) {
    print('❌ Error in fetchflitterelectroicsBrandProvider: $e');
    throw e;
  }
});

final fetchFlittCarBrandProvider =
    FutureProvider.family<List<CarBrand>, String>((ref, subcatId) async {
  final repo = ref.read(dropDownRepositoryProvider);

  try {
    final url = subcatId.trim().isNotEmpty
        ? '${ConstsApi.dropdowndelcarbrand}?subcategory_id=$subcatId'
        : ConstsApi.dropdowndelcarbrand;

    final response = await repo.fetchFilterCarBrands(url); // updated method
    return response;
  } catch (e) {
    print('❌ Error in fetchFlittCarBrandProvider: $e');
    throw e;
  }
});
final fetchFlittBikeBrandProvider =
    FutureProvider.family<List<BikeBrand>, String>((ref, subcatId) async {
  final repo = ref.read(dropDownRepositoryProvider);

  try {
    final url = subcatId.trim().isNotEmpty
        ? '${ConstsApi.dropdowndelbikebrand}?subcategory_id=$subcatId'
        : ConstsApi.dropdowndelbikebrand;

    final response = await repo.fetchFilterBikeBrands(url);
    return response;
  } catch (e) {
    print('❌ Error in fetchFlittBikeBrandProvider: $e');
    throw e;
  }
});

//bike brand
final fetchbikeBrandProvider = FutureProvider<List<Brand>>((ref) async {
  final repo = ref.read(dropDownRepositoryProvider);
  try {
    final brands = await repo.fetchBrands(ConstsApi.dropdowndbikebrand);
    return brands;
  } catch (e) {
    print('❌ Error in fetchBrandProvider: $e');
    throw e;
  }
});

// Model provider (depends on selected brand ID)
final fetchModelProvider =
    FutureProvider.family<List<Model>, dynamic>((ref, brandId) async {
  final repo = ref.read(dropDownRepositoryProvider);

  if (brandId == null || brandId.toString().isEmpty) {
    print('⚠️ Invalid brand ID: $brandId');
    return <Model>[];
  }

  try {
    final models = await repo.fetchModels(ConstsApi.dropdowndmodel, brandId);
    return models;
  } catch (e) {
    print('❌ Error in fetchModelProvider: $e');
    throw e;
  }
});

//electrios Model provider (depends on selected brand ID)
final fetchelectriosModelProvider =
    FutureProvider.family<List<Model>, dynamic>((ref, brandId) async {
  final repo = ref.read(dropDownRepositoryProvider);

  if (brandId == null || brandId.toString().isEmpty) {
    print('⚠️ Invalid brand ID: $brandId');
    return <Model>[];
  }

  try {
    final models =
        await repo.fetchModels(ConstsApi.dropdowndelectroincsmodel, brandId);
    return models;
  } catch (e) {
    print('❌ Error in fetchModelProvider: $e');
    throw e;
  }
});
final fetchelectriosflitterModelProvider =
    FutureProvider.family<List<FlitterModel>, dynamic>((ref, brandId) async {
  final repo = ref.read(dropDownRepositoryProvider);

  if (brandId == null || brandId.toString().isEmpty) {
    print('⚠️ Invalid brand ID: $brandId');
    return <FlitterModel>[];
  }

  try {
    final models = await repo.fetchflitterModels(
        ConstsApi.dropdowndelectroincsfittermodel, brandId);
    return models;
  } catch (e) {
    print('❌ Error in fetchModelProvider: $e');
    throw e;
  }
});

final fetchcarflitterModelProvider =
    FutureProvider.family<List<FlitterModel>, dynamic>((ref, brandId) async {
  final repo = ref.read(dropDownRepositoryProvider);

  if (brandId == null || brandId.toString().isEmpty) {
    print('⚠️ Invalid brand ID: $brandId');
    return <FlitterModel>[];
  }

  try {
    final models = await repo.fetchflitterModels(
        ConstsApi.dropdowndelcarfittermodel, brandId);
    return models;
  } catch (e) {
    print('❌ Error in fetchModelProvider: $e');
    throw e;
  }
});
//bike
final fetchbikeflitterModelProvider =
    FutureProvider.family<List<FlitterModel>, dynamic>((ref, brandId) async {
  final repo = ref.read(dropDownRepositoryProvider);

  if (brandId == null || brandId.toString().isEmpty) {
    print('⚠️ Invalid brand ID: $brandId');
    return <FlitterModel>[];
  }

  try {
    final models = await repo.fetchflitterModels(
        ConstsApi.dropdowndelbikefittermodel, brandId);
    return models;
  } catch (e) {
    print('❌ Error in fetchbikeflitterModelProvider: $e');
    throw e;
  }
});

final fetchbikeModelProvider =
    FutureProvider.family<List<Model>, dynamic>((ref, brandId) async {
  final repo = ref.read(dropDownRepositoryProvider);

  if (brandId == null || brandId.toString().isEmpty) {
    print('⚠️ Invalid brand ID: $brandId');
    return <Model>[];
  }

  try {
    final models =
        await repo.fetchModels(ConstsApi.dropdowndbikemodel, brandId);
    return models;
  } catch (e) {
    print('❌ Error in fetchModelProvider: $e');
    throw e;
  }
});

final fuelTypeProvider = FutureProvider<List<FuelType>>((ref) async {
  final repo = ref.read(dropDownRepositoryProvider);
  try {
    final fuelTypes = await repo.fetchFuelTypes(ConstsApi.dropdowndfueltype);
    return fuelTypes;
  } catch (e) {
    print('❌ Error in fuelTypeProvider: $e');
    throw e;
  }
});
final transmissionProvider = FutureProvider<List<Transmission>>((ref) async {
  final repo = ref.read(dropDownRepositoryProvider);
  try {
    final transmissions =
        await repo.fetchTransmissions(ConstsApi.dropdowndtransmission);
    return transmissions;
  } catch (e) {
    print('❌ Error in transmissionProvider: $e');
    throw e;
  }
});

final noOfOwnerProvider = FutureProvider<List<NoOfOwner>>((ref) async {
  final repo = ref.read(dropDownRepositoryProvider);
  try {
    final owners = await repo.fetchNoOfOwners(ConstsApi.dropdownOwner);
    return owners;
  } catch (e) {
    print('❌ Error in noOfOwnerProvider: $e');
    throw e;
  }
});
