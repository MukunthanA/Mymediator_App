import 'package:facebook_app_events/facebook_app_events.dart';
import 'package:flutter/foundation.dart';

/// Central service for logging Meta / Facebook App Events.
///
/// Wraps all calls in safe try-catch blocks so missing or placeholder credentials
/// will never crash the app.
class FacebookAnalyticsService {
  static final FacebookAppEvents _facebookAppEvents = FacebookAppEvents();

  /// Initialize SDK & notify app launch / install activation.
  static Future<void> initialize() async {
    try {
      await _facebookAppEvents.initializeSdk();
      await _facebookAppEvents.activateApp();
      debugPrint("✅ [FacebookAnalyticsService] SDK initialized and app activated.");
    } catch (e) {
      debugPrint("⚠️ [FacebookAnalyticsService] Init failed (safe to ignore if keys not set yet): $e");
    }
  }

  /// 1. Complete Registration (Event name: fb_mobile_complete_registration)
  /// Called when a user completes OTP verification and creates an account.
  static Future<void> logCompleteRegistration({
    String registrationMethod = "Mobile OTP",
  }) async {
    try {
      await _facebookAppEvents.logCompletedRegistration(
        registrationMethod: registrationMethod,
      );
      debugPrint("🎯 [FacebookAnalyticsService] Logged Complete Registration: $registrationMethod");
    } catch (e) {
      debugPrint("⚠️ [FacebookAnalyticsService] Error logging Complete Registration: $e");
    }
  }

  /// 2. View Content (Event name: fb_mobile_content_view)
  /// Called when a user views a property, car, bike, or electronic product.
  static Future<void> logViewContent({
    required String id,
    required String type,
    double? price,
    String currency = "INR",
  }) async {
    try {
      await _facebookAppEvents.logViewContent(
        id: id,
        type: type,
        price: price ?? 0.0,
        currency: currency,
      );
      debugPrint("🎯 [FacebookAnalyticsService] Logged View Content: $type ($id)");
    } catch (e) {
      debugPrint("⚠️ [FacebookAnalyticsService] Error logging View Content: $e");
    }
  }

  /// 3. Search (Event name: fb_mobile_search)
  /// Called when a user executes a search for listings.
  static Future<void> logSearch({
    required String query,
    String? category,
  }) async {
    try {
      await _facebookAppEvents.logSearched(
        searchString: query,
        contentType: category ?? "all",
      );
      debugPrint("🎯 [FacebookAnalyticsService] Logged Search: '$query' in $category");
    } catch (e) {
      debugPrint("⚠️ [FacebookAnalyticsService] Error logging Search: $e");
    }
  }

  /// 4. Add to Wishlist (Event name: fb_mobile_add_to_wishlist)
  /// Called when a user bookmarks an item to their wishlist.
  static Future<void> logAddToWishlist({
    required String id,
    required String type,
    double? price,
    String currency = "INR",
  }) async {
    try {
      await _facebookAppEvents.logAddToWishlist(
        id: id,
        type: type,
        price: price ?? 0.0,
        currency: currency,
      );
      debugPrint("🎯 [FacebookAnalyticsService] Logged Add to Wishlist: $type ($id)");
    } catch (e) {
      debugPrint("⚠️ [FacebookAnalyticsService] Error logging Add to Wishlist: $e");
    }
  }

  /// 5. Initiate Checkout (Event name: fb_mobile_initiated_checkout)
  /// Called when user opens Razorpay payment gateway to purchase a plan.
  static Future<void> logInitiateCheckout({
    required String packageId,
    required double amount,
    String currency = "INR",
  }) async {
    try {
      await _facebookAppEvents.logInitiatedCheckout(
        contentId: packageId,
        contentType: "Subscription Package",
        totalPrice: amount,
        currency: currency,
      );
      debugPrint("🎯 [FacebookAnalyticsService] Logged Initiate Checkout: pkg $packageId (₹$amount)");
    } catch (e) {
      debugPrint("⚠️ [FacebookAnalyticsService] Error logging Initiate Checkout: $e");
    }
  }

  /// 6. Purchase / Subscribe (Event name: fb_mobile_purchase / Subscribe)
  /// Called when Razorpay payment succeeds.
  static Future<void> logPurchase({
    required String packageId,
    required double amount,
    String currency = "INR",
  }) async {
    try {
      await _facebookAppEvents.logPurchase(
        amount: amount,
        currency: currency,
        parameters: {
          'package_id': packageId,
        },
      );
      await _facebookAppEvents.logEvent(
        name: FacebookAppEvents.eventNameSubscribe,
        parameters: {
          'package_id': packageId,
          'amount': amount,
          'currency': currency,
        },
      );
      debugPrint("🎯 [FacebookAnalyticsService] Logged Purchase/Subscribe: pkg $packageId (₹$amount)");
    } catch (e) {
      debugPrint("⚠️ [FacebookAnalyticsService] Error logging Purchase: $e");
    }
  }

  /// 7. Contact (Event name: Contact)
  /// Called when a user clicks WhatsApp or Call to contact the mediator/seller.
  static Future<void> logContact({
    required String method,
    String? listingId,
  }) async {
    try {
      await _facebookAppEvents.logContact(
        parameters: {
          'contact_method': method,
          if (listingId != null) 'listing_id': listingId,
        },
      );
      debugPrint("🎯 [FacebookAnalyticsService] Logged Contact via $method");
    } catch (e) {
      debugPrint("⚠️ [FacebookAnalyticsService] Error logging Contact: $e");
    }
  }

  /// 8. Submit Application (Event name: SubmitApplication)
  /// Called when user submits an enquiry form.
  static Future<void> logSubmitApplication({
    required String listingId,
    String? category,
  }) async {
    try {
      await _facebookAppEvents.logSubmitApplication(
        parameters: {
          'listing_id': listingId,
          if (category != null) 'category': category,
        },
      );
      debugPrint("🎯 [FacebookAnalyticsService] Logged Submit Application for $listingId");
    } catch (e) {
      debugPrint("⚠️ [FacebookAnalyticsService] Error logging Submit Application: $e");
    }
  }

  /// 9. Rate (Event name: fb_mobile_rate)
  /// Called when a user submits a review or rating.
  static Future<void> logRate({
    required double rating,
    String? contentType,
  }) async {
    try {
      await _facebookAppEvents.logRated(
        valueToSum: rating,
        parameters: {
          'fb_max_rating_value': 5,
          if (contentType != null) 'fb_content_type': contentType,
        },
      );
      debugPrint("🎯 [FacebookAnalyticsService] Logged Rating: $rating / 5");
    } catch (e) {
      debugPrint("⚠️ [FacebookAnalyticsService] Error logging Rate: $e");
    }
  }
}
