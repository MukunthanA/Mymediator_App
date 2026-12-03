// drop_down_api_repository.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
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

class DropDownApiRepository {
  final storage = const FlutterSecureStorage();

  Future<List<States>> fetchStates(String url) async {
    try {
      // 🔐 Get token from secure storage
      final token = await storage.read(key: 'auth_token');

      print('🔍 Fetching states from: $url'); // Debug log

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      print(
          '📡 States API Response Status: ${response.statusCode}'); // Debug log
      print('📡 States API Response Body: ${response.body}'); // Debug log

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);

        // Handle different possible response structures
        if (jsonBody is Map<String, dynamic>) {
          if (jsonBody.containsKey('data')) {
            final statesModel = StatesModel.fromJson(jsonBody);
            print(
                '✅ Successfully fetched ${statesModel.data.length} states'); // Debug log
            return statesModel.data;
          } else if (jsonBody.containsKey('states')) {
            // Alternative structure
            final List<dynamic> statesData = jsonBody['states'];
            return statesData
                .map((state) => States.fromJson(state as Map<String, dynamic>))
                .toList();
          }
        } else if (jsonBody is List) {
          // Direct array response
          return jsonBody
              .map((state) => States.fromJson(state as Map<String, dynamic>))
              .toList();
        }

        throw Exception('Unexpected response structure for states');
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage = errorBody['message'] ?? 'Failed to fetch states';
        print('❌ States API Error: $errorMessage'); // Debug log
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('❌ States fetch error: $e'); // Debug log
      throw Exception('Error fetching states: $e');
    }
  }

  Future<List<District>> fetchDistrict(String url, int stateId) async {
    try {
      final token = await storage.read(key: 'auth_token');

      print(
          '🔍 Fetching districts from: $url for state ID: $stateId'); // Debug log

      // Create request body
      final requestBody = jsonEncode({
        'state_id': stateId,
      });

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: requestBody,
      );

      print(
          '📡 Districts API Response Status: ${response.statusCode}'); // Debug log
      print('📡 Districts API Response Body: ${response.body}'); // Debug log

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);

        // Handle different possible response structures
        List<District> districts = [];

        if (jsonBody is Map<String, dynamic>) {
          if (jsonBody.containsKey('data')) {
            final List<dynamic> districtsData = jsonBody['data'];
            districts = districtsData
                .map((district) =>
                    District.fromJson(district as Map<String, dynamic>))
                .toList();
          } else if (jsonBody.containsKey('districts')) {
            final List<dynamic> districtsData = jsonBody['districts'];
            districts = districtsData
                .map((district) =>
                    District.fromJson(district as Map<String, dynamic>))
                .toList();
          }
        } else if (jsonBody is List) {
          // Direct array response
          districts = jsonBody
              .map((district) =>
                  District.fromJson(district as Map<String, dynamic>))
              .toList();
        }

        print(
            '✅ Successfully fetched ${districts.length} districts for state ID: $stateId'); // Debug log
        return districts;
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage =
            errorBody['message'] ?? 'Failed to fetch districts';
        print('❌ Districts API Error: $errorMessage'); // Debug log
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('❌ District fetch error for state ID $stateId: $e'); // Debug log
      throw Exception('Error fetching districts: $e');
    }
  }

  // Modified fetchCities method - POST request with body
  Future<List<City>> fetchCities(String url, int districtId) async {
    try {
      final token = await storage.read(key: 'auth_token');

      print('🔍 Fetching cities from: $url for district ID: $districtId');

      // Create request body
      final requestBody = jsonEncode({
        'district_id': districtId,
      });

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: requestBody,
      );

      if (response.statusCode == 200) {
        final dynamic jsonBody = jsonDecode(response.body);

        // Handle different possible response structures
        List<City> cities = [];

        try {
          if (jsonBody is Map<String, dynamic>) {
            List<dynamic>? citiesData;

            if (jsonBody.containsKey('data') && jsonBody['data'] != null) {
              citiesData = jsonBody['data'] as List<dynamic>?;
            } else if (jsonBody.containsKey('cities') &&
                jsonBody['cities'] != null) {
              citiesData = jsonBody['cities'] as List<dynamic>?;
            }

            if (citiesData != null) {
              cities = citiesData
                  .where((city) => city != null) // Filter out null entries
                  .map((city) {
                    try {
                      // Additional validation before parsing
                      if (city is! Map<String, dynamic>) {
                        return null;
                      }

                      // Validate essential fields
                      if (city['name'] == null ||
                          city['name'].toString().isEmpty) {
                        return null;
                      }

                      return City.fromJson(city);
                    } catch (e) {
                      return null;
                    }
                  })
                  .where((city) => city != null) // Filter out failed parsing
                  .cast<City>()
                  .toList();
            }
          } else if (jsonBody is List) {
            // Direct array response
            cities = jsonBody
                .where((city) => city != null) // Filter out null entries
                .map((city) {
                  try {
                    // Additional validation before parsing
                    if (city is! Map<String, dynamic>) {
                      return null;
                    }

                    // Validate essential fields
                    if (city['name'] == null ||
                        city['name'].toString().isEmpty) {
                      return null;
                    }

                    return City.fromJson(city);
                  } catch (e) {
                    print('⚠️ Error parsing city: $city, Error: $e');
                    return null;
                  }
                })
                .where((city) => city != null) // Filter out failed parsing
                .cast<City>()
                .toList();
          }

          return cities;
        } catch (parseError) {
          // Return empty list instead of throwing exception
          return <City>[];
        }
      } else {
        String errorMessage = 'Failed to fetch cities';
        try {
          final errorBody = jsonDecode(response.body);
          errorMessage = errorBody['message'] ?? errorMessage;
        } catch (e) {}

        // Return empty list instead of throwing exception for non-200 responses
        // unless it's a critical error
        if (response.statusCode == 401 || response.statusCode == 403) {
          throw Exception('Authentication error: $errorMessage');
        }

        return <City>[];
      }
    } catch (e) {
      // Only rethrow authentication errors
      if (e.toString().contains('Authentication error')) {
        rethrow;
      }

      return <City>[];
    }
  }

  Future<List<FurnishedData>> fetchFurnished(String url) async {
    try {
      final token = await storage.read(key: 'auth_token');
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        if (jsonBody is Map<String, dynamic> && jsonBody.containsKey('data')) {
          final furnishedModel = FurnishedModel.fromJson(jsonBody);
          return furnishedModel.data;
        } else {
          throw Exception('Unexpected response format');
        }
      } else {
        throw Exception('API error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching furnished data: $e');
    }
  }

  Future<List<ListedBy>> fetchListedBy(String url) async {
    try {
      final token = await storage.read(key: 'auth_token');
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        if (jsonBody is Map<String, dynamic> && jsonBody.containsKey('data')) {
          final listedByModel = ListedByModel.fromJson(jsonBody);
          return listedByModel.data;
        } else {
          throw Exception('Unexpected response format');
        }
      } else {
        throw Exception('API error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching listedBy data: $e');
    }
  }

  Future<List<BuildingDirection>> fetchBuildingDirection(String url) async {
    try {
      final token = await storage.read(key: 'auth_token');
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        if (jsonBody is Map<String, dynamic> && jsonBody.containsKey('data')) {
          final model = BuildingDirectionModel.fromJson(jsonBody);
          return model.data;
        } else {
          throw Exception('Unexpected response format');
        }
      } else {
        throw Exception('API error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching building direction: $e');
    }
  }

  Future<List<PropertySubdropdown>> fetchPropertySubDropdown(String url) async {
    try {
      final token = await storage.read(key: 'auth_token');
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        if (jsonBody is Map<String, dynamic> && jsonBody.containsKey('data')) {
          final List<dynamic> dataList = jsonBody['data'];
          return dataList.map((e) => PropertySubdropdown.fromJson(e)).toList();
        } else {
          throw Exception('Unexpected response format');
        }
      } else {
        throw Exception('API error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching property sub dropdown: $e');
    }
  }

  Future<List<Bedrooms>> fetchBedrooms(String url) async {
    try {
      final token = await storage.read(key: 'auth_token');
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded is List) {
          return decoded.map((e) => Bedrooms.fromJson(e)).toList();
        } else {
          throw Exception("Unexpected response structure (expected a List)");
        }
      } else {
        throw Exception('API error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching bedrooms: $e');
    }
  }

  Future<List<Price>> fetchprice(String url) async {
    try {
      final token = await storage.read(key: 'auth_token');
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded is List) {
          return decoded.map((e) => Price.fromJson(e)).toList();
        } else {
          throw Exception("Unexpected response structure (expected a List)");
        }
      } else {
        throw Exception('API error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching bedrooms: $e');
    }
  }

  Future<List<YearModel>> fetchyear(String url) async {
    try {
      final token = await storage.read(key: 'auth_token');
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded is List) {
          return decoded.map((e) => YearModel.fromJson(e)).toList();
        } else {
          throw Exception("Unexpected response structure (expected a List)");
        }
      } else {
        throw Exception('API error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching bedrooms: $e');
    }
  }

  Future<List<Bathroom>> fetchbathroom(String url) async {
    try {
      final token = await storage.read(key: 'auth_token');
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded is List) {
          return decoded.map((e) => Bathroom.fromJson(e)).toList();
        } else {
          throw Exception("Unexpected response structure (expected a List)");
        }
      } else {
        throw Exception('API error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching bedrooms: $e');
    }
  }

  Future<List<Bhk>> fetchBhk(String url) async {
    try {
      final token = await storage.read(key: 'auth_token');
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        if (jsonBody is Map<String, dynamic> && jsonBody.containsKey('data')) {
          final model = BhkModel.fromJson(jsonBody);
          return model.data;
        } else {
          throw Exception('Unexpected response format');
        }
      } else {
        throw Exception('API error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching BHK list: $e');
    }
  }

  Future<List<ConstructionStatus>> fetchConstructionStatus(String url) async {
    try {
      final token = await storage.read(key: 'auth_token');
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        if (jsonBody is Map<String, dynamic> && jsonBody.containsKey('data')) {
          final model = ConstructionStatusModel.fromJson(jsonBody);
          return model.data;
        } else {
          throw Exception('Unexpected response format');
        }
      } else {
        throw Exception('API error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching construction status: $e');
    }
  }

  Future<List<Maintenance>> fetchMaintenance(String url) async {
    try {
      final token = await storage.read(key: 'auth_token');
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        if (jsonBody is Map<String, dynamic> && jsonBody.containsKey('data')) {
          final model = MaintenanceModel.fromJson(jsonBody);
          return model.data;
        } else {
          throw Exception('Unexpected response format');
        }
      } else {
        throw Exception('API error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching maintenance data: $e');
    }
  }

  Future<List<Brand>> fetchBrands(String url) async {
    try {
      final token = await storage.read(key: 'auth_token');
      print('🔍 Fetching from: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      print('📡 Response: ${response.statusCode}');
      print('📡 Body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);

        // More robust parsing
        final data = jsonBody['data'] as List;

        // Try parsing as both Model and Brand
        try {
          // First try as Brand
          return data
              .map((e) => Brand.fromJson(e as Map<String, dynamic>))
              .toList();
        } catch (e) {
          print('⚠️ Failed to parse as Brand, trying as Model');
          // If fails, parse as Model and convert
          final models = data
              .map((e) => Model.fromJson(e as Map<String, dynamic>))
              .toList();
          return models
              .map((model) => Brand(
                    id: model.id,
                    name: model.name,
                    // other field mappings
                  ))
              .toList();
        }
      } else {
        throw Exception('Failed with status ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Fetch error: $e');
      rethrow;
    }
  }

  Future<List<BrandFilter>> fetchflitterBrands(String url) async {
    final token = await storage.read(key: 'auth_token');
    final response = await http.get(
      Uri.parse(url),
      headers: {
        if (token != null && token.isNotEmpty)
          'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      // ✅ FIX: Extract from `brands` field
      if (decoded['brands'] != null && decoded['brands'] is List) {
        return (decoded['brands'] as List)
            .map((e) => BrandFilter.fromJson(e))
            .toList();
      } else {
        print("! Unexpected or null data field");
        return [];
      }
    } else {
      throw Exception('Failed to fetch brand filters');
    }
  }
Future<List<CarBrand>> fetchFilterCarBrands(String url) async {
  final token = await storage.read(key: 'auth_token');

  final response = await http.get(
    Uri.parse(url),
    headers: {
      if (token != null && token.isNotEmpty)
        'Authorization': 'Bearer $token',
    },
  );

  if (response.statusCode == 200) {
    final decoded = jsonDecode(response.body);

    // ✅ Extract from 'brands' field safely
    if (decoded['brands'] != null && decoded['brands'] is List) {
      return (decoded['brands'] as List)
          .map((e) => CarBrand.fromJson(e))
          .toList();
    } else {
      print("! Unexpected or null 'brands' field");
      return [];
    }
  } else {
    throw Exception('❌ Failed to fetch car brand filters');
  }
}
Future<List<BikeBrand>> fetchFilterBikeBrands(String url) async {
  final token = await storage.read(key: 'auth_token');

  final response = await http.get(
    Uri.parse(url),
    headers: {
      if (token != null && token.isNotEmpty)
        'Authorization': 'Bearer $token',
    },
  );

  if (response.statusCode == 200) {
    final decoded = jsonDecode(response.body);

    if (decoded['brands'] != null && decoded['brands'] is List) {
      return (decoded['brands'] as List)
          .map((e) => BikeBrand.fromJson(e))
          .toList();
    } else {
      print("! Unexpected or null 'brands' field");
      return [];
    }
  } else {
    throw Exception('❌ Failed to fetch bike brand filters');
  }
}

  Future<List<Model>> fetchModels(String url, dynamic brandId) async {
    try {
      final token = await storage.read(key: 'auth_token');

      print('🔍 Fetching models from: $url for brand ID: $brandId');

      final response = await http.post(
        Uri.parse(url),
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'brand_id': brandId.toString(),
        }),
      );

      print('📡 Models API Status: ${response.statusCode}');
      print('📡 Models API Body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);

        if (jsonBody is Map<String, dynamic> && jsonBody.containsKey('data')) {
          final List<dynamic> modelsData = jsonBody['data'];
          final models = modelsData
              .map((model) => Model.fromJson(model as Map<String, dynamic>))
              .toList();
          print('✅ Fetched ${models.length} models for brand $brandId');
          return models;
        }

        throw Exception('Unexpected model response structure');
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage = errorBody['message'] ?? 'Failed to fetch models';
        print('❌ Model API Error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('❌ Model fetch error for brand ID $brandId: $e');
      throw Exception('Error fetching models: $e');
    }
  }

  Future<List<FlitterModel>> fetchflitterModels(
      String url, dynamic brandId) async {
    try {
      final token = await storage.read(key: 'auth_token');
      final strBrandId = brandId?.toString().trim() ?? '';
      if (strBrandId.isEmpty) return <FlitterModel>[];

      final brandIdList = strBrandId
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toSet()
          .toList();

      if (brandIdList.isEmpty) return <FlitterModel>[];

      if (brandIdList.length > 1) {
        print(
            '🔍 Fetching models in parallel for ${brandIdList.length} brands: $brandIdList');
        final results = await Future.wait(
          brandIdList.map(
              (singleId) => _fetchSingleBrandFlitterModels(url, singleId, token)),
        );
        final Map<int, FlitterModel> combined = {};
        for (final list in results) {
          for (final model in list) {
            combined[model.id] = model;
          }
        }
        print('✅ Fetched total ${combined.length} models for brands $brandIdList');
        return combined.values.toList();
      }

      return await _fetchSingleBrandFlitterModels(url, brandIdList.first, token);
    } catch (e) {
      print('❌ Model fetch error for brand ID $brandId: $e');
      throw Exception('Error fetching models: $e');
    }
  }

  Future<List<FlitterModel>> _fetchSingleBrandFlitterModels(
      String url, String singleBrandId, String? token) async {
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'brand_id': singleBrandId,
        }),
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);

        if (jsonBody is Map<String, dynamic> &&
            jsonBody.containsKey('models')) {
          final List<dynamic> modelsData = jsonBody['models'];

          // Filter out "other"
          final filteredModels =
              modelsData.where((model) => model['id'] != "other").toList();

          return filteredModels
              .map((model) =>
                  FlitterModel.fromJson(model as Map<String, dynamic>))
              .toList();
        }
      }
      return <FlitterModel>[];
    } catch (e) {
      print('❌ Error fetching models for single brand $singleBrandId: $e');
      return <FlitterModel>[];
    }
  }

  Future<List<FuelType>> fetchFuelTypes(String url) async {
    try {
      final token = await storage.read(key: 'auth_token');

      print('🔍 Fetching fuel types from: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      print('📡 FuelType API Status: ${response.statusCode}');
      print('📡 FuelType API Body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);

        if (jsonBody is Map<String, dynamic> && jsonBody.containsKey('data')) {
          final List<dynamic> fuelData = jsonBody['data'];
          final fuelTypes = fuelData
              .map((item) => FuelType.fromJson(item as Map<String, dynamic>))
              .toList();
          print('✅ Fetched ${fuelTypes.length} fuel types');
          return fuelTypes;
        }

        throw Exception('Unexpected fuel type response structure');
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage =
            errorBody['message'] ?? 'Failed to fetch fuel types';
        print('❌ FuelType API Error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('❌ FuelType fetch error: $e');
      throw Exception('Error fetching fuel types: $e');
    }
  }

  Future<List<Transmission>> fetchTransmissions(String url) async {
    try {
      final token = await storage.read(key: 'auth_token');

      print('🔍 Fetching transmissions from: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      print('📡 Transmission API Status: ${response.statusCode}');
      print('📡 Transmission API Body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);

        if (jsonBody is Map<String, dynamic> && jsonBody.containsKey('data')) {
          final List<dynamic> transData = jsonBody['data'];
          final transmissions = transData
              .map(
                  (item) => Transmission.fromJson(item as Map<String, dynamic>))
              .toList();
          print('✅ Fetched ${transmissions.length} transmissions');
          return transmissions;
        }

        throw Exception('Unexpected transmission response structure');
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage =
            errorBody['message'] ?? 'Failed to fetch transmissions';
        print('❌ Transmission API Error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('❌ Transmission fetch error: $e');
      throw Exception('Error fetching transmissions: $e');
    }
  }

  Future<List<NoOfOwner>> fetchNoOfOwners(String url) async {
    try {
      final token = await storage.read(key: 'auth_token');

      print('🔍 Fetching number of owners from: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      print('📡 Owners API Status: ${response.statusCode}');
      print('📡 Owners API Body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);

        if (jsonBody is Map<String, dynamic> && jsonBody.containsKey('data')) {
          final List<dynamic> ownerData = jsonBody['data'];
          final owners = ownerData
              .map((item) => NoOfOwner.fromJson(item as Map<String, dynamic>))
              .toList();
          print('✅ Fetched ${owners.length} owners');
          return owners;
        }

        throw Exception('Unexpected owner response structure');
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage =
            errorBody['message'] ?? 'Failed to fetch number of owners';
        print('❌ Owners API Error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('❌ Owner fetch error: $e');
      throw Exception('Error fetching number of owners: $e');
    }
  }
}
