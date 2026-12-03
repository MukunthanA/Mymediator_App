import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_place/google_place.dart';
import 'package:intl/intl.dart';
import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/app_assets.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/comman_headers.dart';
import 'package:mymediator/conts/comman_location.dart';
import 'package:mymediator/conts/fonts_family.dart';
import 'package:mymediator/conts/respovise_helper.dart';
import 'package:mymediator/models/post_detailspro_model.dart';
import 'package:mymediator/providers/api_controller.dart';
import 'package:mymediator/widgets/seller_category_tabs.dart';
import 'package:mymediator/widgets/seller_profile_card.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mymediator/conts/comman_sucess_fail_popup.dart';

class PostProfile extends ConsumerStatefulWidget {
  final int vendorid;
  const PostProfile({super.key, required this.vendorid});

  @override
  ConsumerState<PostProfile> createState() => _PostProfileState();
}

class _PostProfileState extends ConsumerState<PostProfile> {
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
          .read(propertiesPaginationProvider(widget.vendorid).notifier)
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
      ref
          .read(propertiesPaginationProvider(widget.vendorid).notifier)
          .loadNextPage();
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
    final paginationState =
        ref.watch(propertiesPaginationProvider(widget.vendorid));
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
              Icons.campaign_rounded,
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
                  "Vendor Ads Profile",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  "Browse all active listings and vendor information",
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
    PaginationState paginationState,
    AsyncValue profileAsync,
  ) {
    if (paginationState.error != null && paginationState.properties.isEmpty) {
      return _buildErrorWidget(paginationState.error!);
    }

    if (paginationState.properties.isEmpty && paginationState.isLoading) {
      return Center(
        child: CircularProgressIndicator(color: AppColors.primary),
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
              profileImage:
                  profile.imageUrl.isEmpty ? null : profile.imageUrl,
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
                  activeCategory: 'property',
                  vendorId: widget.vendorid,
                ),
                SizedBox(height: 16.h),
                _buildPropertiesGrid(paginationState.properties),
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

  Widget _buildProfileHeader(VendorData? vendor) {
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

  Widget _buildPropertiesGrid(List<PropertyItem> properties) {
    final r = context.responsive;

    if (properties.isEmpty) {
      return Center(
        child: Column(
          children: [
            Icon(Icons.home_outlined, size: 64, color: Colors.grey[400]),
            SizedBox(height: r.spacing(mobile: 16, tablet: 20, desktop: 24)),
            Text(
              'No properties found',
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
      itemCount: properties.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: r.spacing(mobile: 10, tablet: 14, desktop: 18),
        mainAxisSpacing: r.spacing(mobile: 20, tablet: 24, desktop: 28),
        childAspectRatio:
            r.getValue<double>(mobile: 0.67, tablet: 0.74, desktop: 0.80),
      ),
      itemBuilder: (context, index) {
        final property = properties[index];
        return _buildPropertyCard(property);
      },
    );
  }

  Widget _buildPropertyCard(PropertyItem property) {
    final r = context.responsive;

    return GestureDetector(
      onTap: () {
        Get.toNamed(
          RouterConts.propertydescripiton,
          arguments: {
            'actionslug': property.actionSlug ?? '',
            'formtype': 'properties',
            'mobile': property.mobileNumber ?? '',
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
            _buildPropertyImage(property),
            Padding(
              padding: r.padding(mobile: 8, tablet: 10, desktop: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    property.title,
                    style: FontFamilies.poppinsBold.copyWith(
                      color: Colors.black,
                      fontSize: r.fontSize(mobile: 15, tablet: 16, desktop: 17),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(
                      height: r.spacing(mobile: 4, tablet: 5, desktop: 6)),
                  // Description (2 lines alone)
                  Text(
                    (property.description.trim().isNotEmpty)
                        ? property.description.trim()
                        : [property.district, property.city]
                            .where((s) => s.isNotEmpty)
                            .join(' • '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: FontFamilies.poppinsRegular.copyWith(
                      fontSize:
                          r.fontSize(mobile: 12, tablet: 13, desktop: 14),
                      color: AppColors.gray,
                      height: 1.25,
                    ),
                  ),
                  SizedBox(
                      height: r.spacing(mobile: 6, tablet: 8, desktop: 10)),
                  // Price
                  Text(
                    formatIndianCurrency(property.price),
                    style: FontFamilies.poppinsSemiBold.copyWith(
                      fontSize:
                          r.fontSize(mobile: 16, tablet: 17, desktop: 18),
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

  Widget _buildPropertyImage(PropertyItem property) {
    final r = context.responsive;
    final imageHeight =
        r.getValue<double>(mobile: 105, tablet: 120, desktop: 140);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
      child: property.imageUrl != null
          ? Image.network(
              property.imageUrl!,
              fit: BoxFit.cover,
              height: imageHeight,
              width: double.infinity,
              errorBuilder: (_, __, ___) =>
                  _buildDefaultPropertyImage(imageHeight),
            )
          : _buildDefaultPropertyImage(imageHeight),
    );
  }

  Widget _buildDefaultPropertyImage([double height = 105]) {
    return Container(
      height: height,
      width: double.infinity,
      color: Colors.grey[300],
      child: Icon(Icons.image, size: 40, color: Colors.grey[600]),
    );
  }


  Widget _buildLoadingIndicator(PaginationState paginationState) {
    final r = context.responsive;
    if (paginationState.isLoading && paginationState.properties.isNotEmpty) {
      return Padding(
        padding: r.padding(mobile: 20, tablet: 24, desktop: 28),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildNoMoreDataIndicator(PaginationState paginationState) {
    final r = context.responsive;
    if (!paginationState.hasMore &&
        paginationState.properties.isNotEmpty &&
        !paginationState.isLoading) {
      return Padding(
        padding: r.padding(mobile: 20, tablet: 24, desktop: 28),
        child: Center(
          child: Text(
            "No more properties",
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
                  .read(propertiesPaginationProvider(widget.vendorid).notifier)
                  .reset();
              ref
                  .read(propertiesPaginationProvider(widget.vendorid).notifier)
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

String formatIndianCurrency(String? amountStr) {
  if (amountStr == null || amountStr.isEmpty) return '₹0';
  final cleaned = amountStr.replaceAll(',', '');
  final amount = double.tryParse(cleaned);
  if (amount == null) return '₹0';
  final format =
      NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
  return format.format(amount);
}
