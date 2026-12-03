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
import 'package:mymediator/providers/api_controller.dart';
import 'package:share_plus/share_plus.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:tuple/tuple.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:mymediator/widgets/fast_cached_image.dart';

class ElectroicsDetails extends ConsumerStatefulWidget {
  final String formtype;
  final String actionslug;
  final String mobilenumber;
  const ElectroicsDetails(
      {super.key,
      required this.actionslug,
      required this.formtype,
      required this.mobilenumber});

  @override
  ConsumerState<ElectroicsDetails> createState() => _ElectroicsDetailsState();
}

class _ElectroicsDetailsState extends ConsumerState<ElectroicsDetails> {
  int _currentIndex = 0;
  bool isInWishlist = false;
  bool isWishlistLoading = false;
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
  }

  void _updateCurrentbike(
      String actionSlug, String formType, String mobileNumber) {
    setState(() {
      currentActionSlug = actionSlug;
      currentFormType = formType;
      currentMobileNumber = mobileNumber;
      _currentIndex = 0; // Reset carousel index
    });
  }

  // Function to build property details list from ElectronicsDescriptionModel
  List<Map<String, String>> buildElectronicsDetailsList(electronics) {
    List<Map<String, String>> details = [];

    bool hasText(dynamic val) => val != null && val.toString().trim().isNotEmpty;

    if (hasText(electronics.subcategory)) {
      details.add({"title": "Type", "value": electronics.subcategory.toString()});
    }

    if (hasText(electronics.brand)) {
      details.add({"title": "Brand", "value": electronics.brand.toString()});
    }

    if (hasText(electronics.model)) {
      details.add({"title": "Model", "value": electronics.model.toString()});
    }

    if (electronics.price != null && (electronics.price as num) > 0) {
      details.add({"title": "Price", "value": "₹ ${electronics.price}"});
    }

    if (hasText(electronics.features)) {
      details.add({"title": "Features", "value": electronics.features.toString()});
    }

    if (hasText(electronics.specifications)) {
      details.add(
          {"title": "Specifications", "value": electronics.specifications.toString()});
    }

    if (hasText(electronics.vendorName)) {
      details.add({"title": "Vendor", "value": electronics.vendorName.toString()});
    }

    if (hasText(electronics.postDate)) {
      details.add({"title": "Posted On", "value": electronics.postDate.toString()});
    }

    if (hasText(electronics.city)) {
      details.add({"title": "City", "value": electronics.city.toString()});
    }

    if (hasText(electronics.state)) {
      details.add({"title": "State", "value": electronics.state.toString()});
    }

    if (hasText(electronics.statusLabel)) {
      details.add({"title": "Status", "value": electronics.statusLabel.toString()});
    }

    return details;
  }

  @override
  Widget build(BuildContext context) {
    // Use current property values instead of widget values
    final descriptionAsync = ref.watch(
      electronnicsdescriptionProvider(Tuple2(
        currentFormType,
        currentActionSlug,
      )),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              child: descriptionAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Center(child: Text('Error: $error')),
                data: (electronics) {
                  if (electronics.isEmpty) {
                    return const Center(child: Text('No bike data available'));
                  }

                  final Electrions = electronics.first;
                  final images = Electrions.imageUrl;

                  // Build dynamic property details list
                  final ElectroinsDetails =
                      buildElectronicsDetailsList(Electrions);

                  // If no images, use a placeholder
                  final displayImages =
                      images.isEmpty ? [AppAssets.bike] : images;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Keep all your existing UI code as is
                      Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          CarouselSlider(
                            carouselController: _carouselController,
                            options: CarouselOptions(
                              height: 250.h,
                              viewportFraction: 1.0,
                              autoPlay: true,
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
                                    decoration: BoxDecoration(
                                      color: Colors.grey[200],
                                    ),
                                    child: Image.network(
                                      imageUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return Image.asset(
                                          AppAssets.bike,
                                          fit: BoxFit.cover,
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
                                            'https://www.mymediator.amrithaa.net/${widget.formtype}/${widget.actionslug}';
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
                                              Electrions.id, Electrions.formType),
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
                                                Electrions.wishlist == true
                                                    ? Icons.favorite_rounded
                                                    : Icons
                                                        .favorite_border_rounded,
                                                color: Colors.pink,
                                                size: 19.r,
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
                                      Electrions.title, // Use data from API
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
                                  Expanded(
                                    child: Text(
                                      (Electrions.model != null &&
                                              Electrions.model
                                                  .toString()
                                                  .trim()
                                                  .isNotEmpty &&
                                              Electrions.model.toString() !=
                                                  'null')
                                          ? Electrions.model.toString()
                                          : (Electrions.subcategory ?? ''),
                                      style:
                                          FontFamilies.poppinsMedium.copyWith(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w400,
                                        letterSpacing: 0.0,
                                        color: const Color(0xFF000000),
                                      ),
                                      textAlign: TextAlign.start,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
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
                                        Electrions.averageRating != null
                                            ? "${Electrions.averageRating!.toStringAsFixed(1)}"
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
                                crossAxisAlignment:
                                    CrossAxisAlignment.start, // top align
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  // Address with icon
                                  Expanded(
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
                                            Electrions.address,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: FontFamilies.poppinsSemiBold
                                                .copyWith(
                                              fontSize: 13.sp,
                                              fontWeight: FontWeight.w500,
                                              height: 1.5,
                                              letterSpacing: -0.52,
                                              color: Colors.black,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  SizedBox(width: 8.w),

                                  // Price section (flexible to prevent overflow)
                                  Flexible(
                                      child: Text(
                                    Electrions.price != null
                                        ? "₹${Electrions.price!}"
                                        : "Price on request",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.end,
                                    style:
                                        FontFamilies.poppinsSemiBold.copyWith(
                                      fontSize: 26.sp,
                                      fontWeight: FontWeight.w600,
                                      height: 1.2,
                                      letterSpacing: 0,
                                      color: Colors.black,
                                    ),
                                  )),
                                ],
                              ),
                            ),
                            SizedBox(height: 14.h),
                            // Enquiry & Chat action buttons directly below Price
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
                                            electronnicsdescriptionProvider(
                                                Tuple2(
                                              currentFormType,
                                              currentActionSlug,
                                            )),
                                          );

                                          descriptionAsync
                                              .whenData((items) {
                                            if (items.isNotEmpty) {
                                              final item = items.first;
                                              Get.toNamed(
                                                RouterConts.enqurieform,
                                                arguments: {
                                                  'id': item.id,
                                                  'formtype': item.formType,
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
                                                overflow:
                                                    TextOverflow.ellipsis,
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
                                  // Chat Button
                                  Expanded(
                                    child: SizedBox(
                                      height: 42.h,
                                      child: ElevatedButton(
                                        onPressed: () {
                                          final descriptionAsync = ref.read(
                                            electronnicsdescriptionProvider(
                                                Tuple2(
                                              currentFormType,
                                              currentActionSlug,
                                            )),
                                          );

                                          descriptionAsync
                                              .whenData((items) {
                                            if (items.isNotEmpty) {
                                              final item = items.first;
                                              final firstImage =
                                                  item.imageUrl.firstWhere(
                                                (e) => e.trim().isNotEmpty,
                                                orElse: () => '',
                                              );
                                              Get.toNamed(
                                                RouterConts.chatDetail,
                                                arguments: {
                                                  'partnerId': item.vendorid,
                                                  'partnerName':
                                                      item.vendorName ??
                                                          'Seller',
                                                  'propertyId':
                                                      'electronics-${item.id}',
                                                  'propertyTitle': item.title,
                                                  'propertyImage': firstImage,
                                                  'propertyPrice':
                                                      (item.price > 0)
                                                          ? '₹ ${item.price.toStringAsFixed(0)}'
                                                          : '',
                                                  'propertyUrl':
                                                      'https://www.mymediator.in/${currentFormType.isNotEmpty ? currentFormType : 'gelectronics'}/${currentActionSlug}',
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
                                                overflow:
                                                    TextOverflow.ellipsis,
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
                            SizedBox(height: 14.h),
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
                                        const Icon(Icons.branding_watermark),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text("Brand",
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: FontFamilies
                                                      .poppinsSemiBold
                                                      .copyWith(
                                                    fontSize: 13.sp,
                                                    letterSpacing: 0.0,
                                                    color: Colors.black,
                                                  )),
                                              Text(Electrions.brand,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: FontFamilies
                                                      .poppinsSemiBold
                                                      .copyWith(
                                                    fontSize: 13.sp,
                                                    letterSpacing: 0.0,
                                                    color: Colors.black,
                                                  )),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: 6.w),
                                  Expanded(
                                    child: Row(
                                      children: [
                                        const Icon(Icons.location_on),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(Electrions.district,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: FontFamilies
                                                      .poppinsSemiBold
                                                      .copyWith(
                                                    fontSize: 13.sp,
                                                    letterSpacing: 0.0,
                                                    color: Colors.black,
                                                  )),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: 6.w),
                                  Expanded(
                                    child: Row(
                                      children: [
                                        const Icon(Icons.post_add),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text("Posting Date",
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: FontFamilies
                                                      .poppinsSemiBold
                                                      .copyWith(
                                                    fontSize: 13.sp,
                                                    letterSpacing: 0.0,
                                                    color: Colors.black,
                                                  )),
                                              Text(Electrions.postDate ?? "N/A",
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: FontFamilies
                                                      .poppinsSemiBold
                                                      .copyWith(
                                                    fontSize: 13.sp,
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
                                      (Electrions.description != null &&
                                              Electrions.description
                                                  .toString()
                                                  .trim()
                                                  .isNotEmpty)
                                          ? Electrions.description.toString()
                                          : "No description available",
                                      style:
                                          FontFamilies.poppinsMedium.copyWith(
                                        fontSize: 11.75,
                                        letterSpacing: 0.0,
                                        color: Colors.black,
                                      )),
                                  SizedBox(height: 16.h),
                                  Text(
                                    "Electronics Details",
                                    style:
                                        FontFamilies.poppinsExtraBold.copyWith(
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.0,
                                      color: Colors.black,
                                    ),
                                  ),
                                  // // Show message if no property details available
                                  if (ElectroinsDetails.isEmpty)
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
                                  if (ElectroinsDetails.isNotEmpty)
                                    ListView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: ElectroinsDetails.length,
                                      itemBuilder: (context, index) {
                                        return Padding(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 4),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              SizedBox(
                                                  width: 105.w,
                                                  child: Text(
                                                    ElectroinsDetails[index]
                                                        ['title']!,
                                                    textAlign: TextAlign.start,
                                                    style: FontFamilies
                                                        .poppinsBold
                                                        .copyWith(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      fontSize: 14.sp,
                                                      height: 21.2 / 13.43,
                                                      letterSpacing: 0.0,
                                                      color: Colors.black,
                                                    ),
                                                  )),
                                              SizedBox(
                                                width: 14.w,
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
                                                  ElectroinsDetails[index]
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
                            SizedBox(height: 20.h),
                            Padding(
                                padding: const EdgeInsets.all(16),
                                child: Container(
                                  width: 327.42.w, // Responsive width
                                  height: 74.04.h, // Responsive height
                                  decoration: BoxDecoration(
                                    color: const Color(
                                        0xFFFCFCFC), // Background color
                                    borderRadius: BorderRadius.circular(
                                        62.52.r), // Rounded corners
                                    border: Border.all(
                                        color: const Color(0xFFE8E8E8),
                                        width: 0.82), // Border
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(
                                            0x40DEDEDE), // Shadow color with opacity
                                        blurRadius: 3.29,
                                        spreadRadius: 0,
                                        offset: Offset(0, 0.82),
                                      ),
                                    ],
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.all(8.h),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Row(
                                            children: [
                                            CircleAvatar(
                                              radius: 30
                                                  .h, // Adjusted radius to match width & height
                                              backgroundImage: const AssetImage(
                                                  AppAssets
                                                      .descripitionprofileicon),
                                            ),
                                            SizedBox(width: 10.w),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    Electrions.vendorName,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: FontFamilies
                                                        .poppinsExtraBold
                                                        .copyWith(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      fontSize: 18.88.sp,
                                                      height: 26.77 / 18.88,
                                                      color: Colors.black,
                                                    ),
                                                  ),
                                                  SizedBox(
                                                    height: 5.h,
                                                  ),
                                                  Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    children: [
                                                      GestureDetector(
                                                        onTap: () =>
                                                            Get.toNamed(
                                                          RouterConts
                                                              .electronicpost,
                                                          arguments: Electrions
                                                              .vendorid,
                                                        ),
                                                        child: Text(
                                                          "See Profile",
                                                          style: FontFamilies
                                                              .poppinsSemiBold
                                                              .copyWith(
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            fontSize: 12.59.sp,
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
                                )),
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
                                          //   Electrions.city,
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

                                          Text(
                                            Electrions.district,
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
                                      onTap: () {
                                        final lat = 13.040680;
                                        final lng = 80.222633;
                                        final url =
                                            'https://www.google.com/maps/search/?api=1&query=$lat,$lng';
                                        launchUrl(Uri.parse(url),
                                            mode:
                                                LaunchMode.externalApplication);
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
                                        Electrions.uniqueCode,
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
                                  Text(
                                    'REPORT AD',
                                    style:
                                        FontFamilies.poppinsSemiBold.copyWith(
                                      fontWeight:
                                          FontWeight.w500, // Equivalent to 500
                                      fontSize: 15.sp,
                                      height: 1.1, // Line height converted
                                      letterSpacing: 0, // No letter spacing
                                      color: AppColors.primary, // #000000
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
                                    'Recommended Electronics',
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
                                    electronicsPopularProvider(
                                        Electrions.id));

                                return popularAsync.when(
                                  data: (electronicsData) {
                                    final electronicsList =
                                        electronicsData.data;

                                    if (electronicsList.isEmpty) {
                                      return const Center(
                                          child:
                                              Text("No electronics available"));
                                    }

                                    return SizedBox(
                                      height: 218.h,
                                      child: ListView.separated(
                                        scrollDirection: Axis.horizontal,
                                        physics: const BouncingScrollPhysics(),
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 16.w),
                                        itemCount: electronicsList.length,
                                        separatorBuilder: (_, __) =>
                                            SizedBox(width: 14.w),
                                        itemBuilder: (context, index) {
                                          final bike =
                                              electronicsList[index];
                                          final locationText = [bike.district, bike.city]
                                              .where((s) => s != null && s.toString().trim().isNotEmpty)
                                              .join(', ');
                                          final sellerLocation = locationText.isNotEmpty
                                              ? locationText
                                              : (bike.address?.trim() ?? '');
                                          final descText = (bike.description != null && bike.description.trim().isNotEmpty)
                                              ? bike.description.trim()
                                              : (bike.subcategory?.toString() ?? '');

                                          return GestureDetector(
                                            onTap: () {
                                              _updateCurrentbike(
                                                bike.actionSlug ?? '',
                                                'gelectronics',
                                                bike.mobileNumber ?? '',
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
                                                          child: (bike.imageUrl != null &&
                                                                  bike.imageUrl.isNotEmpty)
                                                              ? FastCachedImage(
                                                                  imageUrl: bike
                                                                      .imageUrl,
                                                                  fit: BoxFit
                                                                      .cover,
                                                                  width: double
                                                                      .infinity,
                                                                  height: 110.h,
                                                                  errorWidget:
                                                                      Center(
                                                                    child: Icon(
                                                                      Icons
                                                                          .devices_other_outlined,
                                                                      size: 32.r,
                                                                      color: const Color(
                                                                          0xFF94A3B8),
                                                                    ),
                                                                  ),
                                                                )
                                                              : Center(
                                                                  child: Icon(
                                                                    Icons
                                                                        .devices_other_outlined,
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
                                                                    'Electronics',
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
                        height: 150.h,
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

  String formatToLakhs(num price) {
    if (price >= 100000) {
      return "${(price / 100000).toStringAsFixed(1)}L";
    } else {
      return price.toStringAsFixed(0);
    }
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating wishlist: $e')),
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
    final url =
        Uri.parse('https://www.mymediator.amrithaa.net/backend/api/wishlist');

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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Added to wishlist')),
      );
      ref.invalidate(electronnicsdescriptionProvider);
    } else {
      throw Exception('Failed to add to wishlist');
    }
  }

// Fixed removeFromWishlist method
  Future<void> removeFromWishlist(int id, String cat) async {
    final FlutterSecureStorage secureStorage = const FlutterSecureStorage();
    final token = await secureStorage.read(key: 'auth_token');
    final url =
        Uri.parse('https://www.mymediator.amrithaa.net/backend/api/wishlist');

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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Removed from wishlist')),
      );
      ref.invalidate(electronnicsdescriptionProvider);
    } else {
      throw Exception('Failed to remove from wishlist');
    }
  }
}
