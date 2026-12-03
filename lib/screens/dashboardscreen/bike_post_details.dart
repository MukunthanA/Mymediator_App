import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:google_place/google_place.dart';
import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/comman_headers.dart';
import 'package:mymediator/conts/comman_location.dart';
import 'package:mymediator/conts/fonts_family.dart';
import 'package:mymediator/conts/respovise_helper.dart';
import 'package:mymediator/models/bike_post_details_model.dart';
import 'package:mymediator/providers/api_controller.dart';
import 'package:mymediator/widgets/seller_category_tabs.dart';
import 'package:mymediator/widgets/seller_profile_card.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mymediator/conts/comman_sucess_fail_popup.dart';
import 'package:mymediator/conts/shimmer.dart';

class BikePostDetails extends ConsumerStatefulWidget {
  final int vendorid;
  const BikePostDetails({super.key, required this.vendorid});

  @override
  ConsumerState<BikePostDetails> createState() => _BikePostDetailsState();
}

class _BikePostDetailsState extends ConsumerState<BikePostDetails> {
  final ScrollController _scrollController = ScrollController();
  final _addressController = TextEditingController();
  final addressError = ValueNotifier<String?>(null);
  final List<AutocompletePrediction> _predictions = [];

  late GooglePlace googlePlace;

  @override
  void initState() {
    super.initState();
    googlePlace = GooglePlace("AIzaSyDpAwWixX0RpZRLKOibcQmEVS65XVVM_mY");
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(bikePaginationProvider(widget.vendorid).notifier)
          .loadInitialData();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      ref.read(bikePaginationProvider(widget.vendorid).notifier).loadNextPage();
    }
  }

  void _showLocation() {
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

  @override
  Widget build(BuildContext context) {
    final paginationState = ref.watch(bikePaginationProvider(widget.vendorid));
    final profileAsync = ref.watch(profileProvider);
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(child: _buildBody(paginationState, profileAsync)),
    );
  }

  Widget _buildBanner() {
    return Container(
      width: double.infinity,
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
              Icons.two_wheeler_rounded,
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
                  "Bike Vendor Profile",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  "Browse all active bike listings and vendor details",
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

  Widget _buildBody(
    BikePaginationState paginationState,
    AsyncValue profileAsync,
  ) {
    if (paginationState.error != null && paginationState.bikes.isEmpty) {
      return _buildErrorWidget(paginationState.error!);
    }

    if (paginationState.bikes.isEmpty && paginationState.isLoading) {
      return SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
          child: Column(
            children: [
              ShimmerContainer(
                width: double.infinity,
                height: 120.h,
                borderRadius: BorderRadius.circular(12.r),
              ),
              SizedBox(height: 16.h),
              ShimmerCircle(diameter: 90.r),
              SizedBox(height: 16.h),
              const PropertyGridSkeleton(itemCount: 4),
            ],
          ),
        ),
      );
    }

    final r = context.responsive;

    return SingleChildScrollView(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Edge-to-edge CommonHeader
          profileAsync.when(
            loading: () => CommonHeader(
              userName: "User",
              profileImage: null,
              onLocationTap: _showLocation,
            ),
            error: (err, stack) => CommonHeader(
              userName: "User",
              profileImage: null,
              onLocationTap: _showLocation,
            ),
            data: (profile) => CommonHeader(
              userName: profile.name,
              profileImage: profile.imageUrl.isEmpty ? null : profile.imageUrl,
              onLocationTap: _showLocation,
            ),
          ),

          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: r.spacing(mobile: 16, tablet: 24, desktop: 36),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 14.h),
                _buildBanner(),
                SizedBox(height: 18.h),
                _buildProfileHeader(paginationState.vendor),
                SizedBox(height: 16.h),
                SellerCategoryTabs(
                  activeCategory: 'bike',
                  vendorId: widget.vendorid,
                ),
                SizedBox(height: 16.h),
                _buildBikesGrid(paginationState.bikes),
                _buildLoadingIndicator(paginationState),
                _buildNoMoreDataIndicator(paginationState),
                SizedBox(height: r.spacing(mobile: 20, tablet: 28, desktop: 36)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(BikeVendorData? vendor) {
    return SellerProfileCard(
      name: vendor?.name ?? "Seller",
      profileImage: vendor?.profileImage,
      onCallTap: () => _handleRequestPhone(vendor?.name),
    );
  }

  Widget _buildDefaultProfileImage([double size = 105]) {
    return Container(
      width: size,
      height: size,
      color: Colors.grey[300],
      child: Icon(Icons.person, size: size * 0.47, color: Colors.grey[600]),
    );
  }

  Widget _buildBikesGrid(List<BikeItem> bikes) {
    final r = context.responsive;

    if (bikes.isEmpty) {
      return Center(
        child: Column(
          children: [
            Icon(Icons.motorcycle, size: 64, color: Colors.grey[400]),
            SizedBox(height: r.spacing(mobile: 16, tablet: 20, desktop: 24)),
            Text(
              'No bikes found',
              style: FontFamilies.poppinsSemiBold.copyWith(
                fontSize: r.fontSize(mobile: 16, tablet: 18, desktop: 20),
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    final crossAxisCount = r.getValue<int>(mobile: 2, tablet: 3, desktop: 4);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: bikes.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: r.spacing(mobile: 10, tablet: 14, desktop: 18),
        mainAxisSpacing: r.spacing(mobile: 20, tablet: 24, desktop: 28),
        childAspectRatio: 0.66,
      ),
      itemBuilder: (context, index) => _buildBikeCard(bikes[index]),
    );
  }

  Widget _buildBikeCard(BikeItem bike) {
    final r = context.responsive;

    return GestureDetector(
      onTap: () {
        Get.toNamed(
          RouterConts.bikedestails,
          arguments: {
            'actionslug': bike.actionSlug ?? '',
            'formtype': 'gbike',
            'mobile': bike.mobileNumber ?? '',
          },
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(
            r.borderRadius(mobile: 12, tablet: 14, desktop: 16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 3,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBikeImage(bike),
            Padding(
              padding: r.padding(mobile: 8, tablet: 10, desktop: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    bike.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FontFamilies.poppinsExtraBold.copyWith(
                      fontSize: r.fontSize(mobile: 14, tablet: 15, desktop: 16),
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(
                      height: r.spacing(mobile: 4, tablet: 5, desktop: 6)),
                  // Brand
                  Text(
                    bike.brand ?? 'No brand',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FontFamilies.poppinsRegular.copyWith(
                      fontSize: r.fontSize(mobile: 12, tablet: 13, desktop: 14),
                      color: AppColors.gray,
                    ),
                  ),
                  SizedBox(
                      height: r.spacing(mobile: 3, tablet: 4, desktop: 5)),
                  // Model
                  Text(
                    bike.model ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FontFamilies.poppinsRegular.copyWith(
                      fontSize: r.fontSize(mobile: 12, tablet: 13, desktop: 14),
                      color: AppColors.gray,
                    ),
                  ),
                  SizedBox(height: r.spacing(mobile: 4, tablet: 5, desktop: 6)),
                  // Price below model in column
                  Text(
                    "₹${bike.price}",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FontFamilies.poppinsSemiBold.copyWith(
                      fontSize: r.fontSize(mobile: 14, tablet: 15, desktop: 16),
                      fontWeight: FontWeight.bold,
                      color: AppColors.black,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBikeImage(BikeItem bike) {
    final r = context.responsive;
    final imageHeight =
        r.getValue<double>(mobile: 105, tablet: 120, desktop: 140);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
      child: bike.imageUrl != null
          ? Image.network(
              bike.imageUrl!,
              fit: BoxFit.cover,
              height: imageHeight,
              width: double.infinity,
              errorBuilder: (_, __, ___) => _buildDefaultBikeImage(imageHeight),
            )
          : _buildDefaultBikeImage(imageHeight),
    );
  }

  Widget _buildDefaultBikeImage([double height = 105]) {
    return Container(
      height: height,
      width: double.infinity,
      color: Colors.grey[300],
      child: Icon(Icons.image, size: 40, color: Colors.grey[600]),
    );
  }

  Widget _buildLoadingIndicator(BikePaginationState paginationState) {
    if (paginationState.isLoading && paginationState.bikes.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        child: const PropertyGridSkeleton(itemCount: 2),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildNoMoreDataIndicator(BikePaginationState paginationState) {
    final r = context.responsive;
    if (!paginationState.hasMore &&
        paginationState.bikes.isNotEmpty &&
        !paginationState.isLoading) {
      return Padding(
        padding: r.padding(mobile: 20, tablet: 24, desktop: 28),
        child: Center(
          child: Text(
            "No more bikes",
            style: FontFamilies.poppinsSemiBold.copyWith(
              fontSize: r.fontSize(mobile: 14, tablet: 15, desktop: 16),
              color: Colors.grey,
            ),
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Future<void> _handleRequestPhone(String? vendorName) async {
    final r = context.responsive;
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.call, color: AppColors.primary, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "Request Phone Number",
                    style: FontFamilies.poppinsBold.copyWith(
                      fontSize: r.fontSize(mobile: 15, tablet: 16, desktop: 17),
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
            content: Text(
              "Are you sure you want to request the seller's phone number?",
              style: FontFamilies.poppinsRegular.copyWith(
                fontSize: r.fontSize(mobile: 13, tablet: 14, desktop: 15),
                color: Colors.grey.shade700,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(
                  "Cancel",
                  style: FontFamilies.poppinsSemiBold.copyWith(
                    fontSize: r.fontSize(mobile: 13, tablet: 14, desktop: 15),
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  "Yes, Request",
                  style: FontFamilies.poppinsSemiBold.copyWith(
                    fontSize: r.fontSize(mobile: 13, tablet: 14, desktop: 15),
                  ),
                ),
              ),
            ],
          ),
        );
        if (confirmed == true) {
          Get.toNamed(
            RouterConts.chatDetail,
            arguments: {
              'partnerId': widget.vendorid,
              'partnerName': vendorName ?? 'Seller',
              'initialMessage': 'Hello,Can i get your number please',
            },
          );
        }
  }

  Widget _buildErrorWidget(String error) {
    final r = context.responsive;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          SizedBox(height: r.spacing(mobile: 16, tablet: 20, desktop: 24)),
          Text(
            'Error loading data',
            style: FontFamilies.poppinsSemiBold.copyWith(
              fontSize: r.fontSize(mobile: 16, tablet: 18, desktop: 20),
              color: Colors.red,
            ),
          ),
          SizedBox(height: r.spacing(mobile: 8, tablet: 10, desktop: 12)),
          Text(
            error,
            style: FontFamilies.poppinsRegular.copyWith(
              fontSize: r.fontSize(mobile: 14, tablet: 15, desktop: 16),
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: r.spacing(mobile: 16, tablet: 20, desktop: 24)),
          ElevatedButton(
            onPressed: () {
              ref
                  .read(bikePaginationProvider(widget.vendorid).notifier)
                  .reset();
              ref
                  .read(bikePaginationProvider(widget.vendorid).notifier)
                  .loadInitialData();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Retry', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
