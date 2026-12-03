import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_place/google_place.dart';
import 'package:mymediator/conts/app_assets.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/comman_headers.dart';
import 'package:mymediator/conts/comman_location.dart';
import 'package:mymediator/conts/fonts_family.dart';
import 'package:mymediator/models/packagescreen/package_screen_model.dart';
import 'package:mymediator/providers/api_Repository.dart';
import 'package:mymediator/providers/api_controller.dart';
import 'package:mymediator/screens/dashboardscreen/Enqurie_form/comman_popup.dart';
import 'package:mymediator/conts/comman_sucess_fail_popup.dart';
import 'package:mymediator/conts/facebook_analytics_service.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class PackageScreen extends ConsumerStatefulWidget {
  const PackageScreen({super.key});

  @override
  ConsumerState<PackageScreen> createState() => _PackageScreenState();
}

class _PackageScreenState extends ConsumerState<PackageScreen> {
  late Razorpay _razorpay;
  bool _isProcessingPayment = false;
  final _addressController = TextEditingController();
  final addressError = ValueNotifier<String?>(null);
  final List<AutocompletePrediction> _predictions = [];
  late GooglePlace googlePlace;

  final List<PlanModel> fallbackPlans = [
    PlanModel(
      id: 1,
      name: 'FREE PLAN ACESS',
      price: '0.00',
      isFree: true,
      duration: '6 Months',
      billingCycle: 'Month',
      uploadLimit: 50,
      current: true,
      description: ['good'],
    ),
    PlanModel(
      id: 2,
      name: 'TESTING PLAN',
      price: '',
      isFree: false,
      duration: '1 Year',
      billingCycle: 'Year',
      uploadLimit: 16,
      current: false,
      description: [
        'test',
        'In other words, he gets up every morning to help people in his community find their dream homeIn other words, he gets up every morning to help people in his community find their dream home'
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    googlePlace = GooglePlace("AIzaSyDpAwWixX0RpZRLKOibcQmEVS65XVVM_mY");
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    _addressController.dispose();
    addressError.dispose();
    super.dispose();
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

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    setState(() {
      _isProcessingPayment = false;
    });

    try {
      // Meta / Facebook App Event: Purchase & Subscribe
      FacebookAnalyticsService.logPurchase(
        packageId: response.orderId ?? response.paymentId ?? '',
        amount: 0.0,
      );

      CommonPopup.show(
        context,
        title: "Payment Successful",
        message: "Your payment is completed successfully.",
        isSuccess: true,
        onOk: () {
          ref.invalidate(subscriptionProvider);
          ref.invalidate(notificationProvider);
        },
      );

      final verifyResponse = await ApiRepository().verifyPayment(
        razorpayOrderId: response.orderId ?? '',
        razorpayPaymentId: response.paymentId ?? '',
        razorpaySignature: response.signature ?? '',
      );

      if (verifyResponse.success) {
        ref.invalidate(subscriptionProvider);
        ref.invalidate(notificationProvider);
      } else {
        if (!mounted) return;
        CommonPopup.show(
          context,
          title: "Verification Failed",
          message: verifyResponse.message,
        );
      }
    } catch (e) {
      if (!mounted) return;
      CommonPopup.show(
        context,
        title: "Error",
        message: "Payment verification failed. Please contact support.",
      );
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    setState(() {
      _isProcessingPayment = false;
    });

    CommonPopup.show(
      context,
      title: "Payment Failed",
      message: "Payment was unsuccessful. Please try again.",
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    setState(() {
      _isProcessingPayment = false;
    });

    showCommonPopup(
      context: context,
      type: PopupType.success,
      message: 'External Wallet Selected: ${response.walletName}',
    );
  }

  Future<void> _initiatePayment(int planId) async {
    if (_isProcessingPayment) return;

    setState(() {
      _isProcessingPayment = true;
    });

    try {
      final subscribeResponse = await ApiRepository().subscribePlan(planId);

      var options = {
        'key': subscribeResponse.razorpayKey,
        'amount': subscribeResponse.amount,
        'currency': subscribeResponse.currency,
        'name': 'MyMediator',
        'description': subscribeResponse.subscription.subscriptionStatus,
        'order_id': subscribeResponse.razorpayOrderId,
        'prefill': {
          'contact': subscribeResponse.phone,
          'email': subscribeResponse.email,
          'name': subscribeResponse.name,
        },
        'theme': {
          'color': '#${AppColors.primary.value.toRadixString(16).substring(2)}',
        },
      };

      // Meta / Facebook App Event: Initiate Checkout
      final num? rawAmount = num.tryParse('${subscribeResponse.amount}');
      final double totalAmount = (rawAmount != null ? rawAmount / 100.0 : 0.0);
      FacebookAnalyticsService.logInitiateCheckout(
        packageId: '$planId',
        amount: totalAmount,
      );

      _razorpay.open(options);
    } catch (e) {
      setState(() {
        _isProcessingPayment = false;
      });

      if (!mounted) return;
      CommonPopup.show(
        context,
        title: "Error",
        message: "Failed to initiate payment. Please try again.",
      );
    }
  }

  Color _getPlanColor(PlanModel plan, int index) {
    final name = plan.name.toLowerCase();
    if (name.contains('free')) {
      return const Color(0xFF14B8A6); // Teal (matches Image 1)
    } else if (name.contains('test')) {
      return const Color(0xFF0284C7); // Ocean Blue (matches Image 2)
    } else if (name.contains('gold')) {
      return const Color(0xFFD97706);
    } else if (name.contains('basic')) {
      return const Color(0xFFF97316);
    } else {
      return index % 2 == 0 ? const Color(0xFF14B8A6) : const Color(0xFF0284C7);
    }
  }

  Widget _buildPageHeaderBanner() {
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
              Icons.workspace_premium_rounded,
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
                  "Subscription Packages",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  "Choose a plan to boost and feature your listings",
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
    final subscriptionAsync = ref.watch(subscriptionProvider);
    final profileAsync = ref.watch(profileProvider);

    List<PlanModel> displayPlans = fallbackPlans;
    subscriptionAsync.whenData((data) {
      if (data.plans.isNotEmpty) {
        displayPlans = data.plans;
      }
    });

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Edge-to-edge CommonHeader
            profileAsync.when(
              loading: () => CommonHeader(
                showBack: false,
                userName: "User",
                profileImage: null,
                onLocationTap: _openLocationPopup,
              ),
              error: (err, stack) => CommonHeader(
                showBack: false,
                userName: "User",
                profileImage: null,
                onLocationTap: _openLocationPopup,
              ),
              data: (profile) => CommonHeader(
                showBack: false,
                userName: profile.name,
                profileImage:
                    profile.imageUrl.isEmpty ? null : profile.imageUrl,
                onLocationTap: _openLocationPopup,
              ),
            ),

            // Main Content Area with Mint-to-White gradient and pull-to-refresh
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFFE8F7F9),
                      Color(0xFFE0F4F7),
                      Color(0xFFEAF8F8),
                      Colors.white,
                    ],
                    stops: [0.0, 0.35, 0.7, 1.0],
                  ),
                ),
                child: RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () async {
                    ref.refresh(subscriptionProvider);
                    ref.refresh(profileProvider);
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    child: Column(
                      children: [
                        SizedBox(height: 14.h),

                        // Page Banner matching other pages
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: _buildPageHeaderBanner(),
                        ),

                        SizedBox(height: 14.h),

                        // Top Illustration
                        Image.asset(
                          AppAssets.packagepagesub,
                          width: 250.w,
                          height: 145.h,
                          fit: BoxFit.contain,
                        ),

                        SizedBox(height: 16.h),

                        // Card Carousel
                        CarouselSlider(
                          options: CarouselOptions(
                            height: 530.h,
                            enlargeCenterPage: true,
                            enlargeFactor: 0.16,
                            viewportFraction: 0.84,
                            enableInfiniteScroll: displayPlans.length > 1,
                            autoPlay: false,
                          ),
                          items: displayPlans.asMap().entries.map((entry) {
                            final index = entry.key;
                            final plan = entry.value;
                            final planColor = _getPlanColor(plan, index);

                            return Container(
                              margin: EdgeInsets.symmetric(vertical: 8.h),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24.r),
                                border: Border.all(
                                  color: planColor,
                                  width: 2.0,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: planColor.withOpacity(0.14),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  // ─── Colored Header Block ───────────────────────
                                  Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.symmetric(
                                        vertical: 14.h, horizontal: 16.w),
                                    decoration: BoxDecoration(
                                      color: planColor,
                                      borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(21.r),
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        // RECOMMENDED Badge
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 14.w, vertical: 3.5.h),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(0.24),
                                            borderRadius:
                                                BorderRadius.circular(16.r),
                                          ),
                                          child: Text(
                                            "RECOMMENDED",
                                            style: TextStyle(
                                              fontSize: 10.sp,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                              letterSpacing: 1.2,
                                            ),
                                          ),
                                        ),
                                        SizedBox(height: 8.h),
                                        Text(
                                          plan.name.toUpperCase(),
                                          textAlign: TextAlign.center,
                                          style: FontFamilies.poppinsExtraBold
                                              .copyWith(
                                            fontSize: 17.5.sp,
                                            fontWeight: FontWeight.w800,
                                            fontStyle: FontStyle.italic,
                                            color: Colors.white,
                                            letterSpacing: 0.8,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // ─── Card Body ───────────────────────────────────
                                  Expanded(
                                    child: Padding(
                                      padding: EdgeInsets.fromLTRB(
                                          16.w, 14.h, 16.w, 16.h),
                                      child: Column(
                                        children: [
                                          // Price (if available)
                                          if (plan.price.isNotEmpty &&
                                              plan.price != "null" &&
                                              plan.price != "") ...[
                                            Text(
                                              plan.price.startsWith("₹")
                                                  ? plan.price
                                                  : "₹${plan.price}",
                                              style: FontFamilies.poppinsExtraBold
                                                  .copyWith(
                                                fontSize: 32.sp,
                                                fontWeight: FontWeight.w900,
                                                fontStyle: FontStyle.italic,
                                                color: const Color(0xFF0F172A),
                                              ),
                                            ),
                                            SizedBox(height: 10.h),
                                          ],

                                          // Badges: Duration & Upload limit
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              if (plan.duration.isNotEmpty) ...[
                                                Container(
                                                  padding: EdgeInsets.symmetric(
                                                      horizontal: 12.w,
                                                      vertical: 5.h),
                                                  decoration: BoxDecoration(
                                                    color: planColor
                                                        .withOpacity(0.1),
                                                    borderRadius:
                                                        BorderRadius.circular(16.r),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      Icon(
                                                        Icons
                                                            .hourglass_empty_rounded,
                                                        size: 13.r,
                                                        color: planColor,
                                                      ),
                                                      SizedBox(width: 4.w),
                                                      Text(
                                                        plan.duration.toUpperCase(),
                                                        style: TextStyle(
                                                          fontSize: 11.sp,
                                                          fontWeight: FontWeight.w700,
                                                          fontStyle: FontStyle.italic,
                                                          color: planColor,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                SizedBox(width: 8.w),
                                              ],
                                              Container(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 12.w, vertical: 5.h),
                                                decoration: BoxDecoration(
                                                  color: planColor.withOpacity(0.1),
                                                  borderRadius:
                                                      BorderRadius.circular(16.r),
                                                ),
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Icon(
                                                      Icons.cloud_upload_rounded,
                                                      size: 14.r,
                                                      color: planColor,
                                                    ),
                                                    SizedBox(width: 4.w),
                                                    Text(
                                                      "${plan.uploadLimit} UPLOADS",
                                                      style: TextStyle(
                                                        fontSize: 11.sp,
                                                        fontWeight: FontWeight.w700,
                                                        fontStyle: FontStyle.italic,
                                                        color: planColor,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),

                                          SizedBox(height: 12.h),

                                          // Center Illustration
                                          Image.asset(
                                            AppAssets.packagepageplans,
                                            height: 68.h,
                                            width: 68.w,
                                            fit: BoxFit.contain,
                                          ),

                                          SizedBox(height: 12.h),

                                          // Checklist
                                          Expanded(
                                            child: SingleChildScrollView(
                                              physics:
                                                  const BouncingScrollPhysics(),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children:
                                                    plan.description.map((desc) {
                                                  return Padding(
                                                    padding:
                                                        EdgeInsets.only(bottom: 8.h),
                                                    child: Row(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment.start,
                                                      children: [
                                                        Container(
                                                          margin: EdgeInsets.only(
                                                              top: 2.h),
                                                          padding:
                                                              EdgeInsets.all(2.r),
                                                          decoration: BoxDecoration(
                                                            color: planColor
                                                                .withOpacity(0.18),
                                                            shape: BoxShape.circle,
                                                          ),
                                                          child: Icon(
                                                            Icons.check_rounded,
                                                            size: 11.r,
                                                            color: planColor,
                                                          ),
                                                        ),
                                                        SizedBox(width: 8.w),
                                                        Expanded(
                                                          child: Text(
                                                            desc,
                                                            style: FontFamilies
                                                                .poppinsMedium
                                                                .copyWith(
                                                              fontSize: 12.sp,
                                                              fontStyle:
                                                                  FontStyle.italic,
                                                              color: const Color(
                                                                  0xFF334155),
                                                              height: 1.35,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  );
                                                }).toList(),
                                              ),
                                            ),
                                          ),

                                          SizedBox(height: 12.h),

                                          // Action Button
                                          if (plan.current) ...[
                                            Container(
                                              width: double.infinity,
                                              height: 42.h,
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFE2E8F0),
                                                borderRadius:
                                                    BorderRadius.circular(22.r),
                                              ),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  const Icon(
                                                    Icons.check_circle_outline_rounded,
                                                    size: 18,
                                                    color: Color(0xFF475569),
                                                  ),
                                                  SizedBox(width: 6.w),
                                                  Text(
                                                    "Active",
                                                    style: FontFamilies
                                                        .poppinsExtraBold
                                                        .copyWith(
                                                      fontSize: 14.sp,
                                                      fontWeight: FontWeight.w700,
                                                      fontStyle: FontStyle.italic,
                                                      color: const Color(0xFF475569),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ] else ...[
                                            SizedBox(
                                              width: double.infinity,
                                              height: 42.h,
                                              child: ElevatedButton(
                                                onPressed: () =>
                                                    _initiatePayment(plan.id),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: planColor,
                                                  foregroundColor: Colors.white,
                                                  elevation: 0,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(22.r),
                                                  ),
                                                ),
                                                child: Text(
                                                  "Subscribe",
                                                  style: FontFamilies
                                                      .poppinsExtraBold
                                                      .copyWith(
                                                    fontSize: 14.5.sp,
                                                    fontWeight: FontWeight.w700,
                                                    fontStyle: FontStyle.italic,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),

                        SizedBox(height: 30.h),
                      ],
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
}
