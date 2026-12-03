import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Add this import
import 'package:google_place/google_place.dart';
import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/app_assets.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/comman_headers.dart';
import 'package:mymediator/conts/comman_location.dart';
import 'package:mymediator/conts/fonts_family.dart';
import 'package:mymediator/conts/shimmer.dart';
import 'package:mymediator/providers/api_controller.dart';

// Change from StatefulWidget to ConsumerStatefulWidget
class SellSubcategoryPage extends ConsumerStatefulWidget {
  final int id;
  final String categoryName;
  const SellSubcategoryPage(
      {super.key, required this.id, required this.categoryName});

  @override
  ConsumerState<SellSubcategoryPage> createState() =>
      _SellSubcategoryPageState();
}

// Change from State to ConsumerState
class _SellSubcategoryPageState extends ConsumerState<SellSubcategoryPage> {
  final _addressController = TextEditingController();
  final addressError = ValueNotifier<String?>(null);
  final List<AutocompletePrediction> _predictions = [];
  late GooglePlace googlePlace;
  @override
  void initState() {
    super.initState();
    googlePlace = GooglePlace("AIzaSyDpAwWixX0RpZRLKOibcQmEVS65XVVM_mY");
  }

  Widget _buildBanner() {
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
              Icons.grid_view_rounded,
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
                  widget.categoryName,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  "Select a subcategory to post your ad",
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

  @override
  Widget build(BuildContext context) {
    // Watch the subcategories provider
    final subcategoriesAsync = ref.watch(sellsubcatgoriesProvider(widget.id));
    final profileAsync = ref.watch(profileProvider);
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Edge-to-edge Home-style Header
              _buildHeader(profileAsync),

              // Modern Banner
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                child: _buildBanner(),
              ),

              // Content section
              subcategoriesAsync.when(
                // Loading state - show skeleton list
                loading: () => _buildSkeletonList(),

                // Error state - show error message
                error: (error, stackTrace) => SizedBox(
                  height: MediaQuery.of(context).size.height * 0.7,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 50,
                          color: Colors.red,
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          'Error loading subcategories',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        ElevatedButton(
                          onPressed: () {
                            // Refresh the data - fixed provider name
                            ref.invalidate(sellsubcatgoriesProvider(widget.id));
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.green,
                          ),
                          child: const Text(
                            'Retry',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Data state - show the actual list
                data: (subcategories) {
                  if (subcategories.isEmpty) {
                    return SizedBox(
                      height: MediaQuery.of(context).size.height * 0.7,
                      child: const Center(
                        child: Text(
                          'No subcategories found',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    );
                  }

                  return _buildSubcategoriesList(subcategories);
                },
              ),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }

  // Build header skeleton
  Widget _buildHeaderSkeleton() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            // Menu icon skeleton
            ShimmerContainer(
              width: 32.w,
              height: 32.h,
              borderRadius: BorderRadius.circular(8),
            ),
            SizedBox(width: 20.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name skeleton
                ShimmerText(
                  width: 80.w,
                  height: 18.h,
                ),
                SizedBox(height: 5.h),
                Row(
                  children: [
                    // Location icon skeleton
                    ShimmerContainer(
                      width: 12.w,
                      height: 12.h,
                      borderRadius: BorderRadius.circular(2),
                    ),
                    SizedBox(width: 4.w),
                    // Location text skeleton
                    ShimmerText(
                      width: 150.w,
                      height: 12.h,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        // Notification icon skeleton
        Stack(
          children: [
            ShimmerContainer(
              width: 30.w,
              height: 30.h,
              borderRadius: BorderRadius.circular(6),
            ),
            Positioned(
              right: 5,
              top: 5,
              child: ShimmerCircle(diameter: 8.w),
            ),
          ],
        ),
      ],
    );
  }

  // Build actual header
  Widget _buildHeader(
    AsyncValue profileAsync,
  ) {
    return profileAsync.when(
      loading: () => CommonHeader(
        userName: "User",
        profileImage: null,
        onLocationTap: () {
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
        },
      ),
      error: (err, stack) => CommonHeader(
        userName: "User",
        profileImage: null,
        onLocationTap: () {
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
        },
      ),
      data: (profile) => CommonHeader(
        userName: profile.name,
        profileImage: profile.imageUrl.isEmpty ? null : profile.imageUrl,
        onLocationTap: () {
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
        },
      ),
    );
  }

  // Build skeleton list for loading state
  Widget _buildSkeletonList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 8, // Show 8 skeleton items
      itemBuilder: (context, index) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Container(
            margin: EdgeInsets.only(top: 20.h),
            width: double.infinity,
            constraints: BoxConstraints(minHeight: 58.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15.r),
              border: Border.all(
                color: const Color(0xFFE6E6E6),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  spreadRadius: 1,
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Category name skeleton
                  ShimmerText(
                    width: 120.w +
                        (index % 3 * 30.w), // Varying widths for realism
                    height: 16.h,
                  ),
                  // Arrow icon skeleton
                  ShimmerContainer(
                    width: 20.w,
                    height: 20.h,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Build actual subcategories list
  Widget _buildSubcategoriesList(List subcategories) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: subcategories.length,
      itemBuilder: (context, index) {
        final subcategory = subcategories[index];
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: GestureDetector(
            onTap: () {
              if (subcategory.formtype == "property") {
                Get.toNamed(
                  RouterConts.rentshopform,
                  arguments: {
                    'id': subcategory.id,
                    'title': subcategory.name,
                    'slug': subcategory.slug,
                    'Form': subcategory.formtype,
                    'edit': false, // Add this to indicate edit mode
                  },
                );
              } else if (subcategory.formtype == "cars") {
                Get.toNamed(
                  RouterConts.carsform,
                  arguments: {
                    'id': subcategory.id,
                    'title': subcategory.name,
                    'form_type': subcategory.formtype,
                    'edit': false, // Add this to indicate edit mode
                  },
                );
              } else if (subcategory.formtype == "electronics") {
                Get.toNamed(
                  RouterConts.electronicsform,
                  arguments: {
                    'id': subcategory.id,
                    'title': subcategory.name,
                    'form_type': subcategory.formtype,
                    'edit': false, // Add this to indicate edit mode
                  },
                );
              } else if (subcategory.formtype == "bikes") {
                Get.toNamed(
                  RouterConts.bikeform1,
                  arguments: {
                    'id': subcategory.id,
                    'title': subcategory.name,
                    'slug': subcategory.slug,
                    'form_type': subcategory.formtype,
                    'edit': false, // Add this to indicate edit mode
                  },
                );
              }
            },
            child: Container(
              margin: EdgeInsets.only(top: 20.h),
              width: double.infinity,
              constraints: BoxConstraints(minHeight: 58.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15.r),
                border: Border.all(
                  color: const Color(0xFFE6E6E6),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 1,
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        subcategory.name ?? 'Unknown Category',
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF0F172A),
                          height: 1.25,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Image.asset(AppAssets.arrow),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
