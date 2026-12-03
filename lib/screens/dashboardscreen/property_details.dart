import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/comman_report_popup.dart';
import 'package:mymediator/conts/fonts_family.dart';
import 'package:mymediator/conts/respovise_helper.dart';
import 'package:mymediator/providers/api_controller.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tuple/tuple.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../conts/app_assets.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:http/http.dart' as http;
import 'package:mymediator/conts/comman_sucess_fail_popup.dart';
import 'package:mymediator/widgets/video_player_widget.dart';
import 'package:mymediator/widgets/fast_cached_image.dart';
import 'package:mymediator/conts/facebook_analytics_service.dart';
import 'package:mymediator/conts/shimmer.dart';
import 'package:mymediator/providers/api_conts.dart';

class PropertyDetails extends ConsumerStatefulWidget {
  final String formtype;
  final String actionslug;
  final String mobilenumber;
  const PropertyDetails(
      {super.key,
      required this.actionslug,
      required this.formtype,
      required this.mobilenumber});

  @override
  _PropertyDetailsState createState() => _PropertyDetailsState();
}

class _PropertyDetailsState extends ConsumerState<PropertyDetails> {
  int _currentIndex = 0;
  bool isInWishlist = false;
  bool isWishlistLoading = false;
  // Add these variables to track current property
  late String currentActionSlug;
  late String currentFormType;
  late String currentMobileNumber;

