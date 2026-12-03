import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:go_router/go_router.dart';
import 'package:google_place/google_place.dart';
import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/app_assets.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/comman_headers.dart';
import 'package:mymediator/conts/comman_location.dart';
import 'package:mymediator/conts/fonts_family.dart';
import 'package:mymediator/conts/location_controller.dart';
import 'package:mymediator/conts/shimmer.dart';
import 'package:mymediator/models/wishlist_property_model.dart';
import 'package:mymediator/providers/api_Repository.dart';
import 'package:mymediator/providers/api_controller.dart';

class Wishlist extends ConsumerStatefulWidget {
  const Wishlist({super.key});

  @override
  ConsumerState<Wishlist> createState() => _WishlistState();
}

class _WishlistState extends ConsumerState<Wishlist> {
  int selectedtab = 0;

  // Controllers and state variables
  final ScrollController _scrollController = ScrollController();

  // Property
  List<WishlistItem> wishlistProperties = [];
  int currentPropertyPage = 1;
  bool isLoadingProperty = false;
  bool hasMoreProperty = true;

  // Electronics
  List<WishlistItem> wishlistElectronics = [];
  int currentElectronicsPage = 1;
  bool isLoadingElectronics = false;
  bool hasMoreElectronics = true;

  // Car
  List<WishlistItem> wishlistCars = [];
  int currentCarPage = 1;
  bool isLoadingCar = false;
  bool hasMoreCar = true;
  final _addressController = TextEditingController();
  final addressError = ValueNotifier<String?>(null);
  final List<AutocompletePrediction> _predictions = [];
  late ScrollController _tabScrollController;
  late GooglePlace googlePlace;
  // Bike
  List<WishlistItem> wishlistBikes = [];
  int currentBikePage = 1;
  bool isLoadingBike = false;
  bool hasMoreBike = true;

