import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_place/google_place.dart';
import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/app_assets.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/comman_headers.dart';
import 'package:mymediator/conts/comman_location.dart';
import 'package:mymediator/conts/fonts_family.dart';
import 'package:mymediator/conts/shimmer.dart';
import 'package:mymediator/models/electronic_post_details%20_model.dart';
import 'package:mymediator/models/post_detailspro_model.dart';
import 'package:mymediator/providers/api_controller.dart';
import 'package:mymediator/widgets/seller_category_tabs.dart';
import 'package:mymediator/widgets/seller_profile_card.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mymediator/conts/comman_sucess_fail_popup.dart';

/// Responsive utility class for all screens
class ResponsiveUtils {
  final BuildContext context;

  ResponsiveUtils(this.context);

  double get screenWidth => MediaQuery.of(context).size.width;
  double get screenHeight => MediaQuery.of(context).size.height;

  bool get isMobile => screenWidth < 600;
  bool get isTablet => screenWidth >= 600 && screenWidth < 900;
  bool get isDesktop => screenWidth >= 900;

  double widthPercent(double percent) => screenWidth * (percent / 100);
  double heightPercent(double percent) => screenHeight * (percent / 100);

  double fontSize({required double mobile, double? tablet, double? desktop}) {
    if (isDesktop && desktop != null) return desktop;
    if (isTablet && tablet != null) return tablet;
    return mobile;
  }

  double spacing({required double mobile, double? tablet, double? desktop}) {
    if (isDesktop && desktop != null) return desktop;
    if (isTablet && tablet != null) return tablet;
    return mobile;
  }

  EdgeInsets padding(
      {required double mobile, double? tablet, double? desktop}) {
    final value = spacing(mobile: mobile, tablet: tablet, desktop: desktop);
    return EdgeInsets.all(value);
  }

  EdgeInsets horizontalPadding(
      {required double mobile, double? tablet, double? desktop}) {
    final value = spacing(mobile: mobile, tablet: tablet, desktop: desktop);
    return EdgeInsets.symmetric(horizontal: value);
  }

  EdgeInsets verticalPadding(
      {required double mobile, double? tablet, double? desktop}) {
    final value = spacing(mobile: mobile, tablet: tablet, desktop: desktop);
    return EdgeInsets.symmetric(vertical: value);
  }

  double borderRadius(
      {required double mobile, double? tablet, double? desktop}) {
    if (isDesktop && desktop != null) return desktop;
    if (isTablet && tablet != null) return tablet;
    return mobile;
  }

  double cardWidth({
    double mobilePercent = 70,
    double tabletPercent = 45,
    double desktopPercent = 30,
  }) {
    if (isDesktop) return widthPercent(desktopPercent);
    if (isTablet) return widthPercent(tabletPercent);
    return widthPercent(mobilePercent);
  }

  T getValue<T>({required T mobile, T? tablet, T? desktop}) {
    if (isDesktop && desktop != null) return desktop;
    if (isTablet && tablet != null) return tablet;
    return mobile;
  }
}

extension ResponsiveExtension on BuildContext {
  ResponsiveUtils get responsive => ResponsiveUtils(this);

  double get screenWidth => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;
  bool get isMobile => screenWidth < 600;
  bool get isTablet => screenWidth >= 600 && screenWidth < 900;
  bool get isDesktop => screenWidth >= 900;
}

class ElectronicsPostDetails extends ConsumerStatefulWidget {
  final int vendorid;
  const ElectronicsPostDetails({super.key, required this.vendorid});

  @override
  ConsumerState<ElectronicsPostDetails> createState() =>
      _ElectronicsPostDetailsState();
}

