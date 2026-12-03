import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:google_place/google_place.dart';
import 'package:mymediator/Routes/Router_conts.dart';

import 'package:mymediator/conts/app_assets.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/comman_headers.dart';
import 'package:mymediator/conts/comman_location.dart';
import 'package:mymediator/conts/fonts_family.dart';

import 'package:mymediator/providers/api_controller.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mymediator/conts/comman_sucess_fail_popup.dart';
import 'package:mymediator/conts/shimmer.dart';
import 'package:mymediator/providers/api_conts.dart';

class EnquiryList extends ConsumerStatefulWidget {
  const EnquiryList({super.key});

  @override
  ConsumerState<EnquiryList> createState() => _EnquiryListState();
}

class _EnquiryListState extends ConsumerState<EnquiryList> {
  int selectedtab = 0;
  int selectedCategory = 0;
  final _addressController = TextEditingController();
  final addressError = ValueNotifier<String?>(null);
  final List<AutocompletePrediction> _predictions = [];
  late GooglePlace googlePlace;
  int? expandedIndex; // Added this line to declare expandedIndex
  int activeIndex = 0;
  List<String> currentCategories = ["Post enquiry", "Property enquiry"];
  int? targetEnquiryId;
  bool autoExpandFirst = false;

  void _updateCategoriesForTab(int tabIndex) {
    if (tabIndex == 0) {
      currentCategories = [
        "Post enquiry",
        "Property enquiry",
      ];
    } else if (tabIndex == 1) {
      currentCategories = [
        "Post enquiry",
        "Electronics enquiry",
      ];
    } else if (tabIndex == 2) {
      currentCategories = [
        "Post enquiry",
        "Car enquiry",
      ];
    } else if (tabIndex == 3) {
      currentCategories = [
        "Post enquiry",
        "Bike enquiry",
      ];
    }
  }

  int? getEffectiveExpandedIndex(List items) {
    if (expandedIndex != null) {
      return expandedIndex == -1 ? null : expandedIndex;
    }
    if (targetEnquiryId != null) {
      try {
        final idx = items.indexWhere((e) => (e as dynamic).id == targetEnquiryId);
        if (idx != -1) return idx;
      } catch (_) {}
    }
    if (autoExpandFirst && items.isNotEmpty) return 0;
    return null;
  }

  @override
  void initState() {
    super.initState();

    final args = Get.arguments;
    if (args is Map) {
      if (args['initialTab'] != null) {
        final tab = int.tryParse(args['initialTab'].toString()) ?? 0;
        selectedtab = tab.clamp(0, 3);
        _updateCategoriesForTab(selectedtab);
      }
      if (args['initialCategory'] != null) {
        final cat = int.tryParse(args['initialCategory'].toString()) ?? 0;
        selectedCategory = cat.clamp(0, 1);
      }
      if (args['autoExpandFirst'] == true) {
        autoExpandFirst = true;
      }
      if (args['enquiryId'] != null) {
        targetEnquiryId = int.tryParse(args['enquiryId'].toString());
      }
    }

    googlePlace = GooglePlace("AIzaSyDpAwWixX0RpZRLKOibcQmEVS65XVVM_mY");
  }

  void _openLocationPopup() {
    showLocationPopup(
      context: context,
      googlePlace: googlePlace,
      addressController: _addressController,
      addressError: addressError,
      predictions: _predictions,
      updatePredictions: (newList) {
        setState(() {
          _predictions
            ..clear()
            ..addAll(newList);
        });
      },
    );
  }

