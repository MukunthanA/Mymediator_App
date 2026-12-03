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
import 'package:mymediator/models/subcripition_model.dart';
import 'package:mymediator/providers/api_controller.dart';

class SubscriptionHistoryPage extends ConsumerStatefulWidget {
  const SubscriptionHistoryPage({super.key});

  @override
  ConsumerState<SubscriptionHistoryPage> createState() =>
      _SubscriptionHistoryPageState();
}

class _SubscriptionHistoryPageState
    extends ConsumerState<SubscriptionHistoryPage> {
  final _addressController = TextEditingController();
  final addressError = ValueNotifier<String?>(null);
  final List<AutocompletePrediction> _predictions = [];
  late GooglePlace googlePlace;

  final ScrollController _scrollController = ScrollController();
  int _currentPage = 1;
  bool _isLoadingMore = false;
  List<SubscriptionHistory> _allSubscriptions = [];
  bool _hasMoreData = true;

  @override
  void initState() {
    super.initState();
    googlePlace = GooglePlace("AIzaSyDpAwWixX0RpZRLKOibcQmEVS65XVVM_mY");
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent * 0.8 &&
        !_isLoadingMore &&
        _hasMoreData) {
      _loadMoreData();
    }
  }

  Future<void> _loadMoreData() async {
    if (_isLoadingMore || !_hasMoreData) return;

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final nextPage = _currentPage + 1;
      final result =
          await ref.read(subscriptionHistoryProvider(nextPage).future);

      if (result.history.isEmpty ||
          result.pagination.currentPage >= result.pagination.totalPages) {
        setState(() {
          _hasMoreData = false;
        });
      } else {
        setState(() {
          _allSubscriptions.addAll(result.history);
          _currentPage = nextPage;
        });
      }
    } catch (e) {
      print("Error loading more data: $e");
    } finally {
      setState(() {
        _isLoadingMore = false;
      });
    }
  }

  List<SubscriptionHistory> _getActiveSubscriptions(
      List<SubscriptionHistory> all) {
    return all
        .where((sub) =>
            sub.subscriptionStatus.toLowerCase() == 'active' ||
            sub.isCurrent == true)
        .toList();
  }

  List<SubscriptionHistory> _getExpiredSubscriptions(
      List<SubscriptionHistory> all) {
    return all
        .where((sub) =>
            sub.subscriptionStatus.toLowerCase() == 'expired' ||
            sub.subscriptionStatus.toLowerCase() == 'cancelled')
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);
    final subscriptionAsync =
        ref.watch(subscriptionHistoryProvider(_currentPage));

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: subscriptionAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Error: ${error.toString()}'),
                SizedBox(height: 16.h),
                ElevatedButton(
                  onPressed: () {
                    ref.invalidate(subscriptionHistoryProvider(_currentPage));
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
          data: (model) {
            if (_currentPage == 1) {
              _allSubscriptions = List.from(model.history);
              _hasMoreData =
                  model.pagination.currentPage < model.pagination.totalPages;
            }

            final activeSubscriptions =
                _getActiveSubscriptions(_allSubscriptions);
            final expiredSubscriptions =
                _getExpiredSubscriptions(_allSubscriptions);

            return Column(
              children: [
                // Full-width Home-style Header
                _buildHeader(profileAsync),

                Expanded(
                  child: CustomScrollView(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                        sliver: SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSubscriptionBanner(),
                              SizedBox(height: 18.h),
                              Text(
                                "Active Plans",
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                // Active subscriptions list
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  sliver: activeSubscriptions.isEmpty
                      ? SliverToBoxAdapter(
                          child: Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 20.h),
                              child: Text(
                                "No active subscriptions",
                                style: FontFamilies.poppinsMedium.copyWith(
                                  fontSize: 14.sp,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ),
                        )
                      : SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final sub = activeSubscriptions[index];
                              return _buildSubscriptionItem(sub);
                            },
                            childCount: activeSubscriptions.length,
                          ),
                        ),
                ),

                SliverPadding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 25.h),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      Text(
                        "Expired",
                        style: FontFamilies.poppinsExtraBold.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                          height: 17.66 / 15.14,
                          letterSpacing: 0,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 25.h),
                    ]),
                  ),
                ),

                // Expired subscriptions list
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  sliver: expiredSubscriptions.isEmpty
                      ? SliverToBoxAdapter(
                          child: Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 20.h),
                              child: Text(
                                "No expired subscriptions",
                                style: FontFamilies.poppinsMedium.copyWith(
                                  fontSize: 14.sp,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ),
                        )
                      : SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final sub = expiredSubscriptions[index];
                              return _buildSubscriptionexpiredItem(sub);
                            },
                            childCount: expiredSubscriptions.length,
                          ),
                        ),
                ),

                // Loading indicator for pagination
                if (_isLoadingMore)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      child: const Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                  ),

                // Bottom padding
                SliverToBoxAdapter(
                  child: SizedBox(height: 20.h),
                ),
              ],
            ),
          ),
        ],
      );
    },
  ),
),
);
}

