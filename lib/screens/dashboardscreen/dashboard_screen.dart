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
import 'package:mymediator/conts/respovise_helper.dart';
import 'package:mymediator/conts/shimmer.dart';

import 'package:mymediator/providers/api_controller.dart';
import 'package:mymediator/screens/dashboardscreen/homepage_screen.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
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
      if (Get.isRegistered<LocationController>()) {
        final locationController = Get.find<LocationController>();
        if (!locationController.hasUserSavedLocation) {
          Future.delayed(const Duration(milliseconds: 500), () {
            locationController.fetchCurrentLocation();
          });
        }
      }
    }
  }

  void _initializeLocation() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (Get.isRegistered<LocationController>()) {
        final locationController = Get.find<LocationController>();
        await locationController.isInitialized;
        if (!locationController.hasUserSavedLocation) {
          locationController.fetchCurrentLocation();
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const HomeScreen(id: 0);
  }

  Widget _buildErrorWidget(ResponsiveUtils responsive) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: responsive.getValue(
              mobile: 64,
              tablet: 72,
              desktop: 80,
            ),
            color: Colors.red[300],
          ),
          SizedBox(
              height: responsive.spacing(
            mobile: 20,
            tablet: 24,
            desktop: 28,
          )),
          Text(
            'Something went wrong',
            style: FontFamilies.poppinsSemiBold.copyWith(
              fontSize: responsive.getValue(
                mobile: 18,
                tablet: 20,
                desktop: 24,
              ),
            ),
          ),
          SizedBox(
              height: responsive.spacing(
            mobile: 12,
            tablet: 14,
            desktop: 16,
          )),
          Text(
            'Please try again later',
            style: FontFamilies.poppinsMedium.copyWith(
              fontSize: responsive.getValue(
                mobile: 14,
                tablet: 15,
                desktop: 16,
              ),
            ),
          ),
          SizedBox(
              height: responsive.spacing(
            mobile: 32,
            tablet: 36,
            desktop: 40,
          )),
          ElevatedButton(
            onPressed: () => ref.refresh(catgoriesProvider),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.green,
              padding: EdgeInsets.symmetric(
                horizontal: responsive.getValue(
                  mobile: 40,
                  tablet: 44,
                  desktop: 48,
                ),
                vertical: responsive.getValue(
                  mobile: 16,
                  tablet: 18,
                  desktop: 20,
                ),
              ),
            ),
            child: Text(
              'Retry',
              style: FontFamilies.poppinsMedium.copyWith(
                color: Colors.white,
                fontSize: responsive.getValue(
                  mobile: 14,
                  tablet: 15,
                  desktop: 16,
                ),
              ),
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

  // ⭐ STATIC IMAGE SELECTION
  String getCategoryImage(String label, ResponsiveUtils responsive) {
    final key = label.toLowerCase();

    if (key.contains("car")) return AppAssets.carnewdashboard;
    if (key.contains("bike")) return AppAssets.bikenewdashboard;
    if (key.contains("electronic")) return AppAssets.electronicnewdashboard;
    if (key.contains("property")) return AppAssets.properynewdashboard;

    return AppAssets.properynewdashboard;
  }

  // ⭐ CATEGORY BOX UI
  Widget categoryBox({
    required ResponsiveUtils responsive,
    required String label,
    required VoidCallback onTap,
  }) {
    final key = label.toLowerCase();

    final outerColor = getOuterBackgroundColor(key);
    final outerBorderColor = getOuterBorderColor(key);
    final bottomColor = getBottomBackgroundColor(key);
    final bottomBorderColor = getBottomBorderColor(key);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: outerColor,
          borderRadius: BorderRadius.circular(
            responsive.borderRadius(
              mobile: 16,
              tablet: 18,
              desktop: 20,
            ),
          ),
          border: Border.all(
            color: outerBorderColor,
            width: responsive.getValue(
              mobile: 0.84,
              tablet: 1.0,
              desktop: 1.2,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0x33777777),
              blurRadius: responsive.getValue(
                mobile: 6,
                tablet: 7,
                desktop: 8,
              ),
              offset: Offset(
                0,
                responsive.getValue(
                  mobile: 4,
                  tablet: 5,
                  desktop: 6,
                ),
              ),
            ),
          ],
        ),
        child: Column(
          children: [
            SizedBox(
                height: responsive.spacing(
              mobile: 16,
              tablet: 18,
              desktop: 20,
            )),
            Expanded(
              child: Center(
                child: Image.asset(
                  getCategoryImage(label, responsive),
                  width: responsive.getValue(
                    mobile: 70,
                    tablet: 80,
                    desktop: 90,
                  ),
                  height: responsive.getValue(
                    mobile: 70,
                    tablet: 80,
                    desktop: 90,
                  ),
                  fit: BoxFit.contain,
                ),
              ),
            ),
            ClipRRect(
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(
                  responsive.borderRadius(
                    mobile: 16,
                    tablet: 18,
                    desktop: 20,
                  ),
                ),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: responsive.getValue(
                    mobile: 7.8,
                    tablet: 8.5,
                    desktop: 9.2,
                  ),
                  sigmaY: responsive.getValue(
                    mobile: 7.8,
                    tablet: 8.5,
                    desktop: 9.2,
                  ),
                ),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    vertical: responsive.getValue(
                      mobile: 12,
                      tablet: 14,
                      desktop: 16,
                    ),
                  ),
                  decoration: BoxDecoration(
                    color: bottomColor,
                    border: Border.all(
                      color: bottomBorderColor,
                      width: responsive.getValue(
                        mobile: 0.84,
                        tablet: 1.0,
                        desktop: 1.2,
                      ),
                    ),
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(
                        responsive.borderRadius(
                          mobile: 16,
                          tablet: 18,
                          desktop: 20,
                        ),
                      ),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: responsive.getValue(
                          mobile: 16,
                          tablet: 17,
                          desktop: 18,
                        ),
                        color: Colors.black,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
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

  // COLORS
  Color getOuterBackgroundColor(String key) {
    if (key.contains('electronic')) return const Color(0xFFE6F5FD);
    if (key.contains('car')) return const Color(0xFFFFF1D2);
    if (key.contains('bike')) return const Color(0xFFDCDDFD);
    return const Color(0xFFFFEAE4); // default property
  }

  Color getOuterBorderColor(String key) {
    if (key.contains('electronic')) return const Color(0xFFC3F0F8);
    if (key.contains('car')) return const Color(0xFFEFF3B2);
    if (key.contains('bike')) return const Color(0xFFBDD8E9);
    return const Color(0xFFFADBCE); // default
  }

  Color getBottomBackgroundColor(String key) {
    if (key.contains('electronic')) return const Color(0x99A3D3FF);
    if (key.contains('car')) return const Color(0xFFF8E1A1);
    if (key.contains('bike')) return const Color(0xFFB2B3FD);
    return const Color(0xFFFCD4C3);
  }

  Color getBottomBorderColor(String key) {
    if (key.contains('electronic')) return const Color(0xFF98E6F1);
    if (key.contains('car')) return const Color(0xFFF1EF51);
    if (key.contains('bike')) return const Color(0xFFB7D8EC);
    return const Color(0xFFFAC9B6);
  }
}
