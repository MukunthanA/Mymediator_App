import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/app_assets.dart';
import 'package:mymediator/conts/fonts_family.dart';

class SellerCategoryTabs extends StatelessWidget {
  final String activeCategory; // 'property' | 'electronics' | 'car' | 'bike'
  final int vendorId;

  const SellerCategoryTabs({
    super.key,
    required this.activeCategory,
    required this.vendorId,
  });

  @override
  Widget build(BuildContext context) {
    final tabs = [
      {
        'key': 'property',
        'label': 'PROPERTY',
        'icon': AppAssets.homeproperty,
        'route': RouterConts.postprofile,
      },
      {
        'key': 'electronics',
        'label': 'ELECTRONICS',
        'icon': AppAssets.homeelectronics,
        'route': RouterConts.electronicpost,
      },
      {
        'key': 'car',
        'label': 'CAR',
        'icon': AppAssets.homeCar,
        'route': RouterConts.carpost,
      },
      {
        'key': 'bike',
        'label': 'BIKE',
        'icon': AppAssets.homeBike,
        'route': RouterConts.bikepost,
      },
    ];

    return Container(
      padding: EdgeInsets.only(bottom: 12.h),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFE5E7EB), width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: tabs.map((tab) {
          final isActive = tab['key'] == activeCategory;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                if (isActive) return;
                Get.offNamed(
                  tab['route']!,
                  arguments: vendorId,
                  preventDuplicates: false,
                );
              },
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 4.w),
                padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 4.w),
                decoration: BoxDecoration(
                  color: isActive ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(10.r),
                  border: isActive
                      ? Border.all(color: const Color(0xFFE2E8F0), width: 1)
                      : null,
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      tab['icon']!,
                      width: 34.w,
                      height: 34.w,
                      fit: BoxFit.contain,
                    ),
                    SizedBox(height: 6.h),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        tab['label']!,
                        maxLines: 1,
                        style: FontFamilies.poppinsBold.copyWith(
                          fontSize: 10.sp,
                          color: isActive
                              ? const Color(0xFF0F172A)
                              : const Color(0xFF475569),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
