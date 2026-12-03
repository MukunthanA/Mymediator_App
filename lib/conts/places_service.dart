import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:google_place/google_place.dart';
import 'package:http/http.dart' as http;

/// Service to handle Google Places Autocomplete and Details using Places API (New)
/// with graceful fallback to legacy Places API.
class PlacesService {
  static const String defaultApiKey = "AIzaSyDpAwWixX0RpZRLKOibcQmEVS65XVVM_mY";

  /// Fetches autocomplete predictions using Google Places API (New),
  /// with automatic fallback to legacy Google Places API.
  static Future<List<AutocompletePrediction>> getAutocompletePredictions(
    String query, {
    String? apiKey,
    List<String> regionCodes = const ["in"],
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return [];

    final key = (apiKey != null && apiKey.isNotEmpty) ? apiKey : defaultApiKey;

    // 1. Try Google Places API (New)
    try {
      final url = Uri.parse("https://places.googleapis.com/v1/places:autocomplete");
      final requestBody = <String, dynamic>{
        "input": trimmed,
      };
      if (regionCodes.isNotEmpty) {
        requestBody["includedRegionCodes"] = regionCodes;
      }

      final response = await http
          .post(
            url,
            headers: {
              "Content-Type": "application/json",
              "X-Goog-Api-Key": key,
            },
            body: jsonEncode(requestBody),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        var suggestions = data['suggestions'] as List<dynamic>?;

        // If no suggestions with regionCodes, retry globally as a safety net
        if ((suggestions == null || suggestions.isEmpty) && regionCodes.isNotEmpty) {
          try {
            final fallbackRes = await http
                .post(
                  url,
                  headers: {
                    "Content-Type": "application/json",
                    "X-Goog-Api-Key": key,
                  },
                  body: jsonEncode({"input": trimmed}),
                )
                .timeout(const Duration(seconds: 4));
            if (fallbackRes.statusCode == 200) {
              final fbData = jsonDecode(fallbackRes.body);
              suggestions = fbData['suggestions'] as List<dynamic>?;
            }
          } catch (_) {}
        }

        if (suggestions != null && suggestions.isNotEmpty) {
          final List<AutocompletePrediction> list = [];
          for (var item in suggestions) {
            final pred = item['placePrediction'];
            if (pred == null) continue;

            final rawPlaceId = (pred['placeId'] as String?) ??
                (pred['place'] as String?)?.replaceFirst('places/', '');
            final text = pred['text']?['text'] as String?;
            final mainText =
                pred['structuredFormat']?['mainText']?['text'] as String?;
            final secondaryText =
                pred['structuredFormat']?['secondaryText']?['text'] as String?;

            list.add(
              AutocompletePrediction(
                placeId: rawPlaceId,
                description: text ?? mainText ?? '',
                structuredFormatting: StructuredFormatting(
                  mainText: mainText ?? text,
                  secondaryText: secondaryText,
                ),
              ),
            );
          }
          if (list.isNotEmpty) {
            return list;
          }
        }
      } else {
        debugPrint(
            "Places API (New) returned code ${response.statusCode}: ${response.body}");
      }
    } catch (e) {
      debugPrint("Places API (New) autocomplete exception: $e");
    }

    // 2. Fallback: Query legacy endpoint if enabled on project
    try {
      final legacyGooglePlace = GooglePlace(key);
      final result = await legacyGooglePlace.autocomplete.get(trimmed);
      if (result?.predictions != null && result!.predictions!.isNotEmpty) {
        return result.predictions!;
      }
    } catch (e) {
      debugPrint("Legacy Places API autocomplete exception: $e");
    }

    return [];
  }

  /// Fetches place coordinates (lat, lng) and address using Places API (New),
  /// with automatic fallback to legacy details endpoint.
  static Future<Map<String, dynamic>?> getPlaceDetails(
    String placeId, {
    String? apiKey,
  }) async {
    final key = (apiKey != null && apiKey.isNotEmpty) ? apiKey : defaultApiKey;
    final cleanId = placeId.replaceFirst('places/', '');

    // 1. Try Google Places API (New)
    try {
      final url = Uri.parse(
        "https://places.googleapis.com/v1/places/$cleanId?fields=id,displayName,location,formattedAddress",
      );
      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "X-Goog-Api-Key": key,
        },
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final location = data['location'];
        final lat = (location?['latitude'] as num?)?.toDouble() ?? 0.0;
        final lng = (location?['longitude'] as num?)?.toDouble() ?? 0.0;
        final formattedAddress = (data['formattedAddress'] as String?) ??
            (data['displayName']?['text'] as String?) ??
            '';

        if (lat != 0.0 && lng != 0.0) {
          return {
            'lat': lat,
            'lng': lng,
            'address': formattedAddress,
          };
        }
      } else {
        debugPrint(
            "Places Details (New) returned code ${response.statusCode}: ${response.body}");
      }
    } catch (e) {
      debugPrint("Places Details (New) exception: $e");
    }

    // 2. Fallback: Legacy Details API
    try {
      final legacyGooglePlace = GooglePlace(key);
      final details = await legacyGooglePlace.details.get(cleanId);
      final lat = details?.result?.geometry?.location?.lat ?? 0.0;
      final lng = details?.result?.geometry?.location?.lng ?? 0.0;
      final address = details?.result?.formattedAddress ?? '';
      if (lat != 0.0 && lng != 0.0) {
        return {
          'lat': lat,
          'lng': lng,
          'address': address,
        };
      }
    } catch (e) {
      debugPrint("Legacy Details API exception: $e");
    }

    return null;
  }
}