class _ElectronicsPostDetailsState
    extends ConsumerState<ElectronicsPostDetails> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    googlePlace = GooglePlace("AIzaSyDpAwWixX0RpZRLKOibcQmEVS65XVVM_mY");
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(electronicsPaginationProvider(widget.vendorid).notifier)
          .loadInitialData();
    });
  }

  final _addressController = TextEditingController();
  final addressError = ValueNotifier<String?>(null);
  final List<AutocompletePrediction> _predictions = [];

  late GooglePlace googlePlace;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      ref
          .read(electronicsPaginationProvider(widget.vendorid).notifier)
          .loadNextPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final paginationState =
        ref.watch(electronicsPaginationProvider(widget.vendorid));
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
              Icons.devices_rounded,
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
                  "Electronics Vendor Profile",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  "Browse all active electronics listings and vendor details",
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
    electronicPaginationState paginationState,
    AsyncValue profileAsync,
  ) {
    if (paginationState.error != null && paginationState.electronics.isEmpty) {
      return _buildErrorWidget(paginationState.error!);
    }

    if (paginationState.electronics.isEmpty && paginationState.isLoading) {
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
              onLocationTap: () => _showLocation(),
            ),
            error: (err, stack) => CommonHeader(
              userName: "User",
              profileImage: null,
              onLocationTap: () => _showLocation(),
            ),
            data: (profile) => CommonHeader(
              userName: profile.name,
              profileImage:
                  profile.imageUrl.isEmpty ? null : profile.imageUrl,
              onLocationTap: () => _showLocation(),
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
                  activeCategory: 'electronics',
                  vendorId: widget.vendorid,
                ),
                SizedBox(height: 16.h),
                _buildElectronicsGrid(paginationState.electronics),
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

  Widget _buildProfileHeader(electronicVendorData? vendor) {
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

  Widget _buildElectronicsGrid(List<ElectronicsItem> electronics) {
    final r = context.responsive;

    if (electronics.isEmpty) {
      return Center(
        child: Column(
          children: [
            Icon(
              Icons.electrical_services_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            SizedBox(height: r.spacing(mobile: 16, tablet: 20, desktop: 24)),
            Text(
              'No electronics found',
              style: FontFamilies.poppinsSemiBold.copyWith(
                fontSize: r.fontSize(mobile: 16, tablet: 18, desktop: 20),
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    // More columns on wider screens
    final crossAxisCount = r.getValue<int>(mobile: 2, tablet: 3, desktop: 4);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: electronics.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: r.spacing(mobile: 10, tablet: 14, desktop: 18),
        mainAxisSpacing: r.spacing(mobile: 20, tablet: 24, desktop: 28),
        childAspectRatio: 0.62,
      ),
      itemBuilder: (context, index) {
        final electronic = electronics[index];
        return _buildElectronicCard(electronic);
      },
    );
  }

  Widget _buildElectronicCard(ElectronicsItem electronic) {
    final r = context.responsive;

    return GestureDetector(
      onTap: () {
        Get.toNamed(
          RouterConts.electroicsdestails,
          arguments: {
            'actionslug': electronic.actionSlug ?? '',
            'formtype': 'gelectronics',
            'mobile': electronic.mobileNumber ?? '',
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
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildElectronicImage(electronic),
            Padding(
              padding: r.padding(mobile: 8, tablet: 10, desktop: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    electronic.title,
                    style: FontFamilies.poppinsBold.copyWith(
                      color: Colors.black,
                      fontSize: r.fontSize(mobile: 15, tablet: 16, desktop: 17),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: r.spacing(mobile: 4, tablet: 5, desktop: 6)),
                  Text(
                    (electronic.description.trim().isNotEmpty)
                        ? electronic.description.trim()
                        : [electronic.district, electronic.city]
                            .where((s) => s.isNotEmpty)
                            .join(' • '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: FontFamilies.poppinsRegular.copyWith(
                      fontSize: r.fontSize(mobile: 12, tablet: 13, desktop: 14),
                      color: AppColors.gray,
                      height: 1.25,
                    ),
                  ),
                  SizedBox(height: r.spacing(mobile: 4, tablet: 5, desktop: 6)),
                  if ([electronic.district, electronic.city]
                      .any((s) => s.isNotEmpty)) ...[
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          size: r.fontSize(mobile: 13, tablet: 14, desktop: 15),
                          color: Colors.red,
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            [electronic.district, electronic.city]
                                .where((s) => s.isNotEmpty)
                                .join(', '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: FontFamilies.poppinsRegular.copyWith(
                              fontSize:
                                  r.fontSize(mobile: 11, tablet: 12, desktop: 13),
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: r.spacing(mobile: 4, tablet: 5, desktop: 6)),
                  ],
                  Text(
                    "₹${electronic.price}",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FontFamilies.poppinsSemiBold.copyWith(
                      fontSize: r.fontSize(mobile: 15, tablet: 16, desktop: 17),
                      color: Colors.black,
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

  Widget _buildElectronicImage(ElectronicsItem electronic) {
    final r = context.responsive;
    final imageHeight =
        r.getValue<double>(mobile: 105, tablet: 120, desktop: 140);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
      child: electronic.imageUrl != null
          ? Image.network(
              electronic.imageUrl!,
              fit: BoxFit.cover,
              height: imageHeight,
              width: double.infinity,
              errorBuilder: (context, error, stackTrace) {
                return _buildDefaultElectronicImage(imageHeight);
              },
            )
          : _buildDefaultElectronicImage(imageHeight),
    );
  }

  Widget _buildDefaultElectronicImage([double height = 105]) {
    return Container(
      height: height,
      width: double.infinity,
      color: Colors.grey[300],
      child: Icon(Icons.image, size: 40, color: Colors.grey[600]),
    );
  }

  Widget _buildElectronicDetails(ElectronicsItem electronic) {
    final r = context.responsive;

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (electronic.model.isNotEmpty &&
            electronic.model.toLowerCase() != 'null') ...[
          Text(
            electronic.model,
            style: FontFamilies.poppinsRegular.copyWith(
              fontSize: r.fontSize(mobile: 12, tablet: 13, desktop: 14),
              color: AppColors.gray,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: r.spacing(mobile: 4, tablet: 6, desktop: 8)),
        ],
        Text(
          "₹${electronic.price}",
          style: FontFamilies.poppinsSemiBold.copyWith(
            fontSize: r.fontSize(mobile: 15, tablet: 16, desktop: 17),
            color: Colors.black,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildLoadingIndicator(electronicPaginationState paginationState) {
    if (paginationState.isLoading && paginationState.electronics.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        child: const PropertyGridSkeleton(itemCount: 2),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildNoMoreDataIndicator(electronicPaginationState paginationState) {
    final r = context.responsive;
    if (!paginationState.hasMore &&
        paginationState.electronics.isNotEmpty &&
        !paginationState.isLoading) {
      return Padding(
        padding: r.padding(mobile: 20, tablet: 24, desktop: 28),
        child: Center(
          child: Text(
            "No more electronics",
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
          const Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red,
          ),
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
                  .read(electronicsPaginationProvider(widget.vendorid).notifier)
                  .reset();
              ref
                  .read(electronicsPaginationProvider(widget.vendorid).notifier)
                  .loadInitialData();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
            ),
            child: const Text(
              'Retry',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