  final CarouselSliderController _carouselController =
      CarouselSliderController();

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
      type: 'Property',
    );
  }
  void _updateCurrentProperty(
      String actionSlug, String formType, String mobileNumber) {
    Get.toNamed(
      RouterConts.propertydescripiton,
      arguments: {
        'actionslug': actionSlug,
        'formtype': formType,
        'mobile': mobileNumber,
      },
      preventDuplicates: false,
    );
  }
  // Method to update current property and refresh the page


  // Function to build property details list from API data
  List<Map<String, String>> buildPropertyDetailsList(dynamic property) {
    List<Map<String, String>> details = [];

    // Add each property detail if it exists and is not null/empty
    if (property.subcategory.isNotEmpty) {
      details.add({"title": "Type", "value": property.subcategory});
    }

    if (property.bedrooms != null && property.bedrooms!.isNotEmpty) {
      details.add({"title": "Bedrooms", "value": property.bedrooms!});
    }

    if (property.bathroom != null && property.bathroom!.isNotEmpty) {
      details.add({"title": "Bathrooms", "value": property.bathroom!});
    }

    if (property.constructionStatusName != null &&
        property.constructionStatusName!.isNotEmpty) {
      details.add({
        "title": "Construction Status",
        "value": property.constructionStatusName!
      });
    }

    if (property.maintenance != null && property.maintenance!.isNotEmpty) {
      details
          .add({"title": "Maintenance Monthly", "value": property.maintenance});
    }

    if (property.listedBy != null && property.listedBy!.isNotEmpty) {
      details.add({"title": "Listed by", "value": property.listedBy!});
    }

    if (property.superBuiltupArea != null) {
      details.add({
        "title": "Super Builtup Area  Sq . Ft",
        "value": "${property.superBuiltupArea}"
      });
    }

    if (property.carpetArea != null) {
      details.add(
          {"title": "Carpet Area (FT²)", "value": "${property.carpetArea}"});
    }

    if (property.bachelor != null && property.bachelor!.isNotEmpty) {
      details.add({"title": "Bachelors Allowed", "value": property.bachelor!});
    }

    if (property.totalFloors != null) {
      details
          .add({"title": "Total Floors", "value": "${property.totalFloors}"});
    }

    if (property.carParking != null && property.carParking!.isNotEmpty) {
      details.add({"title": "Car Parking", "value": property.carParking!});
    }

    if (property.bikeParking != null && property.bikeParking!.isNotEmpty) {
      details.add({"title": "Bike Parking", "value": property.bikeParking!});
    }

    if (property.floorNo != null) {
      details.add({"title": "Floor No", "value": "${property.floorNo}"});
    }

    if (property.buildingDirection != null &&
        property.buildingDirection!.isNotEmpty) {
      details.add({"title": "Facing", "value": property.buildingDirection!});
    }

    if (property.postYear != null && property.postYear!.isNotEmpty) {
      details.add({"title": "Year Built", "value": property.postYear!});
    }

    if (property.furnished != null && property.furnished!.isNotEmpty) {
      details.add({"title": "Furnished", "value": property.furnished!});
    }

    if (property.bhk != null && property.bhk!.isNotEmpty) {
      details.add({"title": "BHK", "value": property.bhk!});
    }

    if (property.plotArea != null) {
      details
          .add({"title": "Plot Area (FT²)", "value": "${property.plotArea}"});
    }

    if (property.cent != null && property.cent!.isNotEmpty) {
      details.add({"title": "Cent", "value": "${property.cent}"});
    }

    if (property.length != null && property.breadth != null) {
      details.add({
        "title": "Dimensions",
        "value": "${property.length} x ${property.breadth}"
      });
    }

    if (property.washRoom != null && property.washRoom!.isNotEmpty) {
      details.add({"title": "Wash Room", "value": property.washRoom!});
    }

    if (property.vendorName != null && property.vendorName!.isNotEmpty) {
      details.add({"title": "Vendor", "value": property.vendorName!});
    }

    return details;
  }

  @override
  Widget build(BuildContext context) {
    // Use current property values instead of widget values
    final descriptionAsync = ref.watch(
      descriptionProvider(Tuple2(
        currentFormType,
        currentActionSlug,
      )),
    );
    final r = context.responsive;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              child: descriptionAsync.when(
                loading: () => const ProductDetailSkeleton(),
                error: (error, stack) => Center(child: Text('Error: $error')),
                data: (properties) {
                  if (properties.isEmpty) {
                    return const Center(
                        child: Text('No property data available'));
                  }

                  final property = properties.first;
                  final images = property.imageUrl;

                  // Build dynamic property details list
                  final propertyDetails = buildPropertyDetailsList(property);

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
                              height: 215.h,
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
                                height: 215.h,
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
                          // Top action buttons with circular white background for clear visibility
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
                                              property.id, property.formType),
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
                                                property.wishlist == true
                                                    ? Icons.favorite
                                                    : Icons
                                                        .favorite_border_rounded,
                                                color: property.wishlist == true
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
                                      property
                                          .propertyName, // Use data from API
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
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // BHK or Size Text - aligned to start
                                  ((property.bhk != null &&
                                              property.bhk!.isNotEmpty) ||
                                          ((property.length ?? 0) > 0 &&
                                              (property.breadth ?? 0) > 0))
                                      ? Text(
                                          (property.bhk != null &&
                                                  property.bhk!.isNotEmpty)
                                              ? property.bhk!
                                              : "${property.length}L × ${property.breadth}B",
                                          style: FontFamilies.poppinsRegular
                                              .copyWith(
                                            fontSize: 14.sp,
                                            height: 14.03 / 10.69,
                                            letterSpacing: 0,
                                            color: AppColors.dark,
                                          ),
                                        )
                                      : const SizedBox.shrink(),

                                  // Rating - aligned to end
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
                                        property.averageRating != null
                                            ? "${property.averageRating!.toStringAsFixed(1)}"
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
                            // Address (left) & Price (right) Row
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
                                        if (property.latitude != null &&
                                            property.longtitude != null) {
                                          final url =
                                              'https://www.google.com/maps/search/?api=1&query=${property.latitude},${property.longtitude}';
                                          if (await canLaunchUrl(Uri.parse(url))) {
                                            await launchUrl(Uri.parse(url),
                                                mode: LaunchMode.externalApplication);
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
                                              (property.address.isNotEmpty)
                                                  ? property.address
                                                  : [property.district, property.city]
                                                      .where((s) => s.isNotEmpty)
                                                      .join(', '),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: FontFamilies.poppinsSemiBold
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

                                  // Price Section
                                  Flexible(
                                    child: Text(
                                      formatIndianCurrency(
                                          property.amount.toString()),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.end,
                                      style: FontFamilies.poppinsBold.copyWith(
                                        fontSize: 22.sp,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 14.h),

                            // Enquiry, Call, Chat action buttons directly below Price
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
                                            descriptionProvider(Tuple2(
                                              currentFormType,
                                              currentActionSlug,
                                            )),
                                          );

                                          descriptionAsync.whenData((properties) {
                                            if (properties.isNotEmpty) {
                                              final property = properties.first;
                                              Get.toNamed(
                                                RouterConts.enqurieform,
                                                arguments: {
                                                  'id': property.id,
                                                  'formtype': property.formType,
                                                  'message':
                                                      "I'm interested in this property. Please provide more details.",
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
                                  //                   scheme: 'tel',
                                  //                   path: currentMobileNumber);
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
                                            descriptionProvider(Tuple2(
                                              currentFormType,
                                              currentActionSlug,
                                            )),
                                          );

                                          descriptionAsync.whenData((properties) {
                                            if (properties.isNotEmpty) {
                                              final property = properties.first;
                                              Get.toNamed(
                                                RouterConts.chatDetail,
                                                arguments: {
                                                  'partnerId': property.vendorid,
                                                  'partnerName':
                                                      property.vendorName ??
                                                          'Seller',
                                                  'propertyId': property.id.toString(),
                                                  'propertyTitle':
                                                      property.propertyName,
                                                  'propertyImage': property.imageUrl
                                                      .firstWhere(
                                                        (e) => e.trim().isNotEmpty,
                                                        orElse: () => '',
                                                      ),
                                                  'propertyPrice': property.amount != null
                                                      ? '₹ ${property.amount}'
                                                      : '',
                                                  'propertyUrl':
                                                      'https://www.mymediator.in/${currentFormType.isNotEmpty ? currentFormType : 'properties'}/${currentActionSlug}',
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
                                              Icons.chat_rounded,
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
                            if (property.bhk != null ||
                                property.superBuiltupArea != null ||
                                property.plotArea != null ||
                                (property.cent != null &&
                                    property.cent!.isNotEmpty))
                              const Divider(
                                color: Color(0xffEAEAEA),
                                thickness: 2,
                              ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  // ✅ 1st Row item - Carpet Area
                                  if (property.superBuiltupArea != null ||
                                      property.plotArea != null ||
                                      (property.cent != null &&
                                          property.cent!.isNotEmpty))
                                    Expanded(
                                      child: Row(
                                        children: [
                                          const Icon(Icons.house),
                                          SizedBox(width: 5.w),
                                          Expanded(
                                            child: Text(
                                              property.superBuiltupArea != null
                                                  ? "${property.superBuiltupArea} Sq . Ft"
                                                  : property.plotArea != null
                                                      ? "${property.plotArea!.toStringAsFixed(0)} Sq . Ft"
                                                      : "${property.cent} Cent",
                                              overflow: TextOverflow.ellipsis,
                                              maxLines: 1,
                                              style: FontFamilies
                                                  .poppinsSemiBold
                                                  .copyWith(
                                                fontSize: 15.sp,
                                                height: 16.77 / 10.06,
                                                letterSpacing: 0.0,
                                                color: Colors.black,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  SizedBox(width: 10.w),
                                  if (property.bhk != null ||
                                      property.superBuiltupArea != null ||
                                      property.plotArea != null)
                                    // ✅ 2nd Row item - Direction
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Icon(Icons.directions),
                                          SizedBox(width: 5.w),
                                          Expanded(
                                            child: Text(
                                              property.buildingDirection ??
                                                  "N/A",
                                              overflow: TextOverflow.ellipsis,
                                              maxLines: 1,
                                              style: FontFamilies
                                                  .poppinsSemiBold
                                                  .copyWith(
                                                fontSize: 15.sp,
                                                height: 16.77 / 10.06,
                                                letterSpacing: 0.0,
                                                color: Colors.black,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                  if ((property.bhk != null &&
                                          property.bhk!.isNotEmpty) ||
                                      (property.length != null &&
                                          property.breadth != null))
                                    // ✅ 3rd Row item - BHK or Plot Area
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Icon(Icons.door_sliding_sharp),
                                          SizedBox(width: 5.w),
                                          Expanded(
                                            child: Text(
                                              (property.bhk != null &&
                                                      property.bhk!.isNotEmpty)
                                                  ? property.bhk!
                                                  : "${property.length}L × ${property.breadth}B",
                                              overflow: TextOverflow.ellipsis,
                                              maxLines: 2,
                                              style: FontFamilies
                                                  .poppinsSemiBold
                                                  .copyWith(
                                                fontSize: 15.sp,
                                                height: 16.77 / 10.06,
                                                letterSpacing: 0.0,
                                                color: Colors.black,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const Divider(
                              color: Color(0xffEAEAEA),
                              thickness: 2,
                            ),
                            SizedBox(height: 10.h),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Icon(Icons.person_add),
                                        SizedBox(width: 8),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text("Owner",
                                                  style: FontFamilies
                                                      .poppinsSemiBold
                                                      .copyWith(
                                                    fontSize: 14.sp,
                                                    letterSpacing: 0.0,
                                                    color: Colors.black,
                                                  )),
                                              Text(
                                                  property.vendorName ??
                                                      property.propertyName,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: FontFamilies
                                                      .poppinsSemiBold
                                                      .copyWith(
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
                                  Expanded(
                                    child: Row(
                                      children: [
                                        const Icon(Icons.location_on),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(property.district,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: FontFamilies
                                                      .poppinsSemiBold
                                                      .copyWith(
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
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Icon(Icons.post_add),
                                        SizedBox(width: 8),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text("Posting Date",
                                                  style: FontFamilies
                                                      .poppinsSemiBold
                                                      .copyWith(
                                                    fontSize: 14.sp,
                                                    letterSpacing: 0.0,
                                                    color: Colors.black,
                                                  )),
                                              Text(property.postDate ?? "N/A",
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: FontFamilies
                                                      .poppinsSemiBold
                                                      .copyWith(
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
                                      property.description.isNotEmpty
                                          ? property.description
                                          : "No description available",
                                      style:
                                          FontFamilies.poppinsMedium.copyWith(
                                        fontSize: 15.sp,
                                        letterSpacing: 0.0,
                                        color: Colors.black,
                                      )),
                                  SizedBox(height: 16.h),
                                  Text(
                                    "Property Details",
                                    style:
                                        FontFamilies.poppinsExtraBold.copyWith(
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.0,
                                      color: Colors.black,
                                    ),
                                  ),
                                  // Show message if no property details available
                                  if (propertyDetails.isEmpty)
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
                                  if (propertyDetails.isNotEmpty)
                                    ListView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: propertyDetails.length,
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
                                                    propertyDetails[index]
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
                                                  propertyDetails[index]
                                                      ['value']!,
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
                            if (property.videoUrl.isNotEmpty) ...[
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
                                  itemCount: property.videoUrl.length,
                                  itemBuilder: (context, index) {
                                    final videoUrl = property.videoUrl[index];
                                    return GestureDetector(
                                      onTap: () {
                                        Get.to(() => VideoPlayerScreen(
                                            videoUrl: videoUrl));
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
                                    children: [
                                      // Avatar
                                      CircleAvatar(
                                        radius: r.spacing(
                                            mobile: 30,
                                            tablet: 34,
                                            desktop: 38),
                                        backgroundColor: Colors.grey[200],
                                        backgroundImage:
                                            property.profileImage != null &&
                                                    property.profileImage!
                                                        .isNotEmpty
                                                ? NetworkImage(
                                                    property.profileImage!)
                                                : null,
                                        child: property.profileImage == null ||
                                                property.profileImage!.isEmpty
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
                                      // ✅ Expanded so text column never overflows
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            // Vendor name
                                            Text(
                                              property.vendorName.toString(),
                                              style: FontFamilies
                                                  .poppinsExtraBold
                                                  .copyWith(
                                                fontWeight: FontWeight.w600,
                                                fontSize: r.fontSize(
                                                    mobile: 18.88,
                                                    tablet: 20,
                                                    desktop: 22),
                                                height: 26.77 / 18.88,
                                                color: Colors.black,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            SizedBox(
                                                height: r.spacing(
                                                    mobile: 5,
                                                    tablet: 6,
                                                    desktop: 8)),
                                            Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                // "See Profile" — fixed size, never squeezed
                                                GestureDetector(
                                                  onTap: () => Get.toNamed(
                                                    RouterConts.postprofile,
                                                    arguments:
                                                        property.vendorid,
                                                  ),
                                                  child: Text(
                                                    "See Profile",
                                                    style: FontFamilies
                                                        .poppinsSemiBold
                                                        .copyWith(
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      fontSize: r.fontSize(
                                                          mobile: 12.59,
                                                          tablet: 13.5,
                                                          desktop: 14),
                                                      height: 21.2 / 12.59,
                                                      color: Colors.black,
                                                      decoration: TextDecoration
                                                          .underline,
                                                      decorationStyle:
                                                          TextDecorationStyle
                                                              .solid,
                                                      decorationColor:
                                                          Colors.black,
                                                      decorationThickness: 1,
                                                    ),
                                                    textAlign: TextAlign.center,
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
                                          // Text(
                                          //   property.city,
                                          //   style: FontFamilies.poppinsSemiBold
                                          //       .copyWith(
                                          //     fontWeight: FontWeight
                                          //         .w500, // Equivalent to 500
                                          //     fontSize: 12.72.sp,
                                          //     height:
                                          //         1.1, // Line height converted
                                          //     letterSpacing:
                                          //         0, // No letter spacing
                                          //     color: Colors.black, // #000000
                                          //   ),
                                          // ),
                                          SizedBox(
                                            height: 5.h,
                                          ),
                                          Text(
                                            property.district,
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
                                        if (property.latitude != null &&
                                            property.longtitude != null) {
                                          final url =
                                              'https://www.google.com/maps/search/?api=1&query=${property.latitude},${property.longtitude}';
                                          if (await canLaunchUrl(
                                              Uri.parse(url))) {
                                            await launchUrl(Uri.parse(url),
                                                mode: LaunchMode
                                                    .externalApplication);
                                          }
                                        }
                                      },
                                      child: Image.network(
                                          'https://maps.googleapis.com/maps/api/staticmap?center=13.040680,80.222633&zoom=15&size=200x200&markers=color:red%7C13.040680,80.222633&key=YOUR_GOOGLE_MAPS_API_KEY',
                                          width: 80.w,
                                          height: 80.h,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error,
                                                  stackTrace) =>
                                              Image.asset(AppAssets.mapimage)),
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
                                        property.uniqueCode,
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
                                      // Simple call from any widget
                                      CommonReportPopup.show(
                                        context,
                                        title: 'Report Content',
                                        hint:
                                            'Tell us what\'s wrong with this post...',
                                        reportableType: 'property',
                                        reportableId: property.id,
                                        onSubmit: (description) {
                                          print(
                                              'Report submitted: $description');
                                          // call your API here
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
                                    'Recommended Property',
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
                                final popularAsync = ref.watch(
                                    propertyPopularProvider(property.id));

                                return popularAsync.when(
                                  data: (popularData) {
                                    final properties = popularData.data ?? [];

                                    if (properties.isEmpty) {
                                      return const Center(
                                          child:
                                              Text("No properties available"));
                                    }

                                    return SizedBox(
                                      height: 218.h,
                                      child: ListView.separated(
                                        scrollDirection: Axis.horizontal,
                                        physics: const BouncingScrollPhysics(),
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 16.w),
                                        itemCount: properties.length,
                                        separatorBuilder: (_, __) =>
                                            SizedBox(width: 14.w),
                                        itemBuilder: (context, index) {
                                          final prop = properties[index];
                                          return GestureDetector(
                                            onTap: () {
                                              _updateCurrentProperty(
                                                prop.actionSlug ?? '',
                                                'properties',
                                                prop.mobileNumber ?? '',
                                              );
                                            },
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
                                                          child: (prop.imageUrl !=
                                                                      null &&
                                                                  prop.imageUrl!
                                                                      .isNotEmpty)
                                                              ? FastCachedImage(
                                                                  imageUrl: prop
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
                                                                          .home_work_outlined,
                                                                      size: 32.r,
                                                                      color: const Color(
                                                                          0xFF94A3B8),
                                                                    ),
                                                                  ),
                                                                )
                                                              : Center(
                                                                  child: Icon(
                                                                    Icons
                                                                        .home_work_outlined,
                                                                    size: 32.r,
                                                                    color: const Color(
                                                                        0xFF94A3B8),
                                                                  ),
                                                                ),
                                                        ),
                                                      ),
                                                      if (prop.subcategory !=
                                                              null &&
                                                          prop.subcategory!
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
                                                              prop.subcategory!,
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
                                                              Builder(
                                                                builder: (context) {
                                                                  final locationText = [prop.district, prop.city]
                                                                      .where((s) => s != null && s.toString().trim().isNotEmpty)
                                                                      .join(', ');
                                                                  final sellerLocation = locationText.isNotEmpty
                                                                      ? locationText
                                                                      : (prop.address?.trim() ?? '');
                                                                  final descText = (prop.description != null && prop.description!.trim().isNotEmpty)
                                                                      ? prop.description!.trim()
                                                                      : (prop.subcategory ?? '');

                                                                  return Column(
                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                    children: [
                                                                      Text(
                                                                        prop.propertyName ??
                                                                            'Property for sale',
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
                                                                  );
                                                                },
                                                              ),
                                                            ],
                                                          ),
                                                          Text(
                                                            formatIndianCurrency(
                                                                prop.amount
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
                        height: 90.h,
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

    // Remove commas from API string like "500,000.00"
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
    const secureStorage = FlutterSecureStorage();
    final token = await secureStorage.read(key: 'auth_token');
    final url = Uri.parse(ConstsApi.wislistproperty);

    final wishType =
        cat.toLowerCase().contains('prop') ? 'property' : cat.toLowerCase();
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'wishable_id': id,
        'wishable_type': wishType,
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
      ref.invalidate(descriptionProvider);
    } else {
      throw Exception('Failed to add to wishlist');
    }
  }

// Fixed removeFromWishlist method
  Future<void> removeFromWishlist(int id, String cat) async {
    const secureStorage = FlutterSecureStorage();
    final token = await secureStorage.read(key: 'auth_token');
    final url = Uri.parse(ConstsApi.wislistproperty);

    final wishType =
        cat.toLowerCase().contains('prop') ? 'property' : cat.toLowerCase();
    final response = await http.delete(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'wishable_id': id,
        'wishable_type': wishType,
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
      ref.invalidate(descriptionProvider);
    } else {
      throw Exception('Failed to remove from wishlist');
    }
  }
}
