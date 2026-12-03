import 'dart:convert';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/app_assets.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/fonts_family.dart';
import 'package:mymediator/conts/comman_report_popup.dart';
import 'package:mymediator/conts/respovise_helper.dart';

import 'package:mymediator/providers/api_controller.dart';
import 'package:share_plus/share_plus.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:tuple/tuple.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import 'package:mymediator/conts/comman_sucess_fail_popup.dart';
import 'package:video_player/video_player.dart';
import 'package:mymediator/conts/shimmer.dart';
import 'package:mymediator/conts/facebook_analytics_service.dart';
import 'package:intl/intl.dart';
import 'package:mymediator/widgets/fast_cached_image.dart';
import 'package:mymediator/providers/api_conts.dart';
import 'package:mymediator/models/bike_descripition_model.dart';

class BikeDescripition extends ConsumerStatefulWidget {
  final String formtype;
  final String actionslug;
  final String mobilenumber;
  const BikeDescripition(
      {super.key,
      required this.actionslug,
      required this.formtype,
      required this.mobilenumber});

  @override
  ConsumerState<BikeDescripition> createState() => _BikeDescripitionState();
}

class _BikeDescripitionState extends ConsumerState<BikeDescripition> {
  int _currentIndex = 0;

  late String currentActionSlug;
  late String currentFormType;
  late String currentMobileNumber;
  bool isInWishlist = false;
  bool isWishlistLoading = false;
  final CarouselSliderController _carouselController =
      CarouselSliderController();

  bool _hasVideoUrls(List<String>? urls) {
    return urls != null && urls.where((u) => u.trim().isNotEmpty).isNotEmpty;
  }

  @override
  void initState() {
    super.initState();
    // Initialize current property values
    currentActionSlug = widget.actionslug;
    currentFormType = widget.formtype;
    currentMobileNumber = widget.mobilenumber;

    // Meta / Facebook App Event: View Content
    FacebookAnalyticsService.logViewContent(
      id: widget.actionslug,
      type: 'Bike',
    );
  }

  void _updateCurrentbike(
      String actionSlug, String formType, String mobileNumber) {
    Get.toNamed(
      RouterConts.bikedestails,
      arguments: {
        'actionslug': actionSlug,
        'formtype': formType,
        'mobile': mobileNumber,
      },
      preventDuplicates: false,
    );
  }




  //Function to build property details list from API data
  List<Map<String, String>> buildBikeDetailsList(bike) {
    List<Map<String, String>> details = [];

    final subLower = bike.subcategory.toString().toLowerCase();
    final titleLower = bike.title.toString().toLowerCase();
    final actionSlugLower = currentActionSlug.toLowerCase();
    final widgetSlugLower = widget.actionslug.toLowerCase();
    final isBicycle = (bike is BikeDescripitionModel && bike.isBicycle) ||
        (!subLower.contains("motor") &&
            !titleLower.contains("motor") &&
            (subLower.contains("bicycle") ||
                titleLower.contains("bicycle") ||
                actionSlugLower.contains("bicycle") ||
                widgetSlugLower.contains("bicycle") ||
                bike.subcategoryId == 19 ||
                subLower == "cycle" ||
                subLower == "cycles"));

    final isElectric = (bike is BikeDescripitionModel && bike.isElectric) ||
        actionSlugLower.contains("electric") ||
        widgetSlugLower.contains("electric") ||
        subLower.contains("electric") ||
        titleLower.contains("electric") ||
        bike.fuelType.toLowerCase().contains("electric") ||
        bike.fuelTypeId == 3 ||
        bike.subcategoryId == 20 ||
        bike.engineCC.toLowerCase().contains("kwh");

    if (bike.subcategory.isNotEmpty) {
      details.add({"title": "Type", "value": bike.subcategory});
    }

    if (bike.brand.isNotEmpty && bike.brand != '0' && bike.brand != 'null') {
      details.add({"title": "Brand", "value": bike.brand});
    }

    if (bike.model.isNotEmpty && bike.model != '0' && bike.model != 'null') {
      details.add({"title": "Model", "value": bike.model});
    }

    if (!isBicycle &&
        bike.engineCC.isNotEmpty &&
        bike.engineCC != '0' &&
        bike.engineCC != 'null') {
      String formattedSpec = bike.engineCC;
      if (isElectric) {
        final cleaned = bike.engineCC
            .replaceAll(RegExp(r'(kwh|kw|v|cc|kmh|volts?)', caseSensitive: false), '')
            .trim();
        formattedSpec = cleaned.isNotEmpty ? "$cleaned kWh" : bike.engineCC;
      } else {
        final cleaned = bike.engineCC
            .replaceAll(RegExp(r'(cc|kwh|kw)', caseSensitive: false), '')
            .trim();
        formattedSpec = cleaned.isNotEmpty ? "$cleaned cc" : bike.engineCC;
      }

      details.add({
        "title": isElectric ? "Battery Capacity" : "Engine (CC)",
        "value": formattedSpec,
      });
    }

    String resolvedFuel = '';
    if (bike is BikeDescripitionModel) {
      resolvedFuel = bike.resolvedFuelType;
    } else if (!isBicycle) {
      if (bike.fuelType.isNotEmpty &&
          bike.fuelType != '0' &&
          bike.fuelType != 'null') {
        resolvedFuel = bike.fuelType;
      } else {
        resolvedFuel = isElectric ? 'Electric' : 'Petrol';
      }
    }
    if (!isBicycle && resolvedFuel.isNotEmpty) {
      details.add({"title": "Fuel Type", "value": resolvedFuel});
    }

    if (!isBicycle &&
        !isElectric &&
        bike.year.isNotEmpty &&
        bike.year != '0' &&
        bike.year != 'null') {
      details.add({"title": "Year", "value": bike.year});
    }

    if (!isBicycle && bike.kilometers > 0) {
      details.add(
          {"title": "Kilometers Driven", "value": "${bike.kilometers} km"});
    }

    if (bike.price > 0) {
      details.add(
          {"title": "Price", "value": "₹ ${bike.price.toStringAsFixed(2)}"});
    }

    if (bike.vendorName.isNotEmpty) {
      details.add({"title": "Vendor", "value": bike.vendorName});
    }

    if (bike.postDate != null && bike.postDate!.isNotEmpty) {
      details.add({"title": "Posted On", "value": bike.postDate!});
    }

    if (bike.viewCount > 0) {
      details.add({"title": "Views", "value": "${bike.viewCount}"});
    }

    if (bike.statusLabel.isNotEmpty) {
      details.add({"title": "Status", "value": bike.statusLabel});
    }

    return details;
  }