  Widget _buildEnquiryBanner() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: const Icon(
              Icons.contact_mail_rounded,
              color: Color(0xFF02487C),
              size: 22,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Enquiry List",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  "Review and manage customer enquiries",
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: const Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildCategorySelector() {
    final categories = [
      {'title': 'PROPERTY', 'icon': AppAssets.homeproperty, 'iconSize': 28.0},
      {'title': 'ELECTRONICS', 'icon': AppAssets.homeelectronics, 'iconSize': 28.0},
      {'title': 'CAR', 'icon': AppAssets.homeCar, 'iconSize': 28.0},
      {'title': 'BIKE', 'icon': AppAssets.homeBike, 'iconSize': 34.0},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: List.generate(categories.length, (index) {
          final item = categories[index];
          final bool isSelected = selectedtab == index;

          return Padding(
            padding: EdgeInsets.only(right: 12.w),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedtab = index;
                  _updateCategoriesForTab(index);
                  selectedCategory = 0;
                  expandedIndex = null;
                  autoExpandFirst = false;
                  targetEnquiryId = null;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 86.w,
                padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFEFF6FF) : Colors.white,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF02487C)
                        : const Color(0xFFE2E8F0),
                    width: isSelected ? 1.8 : 1.0,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: const Color(0xFF02487C).withOpacity(0.12),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      item['icon'] as String,
                      height: (item['iconSize'] as double).r,
                      width: (item['iconSize'] as double).r,
                      fit: BoxFit.contain,
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      item['title'] as String,
                      style: FontFamilies.poppinsBold.copyWith(
                        fontSize: 10.sp,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w600,
                        color: isSelected
                            ? const Color(0xFF02487C)
                            : AppColors.dark,
                        letterSpacing: 0.2,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSubCategoryPills() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: currentCategories.asMap().entries.map((entry) {
          final int index = entry.key;
          final String category = entry.value;
          final bool isSelected = selectedCategory == index;

          return Padding(
            padding: EdgeInsets.only(right: 10.w),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedCategory = index;
                  expandedIndex = null;
                  autoExpandFirst = false;
                  targetEnquiryId = null;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : const Color(0xFFCBD5E1),
                    width: 1.2,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.2),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  category,
                  style: TextStyle(
                    color: isSelected ? Colors.white : const Color(0xFF475569),
                    fontSize: 13.sp,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmptyEnquiryState({
    required bool isVendor,
    required String categoryName,
  }) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.9,
      padding: EdgeInsets.symmetric(vertical: 60.h, horizontal: 20.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 68.r,
            height: 68.r,
            decoration: const BoxDecoration(
              color: Color(0xFFF1F5F9),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.mark_email_unread_outlined,
              size: 34.sp,
              color: const Color(0xFF94A3B8),
            ),
          ),
          SizedBox(height: 14.h),
          Text(
            isVendor ? "No Enquiries Received" : "No Enquiries Sent",
            style: FontFamilies.poppinsBold.copyWith(
              fontSize: 15.sp,
              color: const Color(0xFF1E293B),
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            isVendor
                ? "You haven't received any customer enquiries for this category yet."
                : "You haven't sent any enquiries for this category yet.",
            textAlign: TextAlign.center,
            style: FontFamilies.poppinsMedium.copyWith(
              fontSize: 12.sp,
              color: const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(profileProvider);
            ref.invalidate(enquiryListUserPropertyProvider('property'));
            ref.invalidate(enquiryListvendorPropertyProvider('property'));
            ref.invalidate(enquiryListUserPropertyProvider('properties'));
            ref.invalidate(enquiryListvendorPropertyProvider('properties'));
            ref.invalidate(enquiryListUserbikeProvider('bike'));
            ref.invalidate(enquiryListvendorbikeProvider('bike'));
            ref.invalidate(enquiryListUsercarProvider('car'));
            ref.invalidate(enquiryListvendorcarProvider('car'));
            ref.invalidate(enquiryListUserelectronicProvider('electronics'));
            ref.invalidate(enquiryListvendorelectronicProvider('electronics'));
            ref.invalidate(enquiryListUserelectronicProvider('electronic'));
            ref.invalidate(enquiryListvendorelectronicProvider('electronic'));
            await Future.delayed(const Duration(milliseconds: 500));
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Edge-to-edge Home-style Header
              profileAsync.when(
                loading: () => CommonHeader(
                  userName: "User",
                  profileImage: null,
                  onLocationTap: _openLocationPopup,
                ),
                error: (err, stack) => CommonHeader(
                  userName: "User",
                  profileImage: null,
                  onLocationTap: _openLocationPopup,
                ),
                data: (profile) => CommonHeader(
                  userName: profile.name,
                  profileImage:
                      profile.imageUrl.isEmpty ? null : profile.imageUrl,
                  onLocationTap: _openLocationPopup,
                ),
              ),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: DefaultTabController(
                  length: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 14.h),
                      _buildEnquiryBanner(),
                      SizedBox(height: 18.h),
                      _buildCategorySelector(),
                      SizedBox(height: 16.h),
                      if (selectedtab == 0) ...[
                        // Property tab content
                        _buildSubCategoryPills(),
                        SizedBox(height: 16.h),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              if (selectedCategory == 0)
                                Consumer(
                                  builder: (context, ref, child) {
                                    final enquiryListAsync = ref.watch(
                                        enquiryListvendorPropertyProvider(
                                            'property')); // Replace with your actual type parameter

                                    return enquiryListAsync.when(
                                      loading: () =>
                                          const EnquiryListSkeleton(),
                                      error: (error, stack) =>
                                          Center(child: Text('Error: $error')),
                                      data: (enquiryList) {
                                        return SingleChildScrollView(
                                          scrollDirection: Axis.vertical,
                                          child: Column(
                                            children: List.generate(
                                                enquiryList.length, (index) {
                                              final item = enquiryList[index];
                                              final isExpanded =
                                                  getEffectiveExpandedIndex(enquiryList) == index;

                                              return SizedBox(
                                                width: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.9,
                                                child: Column(
                                                  children: [
                                                    GestureDetector(
                                                      onTap: () {
                                                        Get.toNamed(
                                                          RouterConts
                                                              .propertydescripiton,
                                                          arguments: {
                                                            'actionslug': item
                                                                    .enquirable
                                                                    ?.actionsulg ??
                                                                '',
                                                            'formtype':
                                                                'properties',
                                                            'mobile':
                                                                item.mobileNumber,
                                                          },
                                                        );
                                                      },
                                                      child: Container(
                                                        margin: EdgeInsets
                                                            .symmetric(
                                                                vertical: 10.h,
                                                                horizontal:
                                                                    16.w),
                                                        decoration:
                                                            BoxDecoration(
                                                          color:
                                                              AppColors.white,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(11),
                                                          border: Border.all(
                                                              color: const Color(
                                                                  0xFFE8E8E8),
                                                              width: 1),
                                                          boxShadow: const [
                                                            BoxShadow(
                                                              color: Color(
                                                                  0x66AEAEAE),
                                                              offset:
                                                                  Offset(0, 2),
                                                              blurRadius: 4,
                                                            ),
                                                          ],
                                                        ),
                                                        child: Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(16.0),
                                                          child: Column(
                                                            children: [
                                                                Row(
                                                                  crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .start,
                                                                  children: [
                                                                    ClipRRect(
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              10),
                                                                      child: (item.enquirable?.imageUrl?.isNotEmpty ?? false)
                                                                          ? Image.network(
                                                                              item.enquirable!.imageUrl!,
                                                                              width: 85.w,
                                                                              height: 80.h,
                                                                              fit: BoxFit.cover,
                                                                              errorBuilder: (context, error, stackTrace) =>
                                                                                  const Icon(Icons.image_not_supported),
                                                                            )
                                                                          : Container(
                                                                              width: 85.w,
                                                                              height: 80.h,
                                                                              color: Colors.grey[300],
                                                                              child: const Icon(Icons.image_not_supported),
                                                                            ),
                                                                    ),
                                                                    SizedBox(width: 10.w),
                                                                    Expanded(
                                                                      child: Column(
                                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                                        children: [
                                                                          Text(
                                                                            item.enquirable?.propertyName ?? 'N/A',
                                                                            style: FontFamilies.poppinsExtraBold.copyWith(
                                                                              fontSize: 16.sp,
                                                                              fontWeight: FontWeight.w700,
                                                                              height: 14.77 / 15.14,
                                                                              letterSpacing: 0,
                                                                              color: Colors.black,
                                                                            ),
                                                                            overflow: TextOverflow.ellipsis,
                                                                            maxLines: 2,
                                                                          ),
                                                                          SizedBox(height: 6.h),
                                                                          Text(
                                                                            (item.enquirable?.description != null && item.enquirable!.description!.trim().isNotEmpty)
                                                                                ? item.enquirable!.description!.trim()
                                                                                : (item.enquirable?.address ?? ''),
                                                                            maxLines: 2,
                                                                            overflow: TextOverflow.ellipsis,
                                                                            style: FontFamilies.poppinsRegular.copyWith(
                                                                              fontSize: 12.sp,
                                                                              color: AppColors.gray,
                                                                              height: 1.25,
                                                                            ),
                                                                          ),
                                                                          SizedBox(height: 8.h),
                                                                          GestureDetector(
                                                                            onTap: () {
                                                                              setState(() {
                                                                                autoExpandFirst = false;
                                                                                targetEnquiryId = null;
                                                                                if (isExpanded) {
                                                                                  expandedIndex = -1;
                                                                                } else {
                                                                                  expandedIndex = index;
                                                                                }
                                                                              });
                                                                            },
                                                                            child: Row(
                                                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                              children: [
                                                                                Expanded(
                                                                                  child: Text(
                                                                                    '₹ ${item.enquirable?.amount ?? 'N/A'}',
                                                                                    style: FontFamilies.poppinsExtraBold.copyWith(
                                                                                      fontFamily: 'SF UI Display',
                                                                                      fontWeight: FontWeight.w600,
                                                                                      fontSize: 16.sp,
                                                                                      height: 21.89 / 15.44,
                                                                                      letterSpacing: -0.55,
                                                                                      color: Colors.black,
                                                                                    ),
                                                                                    overflow: TextOverflow.ellipsis,
                                                                                    maxLines: 1,
                                                                                  ),
                                                                                ),
                                                                                Row(
                                                                                  children: [
                                                                                    Text(
                                                                                      isExpanded ? "View Less" : "View More",
                                                                                      textAlign: TextAlign.center,
                                                                                      style: FontFamilies.poppinsExtraBold.copyWith(
                                                                                        fontWeight: FontWeight.w600,
                                                                                        fontSize: 13.15,
                                                                                        height: 5.71 / 13.15,
                                                                                        letterSpacing: 0,
                                                                                        color: const Color(0xFFFF3D00),
                                                                                      ),
                                                                                    ),
                                                                                    SizedBox(width: 5.w),
                                                                                    Icon(
                                                                                      isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                                                                      color: const Color(0xffFF3D00),
                                                                                    ),
                                                                                  ],
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          )
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ),                                                    if (isExpanded)
                                                      Container(
                                                        width: 327,
                                                        margin: const EdgeInsets.symmetric(horizontal: 16),
                                                        padding: const EdgeInsets.all(16),
                                                        decoration: BoxDecoration(
                                                          color: Colors.white,
                                                          borderRadius: BorderRadius.circular(16.43),
                                                          border: Border.all(color: const Color(0xFFE8E8E8), width: 0.82),
                                                          boxShadow: const [
                                                            BoxShadow(
                                                              color: Color(0xA9A9A940),
                                                              blurRadius: 3.29,
                                                              offset: Offset(0, 0.82),
                                                            ),
                                                          ],
                                                        ),
                                                        child: Column(
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          children: [
                                                            Row(
                                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                              children: [
                                                                Expanded(
                                                                  child: Text.rich(
                                                                    TextSpan(
                                                                      children: [
                                                                        TextSpan(
                                                                          text: "Name  : ",
                                                                          style: FontFamilies.poppinsExtraBold.copyWith(
                                                                            fontSize: 13.sp,
                                                                            fontWeight: FontWeight.w700,
                                                                            height: 13.23 / 10.68,
                                                                            letterSpacing: 0.0,
                                                                          ),
                                                                        ),
                                                                        TextSpan(
                                                                          text: item.name,
                                                                          style: FontFamilies.poppinsSemiBold.copyWith(
                                                                            fontSize: 13.sp,
                                                                            fontWeight: FontWeight.w400,
                                                                            height: 13.23 / 10.68,
                                                                            letterSpacing: 0.0,
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    overflow: TextOverflow.ellipsis,
                                                                    maxLines: 1,
                                                                  ),
                                                                ),
                                                                GestureDetector(
                                                                  onTap: () async {
                                                                    final deleted = await deleteEnquiry(item.id.toString(), context, type: "Property Enquiry");
                                                                    if (deleted) {
                                                                      ref.invalidate(enquiryListUserPropertyProvider);
                                                                      ref.invalidate(enquiryListvendorPropertyProvider);
                                                                    }
                                                                  },
                                                                  child: const Icon(Icons.delete, color: AppColors.red, size: 20),
                                                                )
                                                              ],
                                                            ),
                                                            SizedBox(height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text: "Mobile number : ",
                                                                    style: FontFamilies.poppinsExtraBold.copyWith(
                                                                      fontSize: 13.sp,
                                                                      fontWeight: FontWeight.w700,
                                                                      height: 13.23 / 10.68,
                                                                      letterSpacing: 0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item.mobileNumber,
                                                                    style: FontFamilies.poppinsSemiBold.copyWith(
                                                                      fontSize: 13.sp,
                                                                      fontWeight: FontWeight.w400,
                                                                      height: 13.23 / 10.68,
                                                                      letterSpacing: 0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            SizedBox(height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text: "E-mail Id : ",
                                                                    style: FontFamilies.poppinsExtraBold.copyWith(
                                                                      fontSize: 13.sp,
                                                                      fontWeight: FontWeight.w700,
                                                                      height: 13.23 / 10.68,
                                                                      letterSpacing: 0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item.email,
                                                                    style: FontFamilies.poppinsSemiBold.copyWith(
                                                                      fontSize: 13.sp,
                                                                      fontWeight: FontWeight.w400,
                                                                      height: 13.23 / 10.68,
                                                                      letterSpacing: 0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            SizedBox(height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text: "Whatsapp number : ",
                                                                    style: FontFamilies.poppinsExtraBold.copyWith(
                                                                      fontSize: 13.sp,
                                                                      fontWeight: FontWeight.w700,
                                                                      height: 13.23 / 10.68,
                                                                      letterSpacing: 0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item.whatsappNumber,
                                                                    style: FontFamilies.poppinsSemiBold.copyWith(
                                                                      fontSize: 13.sp,
                                                                      fontWeight: FontWeight.w400,
                                                                      height: 13.23 / 10.68,
                                                                      letterSpacing: 0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            SizedBox(height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text: "Message : ",
                                                                    style: FontFamilies.poppinsExtraBold.copyWith(
                                                                      fontSize: 13.sp,
                                                                      fontWeight: FontWeight.w700,
                                                                      height: 13.23 / 10.68,
                                                                      letterSpacing: 0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item.message,
                                                                    style: FontFamilies.poppinsSemiBold.copyWith(
                                                                      fontSize: 13.sp,
                                                                      fontWeight: FontWeight.w400,
                                                                      height: 13.23 / 10.68,
                                                                      letterSpacing: 0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      )
                                                  ],
                                                ),
                                              );
                                            }),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                )
                              else if (selectedCategory == 1)
                                Consumer(
                                  builder: (context, ref, child) {
                                    final enquiryListAsync = ref.watch(
                                        enquiryListUserPropertyProvider(
                                            'property')); // Replace with your actual type parameter

                                    return enquiryListAsync.when(
                                      loading: () =>
                                          const EnquiryListSkeleton(),
                                      error: (error, stack) =>
                                          Center(child: Text('Error: $error')),
                                      data: (enquiryList) {
                                        return SingleChildScrollView(
                                          scrollDirection: Axis.vertical,
                                          child: Column(
                                            children: List.generate(
                                                enquiryList.length, (index) {
                                              final item = enquiryList[index];
                                              final isExpanded =
                                                  getEffectiveExpandedIndex(enquiryList) == index;

                                              return SizedBox(
                                                width: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.9,
                                                child: Column(
                                                  children: [
                                                    GestureDetector(
                                                      onTap: () {
                                                        Get.toNamed(
                                                          RouterConts
                                                              .propertydescripiton,
                                                          arguments: {
                                                            'actionslug': item
                                                                    .enquirable
                                                                    ?.actionsulg ??
                                                                '',
                                                            'formtype':
                                                                'properties',
                                                            'mobile':
                                                                item.mobileNumber ??
                                                                    '',
                                                          },
                                                        );
                                                      },
                                                      child: Container(
                                                        margin: EdgeInsets
                                                            .symmetric(
                                                                vertical: 10.h,
                                                                horizontal:
                                                                    16.w),
                                                        decoration:
                                                            BoxDecoration(
                                                          color:
                                                              AppColors.white,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(11),
                                                          border: Border.all(
                                                              color: const Color(
                                                                  0xFFE8E8E8),
                                                              width: 1),
                                                          boxShadow: const [
                                                            BoxShadow(
                                                              color: Color(
                                                                  0x66AEAEAE),
                                                              offset:
                                                                  Offset(0, 2),
                                                              blurRadius: 4,
                                                            ),
                                                          ],
                                                        ),
                                                        child: Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(16.0),
                                                          child: Column(
                                                            children: [
                                                              Row(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  ClipRRect(
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                            10),
                                                                    child: (item.enquirable?.imageUrl?.isNotEmpty ?? false)
                                                                        ? Image.network(
                                                                            item.enquirable!.imageUrl!,
                                                                            width: 85.w,
                                                                            height: 80.h,
                                                                            fit: BoxFit.cover,
                                                                            errorBuilder: (context, error, stackTrace) =>
                                                                                const Icon(Icons.image_not_supported),
                                                                          )
                                                                        : Container(
                                                                            width: 85.w,
                                                                            height: 80.h,
                                                                            color: Colors.grey[300],
                                                                            child: const Icon(Icons.image_not_supported),
                                                                          ),
                                                                  ),
                                                                  SizedBox(
                                                                      width:
                                                                          10.w),
                                                                  Expanded(
                                                                    child:
                                                                        Column(
                                                                      crossAxisAlignment:
                                                                          CrossAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        Text(
                                                                          item.enquirable?.propertyName ?? 'N/A',
                                                                          style: FontFamilies
                                                                              .poppinsExtraBold
                                                                              .copyWith(
                                                                            fontSize:
                                                                                16.sp,
                                                                            fontWeight:
                                                                                FontWeight.w700,
                                                                            height:
                                                                                14.77 / 15.14,
                                                                            letterSpacing:
                                                                                0,
                                                                            color:
                                                                                Colors.black,
                                                                          ),
                                                                          overflow: TextOverflow.ellipsis,
                                                                          maxLines: 2,
                                                                        ),
                                                                        SizedBox(height: 6.h),
                                                                        Text(
                                                                          (item.enquirable?.description != null && item.enquirable!.description!.trim().isNotEmpty)
                                                                              ? item.enquirable!.description!.trim()
                                                                              : (item.enquirable?.address ?? ''),
                                                                          maxLines: 2,
                                                                          overflow: TextOverflow.ellipsis,
                                                                          style: FontFamilies.poppinsRegular.copyWith(
                                                                            fontSize: 12.sp,
                                                                            color: AppColors.gray,
                                                                            height: 1.25,
                                                                          ),
                                                                        ),
                                                                        SizedBox(height: 8.h),
                                                                        GestureDetector(
                                                                          onTap:
                                                                              () {
                                                                            setState(() {
                                                                              autoExpandFirst = false;
                                                                              targetEnquiryId = null;
                                                                              if (isExpanded) {
                                                                                expandedIndex = -1;
                                                                              } else {
                                                                                expandedIndex = index;
                                                                              }
                                                                            });
                                                                          },
                                                                          child:
                                                                              Row(
                                                                            mainAxisAlignment:
                                                                                MainAxisAlignment.spaceBetween,
                                                                            children: [
                                                                              Expanded(
                                                                                child: Text(
                                                                                  item.enquirable?.amount != null ? '₹ ${item.enquirable!.amount}' : '₹ -',
                                                                                  style: FontFamilies.poppinsExtraBold.copyWith(
                                                                                    fontFamily: 'SF UI Display',
                                                                                    fontWeight: FontWeight.w600,
                                                                                    fontSize: 16.sp,
                                                                                    height: 21.89 / 15.44,
                                                                                    letterSpacing: -0.55,
                                                                                    color: Colors.black,
                                                                                  ),
                                                                                  overflow: TextOverflow.ellipsis,
                                                                                  maxLines: 1,
                                                                                ),
                                                                              ),
                                                                              Row(
                                                                                children: [
                                                                                  Text(
                                                                                    isExpanded ? "View Less" : "View More",
                                                                                    textAlign: TextAlign.center,
                                                                                    style: FontFamilies.poppinsExtraBold.copyWith(
                                                                                      fontWeight: FontWeight.w600,
                                                                                      fontSize: 13.15,
                                                                                      height: 5.71 / 13.15,
                                                                                      letterSpacing: 0,
                                                                                      color: const Color(0xFFFF3D00),
                                                                                    ),
                                                                                  ),
                                                                                  SizedBox(width: 5.w),
                                                                                  Icon(
                                                                                    isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                                                                    color: const Color(0xffFF3D00),
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        )
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    if (isExpanded)
                                                      Container(
                                                        width: 327,
                                                        margin: const EdgeInsets
                                                            .symmetric(
                                                            horizontal: 16),
                                                        padding:
                                                            const EdgeInsets
                                                                .all(16),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: Colors.white,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      16.43),
                                                          border: Border.all(
                                                              color: const Color(
                                                                  0xFFE8E8E8),
                                                              width: 0.82),
                                                          boxShadow: const [
                                                            BoxShadow(
                                                              color: Color(
                                                                  0xA9A9A940),
                                                              blurRadius: 3.29,
                                                              offset: Offset(
                                                                  0, 0.82),
                                                            ),
                                                          ],
                                                        ),
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Row(
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .spaceBetween,
                                                              children: [
                                                                Text.rich(
                                                                  TextSpan(
                                                                    children: [
                                                                      TextSpan(
                                                                        text:
                                                                            "Name  : ",
                                                                        style: FontFamilies
                                                                            .poppinsExtraBold
                                                                            .copyWith(
                                                                          fontSize:
                                                                              13.sp,
                                                                          fontWeight:
                                                                              FontWeight.w700,
                                                                          height:
                                                                              13.23 / 10.68,
                                                                          letterSpacing:
                                                                              0.0,
                                                                        ),
                                                                      ),
                                                                      TextSpan(
                                                                        text: item
                                                                            .name,
                                                                        style: FontFamilies
                                                                            .poppinsSemiBold
                                                                            .copyWith(
                                                                          fontSize:
                                                                              13.sp,
                                                                          fontWeight:
                                                                              FontWeight.w400,
                                                                          height:
                                                                              13.23 / 10.68,
                                                                          letterSpacing:
                                                                              0.0,
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                                GestureDetector(
                                                                  onTap:
                                                                      () async {
                                                                    final deleted = await deleteEnquiry(
                                                                        item.id
                                                                            .toString(),
                                                                        context,
                                                                        type: "Property Enquiry");
                                                                    if (deleted) {
                                                                      ref.invalidate(
                                                                          enquiryListUserPropertyProvider);
                                                                      ref.invalidate(
                                                                          enquiryListvendorPropertyProvider);
                                                                    }
                                                                  },
                                                                  child:
                                                                      const Icon(
                                                                    Icons
                                                                        .delete,
                                                                    color:
                                                                        AppColors
                                                                            .red,
                                                                    size:
                                                                        20, // Same default size as IconButton
                                                                  ),
                                                                )
                                                              ],
                                                            ),
                                                            SizedBox(
                                                                height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text:
                                                                        "Mobile number : ",
                                                                    style: FontFamilies
                                                                        .poppinsExtraBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item
                                                                        .mobileNumber,
                                                                    style: FontFamilies
                                                                        .poppinsSemiBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            SizedBox(
                                                                height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text:
                                                                        "E-mail Id :  ",
                                                                    style: FontFamilies
                                                                        .poppinsExtraBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item
                                                                        .email,
                                                                    style: FontFamilies
                                                                        .poppinsSemiBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            SizedBox(
                                                                height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text:
                                                                        "Whatsapp number :  ",
                                                                    style: FontFamilies
                                                                        .poppinsExtraBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item
                                                                        .whatsappNumber,
                                                                    style: FontFamilies
                                                                        .poppinsSemiBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            SizedBox(
                                                                height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text:
                                                                        "Message :  ",
                                                                    style: FontFamilies
                                                                        .poppinsExtraBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item
                                                                        .message,
                                                                    style: FontFamilies
                                                                        .poppinsSemiBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      )
                                                  ],
                                                ),
                                              );
                                            }),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                )
                            ],
                          ),
                        ),
                      ],
                      // Content based on selected tab
                      if (selectedtab == 1) ...[
                        // Property tab content
                        _buildSubCategoryPills(),
                        SizedBox(height: 16.h),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              if (selectedCategory == 0)
                                Consumer(
                                  builder: (context, ref, child) {
                                    final enquiryListAsync = ref.watch(
                                        enquiryListvendorelectronicProvider(
                                            'electronic')); // Replace with your actual type parameter

                                    return enquiryListAsync.when(
                                      loading: () =>
                                          const EnquiryListSkeleton(),
                                      error: (error, stack) =>
                                          Center(child: Text('Error: $error')),
                                      data: (enquiryList) {
                                        return SingleChildScrollView(
                                          scrollDirection: Axis.vertical,
                                          child: Column(
                                            children: List.generate(
                                                enquiryList.length, (index) {
                                              final item = enquiryList[index];
                                              final isExpanded =
                                                  getEffectiveExpandedIndex(enquiryList) == index;

                                              return SizedBox(
                                                width: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.9,
                                                child: Column(
                                                  children: [
                                                    GestureDetector(
                                                      onTap: () {
                                                        Get.toNamed(
                                                          RouterConts
                                                              .electroicsdestails,
                                                          arguments: {
                                                            'actionslug': item
                                                                    .enquirable
                                                                    ?.actionslug ??
                                                                '',
                                                            'formtype':
                                                                'gelectronics',
                                                            'mobile': item
                                                                    .enquirable
                                                                    ?.mobileNumber ??
                                                                '',
                                                          },
                                                        );
                                                      },
                                                      child: Container(
                                                        margin: EdgeInsets
                                                            .symmetric(
                                                                vertical: 10.h,
                                                                horizontal:
                                                                    16.w),
                                                        decoration:
                                                            BoxDecoration(
                                                          color:
                                                              AppColors.white,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(11),
                                                          border: Border.all(
                                                              color: const Color(
                                                                  0xFFE8E8E8),
                                                              width: 1),
                                                          boxShadow: const [
                                                            BoxShadow(
                                                              color: Color(
                                                                  0x66AEAEAE),
                                                              offset:
                                                                  Offset(0, 2),
                                                              blurRadius: 4,
                                                            ),
                                                          ],
                                                        ),
                                                        child: Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(16.0),
                                                          child: Column(
                                                            children: [
                                                              Row(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  ClipRRect(
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                            10),
                                                                    child: item.enquirable?.imageUrl !=
                                                                                null &&
                                                                            item
                                                                                .enquirable!.imageUrl!.isNotEmpty
                                                                        ? Image
                                                                            .network(
                                                                            item.enquirable!.imageUrl!,
                                                                            width:
                                                                                85.w,
                                                                            height:
                                                                                80.h,
                                                                            fit:
                                                                                BoxFit.cover,
                                                                            errorBuilder: (context, error, stackTrace) =>
                                                                                Container(
                                                                                  width: 85.w,
                                                                                  height: 80.h,
                                                                                  color: Colors.grey[300],
                                                                                  child: const Icon(Icons.image_not_supported),
                                                                                ),
                                                                          )
                                                                        : Container(
                                                                            width:
                                                                                85.w,
                                                                            height:
                                                                                80.h,
                                                                            color:
                                                                                Colors.grey[300],
                                                                            child:
                                                                                const Icon(Icons.image_not_supported),
                                                                          ),
                                                                  ),
                                                                  SizedBox(
                                                                      width:
                                                                          10.w),
                                                                  Expanded(
                                                                    child:
                                                                        Column(
                                                                      crossAxisAlignment:
                                                                          CrossAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        Text(
                                                                          item.enquirable?.title ?? 'N/A',
                                                                          style: FontFamilies
                                                                              .poppinsExtraBold
                                                                              .copyWith(
                                                                            fontSize:
                                                                                16.sp,
                                                                            fontWeight:
                                                                                FontWeight.w700,
                                                                            height:
                                                                                14.77 / 15.14,
                                                                            letterSpacing:
                                                                                0,
                                                                            color:
                                                                                Colors.black,
                                                                          ),
                                                                          overflow: TextOverflow.ellipsis,
                                                                          maxLines: 2,
                                                                        ),
                                                                        SizedBox(
                                                                            height:
                                                                                8.h),
                                                                        Builder(
                                                                          builder: (context) {
                                                                            final features = (item.enquirable?.features != null &&
                                                                                    item.enquirable!.features!.trim().isNotEmpty &&
                                                                                    item.enquirable!.features!.trim() != 'null')
                                                                                ? item.enquirable!.features!.trim()
                                                                                : '';
                                                                            final address = (item.enquirable?.address != null &&
                                                                                    item.enquirable!.address!.trim().isNotEmpty &&
                                                                                    item.enquirable!.address!.trim() != 'null')
                                                                                ? item.enquirable!.address!.trim()
                                                                                : '';
                                                                            final hasFeatures = features.isNotEmpty;
                                                                            final hasAddress = address.isNotEmpty;

                                                                            if (!hasFeatures && !hasAddress) {
                                                                              return const SizedBox.shrink();
                                                                            }

                                                                            return Row(
                                                                              children: [
                                                                                if (hasFeatures)
                                                                                  Expanded(
                                                                                    flex: hasAddress ? 2 : 1,
                                                                                    child: Text(
                                                                                      features,
                                                                                      style: FontFamilies.poppinsSemiBold.copyWith(
                                                                                        fontWeight: FontWeight.w400,
                                                                                        fontSize: 14.sp,
                                                                                        height: 14.96 / 13,
                                                                                        letterSpacing: 0,
                                                                                      ),
                                                                                      overflow: TextOverflow.ellipsis,
                                                                                      maxLines: 1,
                                                                                    ),
                                                                                  ),
                                                                                if (hasFeatures && hasAddress) SizedBox(width: 8.w),
                                                                                if (hasAddress)
                                                                                  Expanded(
                                                                                    flex: hasFeatures ? 3 : 1,
                                                                                    child: Text(
                                                                                      address,
                                                                                      style: FontFamilies.poppinsSemiBold.copyWith(
                                                                                        fontWeight: FontWeight.w500,
                                                                                        fontSize: 13.sp,
                                                                                        height: 15.9 / 9.54,
                                                                                        letterSpacing: -0.4,
                                                                                        color: Colors.black,
                                                                                      ),
                                                                                      overflow: TextOverflow.ellipsis,
                                                                                      maxLines: 1,
                                                                                    ),
                                                                                  ),
                                                                              ],
                                                                            );
                                                                          },
                                                                        ),
                                                                        SizedBox(
                                                                            height:
                                                                                8.h),
                                                                        GestureDetector(
                                                                          onTap:
                                                                              () {
                                                                            setState(() {
                                                                              autoExpandFirst = false;
                                                                              targetEnquiryId = null;
                                                                              if (isExpanded) {
                                                                                expandedIndex = -1;
                                                                              } else {
                                                                                expandedIndex = index;
                                                                              }
                                                                            });
                                                                          },
                                                                          child:
                                                                              Row(
                                                                            mainAxisAlignment:
                                                                                MainAxisAlignment.spaceBetween,
                                                                            children: [
                                                                              Expanded(
                                                                                child: Text(
                                                                                  '₹ ${item.enquirable?.price ?? ''}',
                                                                                  style: FontFamilies.poppinsExtraBold.copyWith(
                                                                                    fontFamily: 'SF UI Display',
                                                                                    fontWeight: FontWeight.w600,
                                                                                    fontSize: 16.sp,
                                                                                    height: 21.89 / 15.44,
                                                                                    letterSpacing: -0.55,
                                                                                    color: Colors.black,
                                                                                  ),
                                                                                  overflow: TextOverflow.ellipsis,
                                                                                  maxLines: 1,
                                                                                ),
                                                                              ),
                                                                              Row(
                                                                                children: [
                                                                                  Text(
                                                                                    isExpanded ? "View Less" : "View More",
                                                                                    textAlign: TextAlign.center,
                                                                                    style: FontFamilies.poppinsExtraBold.copyWith(
                                                                                      fontWeight: FontWeight.w600,
                                                                                      fontSize: 13.15,
                                                                                      height: 5.71 / 13.15,
                                                                                      letterSpacing: 0,
                                                                                      color: const Color(0xFFFF3D00),
                                                                                    ),
                                                                                  ),
                                                                                  SizedBox(width: 5.w),
                                                                                  Icon(
                                                                                    isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                                                                    color: const Color(0xffFF3D00),
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        )
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    if (isExpanded)
                                                      Container(
                                                        width: 327,
                                                        margin: const EdgeInsets
                                                            .symmetric(
                                                            horizontal: 16),
                                                        padding:
                                                            const EdgeInsets
                                                                .all(16),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: Colors.white,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      16.43),
                                                          border: Border.all(
                                                              color: const Color(
                                                                  0xFFE8E8E8),
                                                              width: 0.82),
                                                          boxShadow: const [
                                                            BoxShadow(
                                                              color: Color(
                                                                  0xA9A9A940),
                                                              blurRadius: 3.29,
                                                              offset: Offset(
                                                                  0, 0.82),
                                                            ),
                                                          ],
                                                        ),
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Row(
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .spaceBetween,
                                                              children: [
                                                                Text.rich(
                                                                  TextSpan(
                                                                    children: [
                                                                      TextSpan(
                                                                        text:
                                                                            "Name  : ",
                                                                        style: FontFamilies
                                                                            .poppinsExtraBold
                                                                            .copyWith(
                                                                          fontSize:
                                                                              13.sp,
                                                                          fontWeight:
                                                                              FontWeight.w700,
                                                                          height:
                                                                              13.23 / 10.68,
                                                                          letterSpacing:
                                                                              0.0,
                                                                        ),
                                                                      ),
                                                                      TextSpan(
                                                                        text: item
                                                                            .name,
                                                                        style: FontFamilies
                                                                            .poppinsSemiBold
                                                                            .copyWith(
                                                                          fontSize:
                                                                              13.sp,
                                                                          fontWeight:
                                                                              FontWeight.w400,
                                                                          height:
                                                                              13.23 / 10.68,
                                                                          letterSpacing:
                                                                              0.0,
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                                GestureDetector(
                                                                  onTap:
                                                                      () async {
                                                                    final deleted = await deleteEnquiry(
                                                                        item.id
                                                                            .toString(),
                                                                        context,
                                                                        type: "Electronic Enquiry");

                                                                    if (deleted) {
                                                                      ref.invalidate(
                                                                          enquiryListUserelectronicProvider);
                                                                      ref.invalidate(
                                                                          enquiryListvendorelectronicProvider);
                                                                    }
                                                                  },
                                                                  child: Icon(
                                                                    Icons
                                                                        .delete,
                                                                    color:
                                                                        AppColors
                                                                            .red,
                                                                    size:
                                                                        20, // Optional: Set size to match IconButton default
                                                                  ),
                                                                )
                                                              ],
                                                            ),
                                                            SizedBox(
                                                                height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text:
                                                                        "Mobile number : ",
                                                                    style: FontFamilies
                                                                        .poppinsExtraBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item
                                                                        .mobileNumber,
                                                                    style: FontFamilies
                                                                        .poppinsSemiBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            SizedBox(
                                                                height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text:
                                                                        "E-mail Id :  ",
                                                                    style: FontFamilies
                                                                        .poppinsExtraBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item
                                                                        .email,
                                                                    style: FontFamilies
                                                                        .poppinsSemiBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            SizedBox(
                                                                height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text:
                                                                        "Whatsapp number :  ",
                                                                    style: FontFamilies
                                                                        .poppinsExtraBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item
                                                                        .whatsappNumber,
                                                                    style: FontFamilies
                                                                        .poppinsSemiBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            SizedBox(
                                                                height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text:
                                                                        "Message :  ",
                                                                    style: FontFamilies
                                                                        .poppinsExtraBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item
                                                                        .message,
                                                                    style: FontFamilies
                                                                        .poppinsSemiBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      )
                                                  ],
                                                ),
                                              );
                                            }),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                )
                              else if (selectedCategory == 1)
                                Consumer(
                                  builder: (context, ref, child) {
                                    final enquiryListAsync = ref.watch(
                                        enquiryListUserelectronicProvider(
                                            'electronic')); // Replace with your actual type parameter

                                    return enquiryListAsync.when(
                                      loading: () =>
                                          const EnquiryListSkeleton(),
                                      error: (error, stack) =>
                                          Center(child: Text('Error: $error')),
                                      data: (enquiryList) {
                                        return SingleChildScrollView(
                                          scrollDirection: Axis.vertical,
                                          child: Column(
                                            children: List.generate(
                                                enquiryList.length, (index) {
                                              final item = enquiryList[index];
                                              final isExpanded =
                                                  getEffectiveExpandedIndex(enquiryList) == index;

                                              return SizedBox(
                                                width: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.9,
                                                child: Column(
                                                  children: [
                                                    GestureDetector(
                                                      onTap: () {
                                                        Get.toNamed(
                                                          RouterConts
                                                              .electroicsdestails,
                                                          arguments: {
                                                            'actionslug': item
                                                                    .enquirable
                                                                    ?.actionslug ??
                                                                '',
                                                            'formtype':
                                                                'gelectronics',
                                                            'mobile': item
                                                                    .enquirable
                                                                    ?.mobileNumber ??
                                                                '',
                                                          },
                                                        );
                                                      },
                                                      child: Container(
                                                        margin: EdgeInsets
                                                            .symmetric(
                                                                vertical: 10.h,
                                                                horizontal:
                                                                    16.w),
                                                        decoration:
                                                            BoxDecoration(
                                                          color:
                                                              AppColors.white,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(11),
                                                          border: Border.all(
                                                              color: const Color(
                                                                  0xFFE8E8E8),
                                                              width: 1),
                                                          boxShadow: const [
                                                            BoxShadow(
                                                              color: Color(
                                                                  0x66AEAEAE),
                                                              offset:
                                                                  Offset(0, 2),
                                                              blurRadius: 4,
                                                            ),
                                                          ],
                                                        ),
                                                        child: Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(16.0),
                                                          child: Column(
                                                            children: [
                                                              Row(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  ClipRRect(
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                            10),
                                                                    child: item.enquirable?.imageUrl !=
                                                                                null &&
                                                                            item
                                                                                .enquirable!.imageUrl!.isNotEmpty
                                                                        ? Image
                                                                            .network(
                                                                            item.enquirable!.imageUrl!,
                                                                            width:
                                                                                85.w,
                                                                            height:
                                                                                80.h,
                                                                            fit:
                                                                                BoxFit.cover,
                                                                            errorBuilder: (context, error, stackTrace) =>
                                                                                Container(
                                                                                  width: 85.w,
                                                                                  height: 80.h,
                                                                                  color: Colors.grey[300],
                                                                                  child: const Icon(Icons.image_not_supported),
                                                                                ),
                                                                          )
                                                                        : Container(
                                                                            width:
                                                                                85.w,
                                                                            height:
                                                                                80.h,
                                                                            color:
                                                                                Colors.grey[300],
                                                                            child:
                                                                                Icon(Icons.image_not_supported),
                                                                          ),
                                                                  ),
                                                                  SizedBox(
                                                                      width:
                                                                          10.w),
                                                                  Expanded(
                                                                    child:
                                                                        Column(
                                                                      crossAxisAlignment:
                                                                          CrossAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        Text(
                                                                          item.enquirable?.title ?? 'N/A',
                                                                          style: FontFamilies
                                                                              .poppinsExtraBold
                                                                              .copyWith(
                                                                            fontSize:
                                                                                16.sp,
                                                                            fontWeight:
                                                                                FontWeight.w700,
                                                                            height:
                                                                                14.77 / 15.14,
                                                                            letterSpacing:
                                                                                0,
                                                                            color:
                                                                                Colors.black,
                                                                          ),
                                                                          overflow: TextOverflow.ellipsis,
                                                                          maxLines: 2,
                                                                        ),
                                                                        SizedBox(
                                                                            height:
                                                                                8.h),
                                                                        Builder(
                                                                          builder: (context) {
                                                                            final features = (item.enquirable?.features != null &&
                                                                                    item.enquirable!.features!.trim().isNotEmpty &&
                                                                                    item.enquirable!.features!.trim() != 'null')
                                                                                ? item.enquirable!.features!.trim()
                                                                                : '';
                                                                            final address = (item.enquirable?.address != null &&
                                                                                    item.enquirable!.address!.trim().isNotEmpty &&
                                                                                    item.enquirable!.address!.trim() != 'null')
                                                                                ? item.enquirable!.address!.trim()
                                                                                : '';
                                                                            final hasFeatures = features.isNotEmpty;
                                                                            final hasAddress = address.isNotEmpty;

                                                                            if (!hasFeatures && !hasAddress) {
                                                                              return const SizedBox.shrink();
                                                                            }

                                                                            return Row(
                                                                              children: [
                                                                                if (hasFeatures)
                                                                                  Expanded(
                                                                                    flex: hasAddress ? 2 : 1,
                                                                                    child: Text(
                                                                                      features,
                                                                                      style: FontFamilies.poppinsSemiBold.copyWith(
                                                                                        fontWeight: FontWeight.w400,
                                                                                        fontSize: 14.sp,
                                                                                        height: 14.96 / 13,
                                                                                        letterSpacing: 0,
                                                                                      ),
                                                                                      overflow: TextOverflow.ellipsis,
                                                                                      maxLines: 1,
                                                                                    ),
                                                                                  ),
                                                                                if (hasFeatures && hasAddress) SizedBox(width: 8.w),
                                                                                if (hasAddress)
                                                                                  Expanded(
                                                                                    flex: hasFeatures ? 3 : 1,
                                                                                    child: Text(
                                                                                      address,
                                                                                      style: FontFamilies.poppinsSemiBold.copyWith(
                                                                                        fontWeight: FontWeight.w500,
                                                                                        fontSize: 13.sp,
                                                                                        height: 15.9 / 9.54,
                                                                                        letterSpacing: -0.4,
                                                                                        color: Colors.black,
                                                                                      ),
                                                                                      overflow: TextOverflow.ellipsis,
                                                                                      maxLines: 1,
                                                                                    ),
                                                                                  ),
                                                                              ],
                                                                            );
                                                                          },
                                                                        ),
                                                                        SizedBox(
                                                                            height:
                                                                                8.h),
                                                                        GestureDetector(
                                                                          onTap:
                                                                              () {
                                                                            setState(() {
                                                                              autoExpandFirst = false;
                                                                              targetEnquiryId = null;
                                                                              if (isExpanded) {
                                                                                expandedIndex = -1;
                                                                              } else {
                                                                                expandedIndex = index;
                                                                              }
                                                                            });
                                                                          },
                                                                          child:
                                                                              Row(
                                                                            mainAxisAlignment:
                                                                                MainAxisAlignment.spaceBetween,
                                                                            children: [
                                                                              Expanded(
                                                                                child: Text(
                                                                                  '₹ ${item.enquirable?.price ?? ''}',
                                                                                  style: FontFamilies.poppinsExtraBold.copyWith(
                                                                                    fontFamily: 'SF UI Display',
                                                                                    fontWeight: FontWeight.w600,
                                                                                    fontSize: 16.sp,
                                                                                    height: 21.89 / 15.44,
                                                                                    letterSpacing: -0.55,
                                                                                    color: Colors.black,
                                                                                  ),
                                                                                  overflow: TextOverflow.ellipsis,
                                                                                  maxLines: 1,
                                                                                ),
                                                                              ),
                                                                              Row(
                                                                                children: [
                                                                                  Text(
                                                                                    isExpanded ? "View Less" : "View More",
                                                                                    textAlign: TextAlign.center,
                                                                                    style: FontFamilies.poppinsExtraBold.copyWith(
                                                                                      fontWeight: FontWeight.w600,
                                                                                      fontSize: 13.15,
                                                                                      height: 5.71 / 13.15,
                                                                                      letterSpacing: 0,
                                                                                      color: const Color(0xFFFF3D00),
                                                                                    ),
                                                                                  ),
                                                                                  SizedBox(width: 5.w),
                                                                                  Icon(
                                                                                    isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                                                                    color: const Color(0xffFF3D00),
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        )
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    if (isExpanded)
                                                      Container(
                                                        width: 327,
                                                        margin: const EdgeInsets
                                                            .symmetric(
                                                            horizontal: 16),
                                                        padding:
                                                            const EdgeInsets
                                                                .all(16),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: Colors.white,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      16.43),
                                                          border: Border.all(
                                                              color: const Color(
                                                                  0xFFE8E8E8),
                                                              width: 0.82),
                                                          boxShadow: const [
                                                            BoxShadow(
                                                              color: Color(
                                                                  0xA9A9A940),
                                                              blurRadius: 3.29,
                                                              offset: Offset(
                                                                  0, 0.82),
                                                            ),
                                                          ],
                                                        ),
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Row(
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .spaceBetween,
                                                              children: [
                                                                Text.rich(
                                                                  TextSpan(
                                                                    children: [
                                                                      TextSpan(
                                                                        text:
                                                                            "Name  : ",
                                                                        style: FontFamilies
                                                                            .poppinsExtraBold
                                                                            .copyWith(
                                                                          fontSize:
                                                                              13.sp,
                                                                          fontWeight:
                                                                              FontWeight.w700,
                                                                          height:
                                                                              13.23 / 10.68,
                                                                          letterSpacing:
                                                                              0.0,
                                                                        ),
                                                                      ),
                                                                      TextSpan(
                                                                        text: item
                                                                            .name,
                                                                        style: FontFamilies
                                                                            .poppinsSemiBold
                                                                            .copyWith(
                                                                          fontSize:
                                                                              13.sp,
                                                                          fontWeight:
                                                                              FontWeight.w400,
                                                                          height:
                                                                              13.23 / 10.68,
                                                                          letterSpacing:
                                                                              0.0,
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                                GestureDetector(
                                                                  onTap:
                                                                      () async {
                                                                    final deleted = await deleteEnquiry(
                                                                        item.id
                                                                            .toString(),
                                                                        context,
                                                                        type: "Electronic Enquiry");

                                                                    if (deleted) {
                                                                      ref.invalidate(
                                                                          enquiryListUserelectronicProvider);
                                                                      ref.invalidate(
                                                                          enquiryListvendorelectronicProvider);
                                                                    }
                                                                  },
                                                                  child: Icon(
                                                                    Icons
                                                                        .delete,
                                                                    color:
                                                                        AppColors
                                                                            .red,
                                                                    size:
                                                                        20, // Optional: Set size to match IconButton default
                                                                  ),
                                                                )
                                                              ],
                                                            ),
                                                            SizedBox(
                                                                height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text:
                                                                        "Mobile number : ",
                                                                    style: FontFamilies
                                                                        .poppinsExtraBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item
                                                                        .mobileNumber,
                                                                    style: FontFamilies
                                                                        .poppinsSemiBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            SizedBox(
                                                                height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text:
                                                                        "E-mail Id :  ",
                                                                    style: FontFamilies
                                                                        .poppinsExtraBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item
                                                                        .email,
                                                                    style: FontFamilies
                                                                        .poppinsSemiBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            SizedBox(
                                                                height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text:
                                                                        "Whatsapp number :  ",
                                                                    style: FontFamilies
                                                                        .poppinsExtraBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item
                                                                        .whatsappNumber,
                                                                    style: FontFamilies
                                                                        .poppinsSemiBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            SizedBox(
                                                                height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text:
                                                                        "Message :  ",
                                                                    style: FontFamilies
                                                                        .poppinsExtraBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item
                                                                        .message,
                                                                    style: FontFamilies
                                                                        .poppinsSemiBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      )
                                                  ],
                                                ),
                                              );
                                            }),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                )
                            ],
                          ),
                        ),
                      ],
                      if (selectedtab == 2) ...[
                        // Car tab content
                        _buildSubCategoryPills(),
                        SizedBox(height: 16.h),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              if (selectedCategory == 0)
                                Consumer(
                                  builder: (context, ref, child) {
                                    final enquiryListAsync = ref.watch(
                                      enquiryListvendorcarProvider('car'),
                                    );

                                    return enquiryListAsync.when(
                                      loading: () =>
                                          const EnquiryListSkeleton(),
                                      error: (error, stack) =>
                                          Center(child: Text('Error: $error')),
                                      data: (enquiryList) {
                                        return SingleChildScrollView(
                                          scrollDirection: Axis.vertical,
                                          child: Column(
                                            children: List.generate(
                                                enquiryList.length, (index) {
                                              final item = enquiryList[index];
                                              final isExpanded =
                                                  getEffectiveExpandedIndex(enquiryList) == index;

                                              return SizedBox(
                                                width: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.9,
                                                child: Column(
                                                  children: [
                                                    GestureDetector(
                                                      onTap: () {
                                                        Get.toNamed(
                                                          RouterConts
                                                              .cardestails,
                                                          arguments: {
                                                            'actionslug': item
                                                                    .enquirable!
                                                                    .actionslug ??
                                                                '',
                                                            'formtype': 'gcar',
                                                            'mobile': item
                                                                    .enquirable!
                                                                    .mobileNumber ??
                                                                '',
                                                          },
                                                        );
                                                      },
                                                      child: Container(
                                                        margin: EdgeInsets
                                                            .symmetric(
                                                          vertical: 10.h,
                                                          horizontal: 16.w,
                                                        ),
                                                        decoration:
                                                            BoxDecoration(
                                                          color:
                                                              AppColors.white,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(11),
                                                          border: Border.all(
                                                            color: const Color(
                                                                0xFFE8E8E8),
                                                            width: 1,
                                                          ),
                                                          boxShadow: const [
                                                            BoxShadow(
                                                              color: Color(
                                                                  0x66AEAEAE),
                                                              offset:
                                                                  Offset(0, 2),
                                                              blurRadius: 4,
                                                            ),
                                                          ],
                                                        ),
                                                        child: Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(16.0),
                                                          child: Column(
                                                            children: [
                                                              Row(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  ClipRRect(
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                            10),
                                                                    child: item.enquirable?.imageUrl !=
                                                                                null &&
                                                                            item
                                                                                .enquirable!.imageUrl!.isNotEmpty
                                                                        ? Image
                                                                            .network(
                                                                            item.enquirable!.imageUrl!,
                                                                            width:
                                                                                85.w,
                                                                            height:
                                                                                80.h,
                                                                            fit:
                                                                                BoxFit.cover,
                                                                            errorBuilder: (context, error, stackTrace) =>
                                                                                Icon(Icons.image_not_supported),
                                                                          )
                                                                        : Container(
                                                                            width:
                                                                                85.w,
                                                                            height:
                                                                                80.h,
                                                                            color:
                                                                                Colors.grey[300],
                                                                            child:
                                                                                Icon(Icons.image_not_supported),
                                                                          ),
                                                                  ),
                                                                  SizedBox(
                                                                      width:
                                                                          10.w),
                                                                  Expanded(
                                                                    child:
                                                                        Column(
                                                                      crossAxisAlignment:
                                                                          CrossAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        Text(
                                                                          item.enquirable!
                                                                              .title
                                                                              .toString(),
                                                                          style: FontFamilies
                                                                              .poppinsExtraBold
                                                                              .copyWith(
                                                                            fontSize:
                                                                                16.sp,
                                                                            fontWeight:
                                                                                FontWeight.w700,
                                                                            height:
                                                                                14.77 / 15.14,
                                                                            letterSpacing:
                                                                                0,
                                                                            color:
                                                                                Colors.black,
                                                                          ),
                                                                          overflow:
                                                                              TextOverflow.ellipsis,
                                                                          maxLines:
                                                                              2,
                                                                        ),
                                                                        SizedBox(
                                                                            height:
                                                                                12.h),
                                                                        Row(
                                                                          children: [
                                                                            Expanded(
                                                                              flex: 2,
                                                                              child: Text(
                                                                                "${item.enquirable!.year}",
                                                                                style: FontFamilies.poppinsSemiBold.copyWith(
                                                                                  fontWeight: FontWeight.w400,
                                                                                  fontSize: 15.sp,
                                                                                  height: 14.96 / 13,
                                                                                  letterSpacing: 0,
                                                                                ),
                                                                                overflow: TextOverflow.ellipsis,
                                                                                maxLines: 1,
                                                                              ),
                                                                            ),
                                                                            SizedBox(width: 8.w),
                                                                            Expanded(
                                                                              flex: 3,
                                                                              child: Text(
                                                                                item.enquirable!.address,
                                                                                style: FontFamilies.poppinsSemiBold.copyWith(
                                                                                  fontWeight: FontWeight.w500,
                                                                                  fontSize: 13.sp,
                                                                                  height: 15.9 / 9.54,
                                                                                  letterSpacing: -0.4,
                                                                                  color: Colors.black,
                                                                                ),
                                                                                overflow: TextOverflow.ellipsis,
                                                                                maxLines: 1,
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                        SizedBox(
                                                                            height:
                                                                                12.h),
                                                                        GestureDetector(
                                                                          onTap:
                                                                              () {
                                                                            setState(() {
                                                                              autoExpandFirst = false;
                                                                              targetEnquiryId = null;
                                                                              if (isExpanded) {
                                                                                expandedIndex = -1;
                                                                              } else {
                                                                                expandedIndex = index;
                                                                              }
                                                                            });
                                                                          },
                                                                          child:
                                                                              Row(
                                                                            mainAxisAlignment:
                                                                                MainAxisAlignment.spaceBetween,
                                                                            children: [
                                                                              Expanded(
                                                                                child: Text(
                                                                                  '₹ ${item.enquirable!.price.toString()}',
                                                                                  style: FontFamilies.poppinsExtraBold.copyWith(
                                                                                    fontFamily: 'SF UI Display',
                                                                                    fontWeight: FontWeight.w600,
                                                                                    fontSize: 16.sp,
                                                                                    height: 21.89 / 15.44,
                                                                                    letterSpacing: -0.55,
                                                                                    color: Colors.black,
                                                                                  ),
                                                                                  overflow: TextOverflow.ellipsis,
                                                                                  maxLines: 1,
                                                                                ),
                                                                              ),
                                                                              Row(
                                                                                children: [
                                                                                  Text(
                                                                                    isExpanded ? "View Less" : "View More",
                                                                                    style: FontFamilies.poppinsExtraBold.copyWith(
                                                                                      fontWeight: FontWeight.w600,
                                                                                      fontSize: 13.15,
                                                                                      height: 5.71 / 13.15,
                                                                                      letterSpacing: 0,
                                                                                      color: const Color(0xFFFF3D00),
                                                                                    ),
                                                                                  ),
                                                                                  SizedBox(width: 5.w),
                                                                                  Icon(
                                                                                    isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                                                                    color: const Color(0xffFF3D00),
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        )
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    if (isExpanded)
                                                      Container(
                                                        width: 327,
                                                        margin: const EdgeInsets
                                                            .symmetric(
                                                            horizontal: 16),
                                                        padding:
                                                            const EdgeInsets
                                                                .all(16),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: Colors.white,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      16.43),
                                                          border: Border.all(
                                                            color: const Color(
                                                                0xFFE8E8E8),
                                                            width: 0.82,
                                                          ),
                                                          boxShadow: const [
                                                            BoxShadow(
                                                              color: Color(
                                                                  0xA9A9A940),
                                                              blurRadius: 3.29,
                                                              offset: Offset(
                                                                  0, 0.82),
                                                            ),
                                                          ],
                                                        ),
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Row(
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .spaceBetween,
                                                              children: [
                                                                Expanded(
                                                                  child:
                                                                      Text.rich(
                                                                    TextSpan(
                                                                      children: [
                                                                        TextSpan(
                                                                          text:
                                                                              "Name  : ",
                                                                          style: FontFamilies
                                                                              .poppinsExtraBold
                                                                              .copyWith(
                                                                            fontSize:
                                                                                13.sp,
                                                                            fontWeight:
                                                                                FontWeight.w700,
                                                                            height:
                                                                                13.23 / 10.68,
                                                                            letterSpacing:
                                                                                0.0,
                                                                          ),
                                                                        ),
                                                                        TextSpan(
                                                                          text:
                                                                              item.name,
                                                                          style: FontFamilies
                                                                              .poppinsSemiBold
                                                                              .copyWith(
                                                                            fontSize:
                                                                                13.sp,
                                                                            fontWeight:
                                                                                FontWeight.w400,
                                                                            height:
                                                                                13.23 / 10.68,
                                                                            letterSpacing:
                                                                                0.0,
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    overflow:
                                                                        TextOverflow
                                                                            .ellipsis,
                                                                    maxLines: 1,
                                                                  ),
                                                                ),
                                                                GestureDetector(
                                                                  onTap:
                                                                      () async {
                                                                    final deleted = await deleteEnquiry(
                                                                      item.id
                                                                          .toString(),
                                                                      context,
                                                                      type: "Car Enquiry",
                                                                    );
                                                                    if (deleted) {
                                                                      ref.invalidate(
                                                                          enquiryListUsercarProvider);
                                                                      ref.invalidate(
                                                                          enquiryListvendorcarProvider);
                                                                    }
                                                                  },
                                                                  child:
                                                                      Padding(
                                                                    padding: const EdgeInsets
                                                                        .all(
                                                                        8.0), // Optional: similar feel to IconButton
                                                                    child: Icon(
                                                                      Icons
                                                                          .delete,
                                                                      color: AppColors
                                                                          .red,
                                                                      size: 20,
                                                                    ),
                                                                  ),
                                                                )
                                                              ],
                                                            ),
                                                            SizedBox(
                                                                height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text:
                                                                        "Mobile number : ",
                                                                    style: FontFamilies
                                                                        .poppinsExtraBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item
                                                                        .mobileNumber,
                                                                    style: FontFamilies
                                                                        .poppinsSemiBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              maxLines: 1,
                                                            ),
                                                            SizedBox(
                                                                height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text:
                                                                        "E-mail Id :  ",
                                                                    style: FontFamilies
                                                                        .poppinsExtraBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item
                                                                        .email,
                                                                    style: FontFamilies
                                                                        .poppinsSemiBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              maxLines: 1,
                                                            ),
                                                            SizedBox(
                                                                height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text:
                                                                        "Whatsapp number :  ",
                                                                    style: FontFamilies
                                                                        .poppinsExtraBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item
                                                                        .whatsappNumber,
                                                                    style: FontFamilies
                                                                        .poppinsSemiBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              maxLines: 1,
                                                            ),
                                                            SizedBox(
                                                                height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text:
                                                                        "Message :  ",
                                                                    style: FontFamilies
                                                                        .poppinsExtraBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item
                                                                        .message,
                                                                    style: FontFamilies
                                                                        .poppinsSemiBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      )
                                                  ],
                                                ),
                                              );
                                            }),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                )
                              else if (selectedCategory == 1)
                                Consumer(
                                  builder: (context, ref, child) {
                                    final enquiryListAsync = ref.watch(
                                      enquiryListUsercarProvider('car'),
                                    );

                                    return enquiryListAsync.when(
                                      loading: () =>
                                          const EnquiryListSkeleton(),
                                      error: (error, stack) =>
                                          Center(child: Text('Error: $error')),
                                      data: (enquiryList) {
                                        return SingleChildScrollView(
                                          scrollDirection: Axis.vertical,
                                          child: Column(
                                            children: List.generate(
                                                enquiryList.length, (index) {
                                              final item = enquiryList[index];
                                              final isExpanded =
                                                  getEffectiveExpandedIndex(enquiryList) == index;

                                              return SizedBox(
                                                width: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.9,
                                                child: Column(
                                                  children: [
                                                    GestureDetector(
                                                      onTap: () {
                                                        Get.toNamed(
                                                          RouterConts
                                                              .cardestails,
                                                          arguments: {
                                                            'actionslug': item
                                                                    .enquirable!
                                                                    .actionslug ??
                                                                '',
                                                            'formtype': 'gcar',
                                                            'mobile': item
                                                                    .enquirable!
                                                                    .mobileNumber ??
                                                                '',
                                                          },
                                                        );
                                                      },
                                                      child: Container(
                                                        margin: EdgeInsets
                                                            .symmetric(
                                                          vertical: 10.h,
                                                          horizontal: 16.w,
                                                        ),
                                                        decoration:
                                                            BoxDecoration(
                                                          color:
                                                              AppColors.white,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(11),
                                                          border: Border.all(
                                                            color: const Color(
                                                                0xFFE8E8E8),
                                                            width: 1,
                                                          ),
                                                          boxShadow: const [
                                                            BoxShadow(
                                                              color: Color(
                                                                  0x66AEAEAE),
                                                              offset:
                                                                  Offset(0, 2),
                                                              blurRadius: 4,
                                                            ),
                                                          ],
                                                        ),
                                                        child: Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(16.0),
                                                          child: Column(
                                                            children: [
                                                              Row(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  ClipRRect(
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                            10),
                                                                    child: item.enquirable?.imageUrl !=
                                                                                null &&
                                                                            item
                                                                                .enquirable!.imageUrl!.isNotEmpty
                                                                        ? Image
                                                                            .network(
                                                                            item.enquirable!.imageUrl!,
                                                                            width:
                                                                                85.w,
                                                                            height:
                                                                                80.h,
                                                                            fit:
                                                                                BoxFit.cover,
                                                                            errorBuilder: (context, error, stackTrace) =>
                                                                                Icon(Icons.image_not_supported),
                                                                          )
                                                                        : Container(
                                                                            width:
                                                                                85.w,
                                                                            height:
                                                                                80.h,
                                                                            color:
                                                                                Colors.grey[300],
                                                                            child:
                                                                                Icon(Icons.image_not_supported),
                                                                          ),
                                                                  ),
                                                                  SizedBox(
                                                                      width:
                                                                          10.w),
                                                                  Expanded(
                                                                    child:
                                                                        Column(
                                                                      crossAxisAlignment:
                                                                          CrossAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        Text(
                                                                          item.enquirable!
                                                                              .title
                                                                              .toString(),
                                                                          style: FontFamilies
                                                                              .poppinsExtraBold
                                                                              .copyWith(
                                                                            fontSize:
                                                                                16.sp,
                                                                            fontWeight:
                                                                                FontWeight.w700,
                                                                            height:
                                                                                14.77 / 15.14,
                                                                            letterSpacing:
                                                                                0,
                                                                            color:
                                                                                Colors.black,
                                                                          ),
                                                                          overflow:
                                                                              TextOverflow.ellipsis,
                                                                          maxLines:
                                                                              2,
                                                                        ),
                                                                        SizedBox(
                                                                            height:
                                                                                12.h),
                                                                        Row(
                                                                          children: [
                                                                            Expanded(
                                                                              flex: 2,
                                                                              child: Text(
                                                                                "${item.enquirable!.year}",
                                                                                style: FontFamilies.poppinsSemiBold.copyWith(
                                                                                  fontWeight: FontWeight.w400,
                                                                                  fontSize: 15.sp,
                                                                                  height: 14.96 / 13,
                                                                                  letterSpacing: 0,
                                                                                ),
                                                                                overflow: TextOverflow.ellipsis,
                                                                                maxLines: 1,
                                                                              ),
                                                                            ),
                                                                            SizedBox(width: 8.w),
                                                                            Expanded(
                                                                              flex: 3,
                                                                              child: Text(
                                                                                item.enquirable!.address,
                                                                                style: FontFamilies.poppinsSemiBold.copyWith(
                                                                                  fontWeight: FontWeight.w500,
                                                                                  fontSize: 13.sp,
                                                                                  height: 15.9 / 9.54,
                                                                                  letterSpacing: -0.4,
                                                                                  color: Colors.black,
                                                                                ),
                                                                                overflow: TextOverflow.ellipsis,
                                                                                maxLines: 1,
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                        SizedBox(
                                                                            height:
                                                                                12.h),
                                                                        GestureDetector(
                                                                          onTap:
                                                                              () {
                                                                            setState(() {
                                                                              autoExpandFirst = false;
                                                                              targetEnquiryId = null;
                                                                              if (isExpanded) {
                                                                                expandedIndex = -1;
                                                                              } else {
                                                                                expandedIndex = index;
                                                                              }
                                                                            });
                                                                          },
                                                                          child:
                                                                              Row(
                                                                            mainAxisAlignment:
                                                                                MainAxisAlignment.spaceBetween,
                                                                            children: [
                                                                              Expanded(
                                                                                child: Text(
                                                                                  '₹ ${item.enquirable!.price.toString()}',
                                                                                  style: FontFamilies.poppinsExtraBold.copyWith(
                                                                                    fontFamily: 'SF UI Display',
                                                                                    fontWeight: FontWeight.w600,
                                                                                    fontSize: 16.sp,
                                                                                    height: 21.89 / 15.44,
                                                                                    letterSpacing: -0.55,
                                                                                    color: Colors.black,
                                                                                  ),
                                                                                  overflow: TextOverflow.ellipsis,
                                                                                  maxLines: 1,
                                                                                ),
                                                                              ),
                                                                              Row(
                                                                                children: [
                                                                                  Text(
                                                                                    isExpanded ? "View Less" : "View More",
                                                                                    style: FontFamilies.poppinsExtraBold.copyWith(
                                                                                      fontWeight: FontWeight.w600,
                                                                                      fontSize: 13.15,
                                                                                      height: 5.71 / 13.15,
                                                                                      letterSpacing: 0,
                                                                                      color: const Color(0xFFFF3D00),
                                                                                    ),
                                                                                  ),
                                                                                  SizedBox(width: 5.w),
                                                                                  Icon(
                                                                                    isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                                                                    color: const Color(0xffFF3D00),
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        )
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    if (isExpanded)
                                                      Container(
                                                        width: 327,
                                                        margin: const EdgeInsets
                                                            .symmetric(
                                                            horizontal: 16),
                                                        padding:
                                                            const EdgeInsets
                                                                .all(16),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: Colors.white,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      16.43),
                                                          border: Border.all(
                                                            color: const Color(
                                                                0xFFE8E8E8),
                                                            width: 0.82,
                                                          ),
                                                          boxShadow: const [
                                                            BoxShadow(
                                                              color: Color(
                                                                  0xA9A9A940),
                                                              blurRadius: 3.29,
                                                              offset: Offset(
                                                                  0, 0.82),
                                                            ),
                                                          ],
                                                        ),
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Row(
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .spaceBetween,
                                                              children: [
                                                                Expanded(
                                                                  child:
                                                                      Text.rich(
                                                                    TextSpan(
                                                                      children: [
                                                                        TextSpan(
                                                                          text:
                                                                              "Name  : ",
                                                                          style: FontFamilies
                                                                              .poppinsExtraBold
                                                                              .copyWith(
                                                                            fontSize:
                                                                                13.sp,
                                                                            fontWeight:
                                                                                FontWeight.w700,
                                                                            height:
                                                                                13.23 / 10.68,
                                                                            letterSpacing:
                                                                                0.0,
                                                                          ),
                                                                        ),
                                                                        TextSpan(
                                                                          text:
                                                                              item.name,
                                                                          style: FontFamilies
                                                                              .poppinsSemiBold
                                                                              .copyWith(
                                                                            fontSize:
                                                                                13.sp,
                                                                            fontWeight:
                                                                                FontWeight.w400,
                                                                            height:
                                                                                13.23 / 10.68,
                                                                            letterSpacing:
                                                                                0.0,
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    overflow:
                                                                        TextOverflow
                                                                            .ellipsis,
                                                                    maxLines: 1,
                                                                  ),
                                                                ),
                                                                GestureDetector(
                                                                  onTap:
                                                                      () async {
                                                                    final deleted = await deleteEnquiry(
                                                                      item.id
                                                                          .toString(),
                                                                      context,
                                                                      type: "Car Enquiry",
                                                                    );
                                                                    if (deleted) {
                                                                      ref.invalidate(
                                                                          enquiryListUsercarProvider);
                                                                      ref.invalidate(
                                                                          enquiryListvendorcarProvider);
                                                                    }
                                                                  },
                                                                  child:
                                                                      Padding(
                                                                    padding: const EdgeInsets
                                                                        .all(
                                                                        8.0), // Optional: similar feel to IconButton
                                                                    child: Icon(
                                                                      Icons
                                                                          .delete,
                                                                      color: AppColors
                                                                          .red,
                                                                      size: 20,
                                                                    ),
                                                                  ),
                                                                )
                                                              ],
                                                            ),
                                                            SizedBox(
                                                                height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text:
                                                                        "Mobile number : ",
                                                                    style: FontFamilies
                                                                        .poppinsExtraBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item
                                                                        .mobileNumber,
                                                                    style: FontFamilies
                                                                        .poppinsSemiBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              maxLines: 1,
                                                            ),
                                                            SizedBox(
                                                                height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text:
                                                                        "E-mail Id :  ",
                                                                    style: FontFamilies
                                                                        .poppinsExtraBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item
                                                                        .email,
                                                                    style: FontFamilies
                                                                        .poppinsSemiBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              maxLines: 1,
                                                            ),
                                                            SizedBox(
                                                                height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text:
                                                                        "Whatsapp number :  ",
                                                                    style: FontFamilies
                                                                        .poppinsExtraBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item
                                                                        .whatsappNumber,
                                                                    style: FontFamilies
                                                                        .poppinsSemiBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              maxLines: 1,
                                                            ),
                                                            SizedBox(
                                                                height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text:
                                                                        "Message :  ",
                                                                    style: FontFamilies
                                                                        .poppinsExtraBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item
                                                                        .message,
                                                                    style: FontFamilies
                                                                        .poppinsSemiBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      )
                                                  ],
                                                ),
                                              );
                                            }),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                )
                            ],
                          ),
                        ),
                      ],
                      if (selectedtab == 3) ...[
                        // Bike tab content
                        _buildSubCategoryPills(),
                        SizedBox(height: 16.h),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              if (selectedCategory == 0)
                                Consumer(
                                  builder: (context, ref, child) {
                                    final enquiryListAsync = ref.watch(
                                      enquiryListvendorbikeProvider('bike'),
                                    );

                                    return enquiryListAsync.when(
                                      loading: () =>
                                          const EnquiryListSkeleton(),
                                      error: (error, stack) =>
                                          Center(child: Text('Error: $error')),
                                      data: (enquiryList) {
                                        return SingleChildScrollView(
                                          scrollDirection: Axis.vertical,
                                          child: Column(
                                            children: List.generate(
                                                enquiryList.length, (index) {
                                              final item = enquiryList[index];
                                              final isExpanded =
                                                  getEffectiveExpandedIndex(enquiryList) == index;

                                              return SizedBox(
                                                width: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.9,
                                                child: Column(
                                                  children: [
                                                    GestureDetector(
                                                      onTap: () {
                                                        Get.toNamed(
                                                          RouterConts
                                                              .bikedestails,
                                                          arguments: {
                                                            'actionslug': item
                                                                    .enquirable
                                                                    ?.actionslug ??
                                                                '',
                                                            'formtype': 'gbike',
                                                            'mobile': item
                                                                    .enquirable
                                                                    ?.mobileNumber ??
                                                                '',
                                                          },
                                                        );
                                                      },
                                                      child: Container(
                                                        margin: EdgeInsets
                                                            .symmetric(
                                                          vertical: 10.h,
                                                          horizontal: 16.w,
                                                        ),
                                                        decoration:
                                                            BoxDecoration(
                                                          color:
                                                              AppColors.white,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(11),
                                                          border: Border.all(
                                                            color: const Color(
                                                                0xFFE8E8E8),
                                                            width: 1,
                                                          ),
                                                          boxShadow: const [
                                                            BoxShadow(
                                                              color: Color(
                                                                  0x66AEAEAE),
                                                              offset:
                                                                  Offset(0, 2),
                                                              blurRadius: 4,
                                                            ),
                                                          ],
                                                        ),
                                                        child: Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(16.0),
                                                          child: Column(
                                                            children: [
                                                              Row(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  ClipRRect(
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                            10),
                                                                    child: item.enquirable?.imageUrl !=
                                                                                null &&
                                                                            item
                                                                                .enquirable!.imageUrl!.isNotEmpty
                                                                        ? Image
                                                                            .network(
                                                                            item.enquirable!.imageUrl!,
                                                                            width:
                                                                                85.w,
                                                                            height:
                                                                                80.h,
                                                                            fit:
                                                                                BoxFit.cover,
                                                                            errorBuilder: (context, error, stackTrace) =>
                                                                                Icon(Icons.image_not_supported),
                                                                          )
                                                                        : Container(
                                                                            width:
                                                                                85.w,
                                                                            height:
                                                                                80.h,
                                                                            color:
                                                                                Colors.grey[300],
                                                                            child:
                                                                                Icon(Icons.image_not_supported),
                                                                          ),
                                                                  ),
                                                                  SizedBox(
                                                                      width:
                                                                          10.w),
                                                                  Expanded(
                                                                    child:
                                                                        Column(
                                                                      crossAxisAlignment:
                                                                          CrossAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        Text(
                                                                          item.enquirable
                                                                              .title
                                                                              .toString(),
                                                                          style: FontFamilies
                                                                              .poppinsExtraBold
                                                                              .copyWith(
                                                                            fontSize:
                                                                                16.sp,
                                                                            fontWeight:
                                                                                FontWeight.w700,
                                                                            height:
                                                                                14.77 / 15.14,
                                                                            letterSpacing:
                                                                                0,
                                                                            color:
                                                                                Colors.black,
                                                                          ),
                                                                          overflow:
                                                                              TextOverflow.ellipsis,
                                                                          maxLines:
                                                                              2,
                                                                        ),
                                                                        SizedBox(
                                                                            height:
                                                                                12.h),
                                                                        Row(
                                                                          children: [
                                                                            Expanded(
                                                                              flex: 2,
                                                                              child: Text(
                                                                                "${item.enquirable.year}",
                                                                                style: FontFamilies.poppinsSemiBold.copyWith(
                                                                                  fontWeight: FontWeight.w400,
                                                                                  fontSize: 15.sp,
                                                                                  height: 14.96 / 13,
                                                                                  letterSpacing: 0,
                                                                                ),
                                                                                overflow: TextOverflow.ellipsis,
                                                                                maxLines: 1,
                                                                              ),
                                                                            ),
                                                                            SizedBox(width: 8.w),
                                                                            Expanded(
                                                                              flex: 3,
                                                                              child: Text(
                                                                                item.enquirable.address,
                                                                                style: FontFamilies.poppinsSemiBold.copyWith(
                                                                                  fontWeight: FontWeight.w500,
                                                                                  fontSize: 13.sp,
                                                                                  height: 15.9 / 9.54,
                                                                                  letterSpacing: -0.4,
                                                                                  color: Colors.black,
                                                                                ),
                                                                                overflow: TextOverflow.ellipsis,
                                                                                maxLines: 1,
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                        SizedBox(
                                                                            height:
                                                                                12.h),
                                                                        GestureDetector(
                                                                          onTap:
                                                                              () {
                                                                            setState(() {
                                                                              autoExpandFirst = false;
                                                                              targetEnquiryId = null;
                                                                              if (isExpanded) {
                                                                                expandedIndex = -1;
                                                                              } else {
                                                                                expandedIndex = index;
                                                                              }
                                                                            });
                                                                          },
                                                                          child:
                                                                              Row(
                                                                            mainAxisAlignment:
                                                                                MainAxisAlignment.spaceBetween,
                                                                            children: [
                                                                              Expanded(
                                                                                child: Text(
                                                                                  '₹ ${item.enquirable.price.toString()}',
                                                                                  style: FontFamilies.poppinsExtraBold.copyWith(
                                                                                    fontFamily: 'SF UI Display',
                                                                                    fontWeight: FontWeight.w600,
                                                                                    fontSize: 16.sp,
                                                                                    height: 21.89 / 15.44,
                                                                                    letterSpacing: -0.55,
                                                                                    color: Colors.black,
                                                                                  ),
                                                                                  overflow: TextOverflow.ellipsis,
                                                                                  maxLines: 1,
                                                                                ),
                                                                              ),
                                                                              Row(
                                                                                children: [
                                                                                  Text(
                                                                                    isExpanded ? "View Less" : "View More",
                                                                                    style: FontFamilies.poppinsExtraBold.copyWith(
                                                                                      fontWeight: FontWeight.w600,
                                                                                      fontSize: 13.15,
                                                                                      height: 5.71 / 13.15,
                                                                                      letterSpacing: 0,
                                                                                      color: const Color(0xFFFF3D00),
                                                                                    ),
                                                                                  ),
                                                                                  SizedBox(width: 5.w),
                                                                                  Icon(
                                                                                    isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                                                                    color: const Color(0xffFF3D00),
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        )
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    if (isExpanded)
                                                      Container(
                                                        width: 327,
                                                        margin: const EdgeInsets
                                                            .symmetric(
                                                            horizontal: 16),
                                                        padding:
                                                            const EdgeInsets
                                                                .all(16),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: Colors.white,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      16.43),
                                                          border: Border.all(
                                                            color: const Color(
                                                                0xFFE8E8E8),
                                                            width: 0.82,
                                                          ),
                                                          boxShadow: const [
                                                            BoxShadow(
                                                              color: Color(
                                                                  0xA9A9A940),
                                                              blurRadius: 3.29,
                                                              offset: Offset(
                                                                  0, 0.82),
                                                            ),
                                                          ],
                                                        ),
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Row(
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .spaceBetween,
                                                              children: [
                                                                Expanded(
                                                                  child:
                                                                      Text.rich(
                                                                    TextSpan(
                                                                      children: [
                                                                        TextSpan(
                                                                          text:
                                                                              "Name  : ",
                                                                          style: FontFamilies
                                                                              .poppinsExtraBold
                                                                              .copyWith(
                                                                            fontSize:
                                                                                13.sp,
                                                                            fontWeight:
                                                                                FontWeight.w700,
                                                                            height:
                                                                                13.23 / 10.68,
                                                                            letterSpacing:
                                                                                0.0,
                                                                          ),
                                                                        ),
                                                                        TextSpan(
                                                                          text:
                                                                              item.name,
                                                                          style: FontFamilies
                                                                              .poppinsSemiBold
                                                                              .copyWith(
                                                                            fontSize:
                                                                                13.sp,
                                                                            fontWeight:
                                                                                FontWeight.w400,
                                                                            height:
                                                                                13.23 / 10.68,
                                                                            letterSpacing:
                                                                                0.0,
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    overflow:
                                                                        TextOverflow
                                                                            .ellipsis,
                                                                    maxLines: 1,
                                                                  ),
                                                                ),
                                                                GestureDetector(
                                                                  onTap:
                                                                      () async {
                                                                    final deleted = await deleteEnquiry(
                                                                      item.id
                                                                          .toString(),
                                                                      context,
                                                                      type: "Bike Enquiry",
                                                                    );
                                                                    if (deleted) {
                                                                      ref.invalidate(
                                                                          enquiryListUserbikeProvider);
                                                                      ref.invalidate(
                                                                          enquiryListvendorbikeProvider);
                                                                    }
                                                                  },
                                                                  child:
                                                                      Padding(
                                                                    padding: const EdgeInsets
                                                                        .all(
                                                                        8.0), // Adds space similar to IconButton
                                                                    child: Icon(
                                                                      Icons
                                                                          .delete,
                                                                      color: AppColors
                                                                          .red,
                                                                      size:
                                                                          20, // Optional: adjust size as needed
                                                                    ),
                                                                  ),
                                                                )
                                                              ],
                                                            ),
                                                            SizedBox(
                                                                height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text:
                                                                        "Mobile number : ",
                                                                    style: FontFamilies
                                                                        .poppinsExtraBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item
                                                                        .mobileNumber,
                                                                    style: FontFamilies
                                                                        .poppinsSemiBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              maxLines: 1,
                                                            ),
                                                            SizedBox(
                                                                height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text:
                                                                        "E-mail Id :  ",
                                                                    style: FontFamilies
                                                                        .poppinsExtraBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item
                                                                        .email,
                                                                    style: FontFamilies
                                                                        .poppinsSemiBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              maxLines: 1,
                                                            ),
                                                            SizedBox(
                                                                height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text:
                                                                        "Whatsapp number :  ",
                                                                    style: FontFamilies
                                                                        .poppinsExtraBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item
                                                                        .whatsappNumber,
                                                                    style: FontFamilies
                                                                        .poppinsSemiBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              maxLines: 1,
                                                            ),
                                                            SizedBox(
                                                                height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text:
                                                                        "Message :  ",
                                                                    style: FontFamilies
                                                                        .poppinsExtraBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item
                                                                        .message,
                                                                    style: FontFamilies
                                                                        .poppinsSemiBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      )
                                                  ],
                                                ),
                                              );
                                            }),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                )
                              else if (selectedCategory == 1)
                                Consumer(
                                  builder: (context, ref, child) {
                                    final enquiryListAsync = ref.watch(
                                      enquiryListUserbikeProvider('bike'),
                                    );

                                    return enquiryListAsync.when(
                                      loading: () =>
                                          const EnquiryListSkeleton(),
                                      error: (error, stack) =>
                                          Center(child: Text('Error: $error')),
                                      data: (enquiryList) {
                                        return SingleChildScrollView(
                                          scrollDirection: Axis.vertical,
                                          child: Column(
                                            children: List.generate(
                                                enquiryList.length, (index) {
                                              final item = enquiryList[index];
                                              final isExpanded =
                                                  getEffectiveExpandedIndex(enquiryList) == index;

                                              return SizedBox(
                                                width: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.9,
                                                child: Column(
                                                  children: [
                                                    GestureDetector(
                                                      onTap: () {
                                                        Get.toNamed(
                                                          RouterConts
                                                              .bikedestails,
                                                          arguments: {
                                                            'actionslug': item
                                                                    .enquirable
                                                                    ?.actionslug ??
                                                                '',
                                                            'formtype': 'gbike',
                                                            'mobile': item
                                                                    .enquirable
                                                                    ?.mobileNumber ??
                                                                '',
                                                          },
                                                        );
                                                      },
                                                      child: Container(
                                                        margin: EdgeInsets
                                                            .symmetric(
                                                          vertical: 10.h,
                                                          horizontal: 16.w,
                                                        ),
                                                        decoration:
                                                            BoxDecoration(
                                                          color:
                                                              AppColors.white,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(11),
                                                          border: Border.all(
                                                            color: const Color(
                                                                0xFFE8E8E8),
                                                            width: 1,
                                                          ),
                                                          boxShadow: const [
                                                            BoxShadow(
                                                              color: Color(
                                                                  0x66AEAEAE),
                                                              offset:
                                                                  Offset(0, 2),
                                                              blurRadius: 4,
                                                            ),
                                                          ],
                                                        ),
                                                        child: Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(16.0),
                                                          child: Column(
                                                            children: [
                                                              Row(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  ClipRRect(
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                            10),
                                                                    child: item.enquirable?.imageUrl !=
                                                                                null &&
                                                                            item
                                                                                .enquirable!.imageUrl!.isNotEmpty
                                                                        ? Image
                                                                            .network(
                                                                            item.enquirable!.imageUrl!,
                                                                            width:
                                                                                85.w,
                                                                            height:
                                                                                80.h,
                                                                            fit:
                                                                                BoxFit.cover,
                                                                            errorBuilder: (context, error, stackTrace) =>
                                                                                Icon(Icons.image_not_supported),
                                                                          )
                                                                        : Container(
                                                                            width:
                                                                                85.w,
                                                                            height:
                                                                                80.h,
                                                                            color:
                                                                                Colors.grey[300],
                                                                            child:
                                                                                Icon(Icons.image_not_supported),
                                                                          ),
                                                                  ),
                                                                  SizedBox(
                                                                      width:
                                                                          10.w),
                                                                  Expanded(
                                                                    child:
                                                                        Column(
                                                                      crossAxisAlignment:
                                                                          CrossAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        Text(
                                                                          item.enquirable
                                                                              .title
                                                                              .toString(),
                                                                          style: FontFamilies
                                                                              .poppinsExtraBold
                                                                              .copyWith(
                                                                            fontSize:
                                                                                16.sp,
                                                                            fontWeight:
                                                                                FontWeight.w700,
                                                                            height:
                                                                                14.77 / 15.14,
                                                                            letterSpacing:
                                                                                0,
                                                                            color:
                                                                                Colors.black,
                                                                          ),
                                                                          overflow:
                                                                              TextOverflow.ellipsis,
                                                                          maxLines:
                                                                              2,
                                                                        ),
                                                                        SizedBox(
                                                                            height:
                                                                                12.h),
                                                                        Row(
                                                                          children: [
                                                                            Expanded(
                                                                              flex: 2,
                                                                              child: Text(
                                                                                "${item.enquirable.year}",
                                                                                style: FontFamilies.poppinsSemiBold.copyWith(
                                                                                  fontWeight: FontWeight.w400,
                                                                                  fontSize: 15.sp,
                                                                                  height: 14.96 / 13,
                                                                                  letterSpacing: 0,
                                                                                ),
                                                                                overflow: TextOverflow.ellipsis,
                                                                                maxLines: 1,
                                                                              ),
                                                                            ),
                                                                            SizedBox(width: 8.w),
                                                                            Expanded(
                                                                              flex: 3,
                                                                              child: Text(
                                                                                item.enquirable.address,
                                                                                style: FontFamilies.poppinsSemiBold.copyWith(
                                                                                  fontWeight: FontWeight.w500,
                                                                                  fontSize: 13.sp,
                                                                                  height: 15.9 / 9.54,
                                                                                  letterSpacing: -0.4,
                                                                                  color: Colors.black,
                                                                                ),
                                                                                overflow: TextOverflow.ellipsis,
                                                                                maxLines: 1,
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                        SizedBox(
                                                                            height:
                                                                                12.h),
                                                                        GestureDetector(
                                                                          onTap:
                                                                              () {
                                                                            setState(() {
                                                                              autoExpandFirst = false;
                                                                              targetEnquiryId = null;
                                                                              if (isExpanded) {
                                                                                expandedIndex = -1;
                                                                              } else {
                                                                                expandedIndex = index;
                                                                              }
                                                                            });
                                                                          },
                                                                          child:
                                                                              Row(
                                                                            mainAxisAlignment:
                                                                                MainAxisAlignment.spaceBetween,
                                                                            children: [
                                                                              Expanded(
                                                                                child: Text(
                                                                                  '₹ ${item.enquirable.price.toString()}',
                                                                                  style: FontFamilies.poppinsExtraBold.copyWith(
                                                                                    fontFamily: 'SF UI Display',
                                                                                    fontWeight: FontWeight.w600,
                                                                                    fontSize: 16.sp,
                                                                                    height: 21.89 / 15.44,
                                                                                    letterSpacing: -0.55,
                                                                                    color: Colors.black,
                                                                                  ),
                                                                                  overflow: TextOverflow.ellipsis,
                                                                                  maxLines: 1,
                                                                                ),
                                                                              ),
                                                                              Row(
                                                                                children: [
                                                                                  Text(
                                                                                    isExpanded ? "View Less" : "View More",
                                                                                    style: FontFamilies.poppinsExtraBold.copyWith(
                                                                                      fontWeight: FontWeight.w600,
                                                                                      fontSize: 13.15,
                                                                                      height: 5.71 / 13.15,
                                                                                      letterSpacing: 0,
                                                                                      color: const Color(0xFFFF3D00),
                                                                                    ),
                                                                                  ),
                                                                                  SizedBox(width: 5.w),
                                                                                  Icon(
                                                                                    isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                                                                    color: const Color(0xffFF3D00),
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        )
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    if (isExpanded)
                                                      Container(
                                                        width: 327,
                                                        margin: const EdgeInsets
                                                            .symmetric(
                                                            horizontal: 16),
                                                        padding:
                                                            const EdgeInsets
                                                                .all(16),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: Colors.white,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      16.43),
                                                          border: Border.all(
                                                            color: const Color(
                                                                0xFFE8E8E8),
                                                            width: 0.82,
                                                          ),
                                                          boxShadow: const [
                                                            BoxShadow(
                                                              color: Color(
                                                                  0xA9A9A940),
                                                              blurRadius: 3.29,
                                                              offset: Offset(
                                                                  0, 0.82),
                                                            ),
                                                          ],
                                                        ),
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Row(
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .spaceBetween,
                                                              children: [
                                                                Expanded(
                                                                  child:
                                                                      Text.rich(
                                                                    TextSpan(
                                                                      children: [
                                                                        TextSpan(
                                                                          text:
                                                                              "Name  : ",
                                                                          style: FontFamilies
                                                                              .poppinsExtraBold
                                                                              .copyWith(
                                                                            fontSize:
                                                                                13.sp,
                                                                            fontWeight:
                                                                                FontWeight.w700,
                                                                            height:
                                                                                13.23 / 10.68,
                                                                            letterSpacing:
                                                                                0.0,
                                                                          ),
                                                                        ),
                                                                        TextSpan(
                                                                          text:
                                                                              item.name,
                                                                          style: FontFamilies
                                                                              .poppinsSemiBold
                                                                              .copyWith(
                                                                            fontSize:
                                                                                13.sp,
                                                                            fontWeight:
                                                                                FontWeight.w400,
                                                                            height:
                                                                                13.23 / 10.68,
                                                                            letterSpacing:
                                                                                0.0,
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    overflow:
                                                                        TextOverflow
                                                                            .ellipsis,
                                                                    maxLines: 1,
                                                                  ),
                                                                ),
                                                                GestureDetector(
                                                                  onTap:
                                                                      () async {
                                                                    final deleted = await deleteEnquiry(
                                                                      item.id
                                                                          .toString(),
                                                                      context,
                                                                      type: "Bike Enquiry",
                                                                    );
                                                                    if (deleted) {
                                                                      ref.invalidate(
                                                                          enquiryListUserbikeProvider);
                                                                      ref.invalidate(
                                                                          enquiryListvendorbikeProvider);
                                                                    }
                                                                  },
                                                                  child:
                                                                      Padding(
                                                                    padding: const EdgeInsets
                                                                        .all(
                                                                        8.0), // Adds space similar to IconButton
                                                                    child: Icon(
                                                                      Icons
                                                                          .delete,
                                                                      color: AppColors
                                                                          .red,
                                                                      size:
                                                                          20, // Optional: adjust size as needed
                                                                    ),
                                                                  ),
                                                                )
                                                              ],
                                                            ),
                                                            SizedBox(
                                                                height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text:
                                                                        "Mobile number : ",
                                                                    style: FontFamilies
                                                                        .poppinsExtraBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item
                                                                        .mobileNumber,
                                                                    style: FontFamilies
                                                                        .poppinsSemiBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              maxLines: 1,
                                                            ),
                                                            SizedBox(
                                                                height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text:
                                                                        "E-mail Id :  ",
                                                                    style: FontFamilies
                                                                        .poppinsExtraBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item
                                                                        .email,
                                                                    style: FontFamilies
                                                                        .poppinsSemiBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              maxLines: 1,
                                                            ),
                                                            SizedBox(
                                                                height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text:
                                                                        "Whatsapp number :  ",
                                                                    style: FontFamilies
                                                                        .poppinsExtraBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item
                                                                        .whatsappNumber,
                                                                    style: FontFamilies
                                                                        .poppinsSemiBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              maxLines: 1,
                                                            ),
                                                            SizedBox(
                                                                height: 13.h),
                                                            Text.rich(
                                                              TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text:
                                                                        "Message :  ",
                                                                    style: FontFamilies
                                                                        .poppinsExtraBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: item
                                                                        .message,
                                                                    style: FontFamilies
                                                                        .poppinsSemiBold
                                                                        .copyWith(
                                                                      fontSize:
                                                                          13.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      height: 13.23 /
                                                                          10.68,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              );
                                            }),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
  }

  Future<bool> _showDeleteConfirmationDialog(
    BuildContext context, {
    String type = "Enquiry",
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext confirmContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          backgroundColor: Colors.white,
          elevation: 6,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 22.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 54.r,
                  height: 54.r,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFEE2E2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.delete_forever_rounded,
                    color: const Color(0xFFDC2626),
                    size: 30.r,
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  "Delete $type",
                  textAlign: TextAlign.center,
                  style: FontFamilies.poppinsExtraBold.copyWith(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                SizedBox(height: 10.h),
                Text(
                  "Are you sure you want to delete this $type?",
                  textAlign: TextAlign.center,
                  style: FontFamilies.poppinsMedium.copyWith(
                    fontSize: 14.sp,
                    color: const Color(0xFF64748B),
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  "This action cannot be undone.",
                  textAlign: TextAlign.center,
                  style: FontFamilies.poppinsRegular.copyWith(
                    fontSize: 12.sp,
                    color: const Color(0xFF94A3B8),
                  ),
                ),
                SizedBox(height: 22.h),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(confirmContext).pop(false);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF1F5F9),
                          foregroundColor: const Color(0xFF334155),
                          elevation: 0,
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                            side: const BorderSide(color: Color(0xFFCBD5E1)),
                          ),
                        ),
                        child: Text(
                          "Cancel",
                          style: FontFamilies.poppinsSemiBold.copyWith(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF334155),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(confirmContext).pop(true);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFDC2626),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        child: Text(
                          "Delete",
                          style: FontFamilies.poppinsSemiBold.copyWith(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
    return result ?? false;
  }

  Future<bool> deleteEnquiry(String id, BuildContext context, {String type = "Enquiry"}) async {
    final confirmed = await _showDeleteConfirmationDialog(context, type: type);
    if (!confirmed) return false;

    try {
      const secureStorage = FlutterSecureStorage();
      final token = await secureStorage.read(key: 'auth_token');

      if (token == null || token.isEmpty) {
        throw Exception('Authentication token not found');
      }

      // Make DELETE request
      final response = await http.delete(
        Uri.parse('${ConstsApi.baseUrl}/enquiries/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      // Handle response
      if (response.statusCode == 200) {
        if (!context.mounted) return true;
        showCommonPopup(
          context: context,
          type: PopupType.success,
          message: 'Deleted successfully',
        );
        return true;
      } else {
        throw Exception('Failed to delete: ${response.statusCode}');
      }
    } catch (e) {
      if (context.mounted) {
        showCommonPopup(
          context: context,
          type: PopupType.failure,
          message: 'Error: ${e.toString()}',
        );
      }
      return false;
    }
  }
}
