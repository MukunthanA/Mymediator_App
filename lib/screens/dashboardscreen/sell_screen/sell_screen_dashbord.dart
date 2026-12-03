import 'dart:ui';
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
import 'package:mymediator/conts/location_controller.dart';
import 'package:mymediator/conts/responsive.dart';
import 'package:mymediator/conts/shimmer.dart';
import 'package:mymediator/models/catgories_model.dart';
import 'package:mymediator/providers/api_controller.dart';

class SellScreenDashbord extends ConsumerStatefulWidget {
  const SellScreenDashbord({super.key});

  @override
  ConsumerState<SellScreenDashbord> createState() => _SellScreenDashbordState();
}

class _SellScreenDashbordState extends ConsumerState<SellScreenDashbord>
    with WidgetsBindingObserver {
  final _addressController = TextEditingController();
  final addressError = ValueNotifier<String?>(null);
  final List<AutocompletePrediction> _predictions = [];

  late GooglePlace googlePlace;

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<LocationController>()) {
      Get.put(LocationController());
    }
    WidgetsBinding.instance.addObserver(this);
    googlePlace = GooglePlace("AIzaSyDpAwWixX0RpZRLKOibcQmEVS65XVVM_mY");
    _initializeLocation();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _addressController.dispose();
    addressError.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      final locationController = Get.find<LocationController>();
      if (locationController.currentAddress.value.isEmpty ||
          locationController.currentAddress.value == "Location access denied" ||
          locationController.currentAddress.value ==
              "Location services disabled" ||
          locationController.currentAddress.value == "Failed to get location") {
        Future.delayed(const Duration(milliseconds: 500), () {
          locationController.fetchCurrentLocation();
        });
      }
    }
  }

  void _initializeLocation() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final locationController = Get.find<LocationController>();
      if (locationController.currentAddress.value.isEmpty ||
          locationController.currentAddress.value == "Location access denied" ||
          locationController.currentAddress.value ==
              "Location services disabled" ||
          locationController.currentAddress.value == "Failed to get location") {
        locationController.fetchCurrentLocation();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Responsive(
          mobile: _buildContent(),
          tablet: _buildContent(isLargeScreen: true),
          desktop: _buildContent(isLargeScreen: true),
        ),
      ),
    );
  }

  Widget _buildContent({bool isLargeScreen = false}) {
    final categoriesAsync = ref.watch(catgoriesProvider);
    final profileAsync = ref.watch(profileProvider);

    return categoriesAsync.when(
      loading: () => buildDashboardContent(
        isLargeScreen: isLargeScreen,
        categories: [],
        isLoading: true,
        profileAsync: profileAsync,
      ),
      error: (err, stack) => _buildErrorWidget(isLargeScreen),
      data: (categories) => buildDashboardContent(
        isLargeScreen: isLargeScreen,
        categories: categories,
        isLoading: false,
        profileAsync: profileAsync,
      ),
    );
  }

  Widget _buildErrorWidget(bool isLargeScreen) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline,
              size: isLargeScreen ? 80 : 64, color: Colors.red[300]),
          SizedBox(height: isLargeScreen ? 20.h : 16.h),
          Text('Something went wrong',
              style: FontFamilies.poppinsSemiBold
                  .copyWith(fontSize: isLargeScreen ? 24.sp : 18.sp)),
          SizedBox(height: 12.h),
          Text('Please try again later',
              style: FontFamilies.poppinsMedium
                  .copyWith(fontSize: isLargeScreen ? 16.sp : 14.sp)),
          SizedBox(height: 32.h),
          ElevatedButton(
            onPressed: () => ref.refresh(catgoriesProvider),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.green,
              padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 16.h),
            ),
            child: Text('Retry',
                style: FontFamilies.poppinsMedium
                    .copyWith(color: Colors.white, fontSize: 14.sp)),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectCategoryBanner() {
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
              Icons.category_rounded,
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
                  "Select Categories",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  "Choose a category to list your item",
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

  Widget buildDashboardContent({
    required bool isLargeScreen,
    required List<CategoryData> categories,
    required bool isLoading,
    required AsyncValue profileAsync,
  }) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Edge-to-edge Home-style Header
          profileAsync.when(
            loading: () => ShimmerProfileHeader(isLargeScreen: isLargeScreen),
            error: (err, stack) => CommonHeader(
              showBack: false,
              userName: "User",
              profileImage: null,
              onLocationTap: _openLocationPopup,
            ),
            data: (profile) => CommonHeader(
              showBack: false,
              userName: profile.name,
              profileImage: profile.imageUrl.isEmpty ? null : profile.imageUrl,
              onLocationTap: _openLocationPopup,
            ),
          ),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 14.h),
                _buildSelectCategoryBanner(),
                SizedBox(height: 20.h),

                isLoading
                    ? const ShimmerGrid(
                        itemCount: 6,
                        crossAxisCount: 2,
                        mainAxisSpacing: 20,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.85,
                        duration: Duration(milliseconds: 1500),
                      )
                    : GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 20,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.85,
                        ),
                        itemCount: categories.length,
                        itemBuilder: (context, index) {
                          final category = categories[index];

                          return categoryBox(
                            label: category.name,
                            onTap: () {
                              Get.toNamed(RouterConts.sellsubcat, arguments: {
                                'id': category.id,
                                'name': category.name
                              });
                            },
                          );
                        },
                      ),
                SizedBox(height: 38.h),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ⭐ STATIC IMAGE SELECTION BASED ON CATEGORY NAME
  String getCategoryImage(String label) {
    final key = label.toLowerCase().trim();

    if (key.contains("car")) {
      return AppAssets.carnewdashboard;
    } else if (key.contains("bike")) {
      return AppAssets.bikenewdashboard;
    } else if (key.contains("electronic")) {
      return AppAssets.electronicnewdashboard;
    } else if (key.contains("property")) {
      return AppAssets.properynewdashboard;
    }

    return AppAssets.properynewdashboard; // default fallback
  }

  // ⭐ Category Box (STATIC IMAGES)
  Widget categoryBox({
    required String label,
    required VoidCallback onTap,
  }) {
    final key = label.toLowerCase().trim();

    final outerColor = getOuterBackgroundColor(key);
    final outerBorderColor = getOuterBorderColor(key);
    final bottomColor = getBottomBackgroundColor(key);
    final bottomBorderColor = getBottomBorderColor(key);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: outerColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: outerBorderColor, width: 0.84),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33777777),
              blurRadius: 6,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            const SizedBox(height: 16),

            // 🔥 STATIC IMAGE INSTEAD OF NETWORK IMAGE
            Expanded(
              child: Center(
                child: Image.asset(
                  getCategoryImage(label),
                  width: 70,
                  height: 70,
                  fit: BoxFit.contain,
                ),
              ),
            ),

            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(bottom: Radius.circular(16)),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 7.83, sigmaY: 7.83),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: bottomColor,
                    border: Border.all(
                      color: bottomBorderColor,
                      width: 0.84,
                    ),
                    borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(16)),
                  ),
                  child: Center(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ⋙ COLOR HELPERS ⋘
  Color getOuterBackgroundColor(String key) {
    if (key.contains('electronic')) {
      return const Color.fromARGB(255, 230, 245, 253);
    } else if (key.contains('car')) {
      return const Color.fromARGB(255, 255, 241, 210);
    } else if (key.contains('bike')) {
      return const Color.fromARGB(255, 220, 221, 253);
    }
    return const Color.fromARGB(255, 255, 234, 228);
  }

  Color getOuterBorderColor(String key) {
    if (key.contains('electronic')) {
      return const Color.fromARGB(255, 195, 240, 248);
    } else if (key.contains('car')) {
      return const Color.fromARGB(255, 239, 243, 178);
    } else if (key.contains('bike')) {
      return const Color.fromARGB(255, 189, 216, 233);
    }
    return const Color.fromARGB(255, 250, 219, 206);
  }

  Color getBottomBackgroundColor(String key) {
    if (key.contains('electronic')) {
      return const Color.fromARGB(153, 163, 211, 255);
    } else if (key.contains('car')) {
      return const Color.fromARGB(255, 248, 225, 161);
    } else if (key.contains('bike')) {
      return const Color.fromARGB(255, 178, 179, 253);
    }
    return const Color.fromARGB(255, 252, 212, 195);
  }

  Color getBottomBorderColor(String key) {
    if (key.contains('electronic')) {
      return const Color.fromARGB(255, 152, 230, 241);
    } else if (key.contains('car')) {
      return const Color.fromARGB(255, 241, 239, 81);
    } else if (key.contains('bike')) {
      return const Color.fromARGB(255, 183, 216, 236);
    }
    return const Color.fromARGB(255, 250, 201, 182);
  }
}