  @override
  void initState() {
    super.initState();

    if (!Get.isRegistered<LocationController>()) {
      Get.put(LocationController());
    }

    selectedtab = 0;
    fetchPropertyWishlist();
    googlePlace = GooglePlace("AIzaSyDpAwWixX0RpZRLKOibcQmEVS65XVVM_mY");
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 100) {
      switch (selectedtab) {
        case 0:
          if (!isLoadingProperty && hasMoreProperty) fetchPropertyWishlist();
          break;
        case 1:
          if (!isLoadingElectronics && hasMoreElectronics)
            fetchElectronicsWishlist();
          break;
        case 2:
          if (!isLoadingCar && hasMoreCar) fetchCarWishlist();
          break;
        case 3:
          if (!isLoadingBike && hasMoreBike) fetchBikeWishlist();
          break;
      }
    }
  }

  Future<void> fetchPropertyWishlist() async {
    if (isLoadingProperty) return;
    setState(() => isLoadingProperty = true);
    try {
      final repo = ApiRepository();
      final newItems =
          await repo.fetchWishlist("property", currentPropertyPage);

      setState(() {
        currentPropertyPage++;
        wishlistProperties.addAll(newItems);
        isLoadingProperty = false;
        hasMoreProperty = newItems.isNotEmpty;
      });
    } catch (e) {
      setState(() => isLoadingProperty = false);
      print("Error fetching property wishlist: $e");
    }
  }

  Future<void> fetchElectronicsWishlist() async {
    if (isLoadingElectronics) return;
    setState(() => isLoadingElectronics = true);
    try {
      final repo = ApiRepository();
      final newItems =
          await repo.fetchWishlist("electronics", currentElectronicsPage);

      setState(() {
        currentElectronicsPage++;
        wishlistElectronics.addAll(newItems);
        isLoadingElectronics = false;
        hasMoreElectronics = newItems.isNotEmpty;
      });
    } catch (e) {
      setState(() => isLoadingElectronics = false);
      print("Error fetching electronics wishlist: $e");
    }
  }

  Future<void> fetchCarWishlist() async {
    if (isLoadingCar) return;
    setState(() => isLoadingCar = true);
    try {
      final repo = ApiRepository();
      final newItems = await repo.fetchWishlist("car", currentCarPage);

      setState(() {
        currentCarPage++;
        wishlistCars.addAll(newItems);
        isLoadingCar = false;
        hasMoreCar = newItems.isNotEmpty;
      });
    } catch (e) {
      setState(() => isLoadingCar = false);
      print("Error fetching car wishlist: $e");
    }
  }

  Future<void> fetchBikeWishlist() async {
    if (isLoadingBike) return;
    setState(() => isLoadingBike = true);
    try {
      final repo = ApiRepository();
      final newItems = await repo.fetchWishlist("bike", currentBikePage);

      setState(() {
        currentBikePage++;
        wishlistBikes.addAll(newItems);
        isLoadingBike = false;
        hasMoreBike = newItems.isNotEmpty;
      });
    } catch (e) {
      setState(() => isLoadingBike = false);
      print("Error fetching bike wishlist: $e");
    }
  }

  void resetPagination() {
    switch (selectedtab) {
      case 0:
        setState(() {
          wishlistProperties.clear();
          currentPropertyPage = 1;
          hasMoreProperty = true;
        });
        fetchPropertyWishlist();
        break;
      case 1:
        setState(() {
          wishlistElectronics.clear();
          currentElectronicsPage = 1;
          hasMoreElectronics = true;
        });
        fetchElectronicsWishlist();
        break;
      case 2:
        setState(() {
          wishlistCars.clear();
          currentCarPage = 1;
          hasMoreCar = true;
        });
        fetchCarWishlist();
        break;
      case 3:
        setState(() {
          wishlistBikes.clear();
          currentBikePage = 1;
          hasMoreBike = true;
        });
        fetchBikeWishlist();
        break;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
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
              color: const Color(0xFFFEE2E2),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: const Icon(
              Icons.favorite_rounded,
              color: Color(0xFFDC2626),
              size: 22,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "My Wishlist",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  "Saved items you're interested in",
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

  Widget _buildModernTabs() {
    final tabs = [
      {'title': 'Property', 'icon': AppAssets.homeproperty},
      {'title': 'Electronics', 'icon': AppAssets.homeelectronics},
      {'title': 'Cars', 'icon': AppAssets.homeCar},
      {'title': 'Bikes', 'icon': AppAssets.homeBike},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final isSelected = selectedtab == index;
          return Padding(
            padding: EdgeInsets.only(right: 10.w),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedtab = index;
                  resetPagination();
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF02487C) : Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF02487C)
                        : const Color(0xFFE2E8F0),
                    width: isSelected ? 1.5 : 1,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: const Color(0xFF02487C).withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      tabs[index]['icon']!,
                      height: 20.r,
                      width: 20.r,
                      color:
                          isSelected ? Colors.white : const Color(0xFF64748B),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      tabs[index]['title']!,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w600,
                        color:
                            isSelected ? Colors.white : const Color(0xFF334155),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            resetPagination();
          },
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              // Full-width edge-to-edge Home-style Header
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

              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 28.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Neat Page Banner
                    _buildPageHeaderBanner(),
                    SizedBox(height: 14.h),
                    // Neat Category Tabs
                    _buildModernTabs(),
                    SizedBox(height: 18.h),
                    // Tab Content
                    if (selectedtab == 0) _buildPropertyContent(),
                    if (selectedtab == 1) _buildElectronicsContent(),
                    if (selectedtab == 2) _buildCarContent(),
                    if (selectedtab == 3) _buildBikeContent(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

  Widget _buildTabItem(int tabIndex, String iconPath, String label) {
    return Tab(
      height: 140,
      child: Container(
        height: 90,
        width: 90,
        decoration: BoxDecoration(
          border: Border.all(
            color: selectedtab == tabIndex
                ? AppColors.lightgray
                : Colors.transparent,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(iconPath,
                  height: tabIndex == 3 ? 40 : 30,
                  width: tabIndex == 3 ? 40 : 30),
              SizedBox(height: tabIndex == 3 ? 2.h : 7.h),
              Text(
                label,
                style: FontFamilies.poppinsBold.copyWith(
                  fontSize: 10.sp,
                  height: 11.88 / 9.4,
                  letterSpacing: 0.0,
                  color: AppColors.dark,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(String type) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 60.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(20.r),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.favorite_border_rounded,
                size: 64.r,
                color: AppColors.primary.withOpacity(0.4),
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              "Your Wishlist is Empty",
              style: FontFamilies.poppinsBold.copyWith(
                fontSize: 16.sp,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 8.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 32.w),
              child: Text(
                "You haven't added any $type to your wishlist yet. Tap the heart icon on any post to add them here.",
                textAlign: TextAlign.center,
                style: FontFamilies.poppinsMedium.copyWith(
                  fontSize: 12.sp,
                  color: Colors.grey.shade500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _gridCrossAxisCount(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 1024) return 4;
    if (width >= 600) return 3;
    return 2;
  }

  SliverGridDelegateWithFixedCrossAxisCount _wishlistGridDelegate(
      BuildContext context) {
    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: _gridCrossAxisCount(context),
      crossAxisSpacing: 14.w,
      mainAxisSpacing: 14.h,
      mainAxisExtent: 200.h,
    );
  }

  Widget _buildWishlistShimmerItem({double? imageHeight}) {
    final resolvedImageHeight = imageHeight ?? 115.h;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(14.r)),
            child: ShimmerContainer(
              width: double.infinity,
              height: resolvedImageHeight,
              borderRadius: BorderRadius.zero,
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(11.w, 9.h, 11.w, 10.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerContainer(
                        width: double.infinity,
                        height: 14.h,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      SizedBox(height: 6.h),
                      ShimmerContainer(
                        width: 96.w,
                        height: 12.h,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ],
                  ),
                  ShimmerContainer(
                    width: 72.w,
                    height: 16.h,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWishlistShimmerGrid({int count = 6}) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: count,
      gridDelegate: _wishlistGridDelegate(context),
      itemBuilder: (context, index) => _buildWishlistShimmerItem(),
    );
  }

  Widget _buildWishlistGridSection({
    required List<WishlistItem> items,
    required bool isLoading,
    required String emptyType,
    required Widget Function(WishlistItem item) itemBuilder,
  }) {
    if (isLoading && items.isEmpty) {
      return _buildWishlistShimmerGrid(count: 6);
    }
    if (!isLoading && items.isEmpty) {
      return _buildEmptyState(emptyType);
    }
    return Column(
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: _wishlistGridDelegate(context),
          itemBuilder: (context, index) => itemBuilder(items[index]),
        ),
        if (isLoading)
          Padding(
            padding: EdgeInsets.only(top: 14.h),
            child: _buildWishlistShimmerGrid(count: 2),
          ),
      ],
    );
  }

  Widget _buildPropertyContent() {
    return _buildWishlistGridSection(
      items: wishlistProperties,
      isLoading: isLoadingProperty,
      emptyType: "properties",
      itemBuilder: _buildPropertyItem,
    );
  }

  Widget _buildWishlistCard({
    required String? imageUrl,
    required String title,
    required String location,
    required String priceText,
    required VoidCallback onTap,
  }) {
    final hasImage = imageUrl != null && imageUrl.trim().isNotEmpty;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: const Color(0xFFE2E8F0),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              offset: const Offset(0, 3),
              blurRadius: 10,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(14.r)),
                  child: hasImage
                      ? Image.network(
                          imageUrl,
                          width: double.infinity,
                          height: 115.h,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                            width: double.infinity,
                            height: 115.h,
                            color: const Color(0xFFF1F5F9),
                            child: Icon(
                              Icons.image_outlined,
                              size: 32.r,
                              color: const Color(0xFF94A3B8),
                            ),
                          ),
                        )
                      : Container(
                          width: double.infinity,
                          height: 115.h,
                          color: const Color(0xFFF1F5F9),
                          child: Icon(
                            Icons.image_outlined,
                            size: 32.r,
                            color: const Color(0xFF94A3B8),
                          ),
                        ),
                ),
                Positioned(
                  top: 8.h,
                  right: 8.w,
                  child: Container(
                    padding: EdgeInsets.all(5.r),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.92),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.favorite_rounded,
                      size: 14.r,
                      color: const Color(0xFFEF4444),
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(11.w, 9.h, 11.w, 10.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: FontFamilies.poppinsBold.copyWith(
                            fontSize: 13.5.sp,
                            height: 1.25,
                            color: const Color(0xFF0F172A),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (location.isNotEmpty) ...[
                          SizedBox(height: 4.h),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.location_on_rounded,
                                size: 13.r,
                                color: const Color(0xFFEF4444),
                              ),
                              SizedBox(width: 4.w),
                              Expanded(
                                child: Text(
                                  location,
                                  style: FontFamilies.poppinsRegular.copyWith(
                                    fontSize: 11.5.sp,
                                    color: const Color(0xFF64748B),
                                    height: 1.2,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                    Text(
                      priceText,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: FontFamilies.poppinsBold.copyWith(
                        fontSize: 15.sp,
                        color: const Color(0xFF02487C),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPropertyItem(WishlistItem item) {
    final locationParts = [item.wishable?.district, item.wishable?.city]
        .where((s) => s != null && s.trim().isNotEmpty)
        .join(', ');
    final location = locationParts.isNotEmpty
        ? locationParts
        : (item.wishable?.address?.toString().trim().isNotEmpty == true
            ? item.wishable!.address!.toString().trim()
            : (item.wishable?.description?.trim() ?? ''));

    return _buildWishlistCard(
      imageUrl: (item.wishable?.image ?? item.wishable?.imageUrl)?.toString(),
      title: item.wishable?.propertyName?.toString() ?? 'Property',
      location: location,
      priceText: item.wishable?.amount != null
          ? formatToLakhs(item.wishable!.amount!)
          : '₹0',
      onTap: () {
        Get.toNamed(
          RouterConts.propertydescripiton,
          arguments: {
            'actionslug': item.wishable?.actionSlug ?? '',
            'formtype': 'properties',
            'mobile': item.wishable?.mobileNumber ?? '',
          },
        );
      },
    );
  }

  Widget _buildElectronicsContent() {
    return _buildWishlistGridSection(
      items: wishlistElectronics,
      isLoading: isLoadingElectronics,
      emptyType: "electronics",
      itemBuilder: _buildElectronicsItem,
    );
  }

  Widget _buildElectronicsItem(WishlistItem item) {
    final String? imageUrl = item.wishable?.imageUrl ?? item.wishable?.image;
    return _buildWishlistCard(
      imageUrl: imageUrl,
      title: item.wishable?.title?.toString() ?? 'Electronics',
      location: item.wishable?.address?.toString() ?? '',
      priceText: item.wishable?.price != null
          ? formatToLakhs(
              double.tryParse(item.wishable!.price!.toString()) ?? 0)
          : '₹0',
      onTap: () {
        Get.toNamed(
          RouterConts.electroicsdestails,
          arguments: {
            'actionslug': item.wishable?.actionSlug ?? '',
            'formtype': 'gelectronics',
            'mobile': item.wishable?.mobileNumber ?? '',
          },
        );
      },
    );
  }

  Widget _buildCarContent() {
    return _buildWishlistGridSection(
      items: wishlistCars,
      isLoading: isLoadingCar,
      emptyType: "cars",
      itemBuilder: _buildCarItem,
    );
  }

  Widget _buildCarItem(WishlistItem item) {
    final String? imageUrl = item.wishable?.imageUrl ?? item.wishable?.image;
    return _buildWishlistCard(
      imageUrl: imageUrl,
      title: item.wishable?.title?.toString() ?? 'Car',
      location: item.wishable?.address?.toString() ??
          item.wishable?.district?.toString() ??
          '',
      priceText: item.wishable?.price != null
          ? formatToLakhs(
              double.tryParse(item.wishable!.price!.toString()) ?? 0)
          : '₹0',
      onTap: () {
        Get.toNamed(
          RouterConts.cardestails,
          arguments: {
            'actionslug': item.wishable?.actionSlug ?? '',
            'formtype': 'gcar',
            'mobile': item.wishable?.mobileNumber ?? '',
          },
        );
      },
    );
  }

  Widget _buildBikeContent() {
    return _buildWishlistGridSection(
      items: wishlistBikes,
      isLoading: isLoadingBike,
      emptyType: "bikes",
      itemBuilder: _buildBikeItem,
    );
  }

  Widget _buildBikeItem(WishlistItem item) {
    final String? imageUrl = item.wishable?.imageUrl ?? item.wishable?.image;
    return _buildWishlistCard(
      imageUrl: imageUrl,
      title: item.wishable?.title?.toString() ?? 'Bike',
      location: item.wishable?.district?.toString() ??
          item.wishable?.address?.toString() ??
          '',
      priceText: item.wishable?.price != null
          ? formatToLakhs(
              double.tryParse(item.wishable!.price!.toString()) ?? 0)
          : '₹0',
      onTap: () {
        Get.toNamed(
          RouterConts.bikedestails,
          arguments: {
            'actionslug': item.wishable?.actionSlug ?? '',
            'formtype': 'gbike',
            'mobile': item.wishable?.mobileNumber ?? '',
          },
        );
      },
    );
  }

  String formatToLakhs(dynamic amount) {
    if (amount == null) return '₹0';
    final cleaned = amount.toString().replaceAll(',', '').trim();
    final parsed = double.tryParse(cleaned);
    if (parsed == null) return '₹0';
    final format =
        NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    return format.format(parsed);
  }
}