Widget _buildSubscriptionBanner() {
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
          color: const Color(0xFFFEF3C7),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: const Icon(
          Icons.workspace_premium_rounded,
          color: Color(0xFFD97706),
          size: 22,
        ),
      ),
      SizedBox(width: 12.w),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Subscription History",
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF0F172A),
                letterSpacing: -0.3,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              "Your active packages and past billing history",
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

Widget _buildSubscriptionItem(SubscriptionHistory sub) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9.07),
        border: Border.all(
          color: const Color(0xFFEDEBEB),
          width: 0.82,
        ),
      ),
      child: Row(
        children: [
          Image.asset(
            AppAssets.subscriptionstaticimages,
            height: 60.h,
            width: 60.w,
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sub.planName,
                  style: FontFamilies.poppinsBold.copyWith(
                    fontSize: 15.14.sp,
                    fontWeight: FontWeight.w700,
                    height: 17.66 / 15.14,
                    letterSpacing: 0,
                    color: Colors.black,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 4.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Starting date : ${_formatDate(sub.startsAt)}",
                      style: FontFamilies.poppinsMedium.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        height: 1.0,
                        letterSpacing: 0,
                        color: const Color(0xFF575757),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      "Ads No: ${sub.uploadCount}/${sub.uploadLimit}",
                      style: FontFamilies.poppinsMedium.copyWith(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF575757),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "End Date: ${_formatDate(sub.endsAt)}",
                      style: FontFamilies.poppinsMedium.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF575757),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      "₹ ${sub.planPrice}",
                      style: FontFamilies.poppinsBold.copyWith(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                        height: 17.66 / 15.14,
                        letterSpacing: 0,
                        color: Colors.black,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionexpiredItem(SubscriptionHistory sub) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9.07),
        border: Border.all(
          color: const Color(0xFFEDEBEB),
          width: 0.82,
        ),
      ),
      child: Row(
        children: [
          Image.asset(
            AppAssets.subscriptionstaticimages,
            height: 60.h,
            width: 60.w,
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sub.planName,
                  style: FontFamilies.poppinsBold.copyWith(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w700,
                    height: 17.66 / 15.14,
                    letterSpacing: 0,
                    color: Colors.black,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 10.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Start : ${_formatDate(sub.startsAt)}",
                      style: FontFamilies.poppinsMedium.copyWith(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        height: 1.0,
                        letterSpacing: 0,
                        color: const Color(0xFF575757),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      "End : ${_formatDate(sub.endsAt)}",
                      style: FontFamilies.poppinsMedium.copyWith(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF575757),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "₹ ${sub.planPrice}",
                      style: FontFamilies.poppinsBold.copyWith(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                        height: 17.66 / 15.14,
                        letterSpacing: 0,
                        color: Colors.black,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (sub.isCurrent != true &&
                        !(double.tryParse(sub.planPrice) == 0 ||
                            sub.planName.toLowerCase().contains('free')))
                      ElevatedButton(
                        onPressed: () {
                          // Handle renewal action
                          _handleRenewal(sub);
                          
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF02487C),
                          minimumSize: Size(101.w, 26.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.88),
                          ),
                        ),
                        child: Text(
                          "Renewal",
                          style: FontFamilies.poppinsExtraBold.copyWith(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0,
                            color: Colors.white,
                          ),
                        ),
                      )
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleRenewal(SubscriptionHistory sub) {
    // Navigate to subscription page or show renewal dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          "Renew Subscription",
          style: FontFamilies.poppinsBold.copyWith(fontSize: 16.sp),
        ),
        content: Text(
          "Would you like to renew ${sub.planName} plan for ₹${sub.planPrice}?",
          style: FontFamilies.poppinsMedium.copyWith(fontSize: 14.sp),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "Cancel",
              style: FontFamilies.poppinsMedium.copyWith(
                color: Colors.grey,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Add your renewal logic here
              Get.toNamed(RouterConts.packagescreen);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF02487C),
            ),
            child: Text(
              "Renew",
              style: FontFamilies.poppinsBold.copyWith(
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
    } catch (e) {
      return dateStr;
    }
  }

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
}