  @override
  Widget build(BuildContext context) {
    // Use current property values instead of widget values
    final descriptionAsync = ref.watch(
      bikedescriptionProvider(Tuple2(
        currentFormType,
        currentActionSlug,
      )),
    );
    final r = ResponsiveUtils(context);
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              child: descriptionAsync.when(
                loading: () => const ProductDetailSkeleton(),
                error: (error, stack) => Center(child: Text('Error: $error')),
                data: (bike) {
                  if (bike.isEmpty) {
                    return const Center(child: Text('No bike data available'));
                  }

                  final Bike = bike.first;
                  final images = Bike.imageUrl;

                  // Build dynamic property details list
                  final bikeDetails = buildBikeDetailsList(Bike);

                  // If no images, use clean neutral placeholder
                  final displayImages =
                      images.where((img) => img.trim().isNotEmpty).toList();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Keep all your existing UI code as is
                      Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          if (displayImages.isEmpty)
                            Container(
                              height: 250.h,
                              width: double.infinity,
                              color: const Color(0xFFF1F5F9),
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.image_not_supported_outlined,
                                      size: 48.r,
                                      color: const Color(0xFF94A3B8),
                                    ),
                                    SizedBox(height: 8.h),
                                    Text(
                                      "No image available",
                                      style: FontFamilies.poppinsMedium.copyWith(
                                        fontSize: 13.sp,
                                        color: const Color(0xFF94A3B8),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else
                            CarouselSlider(
                              carouselController: _carouselController,
                              options: CarouselOptions(
                                height: 250.h,
                                viewportFraction: 1.0,
                                autoPlay: displayImages.length > 1,
                                enableInfiniteScroll: displayImages.length > 1,
                                onPageChanged: (index, reason) {
                                  setState(() {
                                    _currentIndex = index;
                                  });
                                },
                              ),
                              items: displayImages.map((imageUrl) {
                                return Builder(
                                  builder: (BuildContext context) {
                                    return Container(
                                      width: MediaQuery.of(context).size.width,
                                      margin:
                                          EdgeInsets.symmetric(horizontal: 1.w),
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFF1F5F9),
                                      ),
                                      child: Image.network(
                                        imageUrl,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                          return Center(
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  Icons.broken_image_rounded,
                                                  size: 44.r,
                                                  color:
                                                      const Color(0xFF94A3B8),
                                                ),
                                                SizedBox(height: 6.h),
                                                Text(
                                                  "Image not available",
                                                  style: FontFamilies
                                                      .poppinsMedium
                                                      .copyWith(
                                                    fontSize: 12.sp,
                                                    color:
                                                        const Color(0xFF94A3B8),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                        loadingBuilder:
                                            (context, child, loadingProgress) {
                                          if (loadingProgress == null)
                                            return child;
                                          return Center(
                                            child: CircularProgressIndicator(
                                              value: loadingProgress
                                                          .expectedTotalBytes !=
                                                      null
                                                  ? loadingProgress
                                                          .cumulativeBytesLoaded /
                                                      loadingProgress
                                                          .expectedTotalBytes!
                                                  : null,
                                            ),
                                          );
                                        },
                                      ),
                                    );
                                  },
                                );
                              }).toList(),
                            ),

                          // Only show indicator if there are multiple images
                          if (displayImages.length > 1)
                            Positioned(
                              bottom: 10.h,
                              child: AnimatedSmoothIndicator(
                                activeIndex: _currentIndex,
                                count: displayImages.length,
                                effect: ExpandingDotsEffect(
                                  dotHeight: 8.h,
                                  dotWidth: 8.w,
                                  activeDotColor: Colors.white,
                                  dotColor: Colors.grey.shade400,
                                ),
                                onDotClicked: (index) {
                                  _carouselController.animateToPage(index);
                                },
                              ),
                            ),

                          // Top action buttons
                          Positioned(
                            top: 16.h,
                            left: 14.w,
                            child: Container(
                              width: 38.r,
                              height: 38.r,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Material(
                                color: Colors.transparent,
                                shape: const CircleBorder(),
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: () {
                                    if (Navigator.canPop(context)) {
                                      Navigator.pop(context);
                                    } else {
                                      Get.back();
                                    }
                                  },
                                  child: Center(
                                    child: Icon(
                                      Icons.arrow_back_ios_new_rounded,
                                      color: const Color(0xFF1E293B),
                                      size: 18.r,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 16.h,
                            right: 14.w,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Share Button
                                Container(
                                  width: 38.r,
                                  height: 38.r,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.2),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    shape: const CircleBorder(),
                                    child: InkWell(
                                      customBorder: const CircleBorder(),
                                      onTap: () {
                                        final shareUrl =
                                            'https://www.mymediator.in/${widget.formtype}/${widget.actionslug}';
                                        Share.share(shareUrl);
                                      },
                                      child: Center(
                                        child: Icon(
                                          Icons.share_rounded,
                                          color: const Color(0xFF1E293B),
                                          size: 18.r,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 10.w),
                                // Wishlist Button
                                Container(
                                  width: 38.r,
                                  height: 38.r,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.2),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    shape: const CircleBorder(),
                                    child: InkWell(
                                      customBorder: const CircleBorder(),
                                      onTap: isWishlistLoading
                                          ? null
                                          : () => toggleWishlist(
                                              Bike.id,
                                              Bike.formType),
                                      child: Center(
                                        child: isWishlistLoading
                                            ? SizedBox(
                                                width: 18.r,
                                                height: 18.r,
                                                child:
                                                    const CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  valueColor:
                                                      AlwaysStoppedAnimation<
                                                          Color>(Colors.pink),
                                                ),
                                              )
                                            : Icon(
                                                Bike.wishlist == true
                                                    ? Icons.favorite
                                                    : Icons
                                                        .favorite_border_rounded,
                                                color: Bike.wishlist ==
                                                        true
                                                    ? Colors.pink
                                                    : const Color(0xFF1E293B),
                                                size: 20.r,
                                              ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      Bike.title, // Use data from API
                                      textAlign: TextAlign.start,
                                      style: FontFamilies.poppinsExtraBold
                                          .copyWith(
                                        fontSize: 17.sp,
                                        fontWeight: FontWeight.bold,
                                        height: 22.19 / 16.79,
                                        letterSpacing: 0,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  SizedBox(
                                      width: 10
                                          .w), // spacing between text and badge
                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      color: const Color(0xffDEDCFF),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.verified,
                                            color: const Color(0xFF0C00FF),
                                            size: 13.h,
                                          ),
                                          SizedBox(width: 4.w),
                                          Text(
                                            "VERIFIED SELLER",
                                            style: FontFamilies.poppinsBold
                                                .copyWith(
                                              fontSize: 10.sp,
                                              fontWeight: FontWeight.w600,
                                              height: 1.0,
                                              letterSpacing: 0.01,
                                              color: const Color(0xFF150AF2),
                                            ),
                                            textAlign: TextAlign.center,
                                          )
                                        ],
                                      ),
                                    ),
                                  )
                                ],
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Builder(
                                    builder: (context) {
                                      final subLower = Bike.subcategory.toLowerCase();
                                      final titleLower = Bike.title.toLowerCase();
                                      final actionSlugLower = currentActionSlug.toLowerCase();
                                      final widgetSlugLower = widget.actionslug.toLowerCase();
                                      final isBicycle = Bike.isBicycle ||
                                          (!subLower.contains("motor") &&
                                              !titleLower.contains("motor") &&
                                              (subLower.contains("bicycle") ||
                                                  titleLower.contains("bicycle") ||
                                                  actionSlugLower.contains("bicycle") ||
                                                  widgetSlugLower.contains("bicycle") ||
                                                  Bike.subcategoryId == 19 ||
                                                  subLower == "cycle" ||
                                                  subLower == "cycles"));

                                      final isBikeElectric = Bike.isElectric ||
                                          actionSlugLower.contains("electric") ||
                                          widgetSlugLower.contains("electric") ||
                                          subLower.contains("electric") ||
                                          titleLower.contains("electric") ||
                                          Bike.fuelType.toLowerCase().contains("electric") ||
                                          Bike.fuelTypeId == 3 ||
                                          Bike.subcategoryId == 20 ||
                                          Bike.engineCC.toLowerCase().contains("kwh");

                                      final hasYear = !isBicycle &&
                                          !isBikeElectric &&
                                          Bike.year.trim().isNotEmpty &&
                                          Bike.year.trim() != '0' &&
                                          Bike.year.trim() != 'null';
                                      final hasKm = !isBicycle &&
                                          Bike.kilometers > 0;

                                      if (!hasYear && !hasKm) {
                                        return const SizedBox.shrink();
                                      }

                                      final yearText = hasYear ? Bike.year.toString().trim() : '';
                                      final separator = (hasYear && hasKm) ? ' - ' : '';
                                      final kmText = hasKm ? '${Bike.kilometers} KM' : '';

                                      return Expanded(
                                        child: Text(
                                          '$yearText$separator$kmText',
                                          style: FontFamilies.poppinsSemiBold
                                              .copyWith(
                                            fontSize: 19.sp,
                                            fontWeight: FontWeight.w400,
                                            height: 20.26 / 18.43,
                                            letterSpacing: 0.0,
                                            color: const Color(0xFF000000),
                                          ),
                                          textAlign: TextAlign.start,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      );
                                    },
                                  ),

                                  SizedBox(
                                      width: 10
                                          .w), // spacing between text and star
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.star_rounded,
                                        color: Colors.amberAccent,
                                        size: 24.h,
                                      ),
                                      SizedBox(width: 4.w),
                                      Text(
                                        Bike.averageRating != null
                                            ? "${Bike.averageRating!.toStringAsFixed(1)}"
                                            : "N/A",
                                        style:
                                            FontFamilies.poppinsBold.copyWith(
                                          fontSize: 18.sp,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              height: 10.h,
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  // Address with icon
                                  Expanded(
                                    child: InkWell(
                                      onTap: () async {
                                        if (Bike.latitude != null &&
                                            Bike.longtitude != null) {
                                          final url =
                                              'https://www.google.com/maps/search/?api=1&query=${Bike.latitude},${Bike.longtitude}';
                                          if (await canLaunchUrl(
                                              Uri.parse(url))) {
                                            await launchUrl(Uri.parse(url),
                                                mode: LaunchMode
                                                    .externalApplication);
                                          }
                                        }
                                      },
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Icon(
                                            Icons.location_on,
                                            color: Colors.red,
                                            size: 18.h,
                                          ),
                                          SizedBox(width: 4.w),
                                          Expanded(
                                            child: Text(
                                              Bike.address,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: FontFamilies
                                                  .poppinsSemiBold
                                                  .copyWith(
                                                fontSize: 13.sp,
                                                fontWeight: FontWeight.w500,
                                                height: 1.4,
                                                color: Colors.black,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),

                                  SizedBox(width: 12.w),

                                  // Price section
                                  Flexible(
                                      child: Text(
                                    "₹${Bike.price.toStringAsFixed(0)}",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.end,
                                    style: FontFamilies.poppinsBold.copyWith(
                                      fontSize: 22.sp,
                                      color: Colors.black,
                                    ),
                                  )),
                                ],
                              ),
                            ),
                            SizedBox(height: 14.h),

                            // Enquiry, Call, Chat action buttons directly below Price & Location
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              child: Row(
                                children: [
                                  // Enquiry Button
                                  Expanded(
                                    child: SizedBox(
                                      height: 42.h,
                                      child: ElevatedButton(
                                        onPressed: () {
                                          final descriptionAsync = ref.read(
                                            bikedescriptionProvider(Tuple2(
                                              currentFormType,
                                              currentActionSlug,
                                            )),
                                          );

                                          descriptionAsync.whenData((bikes) {
                                            if (bikes.isNotEmpty) {
                                              final bike = bikes.first;
                                              Get.toNamed(
                                                RouterConts.enqurieform,
                                                arguments: {
                                                  'id': bike.id,
                                                  'formtype': bike.formType,
                                                  'message':
                                                      "I'm interested in this bike. Please provide more details.",
                                                },
                                              );
                                            }
                                          });
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFF02487C),
                                          foregroundColor: Colors.white,
                                          elevation: 0,
                                          padding: EdgeInsets.zero,
                                          shape: const StadiumBorder(),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.sms_rounded,
                                              size: 16.r,
                                              color: Colors.white,
                                            ),
                                            SizedBox(width: 5.w),
                                            Flexible(
                                              child: Text(
                                                "Enquiry",
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: FontFamilies
                                                    .poppinsSemiBold
                                                    .copyWith(
                                                  fontSize: 13.sp,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  // Call Button
                                  // Expanded(
                                  //   child: SizedBox(
                                  //     height: 42.h,
                                  //     child: ElevatedButton(
                                  //       onPressed: currentMobileNumber.isNotEmpty
                                  //           ? () {
                                  //               final Uri phoneUri = Uri(
                                  //                 scheme: 'tel',
                                  //                 path: currentMobileNumber,
                                  //               );
                                  //               launchUrl(phoneUri);
                                  //             }
                                  //           : null,
                                  //       style: ElevatedButton.styleFrom(
                                  //         backgroundColor:
                                  //             const Color(0xFF02487C),
                                  //         foregroundColor: Colors.white,
                                  //         elevation: 0,
                                  //         padding: EdgeInsets.zero,
                                  //         shape: const StadiumBorder(),
                                  //       ),
                                  //       child: Row(
                                  //         mainAxisAlignment:
                                  //             MainAxisAlignment.center,
                                  //         mainAxisSize: MainAxisSize.min,
                                  //         children: [
                                  //           Icon(
                                  //             Icons.call_rounded,
                                  //             size: 16.r,
                                  //             color: Colors.white,
                                  //           ),
                                  //           SizedBox(width: 5.w),
                                  //           Flexible(
                                  //             child: Text(
                                  //               "Call",
                                  //               maxLines: 1,
                                  //               overflow: TextOverflow.ellipsis,
                                  //               style: FontFamilies
                                  //                   .poppinsSemiBold
                                  //                   .copyWith(
                                  //                 fontSize: 13.sp,
                                  //                 color: Colors.white,
                                  //               ),
                                  //             ),
                                  //           ),
                                  //         ],
                                  //       ),
                                  //     ),
                                  //   ),
                                  // ),
                                  // SizedBox(width: 8.w),
                                  // Chat Button
                                  Expanded(
                                    child: SizedBox(
                                      height: 42.h,
                                      child: ElevatedButton(
                                        onPressed: () {
                                          final descriptionAsync = ref.read(
                                            bikedescriptionProvider(Tuple2(
                                              currentFormType,
                                              currentActionSlug,
                                            )),
                                          );

                                          descriptionAsync.whenData((bikes) {
                                            if (bikes.isNotEmpty) {
                                              final bike = bikes.first;
                                              Get.toNamed(
                                                RouterConts.chatDetail,
                                                arguments: {
                                                  'partnerId': bike.vendorid,
                                                  'partnerName':
                                                      bike.vendorName ?? 'Seller',
                                                  'propertyId': 'bike-${bike.id}',
                                                  'propertyTitle': bike.title,
                                                  'propertyImage': bike.imageUrl
                                                      .firstWhere(
                                                        (e) => e.trim().isNotEmpty,
                                                        orElse: () => '',
                                                      ),
                                                  'propertyPrice': bike.price > 0
                                                      ? '₹ ${bike.price.toStringAsFixed(0)}'
                                                      : '',
                                                  'propertyUrl':
                                                      'https://www.mymediator.in/${currentFormType.isNotEmpty ? currentFormType : 'gbike'}/${currentActionSlug}',
                                                },
                                              );
                                            }
                                          });
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFF02487C),
                                          foregroundColor: Colors.white,
                                          elevation: 0,
                                          padding: EdgeInsets.zero,
                                          shape: const StadiumBorder(),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.chat_bubble_rounded,
                                              size: 16.r,
                                              color: Colors.white,
                                            ),
                                            SizedBox(width: 5.w),
                                            Flexible(
                                              child: Text(
                                                "Chat",
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: FontFamilies
                                                    .poppinsSemiBold
                                                    .copyWith(
                                                  fontSize: 13.sp,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 10.h),
                            Builder(
                              builder: (context) {
                                final subLower = Bike.subcategory.toLowerCase();
                                final titleLower = Bike.title.toLowerCase();
                                final actionSlugLower = currentActionSlug.toLowerCase();
                                final widgetSlugLower = widget.actionslug.toLowerCase();
                                final isBicycle = Bike.isBicycle ||
                                    (!subLower.contains("motor") &&
                                        !titleLower.contains("motor") &&
                                        (subLower.contains("bicycle") ||
                                            titleLower.contains("bicycle") ||
                                            actionSlugLower.contains("bicycle") ||
                                            widgetSlugLower.contains("bicycle") ||
                                            Bike.subcategoryId == 19 ||
                                            subLower == "cycle" ||
                                            subLower == "cycles"));

                                final isBikeElectric = Bike.isElectric ||
                                    actionSlugLower.contains("electric") ||
                                    widgetSlugLower.contains("electric") ||
                                    subLower.contains("electric") ||
                                    titleLower.contains("electric") ||
                                    Bike.fuelType.toLowerCase().contains("electric") ||
                                    Bike.fuelTypeId == 3 ||
                                    Bike.subcategoryId == 20 ||
                                    Bike.engineCC.toLowerCase().contains("kwh");

                                final brandDisplay = (Bike.brand.isNotEmpty && Bike.brand != '0' && Bike.brand != 'null')
                                    ? Bike.brand
                                    : (Bike.brandName != null && Bike.brandName!.isNotEmpty && Bike.brandName != '0' && Bike.brandName != 'null')
                                        ? Bike.brandName!
                                        : '';

                                String fuelDisplayName = '';
                                if (!isBicycle) {
                                  fuelDisplayName = Bike.resolvedFuelType;
                                  if (fuelDisplayName.isEmpty) {
                                    fuelDisplayName = isBikeElectric ? 'Electric' : 'Petrol';
                                  }
                                }

                                String powerSpec = '';
                                if (!isBicycle &&
                                    Bike.engineCC.isNotEmpty &&
                                    Bike.engineCC != '0' &&
                                    Bike.engineCC != 'null') {
                                  if (isBikeElectric) {
                                    final cleaned = Bike.engineCC
                                        .replaceAll(RegExp(r'(kwh|kw|v|cc|kmh|volts?)', caseSensitive: false), '')
                                        .trim();
                                    powerSpec = cleaned.isNotEmpty ? '$cleaned kWh' : Bike.engineCC;
                                  } else {
                                    final cleaned = Bike.engineCC
                                        .replaceAll(RegExp(r'(cc|kwh|kw)', caseSensitive: false), '')
                                        .trim();
                                    powerSpec = cleaned.isNotEmpty ? '$cleaned cc' : Bike.engineCC;
                                  }
                                }

                                final hasKilometers = !isBicycle &&
                                    Bike.kilometers > 0 &&
                                    Bike.kilometers.toString().trim() != '0';

                                final hasYear = !isBicycle &&
                                    !isBikeElectric &&
                                    Bike.year.trim().isNotEmpty &&
                                    Bike.year.trim() != '0' &&
                                    Bike.year.trim() != 'null';

                                final List<Widget> chips = [];

                                // 1. Bike Icon + Brand Name (Motor bikes & Electric bikes only; removed above for bicycles)
                                if (brandDisplay.isNotEmpty && !isBicycle) {
                                  chips.add(
                                    Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.two_wheeler_outlined,
                                            size: 20.sp,
                                            color: Colors.black,
                                          ),
                                          SizedBox(width: 4.w),
                                          Text(
                                            brandDisplay,
                                            style: FontFamilies.poppinsSemiBold.copyWith(
                                              fontSize: 14.sp,
                                              color: Colors.black,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }

                                // 2. Engine Icon + CC (or Battery Icon + kWh for electric)
                                if (powerSpec.isNotEmpty && !isBicycle) {
                                  chips.add(
                                    Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          if (isBikeElectric)
                                            Icon(
                                              Icons.battery_charging_full,
                                              size: 20.sp,
                                              color: Colors.black,
                                            )
                                          else
                                            EngineIcon(
                                              size: 20.sp,
                                              color: Colors.black,
                                            ),
                                          SizedBox(width: 4.w),
                                          Text(
                                            powerSpec,
                                            style: FontFamilies.poppinsSemiBold.copyWith(
                                              fontSize: 14.sp,
                                              color: Colors.black,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }

                                // 3. Fuel Icon + Fuel Type (hidden for motor bikes and bicycles)
                                if (fuelDisplayName.isNotEmpty && !isBicycle && isBikeElectric) {
                                  chips.add(
                                    Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.local_gas_station,
                                            size: 20.sp,
                                            color: Colors.black,
                                          ),
                                          SizedBox(width: 4.w),
                                          Text(
                                            fuelDisplayName,
                                            style: FontFamilies.poppinsSemiBold.copyWith(
                                              fontSize: 14.sp,
                                              color: Colors.black,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }

                                // 4. Kilometers
                                if (hasKilometers) {
                                  chips.add(
                                    Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          Icon(Icons.speed, size: 20.sp, color: Colors.black),
                                          SizedBox(width: 4.w),
                                          Text(
                                            Bike.kilometers.toString(),
                                            style: FontFamilies.poppinsSemiBold.copyWith(
                                              fontSize: 14.sp,
                                              color: Colors.black,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }

                                // 5. Year (Omitted for cycles and electric bikes!)
                                if (hasYear) {
                                  chips.add(
                                    Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          Icon(Icons.date_range, size: 20.sp, color: Colors.black),
                                          SizedBox(width: 4.w),
                                          Text(
                                            Bike.year,
                                            style: FontFamilies.poppinsSemiBold.copyWith(
                                              fontSize: 14.sp,
                                              color: Colors.black,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }

                                if (chips.isEmpty) {
                                  return const SizedBox.shrink();
                                }

                                return Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Divider(
                                      color: Color(0xffEAEAEA),
                                      thickness: 2,
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                                      child: LayoutBuilder(
                                        builder: (context, constraints) {
                                          return SingleChildScrollView(
                                            scrollDirection: Axis.horizontal,
                                            physics: const BouncingScrollPhysics(),
                                            child: ConstrainedBox(
                                              constraints: BoxConstraints(minWidth: constraints.maxWidth),
                                              child: Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: chips,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                    const Divider(
                                      color: Color(0xffEAEAEA),
                                      thickness: 2,
                                    ),
                                  ],
                                );
                              },
                            ),
                            SizedBox(height: 10.h),
                            Builder(
                              builder: (context) {
                                final subLower = Bike.subcategory.toLowerCase();
                                final titleLower = Bike.title.toLowerCase();
                                final actionSlugLower = currentActionSlug.toLowerCase();
                                final widgetSlugLower = widget.actionslug.toLowerCase();
                                final isBicycle = Bike.isBicycle ||
                                    (!subLower.contains("motor") &&
                                        !titleLower.contains("motor") &&
                                        (subLower.contains("bicycle") ||
                                            titleLower.contains("bicycle") ||
                                            actionSlugLower.contains("bicycle") ||
                                            widgetSlugLower.contains("bicycle") ||
                                            Bike.subcategoryId == 19 ||
                                            subLower == "cycle" ||
                                            subLower == "cycles"));

                                final cycleBrand = (Bike.brand.isNotEmpty && Bike.brand != '0')
                                    ? Bike.brand
                                    : (Bike.brandName != null &&
                                            Bike.brandName!.isNotEmpty &&
                                            Bike.brandName != '0')
                                        ? Bike.brandName!
                                        : 'Bicycle';

                                return Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  child: Wrap(
                                    spacing: 16,
                                    runSpacing: 12,
                                    children: [
                                      if (isBicycle)
                                        SizedBox(
                                          width: MediaQuery.of(context).size.width / 2 - 24,
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.directions_bike_outlined),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text("Brand",
                                                        style: FontFamilies.poppinsSemiBold.copyWith(
                                                          fontSize: 14.sp,
                                                          letterSpacing: 0.0,
                                                          color: Colors.black,
                                                        )),
                                                    Text(cycleBrand,
                                                        maxLines: 1,
                                                        overflow: TextOverflow.ellipsis,
                                                        style: FontFamilies.poppinsSemiBold.copyWith(
                                                          fontSize: 14.sp,
                                                          letterSpacing: 0.0,
                                                          color: Colors.black,
                                                        )),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        )
                                      else
                                        SizedBox(
                                          width: MediaQuery.of(context).size.width / 2 - 24,
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.person_add),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text("Owner",
                                                        style: FontFamilies.poppinsSemiBold.copyWith(
                                                          fontSize: 14.sp,
                                                          letterSpacing: 0.0,
                                                          color: Colors.black,
                                                        )),
                                                    Text(Bike.numberOfOwner,
                                                        maxLines: 1,
                                                        overflow: TextOverflow.ellipsis,
                                                        style: FontFamilies.poppinsSemiBold.copyWith(
                                                          fontSize: 14.sp,
                                                          letterSpacing: 0.0,
                                                          color: Colors.black,
                                                        )),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      SizedBox(
                                        width: MediaQuery.of(context).size.width / 2 - 24,
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.location_on),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(Bike.district,
                                                      maxLines: 1,
                                                      overflow: TextOverflow.ellipsis,
                                                      style: FontFamilies.poppinsSemiBold.copyWith(
                                                        fontSize: 14.sp,
                                                        letterSpacing: 0.0,
                                                        color: Colors.black,
                                                      )),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        width: MediaQuery.of(context).size.width / 2 - 24,
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.post_add),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text("Posting Date",
                                                      style: FontFamilies.poppinsSemiBold.copyWith(
                                                        fontSize: 14.sp,
                                                        letterSpacing: 0.0,
                                                        color: Colors.black,
                                                      )),
                                                  Text(Bike.postDate ?? "N/A",
                                                      maxLines: 1,
                                                      overflow: TextOverflow.ellipsis,
                                                      style: FontFamilies.poppinsSemiBold.copyWith(
                                                        fontSize: 14.sp,
                                                        letterSpacing: 0.0,
                                                        color: Colors.black,
                                                      )),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (!isBicycle && Bike.resolvedFuelType.isNotEmpty)
                                        SizedBox(
                                          width: MediaQuery.of(context).size.width / 2 - 24,
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.local_gas_station),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text("Fuel Type",
                                                        style: FontFamilies.poppinsSemiBold.copyWith(
                                                          fontSize: 14.sp,
                                                          letterSpacing: 0.0,
                                                          color: Colors.black,
                                                        )),
                                                    Text(Bike.resolvedFuelType,
                                                        maxLines: 1,
                                                        overflow: TextOverflow.ellipsis,
                                                        style: FontFamilies.poppinsSemiBold.copyWith(
                                                          fontSize: 14.sp,
                                                          letterSpacing: 0.0,
                                                          color: Colors.black,
                                                        )),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                );
                              },
                            ),
                            const Divider(
                              color: Color(0xffEAEAEA),
                              thickness: 2,
                            ),
                            SizedBox(height: 16.h),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Description",
                                    style:
                                        FontFamilies.poppinsExtraBold.copyWith(
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w700,
                                      height: 21.2 / 15,
                                      letterSpacing: 0.0,
                                      color: Colors.black,
                                    ),
                                  ),
                                  SizedBox(height: 10.h),
                                  Text(
                                      Bike.description.isNotEmpty
                                          ? Bike.description
                                          : "No description available",
                                      style:
                                          FontFamilies.poppinsMedium.copyWith(
                                        fontSize: 15.sp,
                                        letterSpacing: 0.0,
                                        color: Colors.black,
                                      )),
                                  SizedBox(height: 16.h),
                                  Text(
                                    "Bike Details",
                                    style:
                                        FontFamilies.poppinsExtraBold.copyWith(
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.0,
                                      color: Colors.black,
                                    ),
                                  ),
                                  // // Show message if no property details available
                                  if (bikeDetails.isEmpty)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 16),
                                      child: Text(
                                        "No detailed property information available",
                                        style:
                                            FontFamilies.poppinsMedium.copyWith(
                                          fontSize: 12.sp,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ),
                                  // Show property details if available
                                  if (bikeDetails.isNotEmpty)
                                    ListView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: bikeDetails.length,
                                      itemBuilder: (context, index) {
                                        return Padding(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 4),
                                          child: Row(
                                            children: [
                                              SizedBox(
                                                  width:
                                                      150, // Adjust width to align all labels consistently
                                                  child: Text(
                                                    bikeDetails[index]
                                                        ['title']!,
                                                    textAlign: TextAlign
                                                        .start, // Center-align text
                                                    style: FontFamilies
                                                        .poppinsBold
                                                        .copyWith(
                                                      fontWeight: FontWeight
                                                          .w600, // Semi-bold (600)
                                                      fontSize: 15.sp,
                                                      height: 21.2 /
                                                          13.43, // Line height calculation
                                                      letterSpacing:
                                                          0.0, // No letter spacing
                                                      color: Colors.black,
                                                    ),
                                                  )),
                                              SizedBox(
                                                width: 20
                                                    .w, // Ensures colons are aligned
                                                child: Text(
                                                  ":",
                                                  style: FontFamilies
                                                      .poppinsBold
                                                      .copyWith(
                                                    fontWeight: FontWeight
                                                        .w600, // Semi-bold (600)
                                                    fontSize: 15.sp,
                                                    height: 21.2 /
                                                        13.43, // Line height calculation
                                                    letterSpacing:
                                                        0.0, // No letter spacing
                                                    color: Colors.black,
                                                  ),
                                                  textAlign: TextAlign.center,
                                                ),
                                              ),
                                              SizedBox(
                                                width: 16.w,
                                              ),
                                              Expanded(
                                                child: Text(
                                                  bikeDetails[index]['value']!,
                                                  style: FontFamilies
                                                      .poppinsBold
                                                      .copyWith(
                                                    fontWeight: FontWeight
                                                        .w600, // Semi-bold (600)
                                                    fontSize: 15.sp,
                                                    height: 21.2 /
                                                        13.43, // Line height calculation
                                                    letterSpacing:
                                                        0.0, // No letter spacing
                                                    color: Colors.black,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                ],
                              ),
                            ),

                            // ─── Videos Section ───────────────────────────────
                            if (_hasVideoUrls(Bike.videoUrl)) ...[
                              const Divider(
                                color: Color(0xffEAEAEA),
                                thickness: 2,
                              ),
                              SizedBox(height: 12.h),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16.w),
                                child: Text(
                                  'Videos',
                                  style: FontFamilies.poppinsExtraBold.copyWith(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                              SizedBox(height: 10.h),
                              SizedBox(
                                height: 120.h,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 16.w),
                                  itemCount: Bike.videoUrl.length,
                                  itemBuilder: (context, index) {
                                    final videoUrl = Bike.videoUrl[index];
                                    return GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => _VideoPlayerScreen(
                                                videoUrl: videoUrl),
                                          ),
                                        );
                                      },
                                      child: Container(
                                        width: 160.w,
                                        margin: EdgeInsets.only(right: 12.w),
                                        decoration: BoxDecoration(
                                          color: Colors.black,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              child: Container(
                                                color: const Color(0xFF1a1a2e),
                                              ),
                                            ),
                                            Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Container(
                                                  decoration: BoxDecoration(
                                                    color: Colors.white
                                                        .withOpacity(0.15),
                                                    shape: BoxShape.circle,
                                                  ),
                                                  padding: EdgeInsets.all(12.w),
                                                  child: Icon(
                                                    Icons.play_arrow_rounded,
                                                    color: Colors.white,
                                                    size: 36.h,
                                                  ),
                                                ),
                                                SizedBox(height: 8.h),
                                                Text(
                                                  'Video ${index + 1}',
                                                  style: const TextStyle(
                                                    color: Colors.white70,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              SizedBox(height: 12.h),
                            ],
                            // ─────────────────────────────────────────────────

                            SizedBox(height: 20.h),
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFCFCFC),
                                  borderRadius: BorderRadius.circular(
                                    r.borderRadius(
                                        mobile: 62.52, tablet: 50, desktop: 40),
                                  ),
                                  border: Border.all(
                                      color: const Color(0xFFE8E8E8),
                                      width: 0.82),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x40DEDEDE),
                                      blurRadius: 3.29,
                                      spreadRadius: 0,
                                      offset: Offset(0, 0.82),
                                    ),
                                  ],
                                ),
                                child: Padding(
                                  padding: r.padding(
                                      mobile: 8, tablet: 10, desktop: 12),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            CircleAvatar(
                                              radius: r.spacing(
                                                  mobile: 30,
                                                  tablet: 34,
                                                  desktop: 38),
                                              backgroundColor: Colors.grey[200],
                                              backgroundImage:
                                                  Bike.profileImage != null &&
                                                          Bike.profileImage!
                                                              .isNotEmpty
                                                      ? NetworkImage(
                                                          Bike.profileImage!)
                                                      : null,
                                              child: Bike.profileImage ==
                                                          null ||
                                                      Bike.profileImage!.isEmpty
                                                  ? Icon(
                                                      Icons.person,
                                                      size: r.spacing(
                                                          mobile: 30,
                                                          tablet: 34,
                                                          desktop: 38),
                                                      color: Colors.grey,
                                                    )
                                                  : null,
                                            ),
                                            SizedBox(
                                                width: r.spacing(
                                                    mobile: 10,
                                                    tablet: 12,
                                                    desktop: 14)),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    Bike.vendorName,
                                                    style: FontFamilies
                                                        .poppinsExtraBold
                                                        .copyWith(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      fontSize: r.fontSize(
                                                          mobile: 18.88,
                                                          tablet: 20,
                                                          desktop: 22),
                                                      height: 26.77 / 18.88,
                                                      color: Colors.black,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                  SizedBox(
                                                      height: r.spacing(
                                                          mobile: 5,
                                                          tablet: 6,
                                                          desktop: 8)),
                                                  Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    children: [
                                                      GestureDetector(
                                                        onTap: () =>
                                                            Get.toNamed(
                                                          RouterConts.bikepost,
                                                          arguments:
                                                              Bike.vendorId,
                                                        ),
                                                        child: Text(
                                                          "See Profile",
                                                          style: FontFamilies
                                                              .poppinsSemiBold
                                                              .copyWith(
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            fontSize:
                                                                r.fontSize(
                                                                    mobile:
                                                                        12.59,
                                                                    tablet:
                                                                        13.5,
                                                                    desktop:
                                                                        14),
                                                            height:
                                                                21.2 / 12.59,
                                                            color: Colors.black,
                                                            decoration:
                                                                TextDecoration
                                                                    .underline,
                                                            decorationStyle:
                                                                TextDecorationStyle
                                                                    .solid,
                                                            decorationColor:
                                                                Colors.black,
                                                            decorationThickness:
                                                                1,
                                                          ),
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const Divider(
                              color: Color(0xffEAEAEA),
                              thickness: 2,
                            ),
                            SizedBox(
                              height: 10.h,
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 30.w),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.location_on,
                                        color: Colors.black,
                                        size: 24.h,
                                      ),
                                      SizedBox(
                                        width: 8.w,
                                      ),
                                      Column(
                                        children: [
                                          Text(
                                            Bike.district,
                                            style: FontFamilies.poppinsSemiBold
                                                .copyWith(
                                              fontWeight: FontWeight
                                                  .w500, // Equivalent to 500
                                              fontSize: 12.72.sp,
                                              height:
                                                  1.1, // Line height converted
                                              letterSpacing:
                                                  0, // No letter spacing
                                              color: Colors.black, // #000000
                                            ),
                                          )
                                        ],
                                      ),
                                    ],
                                  ),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(16),
                                    child: GestureDetector(
                                      onTap: () async {
                                        if (Bike.latitude != null &&
                                            Bike.longtitude != null) {
                                          final url =
                                              'https://www.google.com/maps/search/?api=1&query=${Bike.latitude},${Bike.longtitude}';
                                          if (await canLaunchUrl(
                                              Uri.parse(url))) {
                                            await launchUrl(Uri.parse(url),
                                                mode: LaunchMode
                                                    .externalApplication);
                                          }
                                        }
                                      },
                                      child: Builder(builder: (context) {
                                        final hasLocation =
                                            Bike.latitude != null &&
                                                Bike.longtitude != null;
                                        final mapApiKey = const String
                                            .fromEnvironment(
                                            'AIzaSyDpAwWixX0RpZRLKOibcQmEVS65XVVM_mY',
                                            defaultValue: '');
                                        final mapUrl = hasLocation &&
                                                mapApiKey.isNotEmpty
                                            ? 'https://maps.googleapis.com/maps/api/staticmap?center=${Bike.latitude},${Bike.longtitude}&zoom=15&size=200x200&markers=color:red%7C${Bike.latitude},${Bike.longtitude}&key=$mapApiKey'
                                            : '';

                                        if (mapUrl.isNotEmpty) {
                                          return Image.network(
                                            mapUrl,
                                            width: 80.w,
                                            height: 80.h,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error,
                                                    stackTrace) =>
                                                Image.asset(AppAssets.mapimage,
                                                    width: 80.w,
                                                    height: 80.h,
                                                    fit: BoxFit.cover),
                                          );
                                        }

                                        return Image.asset(AppAssets.mapimage,
                                            width: 80.w,
                                            height: 80.h,
                                            fit: BoxFit.cover);
                                      }),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              height: 20.h,
                            ),
                            const Divider(
                              color: Color(0xffEAEAEA),
                              thickness: 2,
                            ),
                            SizedBox(
                              height: 10.h,
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        'ADS ID :',
                                        style: FontFamilies.poppinsExtraBold
                                            .copyWith(
                                          fontWeight: FontWeight
                                              .bold, // Equivalent to 500
                                          fontSize: 15.sp,
                                          height: 1.1, // Line height converted
                                          letterSpacing: 0, // No letter spacing
                                          color: Colors.black, // #000000
                                        ),
                                      ),
                                      SizedBox(
                                        width: 6.w,
                                      ),
                                      Text(
                                        Bike.uniqueCode,
                                        style: FontFamilies.poppinsSemiBold
                                            .copyWith(
                                          fontWeight: FontWeight
                                              .w500, // Equivalent to 500
                                          fontSize: 15.sp,
                                          height: 1.1, // Line height converted
                                          letterSpacing: 0, // No letter spacing
                                          color: Colors.black, // #000000
                                        ),
                                      ),
                                    ],
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      CommonReportPopup.show(
                                        context,
                                        title: 'Report Content',
                                        hint:
                                            'Tell us what\'s wrong with this post...',
                                        reportableType: 'bike',
                                        reportableId: Bike.id,
                                        onSubmit: (description) {
                                          print(
                                              'Report submitted: $description');
                                        },
                                      );
                                    },
                                    child: Text(
                                      'REPORT AD',
                                      style:
                                          FontFamilies.poppinsSemiBold.copyWith(
                                        fontWeight: FontWeight
                                            .w500, // Equivalent to 500
                                        fontSize: 15.sp,
                                        height: 1.1, // Line height converted
                                        letterSpacing: 0, // No letter spacing
                                        color: AppColors.primary, // #000000
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              height: 10.h,
                            ),
                            const Divider(
                              color: Color(0xffEAEAEA),
                              thickness: 2,
                            ),
                            Padding(
                              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 14.h),
                              child: Row(
                                children: [
                                  Container(
                                    width: 3.5.w,
                                    height: 18.h,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF02487C),
                                      borderRadius: BorderRadius.circular(2.r),
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Text(
                                    'Recommended Bikes',
                                    style: FontFamilies.poppinsBold.copyWith(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF0F172A),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Consumer(
                              builder: (context, ref, _) {
                                final popularAsync =
                                    ref.watch(bikefreshProvider(Bike.id));

                                return popularAsync.when(
                                  data: (bikedata) {
                                    final bikes = bikedata;

                                    if (bikes.isEmpty) {
                                      return const Center(
                                          child:
                                              Text("No bikes available"));
                                    }

                                    return SizedBox(
                                      height: 218.h,
                                      child: ListView.separated(
                                        scrollDirection: Axis.horizontal,
                                        physics: const BouncingScrollPhysics(),
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 16.w),
                                        itemCount: bikes.length,
                                        separatorBuilder: (_, __) =>
                                            SizedBox(width: 14.w),
                                        itemBuilder: (context, index) {
                                          final bike = bikes[index];
                                          final subLower = bike.subcategory.toString().toLowerCase();
                                          final isCardBicycle = !subLower.contains('motor') &&
                                              (subLower.contains('bicycle') || subLower == 'cycle' || subLower == 'cycles');
                                          final isCardElectric = subLower.contains('electric');
                                          final hasYear = !isCardBicycle &&
                                              !isCardElectric &&
                                              bike.year.toString().trim().isNotEmpty &&
                                              bike.year.toString().trim() != '0' &&
                                              bike.year.toString().trim() != 'null';
                                          final kmText = (bike.kilometers != null && bike.kilometers > 0)
                                              ? '${bike.kilometers} KM'
                                              : '';
                                          final yearKm = [
                                            if (hasYear) bike.year.toString(),
                                            if (kmText.isNotEmpty) kmText
                                          ].join(' • ');
                                          final locationText = [bike.district, bike.city]
                                              .where((s) => s != null && s.toString().trim().isNotEmpty)
                                              .join(', ');
                                          final sellerLocation = locationText.isNotEmpty
                                              ? locationText
                                              : (bike.address?.trim() ?? '');
                                          final descText = yearKm.isNotEmpty
                                              ? yearKm
                                              : (bike.description != null && bike.description.trim().isNotEmpty
                                                  ? bike.description.trim()
                                                  : (bike.subcategory?.toString() ?? ''));

                                          return GestureDetector(
                                            onTap: () => _updateCurrentbike(
                                              bike.actionSlug ?? '',
                                              'gbike',
                                              bike.mobileNumber ?? '',
                                            ),
                                            child: Container(
                                              width: 185.w,
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(14.r),
                                                color: Colors.white,
                                                border: Border.all(
                                                  color:
                                                      const Color(0xFFE2E8F0),
                                                  width: 1,
                                                ),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black
                                                        .withOpacity(0.04),
                                                    blurRadius: 8,
                                                    offset: const Offset(0, 3),
                                                  ),
                                                ],
                                              ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  // Image block with Category badge
                                                  Stack(
                                                    children: [
                                                      ClipRRect(
                                                        borderRadius:
                                                            BorderRadius.vertical(
                                                          top: Radius.circular(
                                                              14.r),
                                                        ),
                                                        child: Container(
                                                          width: double.infinity,
                                                          height: 110.h,
                                                          color: const Color(
                                                              0xFFF1F5F9),
                                                          child: (bike.imageUrl != null &&
                                                                  bike.imageUrl!.isNotEmpty)
                                                              ? FastCachedImage(
                                                                  imageUrl: bike
                                                                      .imageUrl!,
                                                                  fit: BoxFit
                                                                      .cover,
                                                                  width: double
                                                                      .infinity,
                                                                  height: 110.h,
                                                                  errorWidget:
                                                                      Center(
                                                                    child: Icon(
                                                                      Icons
                                                                          .two_wheeler_outlined,
                                                                      size: 32.r,
                                                                      color: const Color(
                                                                          0xFF94A3B8),
                                                                    ),
                                                                  ),
                                                                )
                                                              : Center(
                                                                  child: Icon(
                                                                    Icons
                                                                        .two_wheeler_outlined,
                                                                    size: 32.r,
                                                                    color: const Color(
                                                                        0xFF94A3B8),
                                                                  ),
                                                                ),
                                                        ),
                                                      ),
                                                      if (bike.subcategory != null &&
                                                          bike.subcategory
                                                              .toString()
                                                              .trim()
                                                              .isNotEmpty)
                                                        Positioned(
                                                          top: 8.h,
                                                          left: 8.w,
                                                          child: Container(
                                                            padding:
                                                                EdgeInsets.symmetric(
                                                              horizontal: 7.w,
                                                              vertical: 3.h,
                                                            ),
                                                            decoration:
                                                                BoxDecoration(
                                                              color: const Color(
                                                                      0xFF02487C)
                                                                  .withOpacity(
                                                                      0.88),
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          6.r),
                                                            ),
                                                            child: Text(
                                                              bike.subcategory
                                                                  .toString(),
                                                              style: TextStyle(
                                                                fontSize: 9.sp,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                color: Colors
                                                                    .white,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                    ],
                                                  ),

                                                  // Details content
                                                  Expanded(
                                                    child: Padding(
                                                      padding:
                                                          EdgeInsets.fromLTRB(
                                                              10.w,
                                                              8.h,
                                                              10.w,
                                                              8.h),
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .spaceBetween,
                                                        children: [
                                                          Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              Text(
                                                                bike.title ??
                                                                    'Bike',
                                                                style: FontFamilies
                                                                    .poppinsBold
                                                                    .copyWith(
                                                                  fontSize:
                                                                      13.sp,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w700,
                                                                  color: const Color(
                                                                      0xFF0F172A),
                                                                ),
                                                                maxLines: 1,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                              ),
                                                              if (descText.isNotEmpty) ...[
                                                                SizedBox(height: 2.h),
                                                                Text(
                                                                  descText,
                                                                  maxLines: 1,
                                                                  overflow:
                                                                      TextOverflow
                                                                          .ellipsis,
                                                                  style: FontFamilies
                                                                      .poppinsRegular
                                                                      .copyWith(
                                                                    fontSize:
                                                                        11.sp,
                                                                    color: const Color(
                                                                        0xFF64748B),
                                                                    height: 1.2,
                                                                  ),
                                                                ),
                                                              ],
                                                              if (sellerLocation.isNotEmpty) ...[
                                                                SizedBox(height: 3.h),
                                                                Row(
                                                                  children: [
                                                                    Icon(
                                                                      Icons.location_on,
                                                                      size: 13.r,
                                                                      color: Colors.red,
                                                                    ),
                                                                    SizedBox(width: 3.w),
                                                                    Expanded(
                                                                      child: Text(
                                                                        sellerLocation,
                                                                        maxLines: 1,
                                                                        overflow:
                                                                            TextOverflow
                                                                                .ellipsis,
                                                                        style: FontFamilies
                                                                            .poppinsRegular
                                                                            .copyWith(
                                                                          fontSize:
                                                                              11.sp,
                                                                          color: const Color(
                                                                              0xFF64748B),
                                                                          height: 1.2,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ],
                                                            ],
                                                          ),
                                                          Text(
                                                            formatIndianCurrency(
                                                                bike.price
                                                                    .toString()),
                                                            style: FontFamilies
                                                                .poppinsBold
                                                                .copyWith(
                                                              fontSize:
                                                                  14.sp,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w800,
                                                              color: const Color(
                                                                  0xFF02487C),
                                                            ),
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    );
                                  },
                                  loading: () => SizedBox(
                                    height: 140.h,
                                    child: const Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  ),
                                  error: (e, _) =>
                                      Center(child: Text('Error: $e')),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 24.h,
                      )
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String formatIndianCurrency(String? amountStr) {
    if (amountStr == null || amountStr.isEmpty) {
      return '₹0';
    }
    final cleaned = amountStr.replaceAll(',', '');
    final amount = double.tryParse(cleaned);
    if (amount == null) {
      return '₹0';
    }
    final format =
        NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    return format.format(amount);
  }

  Future<void> toggleWishlist(int id, String cat) async {
    setState(() {
      isWishlistLoading = true;
    });

    try {
      if (isInWishlist) {
        // Remove from wishlist (DELETE request)
        await removeFromWishlist(id, cat); // Fixed: pass parameters
      } else {
        // Add to wishlist (POST request)
        await addToWishlist(id, cat); // Fixed: pass parameters
      }
    } catch (e) {
      // Handle error
      showCommonPopup(
        context: context,
        type: PopupType.failure,
        message: 'Error updating wishlist: $e',
      );
    } finally {
      setState(() {
        isWishlistLoading = false;
      });
    }
  }

// Fixed addToWishlist method
  Future<void> addToWishlist(int id, String cat) async {
    final FlutterSecureStorage secureStorage = const FlutterSecureStorage();
    final token = await secureStorage.read(key: 'auth_token');
    final url = Uri.parse(ConstsApi.wislistproperty);

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'wishable_id': id,
        'wishable_type': cat.toLowerCase(),
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      setState(() {
        isInWishlist = true;
      });

      // Meta / Facebook App Event: Add to Wishlist
      FacebookAnalyticsService.logAddToWishlist(
        id: id.toString(),
        type: cat,
      );

      showCommonPopup(
        context: context,
        type: PopupType.success,
        message: 'Added to wishlist',
      );
      ref.invalidate(bikedescriptionProvider);
    } else {
      throw Exception('Failed to add to wishlist');
    }
  }

// Fixed removeFromWishlist method
  Future<void> removeFromWishlist(int id, String cat) async {
    final FlutterSecureStorage secureStorage = const FlutterSecureStorage();
    final token = await secureStorage.read(key: 'auth_token');
    final url = Uri.parse(ConstsApi.wislistproperty);

    final response = await http.delete(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'wishable_id': id,
        'wishable_type': cat.toLowerCase(),
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 204) {
      setState(() {
        isInWishlist = false;
      });
      showCommonPopup(
        context: context,
        type: PopupType.success,
        message: 'Removed from wishlist',
      );
      ref.invalidate(bikedescriptionProvider);
    } else {
      throw Exception('Failed to remove from wishlist');
    }
  }
}

// ─── Full-Screen Video Player ───────────────────────────────────────────────
class _VideoPlayerScreen extends StatefulWidget {
  final String videoUrl;
  const _VideoPlayerScreen({required this.videoUrl});

  @override
  State<_VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<_VideoPlayerScreen> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl))
      ..initialize().then((_) {
        setState(() {
          _isInitialized = true;
        });
        _controller.play();
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Video', style: TextStyle(color: Colors.white)),
      ),
      body: Center(
        child: _isInitialized
            ? GestureDetector(
                onTap: () {
                  setState(() {
                    _controller.value.isPlaying
                        ? _controller.pause()
                        : _controller.play();
                  });
                },
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AspectRatio(
                      aspectRatio: _controller.value.aspectRatio,
                      child: VideoPlayer(_controller),
                    ),
                    ValueListenableBuilder(
                      valueListenable: _controller,
                      builder: (context, value, child) {
                        return AnimatedOpacity(
                          opacity: !value.isPlaying ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 300),
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.black38,
                              shape: BoxShape.circle,
                            ),
                            padding: const EdgeInsets.all(16),
                            child: const Icon(
                              Icons.play_arrow_rounded,
                              size: 64,
                              color: Colors.white,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              )
            : const CircularProgressIndicator(color: Colors.white),
      ),
    );
  }
}

class EngineIcon extends StatelessWidget {
  final double size;
  final Color color;

  const EngineIcon({
    super.key,
    this.size = 20,
    this.color = Colors.black,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        size: Size(size, size),
        painter: _EnginePainter(color: color),
      ),
    );
  }
}

class _EnginePainter extends CustomPainter {
  final Color color;

  _EnginePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Top spark plugs: M8 5v3, M12 5v3, M16 5v3
    canvas.drawLine(Offset(8 * s, 5 * s), Offset(8 * s, 8 * s), strokePaint);
    canvas.drawLine(Offset(12 * s, 5 * s), Offset(12 * s, 8 * s), strokePaint);
    canvas.drawLine(Offset(16 * s, 5 * s), Offset(16 * s, 8 * s), strokePaint);

    // Left connector: M3 10v6
    canvas.drawLine(Offset(3 * s, 10 * s), Offset(3 * s, 16 * s), strokePaint);

    // Left block/pulley: M3 9h3v8h-3z
    final leftRect = Rect.fromLTWH(3 * s, 9 * s, 3 * s, 8 * s);
    canvas.drawRect(leftRect, strokePaint);

    // Main engine block
    final body = Path();
    body.moveTo(6 * s, 8 * s);
    body.lineTo(17 * s, 8 * s);
    body.arcToPoint(Offset(18 * s, 9 * s), radius: Radius.circular(1 * s));
    body.lineTo(18 * s, 11 * s);
    body.arcToPoint(Offset(19 * s, 12 * s), radius: Radius.circular(1 * s));
    body.lineTo(20 * s, 12 * s);
    body.arcToPoint(Offset(21 * s, 13 * s), radius: Radius.circular(1 * s));
    body.lineTo(21 * s, 15 * s);
    body.arcToPoint(Offset(20 * s, 16 * s), radius: Radius.circular(1 * s));
    body.lineTo(19 * s, 16 * s);
    body.arcToPoint(Offset(18 * s, 17 * s), radius: Radius.circular(1 * s));
    body.lineTo(18 * s, 19 * s);
    body.arcToPoint(Offset(17 * s, 20 * s), radius: Radius.circular(1 * s));
    body.lineTo(6 * s, 20 * s);
    body.arcToPoint(Offset(5 * s, 19 * s), radius: Radius.circular(1 * s));
    body.lineTo(5 * s, 9 * s);
    body.arcToPoint(Offset(6 * s, 8 * s), radius: Radius.circular(1 * s));
    body.close();
    canvas.drawPath(body, strokePaint);

    // Center bar: M10 14h4
    canvas.drawLine(Offset(10 * s, 14 * s), Offset(14 * s, 14 * s), strokePaint);
  }

  @override
  bool shouldRepaint(covariant _EnginePainter oldDelegate) =>
      oldDelegate.color != color;
}
