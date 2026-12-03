import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/app_assets.dart';
import 'package:mymediator/conts/app_colors.dart';

import 'package:mymediator/conts/shimmer.dart';
import 'package:mymediator/providers/api_controller.dart';

import 'package:mymediator/conts/comman_headers.dart';

class SubcatorgiesScreen extends ConsumerStatefulWidget {
  final int id;
  final String catcategoryName;
  const SubcatorgiesScreen(
      {super.key, required this.id, required this.catcategoryName});

  @override
  ConsumerState<SubcatorgiesScreen> createState() => _SubcatorgiesScreenState();
}

class _SubcatorgiesScreenState extends ConsumerState<SubcatorgiesScreen> {
  @override
  Widget build(BuildContext context) {
    // Watch the subcategories provider
    final subcategoriesAsync = ref.watch(subcatgoriesProvider(widget.id));

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Home-style Header
              const CommonHeader(),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                child: Container(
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
                              widget.catcategoryName,
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF0F172A),
                                letterSpacing: -0.3,
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              "Select a subcategory to browse listings",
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
                ),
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
                            // Refresh the data
                            ref.invalidate(subcatgoriesProvider(widget.id));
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
              Get.toNamed(
                RouterConts.home,
                arguments: subcategory.category?.id,
              );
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
