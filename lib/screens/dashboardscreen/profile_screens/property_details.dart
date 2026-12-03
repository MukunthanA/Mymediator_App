import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

import 'package:google_place/google_place.dart';
import 'package:intl/intl.dart';
import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/app_assets.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/comman_headers.dart';
import 'package:mymediator/conts/comman_location.dart';
import 'package:mymediator/conts/fonts_family.dart';
import 'package:mymediator/conts/shimmer.dart';
import 'package:mymediator/models/bike_model.dart';
import 'package:mymediator/models/carlist_model.dart';
import 'package:mymediator/models/electronics_model.dart';

import 'package:mymediator/models/porperty_lists.dart';
import 'package:mymediator/providers/api_controller.dart';
import 'package:http/http.dart' as http;
import 'package:fluttertoast/fluttertoast.dart';
import 'package:mymediator/providers/api_conts.dart';

// ignore: camel_case_types
class myPropertyDetails extends ConsumerStatefulWidget {
  const myPropertyDetails({super.key});

  @override
  ConsumerState<myPropertyDetails> createState() => _myPropertyDetailsState();
}

class _myPropertyDetailsState extends ConsumerState<myPropertyDetails> {
  final FlutterSecureStorage secureStorage = const FlutterSecureStorage();
  // String selectedCategory = "";
  bool isToggled = false;
  String? selectedValue;
  String? selectedValue1;
  String? selectedOption;
  int selectedCategory = 0;
  int selectedtab = 0;
  int activeIndex = 0;
  List<String> currentCategories = [];
  final _addressController = TextEditingController();
  final addressError = ValueNotifier<String?>(null);
  final List<AutocompletePrediction> _predictions = [];
  late GooglePlace googlePlace;
  @override
  void setState(VoidCallback fn) {
    selectedtab;
    selectedCategory;
    super.setState(fn);
  }

  @override
  void initState() {
    super.initState();
    selectedtab = 0;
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

  Widget _buildMyAdsBanner() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: const Icon(
              Icons.campaign_rounded,
              color: Color(0xFF02487C),
              size: 24,
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "My Ads Details",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  "Manage, view, and track all your posted listings",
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

  Widget _buildModernTabs() {
    final tabs = [
      {'title': 'Property', 'icon': AppAssets.homeproperty},
      {'title': 'Electronics', 'icon': AppAssets.homeelectronics},
      {'title': 'Cars', 'icon': AppAssets.homeCar},
      {'title': 'Bikes', 'icon': AppAssets.homeBike},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final isSelected = selectedtab == index;
          return Padding(
            padding: EdgeInsets.only(right: 10.w),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedtab = index;
                });
                if (index == 0) {
                  ref.invalidate(propertyListProvider);
                } else if (index == 1) {
                  ref.invalidate(elecronicsListProvider);
                } else if (index == 2) {
                  ref.invalidate(carListProvider);
                } else if (index == 3) {
                  ref.invalidate(bikeListProvider);
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF02487C) : Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF02487C)
                        : const Color(0xFFE2E8F0),
                    width: isSelected ? 1.5 : 1,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: const Color(0xFF02487C).withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      tabs[index]['icon']!,
                      height: 20.r,
                      width: 20.r,
                      color: isSelected ? Colors.white : const Color(0xFF64748B),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      tabs[index]['title']!,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                        color: isSelected ? Colors.white : const Color(0xFF334155),
                      ),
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

  @override
  Widget build(BuildContext context) {
    final propertyAsyncValue = ref.watch(propertyListProvider);
    final carAsyncValue = ref.watch(carListProvider);
    final electronicsAsyncValue = ref.watch(elecronicsListProvider);
    final bikeAsyncValue = ref.watch(bikeListProvider);
    final profileAsync = ref.watch(profileProvider);
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Edge-to-edge CommonHeader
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
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMyAdsBanner(),
                    SizedBox(height: 16.h),
                    _buildModernTabs(),
                    SizedBox(height: 20.h),
                if (selectedtab == 0)
                  propertyAsyncValue.when(
                    data: (properties) {
                      if (properties.isEmpty) {
                        return const Center(
                          child: Text(
                            'No property posted yet.',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w500),
                          ),
                        );
                      }
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: properties.length,
                        itemBuilder: (context, index) {
                          final item = properties[index];
                          return _buildListItem(item);
                        },
                      );
                    },
                    loading: () => ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 5,
                      itemBuilder: (context, index) => const ShimmerCard(),
                    ),
                    error: (err, stack) => Center(child: Text('Error: $err')),
                  ),

                // Electronics Tab Content
                if (selectedtab == 1)
                  electronicsAsyncValue.when(
                    data: (electrincs) {
                      if (electrincs.isEmpty) {
                        return const Center(
                          child: Text(
                            'No Electronics posted yet.',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w500),
                          ),
                        );
                      }
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: electrincs.length,
                        itemBuilder: (context, index) {
                          final item = electrincs[index];
                          return _buildelectronicsListItem(item);
                        },
                      );
                    },
                    loading: () => ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 5,
                      itemBuilder: (context, index) => const ShimmerCard(),
                    ),
                    error: (err, stack) => Center(child: Text('Error: $err')),
                  ),
                // Car Tab Content

                if (selectedtab == 2)
                  carAsyncValue.when(
                    data: (car) {
                      if (car.isEmpty) {
                        return const Center(
                          child: Text(
                            'No Car posted yet.',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w500),
                          ),
                        );
                      }
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: car.length,
                        itemBuilder: (context, index) {
                          final item = car[index];
                          return _buildcarListItem(item);
                        },
                      );
                    },
                    loading: () => ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 5,
                      itemBuilder: (context, index) => const ShimmerCard(),
                    ),
                    error: (err, stack) => Center(child: Text('Error: $err')),
                  ),

                // Bike Tab Content
                if (selectedtab == 3)
                  bikeAsyncValue.when(
                    data: (bike) {
                      if (bike.isEmpty) {
                        return const Center(
                          child: Text(
                            'No Bike posted yet.',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w500),
                          ),
                        );
                      }
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: bike.length,
                        itemBuilder: (context, index) {
                          final item = bike[index];
                          return _buildbikeItem(item);
                        },
                      );
                    },
                    loading: () => ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 5,
                      itemBuilder: (context, index) => const ShimmerCard(),
                    ),
                    error: (err, stack) => Center(child: Text('Error: $err')),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  ),
);
}

  // Extracted common list item widget to reduce code duplication
  Widget _buildListItem(PropertyList item) {
    return GestureDetector(
      onTap: () {
        if (item.status == 'available') {
          Get.toNamed(
            RouterConts.propertydescripiton,
            arguments: {
              'actionslug': item.actionslug ?? '',
              'formtype': 'properties',
              'mobile': item.mobileNumber ?? '',
            },
          );
        }
      },
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: const Color(0xFFD7D7D7), width: 1),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40A9A9A9),
              offset: Offset(0, 0.82),
              blurRadius: 3.3,
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Section
              ClipRRect(
                borderRadius: BorderRadius.circular(9.25),
                child:
                    (item.imageUrl != null && item.imageUrl.trim().isNotEmpty)
                        ? Image.network(
                            item.imageUrl,
                            width: 85.w,
                            height: 105.h,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Image.asset(
                                AppAssets.descripition3bhkicon,
                                width: 85.w,
                                height: 105.h,
                                fit: BoxFit.cover,
                              );
                            },
                          )
                        : Image.asset(
                            AppAssets.descripition3bhkicon,
                            width: 85.w,
                            height: 105.h,
                            fit: BoxFit.cover,
                          ),
              ),

              SizedBox(width: 10.w),
              // Text Section
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title Row
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.propertyName,
                            style: FontFamilies.poppinsBold.copyWith(
                              fontSize: 17.19.sp,
                              height: 14.82 / 17.19,
                              color: AppColors.dark,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Container(
                          constraints: BoxConstraints(maxWidth: 130.w),
                          padding: EdgeInsets.symmetric(
                              horizontal: 8.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: item.isApproved == 0
                                ? Colors.orange
                                : (item.status.toLowerCase() == 'available')
                                    ? Colors.green
                                    : Colors.red,
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Text(
                            item.isApproved == 0
                                ? 'Pending Approval'
                                : item.status,
                            style: FontFamilies.poppinsSemiBold.copyWith(
                              color: Colors.white,
                              fontSize: 12.sp,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (item.isApproved == 1 && item.isPublished == 0) ...[
                          SizedBox(width: 6.w),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 6.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: const Color(0xFF64748B),
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Text(
                              'Ads Off',
                              style: FontFamilies.poppinsSemiBold.copyWith(
                                color: Colors.white,
                                fontSize: 11.sp,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                        if (item.isApproved == 1) ...[
                          SizedBox(width: 8.w),
                          GestureDetector(
                            onTap: () {
                              Get.toNamed(
                                RouterConts.rentshopform,
                                arguments: {
                                  'id': item.id,
                                  'title': item.subcategory,
                                  'slug': item.actionslug.isNotEmpty ? item.actionslug : item.slug,
                                  'Form': item.formtype,
                                  'edit': true,
                                  'subcategory_id': item.subcategoryId
                                },
                              );
                            },
                            child: Icon(
                              Icons.edit_note_outlined,
                              size: 30.h,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 6.h),

                    // Description (2 lines alone)
                    Text(
                      item.description.trim().isNotEmpty
                          ? item.description.trim()
                          : [item.district, item.city]
                              .where((s) => s.isNotEmpty)
                              .join(' • '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: FontFamilies.poppinsRegular.copyWith(
                        fontSize: 12.sp,
                        color: AppColors.gray,
                        height: 1.25,
                      ),
                    ),

                    SizedBox(height: 8.h),

                    // Price and Button Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            formatIndianCurrency(item.amount),
                            style: FontFamilies.poppinsSemiBold.copyWith(
                              fontSize: 18.sp,
                              color: Colors.black,
                            ),
                            maxLines: 3,
                          ),
                        ),
                        if (item.isApproved == 1)
                          ElevatedButton(
                            onPressed: () => showPopup(
                                context,
                                item.id.toString(),
                                item.formtype.isNotEmpty
                                    ? item.formtype
                                    : 'properties',
                                item.status,
                                isPublished: item.isPublished),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              minimumSize: Size(100.w, 35.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            child: Text(
                              "Status",
                              style: FontFamilies.poppinsExtraBold.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 15.sp,
                                height: 5.73 / 12.65,
                                letterSpacing: 12.65 * 0.06,
                                color: Colors.white,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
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
    );
  }

  Widget _buildcarListItem(CarListModel item) {
    return GestureDetector(
      onTap: () {
        if (item.status == 'available')
          Get.toNamed(
            RouterConts.cardestails,
            arguments: {
              'actionslug': item.actionslug ?? '',
              'formtype': 'gcar',
              'mobile': item.mobileNumber ?? '',
            },
          );
      },
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: const Color(0xFFD7D7D7), width: 1),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40A9A9A9),
              offset: Offset(0, 0.82),
              blurRadius: 3.3,
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Section
              ClipRRect(
                borderRadius: BorderRadius.circular(9.25),
                child:
                    (item.imageUrl != null && item.imageUrl.trim().isNotEmpty)
                        ? Image.network(
                            item.imageUrl,
                            width: 85.w,
                            height: 105.h,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Image.asset(
                                AppAssets.descripition3bhkicon,
                                width: 85.w,
                                height: 105.h,
                                fit: BoxFit.cover,
                              );
                            },
                          )
                        : Image.asset(
                            AppAssets.descripition3bhkicon,
                            width: 85.w,
                            height: 105.h,
                            fit: BoxFit.cover,
                          ),
              ),

              SizedBox(width: 10.w),
              // Text Section
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title Row
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: FontFamilies.poppinsBold.copyWith(
                              fontSize: 17.19.sp,
                              height: 14.82 / 17.19,
                              color: AppColors.dark,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 8.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: item.isApproved == 0
                                ? Colors.orange
                                : (item.status?.toLowerCase() == 'available')
                                    ? Colors.green
                                    : Colors.red,
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Text(
                            item.isApproved == 0
                                ? 'Pending Approval'
                                : (item.status ?? 'Unknown'),
                            style: FontFamilies.poppinsSemiBold.copyWith(
                              color: Colors.white,
                              fontSize: 12.sp,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (item.isApproved == 1 && item.isPublished == 0) ...[
                          SizedBox(width: 6.w),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 6.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: const Color(0xFF64748B),
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Text(
                              'Ads Off',
                              style: FontFamilies.poppinsSemiBold.copyWith(
                                color: Colors.white,
                                fontSize: 11.sp,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                        if (item.isApproved == 1) ...[
                          SizedBox(width: 8.w),
                          GestureDetector(
                            onTap: () {
                              Get.toNamed(
                                RouterConts.carsform,
                                arguments: {
                                  'id': item.id,
                                  'title': item.subcategory,
                                  'form_type': item.form,
                                  'edit': true,
                                  'subcategory_id': item.subcategoryId
                                },
                              );
                            },
                            child: Icon(
                              Icons.edit_note_outlined,
                              size: 30.h,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 15.h),

                    // Address and Brand Row
                    Row(
                      children: [
                        Flexible(
                          flex: 2,
                          child: Text(
                            item.district.toString(),
                            style: FontFamilies.poppinsRegular.copyWith(
                              fontSize: 14.sp,
                              height: 15.01 / 13.97,
                              letterSpacing: 0,
                              color: const Color(0xFF534F4F),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Flexible(
                          flex: 1,
                          child: Text(
                            item.brand.toString(),
                            style: FontFamilies.poppinsRegular.copyWith(
                              fontSize: 14.sp,
                              height: 15.01 / 13.97,
                              letterSpacing: 0,
                              color: const Color(0xFF534F4F),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 15.h),

                    // Price and Button Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            '₹ ${item.price}',
                            style: FontFamilies.poppinsSemiBold.copyWith(
                              fontSize: 19.sp,
                              color: Colors.black,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (item.isApproved == 1)
                          ElevatedButton(
                            onPressed: () => showPopup(
                                context,
                                item.id.toString(),
                                item.form.isNotEmpty ? item.form : 'gcar',
                                item.status,
                                isPublished: item.isPublished),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              minimumSize: Size(100.w, 35.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            child: Text(
                              "Status",
                              style: FontFamilies.poppinsExtraBold.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 15.sp,
                                height: 5.73 / 12.65,
                                letterSpacing: 12.65 * 0.06,
                                color: Colors.white,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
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
    );
  }

  Widget _buildbikeItem(BikeModel item) {
    return GestureDetector(
      onTap: () {
        if (item.status == 'available')
          Get.toNamed(
            RouterConts.bikedestails,
            arguments: {
              'actionslug': item.actionslug ?? '',
              'formtype': 'gbike',
              'mobile': item.mobileNumber ?? '',
            },
          );
      },
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: const Color(0xFFD7D7D7), width: 1),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40A9A9A9),
              offset: Offset(0, 0.82),
              blurRadius: 3.3,
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Section
              ClipRRect(
                borderRadius: BorderRadius.circular(9.25),
                child:
                    (item.imageUrl != null && item.imageUrl!.trim().isNotEmpty)
                        ? Image.network(
                            item.imageUrl!,
                            width: 85.w,
                            height: 105.h,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Image.asset(
                                AppAssets.descripition3bhkicon,
                                width: 85.w,
                                height: 105.h,
                                fit: BoxFit.cover,
                              );
                            },
                          )
                        : Image.asset(
                            AppAssets.descripition3bhkicon,
                            width: 85.w,
                            height: 105.h,
                            fit: BoxFit.cover,
                          ),
              ),

              SizedBox(width: 10.w),
              // Text Section
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title Row
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title!,
                            style: FontFamilies.poppinsBold.copyWith(
                              fontSize: 17.19.sp,
                              height: 14.82 / 17.19,
                              color: AppColors.dark,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Container(
                          constraints: BoxConstraints(
                              maxWidth: 130.w), // Added constraint
                          padding: EdgeInsets.symmetric(
                              horizontal: 8.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: item.isApproved == 0
                                ? Colors.orange
                                : (item.status?.toLowerCase() == 'available')
                                    ? Colors.green
                                    : Colors.red,
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Text(
                            item.isApproved == 0
                                ? 'Pending Approval'
                                : (item.status ?? 'Unknown'),
                            style: FontFamilies.poppinsSemiBold.copyWith(
                              color: Colors.white,
                              fontSize: 12.sp,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (item.isApproved == 1 && item.isPublished == 0) ...[
                          SizedBox(width: 6.w),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 6.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: const Color(0xFF64748B),
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Text(
                              'Ads Off',
                              style: FontFamilies.poppinsSemiBold.copyWith(
                                color: Colors.white,
                                fontSize: 11.sp,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                        if (item.isApproved == 1) ...[
                          SizedBox(width: 8.w),
                          GestureDetector(
                            onTap: () {
                              Get.toNamed(
                                RouterConts.bikeform1,
                                arguments: {
                                  'id': item.id,
                                  'title': item.subcategory,
                                  'slug': (item.actionslug != null && item.actionslug!.isNotEmpty) ? item.actionslug! : (item.slug ?? ''),
                                  'form_type': item.formType,
                                  'edit': true,
                                  'subcategory_id': item.subcategoryId
                                },
                              );
                            },
                            child: Icon(
                              Icons.edit_note_outlined,
                              size: 30.h,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 15.h),

                    // Address and Brand Row
                    Row(
                      children: [
                        Flexible(
                          flex: 2,
                          child: Text(
                            item.district!,
                            style: FontFamilies.poppinsRegular.copyWith(
                              fontSize: 14.sp,
                              height: 15.01 / 13.97,
                              letterSpacing: 0,
                              color: const Color(0xFF534F4F),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Flexible(
                          flex: 1,
                          child: Text(
                            item.brand.toString(),
                            style: FontFamilies.poppinsRegular.copyWith(
                              fontSize: 14.sp,
                              height: 15.01 / 13.97,
                              letterSpacing: 0,
                              color: const Color(0xFF534F4F),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        // Removed duplicate address display
                      ],
                    ),
                    SizedBox(height: 15.h),

                    // Price and Button Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            '₹ ${item.price}',
                            style: FontFamilies.poppinsSemiBold.copyWith(
                              fontSize: 19.sp,
                              color: Colors.black,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (item.isApproved == 1)
                          ElevatedButton(
                            onPressed: () => showPopup(
                                context,
                                (item.id ?? 0).toString(),
                                (item.formType != null &&
                                        item.formType!.isNotEmpty &&
                                        item.formType != 'null')
                                    ? item.formType!
                                    : 'gbike',
                                item.status?.toString() ?? 'available',
                                isPublished: item.isPublished),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              minimumSize: Size(100.w, 35.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            child: Text(
                              "Status",
                              style: FontFamilies.poppinsExtraBold.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 15.sp,
                                height: 5.73 / 12.65,
                                letterSpacing: 12.65 * 0.06,
                                color: Colors.white,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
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
    );
  }

  Widget _buildelectronicsListItem(ElectronicsModel item) {
    return GestureDetector(
      onTap: () {
        if (item.status == 'available')
          Get.toNamed(
            RouterConts.electroicsdestails,
            arguments: {
              'actionslug': item.actionslug ?? '',
              'formtype': 'gelectronics',
              'mobile': item.mobileNumber ?? '',
            },
          );
      },
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: const Color(0xFFD7D7D7), width: 1),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40A9A9A9),
              offset: Offset(0, 0.82),
              blurRadius: 3.3,
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Section
              ClipRRect(
                borderRadius: BorderRadius.circular(9.25),
                child:
                    (item.imageUrl != null && item.imageUrl.trim().isNotEmpty)
                        ? Image.network(
                            item.imageUrl,
                            width: 85.w,
                            height: 105.h,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Image.asset(
                                AppAssets.descripition3bhkicon,
                                width: 85.w,
                                height: 105.h,
                                fit: BoxFit.cover,
                              );
                            },
                          )
                        : Image.asset(
                            AppAssets.descripition3bhkicon,
                            width: 85.w,
                            height: 105.h,
                            fit: BoxFit.cover,
                          ),
              ),

              SizedBox(width: 10.w),
              // Text Section
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title Row
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(
                            item.title,
                            style: FontFamilies.poppinsBold.copyWith(
                              fontSize: 17.19.sp,
                              height: 14.82 / 17.19,
                              color: AppColors.dark,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 8.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: item.isApproved == 0
                                ? Colors.orange
                                : (item.status?.toLowerCase() == 'available')
                                    ? Colors.green
                                    : Colors.red,
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Text(
                            item.isApproved == 0
                                ? 'Pending Approval'
                                : (item.status ?? 'Unknown'),
                            style: FontFamilies.poppinsSemiBold.copyWith(
                              color: Colors.white,
                              fontSize: 12.sp,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (item.isApproved == 1 && item.isPublished == 0) ...[
                          SizedBox(width: 6.w),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 6.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: const Color(0xFF64748B),
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Text(
                              'Ads Off',
                              style: FontFamilies.poppinsSemiBold.copyWith(
                                color: Colors.white,
                                fontSize: 11.sp,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                        if (item.isApproved == 1) ...[
                          SizedBox(width: 8.w),
                          GestureDetector(
                            onTap: () {
                              Get.toNamed(
                                RouterConts.electronicsform,
                                arguments: {
                                  'id': item.id,
                                  'title': item.subcategory,
                                  'form_type': item.formType,
                                  'edit': true,
                                  'subcategory_id': item.subcategoryId
                                },
                              );
                            },
                            child: Icon(
                              Icons.edit_note_outlined,
                              size: 30.h,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 15.h),

                    // Address and Brand Row
                    Row(
                      children: [
                        Flexible(
                          flex: 3,
                          child: Text(
                            item.district,
                            style: FontFamilies.poppinsRegular.copyWith(
                              fontSize: 14.sp,
                              height: 15.01 / 13.97,
                              letterSpacing: 0,
                              color: const Color(0xFF534F4F),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Flexible(
                          flex: 2,
                          child: Text(
                            item.brand.toString(),
                            style: FontFamilies.poppinsRegular.copyWith(
                              fontSize: 14.sp,
                              height: 15.01 / 13.97,
                              letterSpacing: 0,
                              color: const Color(0xFF534F4F),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        // Removed duplicate address display
                      ],
                    ),
                    SizedBox(height: 15.h),

                    // Price and Button Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '₹ ${item.price}',
                            style: FontFamilies.poppinsSemiBold.copyWith(
                              fontSize: 19.sp,
                              color: Colors.black,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.left,
                          ),
                        ),
                        const Spacer(),
                        if (item.isApproved == 1)
                          ElevatedButton(
                            onPressed: () => showPopup(
                                context,
                                item.id.toString(),
                                item.formType.isNotEmpty
                                    ? item.formType
                                    : 'gelectronics',
                                item.status,
                                isPublished: item.isPublished),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              minimumSize: Size(100.w, 35.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            child: Text(
                              "Status",
                              style: FontFamilies.poppinsExtraBold.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 15.sp,
                                height: 5.73 / 12.65,
                                letterSpacing: 12.65 * 0.06,
                                color: Colors.white,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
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
    );
  }

  String _getCategoryDisplayName(String formType) {
    final lower = formType.toLowerCase();
    if (lower.contains('car')) return 'car';
    if (lower.contains('bike')) return 'bike';
    if (lower.contains('electr')) return 'electronics item';
    if (lower.contains('prop') ||
        lower.contains('rent') ||
        lower.contains('sale') ||
        lower.contains('land') ||
        lower.contains('plot') ||
        lower.contains('commercial') ||
        lower.contains('residential')) {
      return 'property';
    }
    switch (selectedtab) {
      case 0:
        return 'property';
      case 1:
        return 'electronics item';
      case 2:
        return 'car';
      case 3:
        return 'bike';
      default:
        return 'post';
    }
  }

  String _resolveFormType(String formType) {
    final trimmed = formType.trim();
    if (trimmed.isNotEmpty && trimmed != 'null') {
      return trimmed;
    }
    switch (selectedtab) {
      case 0:
        return 'properties';
      case 1:
        return 'gelectronics';
      case 2:
        return 'gcar';
      case 3:
        return 'gbike';
      default:
        return 'properties';
    }
  }

  Future<void> _showDeleteConfirmationDialog(
      BuildContext context, String id, String formType) {
    final categoryName = _getCategoryDisplayName(formType);
    final displayCategory = categoryName.isNotEmpty
        ? "${categoryName[0].toUpperCase()}${categoryName.substring(1)}"
        : "Post";

    return showDialog(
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
                  "Delete $displayCategory",
                  textAlign: TextAlign.center,
                  style: FontFamilies.poppinsExtraBold.copyWith(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                SizedBox(height: 10.h),
                Text(
                  "Are you sure you want to delete this $categoryName permanently?",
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
                          Navigator.of(confirmContext).pop();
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
                          "No",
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
                        onPressed: () async {
                          Navigator.of(confirmContext).pop();
                          await deletePost(id, formType);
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
                          "Yes",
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
  }

  Future<void> showPopup(
      BuildContext context,
      String id,
      String formType,
      String status, {
      int? isPublished,
  }) {
    final parentContext = context;
    String? selectedOption = (isPublished == 0) ? "Off" : "On";
    String? selectedValue =
        status == "sold" ? "sold" : "available"; // Preselect based on status

    return showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Text(
                        "Status Update",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 20.sp,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    SizedBox(height: 30.h),
                    Text(
                      "Select Ads Option",
                      style: TextStyle(
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(height: 10.h),

                    // Ads On/Off Radio
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        _buildAnimatedRadio("On", selectedOption,
                            (value) async {
                          setState(() {
                            selectedOption = value;
                          });
                          await updateAdsStatus(1, id, formType); // 1 = On
                          Navigator.of(dialogContext).pop();
                        }),
                        SizedBox(width: 20.w),
                        _buildAnimatedRadio("Off", selectedOption,
                            (value) async {
                          setState(() {
                            selectedOption = value;
                          });
                          await updateAdsStatus(0, id, formType); // 0 = Off
                          Navigator.of(dialogContext).pop();
                        }),
                      ],
                    ),

                    SizedBox(height: 22.h),

                    // Sold Dropdown
                    Container(
                      width: double.infinity,
                      height: 52.h,
                      padding: EdgeInsets.symmetric(horizontal: 14.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedValue,
                          isExpanded: true,
                          dropdownColor: Colors.white,
                          borderRadius: BorderRadius.circular(12.r),
                          icon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: Color(0xFF64748B),
                            size: 24,
                          ),
                          hint: Text(
                            "Select Value",
                            style: FontFamilies.poppinsRegular.copyWith(
                              fontSize: 14.sp,
                              color: const Color(0xFF94A3B8),
                            ),
                          ),
                          items: ["sold", "available"].map((String value) {
                            final bool isSelected = selectedValue == value;
                            final String display = value == "sold" ? "Sold" : "Available";
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    display,
                                    style: FontFamilies.poppinsRegular.copyWith(
                                      fontSize: 14.sp,
                                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                      color: isSelected ? const Color(0xFF02487C) : const Color(0xFF1F2937),
                                    ),
                                  ),
                                  if (isSelected)
                                    Icon(
                                      Icons.check_rounded,
                                      color: const Color(0xFF02487C),
                                      size: 18.sp,
                                    ),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (newValue) {
                            setState(() {
                              selectedValue = newValue;
                            });
                            updateSoldStatus(newValue!, id, formType);
                            Navigator.of(dialogContext).pop(); // Close manually
                          },
                        ),
                      ),
                    ),

                    SizedBox(height: 22.h),

                    // Delete Button
                    SizedBox(
                      width: double.infinity,
                      height: 52.h,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(dialogContext).pop();
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted) {
                              _showDeleteConfirmationDialog(
                                  parentContext, id, formType);
                            }
                          });
                        },
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          size: 20.sp,
                          color: Colors.white,
                        ),
                        label: Text(
                          "Delete Post",
                          style: FontFamilies.poppinsSemiBold.copyWith(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFDC2626),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 15.h),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildAnimatedRadio(
    String value,
    String? selectedOption,
    Future<void> Function(String) onChanged,
  ) {
    bool isSelected = selectedOption == value;

    return GestureDetector(
      onTap: () {
        onChanged(value); // Trigger status change and API call
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              width: isSelected ? 24 : 20,
              height: isSelected ? 24 : 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Colors.blue : Colors.grey,
                  width: isSelected ? 3 : 2,
                ),
              ),
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: isSelected ? 12 : 0,
                  height: isSelected ? 12 : 0,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected ? Colors.blue : Colors.transparent,
                  ),
                ),
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              value,
              style: TextStyle(
                fontSize: 17.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
              textAlign: TextAlign.center,
            )
          ],
        ),
      ),
    );
  }

// POST - Update Ads Status
  Future<void> updateAdsStatus(int status, String id, String formType) async {
    final resolvedFormType = _resolveFormType(formType);
    final url = Uri.parse(
      '${ConstsApi.baseUrl}/$resolvedFormType/publish/$id',
    );
    final token = await secureStorage.read(key: 'auth_token');

    try {
      final response = await http.patch(
        url,
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'Authorization': 'Bearer $token', // 👈 Pass token here
        },
        body: {
          'is_published': status.toString(),
        },
      );

      if (response.statusCode == 200) {
        debugPrint('✅ Ads Status Updated Successfully');
        debugPrint('Response Body: ${response.body}');
        ref.invalidate(propertyPopularProvider(0));
        ref.invalidate(mostorrecentProvider);
        ref.invalidate(electronicsPopularProvider(0));
        ref.invalidate(electronicsMostRecentProvider);
        ref.invalidate(carfreshProvider(0));
        ref.invalidate(carmostorrecentProvider);
        ref.invalidate(bikefreshProvider(0));
        ref.invalidate(bikemostorrecentProvider);
        ref.invalidate(propertyListProvider);
        ref.invalidate(carListProvider);
        ref.invalidate(bikeListProvider);
        ref.invalidate(elecronicsListProvider);
        Fluttertoast.showToast(
          msg: status == 1 ? "Ads turned ON" : "Ads turned OFF",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
      } else {
        Fluttertoast.showToast(
          msg: "Failed to update Ads status",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
        debugPrint('❌ Failed to update Ads Status');
        debugPrint('Status Code: ${response.statusCode}');
        debugPrint('Response Body: ${response.body}');
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Error updating Ads status: $e",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      debugPrint('❗ Exception occurred while updating Ads Status: $e');
    }
  }

// PATCH - Update Sold Status
  Future<void> updateSoldStatus(
      String status, String id, String formType) async {
    final resolvedFormType = _resolveFormType(formType);
    final url = Uri.parse(
      '${ConstsApi.baseUrl}/$resolvedFormType/status/$id',
    );

    final token = await secureStorage.read(key: 'auth_token'); // 👈 Read token

    try {
      final response = await http.patch(
        url,
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'Authorization': 'Bearer $token', // 👈 Pass token here
        },
        body: {
          'status': status,
        },
      );

      if (response.statusCode == 200) {
        debugPrint('✅ Sold Status Updated Successfully');
        ref.invalidate(propertyPopularProvider(0));
        ref.invalidate(mostorrecentProvider);
        ref.invalidate(electronicsPopularProvider(0));
        ref.invalidate(electronicsMostRecentProvider);
        ref.invalidate(carfreshProvider(0));
        ref.invalidate(carmostorrecentProvider);
        ref.invalidate(bikefreshProvider(0));
        ref.invalidate(bikemostorrecentProvider);
        ref.invalidate(propertyListProvider);
        ref.invalidate(carListProvider);
        ref.invalidate(bikeListProvider);
        ref.invalidate(elecronicsListProvider);
        Fluttertoast.showToast(
          msg: "Status updated to ${status == 'sold' ? 'Sold' : 'Available'}",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
        debugPrint('Response Body: ${response.body}');
      } else {
        Fluttertoast.showToast(
          msg: "Failed to update status",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
        debugPrint('❌ Failed to update Sold Status');
        debugPrint('Status Code: ${response.statusCode}');
        debugPrint('Response Body: ${response.body}');
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Error updating status: $e",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      debugPrint('❗ Exception occurred while updating Sold Status: $e');
    }
  }

// DELETE - Delete Post
  Future<void> deletePost(String id, String formType) async {
    final resolvedFormType = _resolveFormType(formType);
    final url = Uri.parse(
      '${ConstsApi.baseUrl}/$resolvedFormType/$id/delete',
    );
    final token = await secureStorage.read(key: 'auth_token');

    try {
      final response = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        debugPrint('✅ Post Deleted Successfully');
        ref.invalidate(propertyPopularProvider(0));
        ref.invalidate(mostorrecentProvider);
        ref.invalidate(electronicsPopularProvider(0));
        ref.invalidate(electronicsMostRecentProvider);
        ref.invalidate(carfreshProvider(0));
        ref.invalidate(carmostorrecentProvider);
        ref.invalidate(bikefreshProvider(0));
        ref.invalidate(bikemostorrecentProvider);
        ref.invalidate(propertyListProvider);
        ref.invalidate(carListProvider);
        ref.invalidate(bikeListProvider);
        ref.invalidate(elecronicsListProvider);

        Fluttertoast.showToast(
          msg: "Post deleted successfully",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
        debugPrint('Response Body: ${response.body}');
      } else {
        Fluttertoast.showToast(
          msg: "Failed to delete post",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
        debugPrint('❌ Failed to delete post');
        debugPrint('Status Code: ${response.statusCode}');
        debugPrint('Response Body: ${response.body}');
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Error deleting post: $e",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      debugPrint('❗ Exception occurred while deleting post: $e');
    }
  }

  String formatIndianCurrency(String? amountStr) {
    if (amountStr == null || amountStr.isEmpty) return '₹0';

    final cleaned = amountStr.replaceAll(',', '').trim();
    final amount = double.tryParse(cleaned);
    if (amount == null) return '₹0';

    // Convert to integer (no decimals)
    final intAmount = amount.toInt();
    final str = intAmount.toString();

    if (str.length <= 3) return '₹$str';

    // Indian format: last 3 digits, then groups of 2
    final last3 = str.substring(str.length - 3);
    final remaining = str.substring(0, str.length - 3);

    final buffer = StringBuffer();
    for (int i = 0; i < remaining.length; i++) {
      if (i != 0 && (remaining.length - i) % 2 == 0) {
        buffer.write(',');
      }
      buffer.write(remaining[i]);
    }

    return '₹$buffer,$last3';
  }
}
