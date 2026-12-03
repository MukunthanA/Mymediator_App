import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:google_place/google_place.dart';
import 'package:intl/intl.dart';
import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/app_assets.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/comman_headers.dart';
import 'package:mymediator/conts/comman_location.dart';
import 'package:mymediator/conts/fonts_family.dart';
import 'package:mymediator/conts/location_controller.dart';
import 'package:mymediator/conts/page_nation.dart';
import 'package:mymediator/conts/respovise_helper.dart';
import 'package:mymediator/conts/shimmer.dart';

import 'package:mymediator/models/bike_fresh_model.dart';
import 'package:mymediator/models/bike_most_model.dart';
import 'package:mymediator/models/car_fresh_model.dart';
import 'package:mymediator/models/car_most_or_recent_model.dart';
import 'package:mymediator/models/electronics_most_recent.dart';
import 'package:mymediator/models/electronics_popular_model.dart';
import 'package:mymediator/models/most_recent_model.dart';

import 'package:mymediator/providers/api_controller.dart';
import 'package:mymediator/providers/drop_down_api/drop_down_api_controller.dart';
import 'package:mymediator/screens/dashboardscreen/home_menu_drawer.dart';
import 'package:mymediator/screens/dashboardscreen/home_web_header.dart';
import 'package:mymediator/screens/dashboardscreen/maincontainer.dart';
import 'package:mymediator/widgets/ads_widgets.dart';
import 'package:mymediator/widgets/fast_cached_image.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class HomeScreen extends ConsumerStatefulWidget {
  final int id;
  const HomeScreen({super.key, required this.id});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late PropertyServiceController propertyController;
  late ScrollController _propertyScrollController;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int selectedtab = 0;
  int selectedCategory = 0;
  String selectedCategoryId = "0"; // Default to "All"

  int activeIndex = 0;

  final _addressController = TextEditingController();
  final _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _showSuggestions = false;
  String _searchKeyword = '';
  bool _showAllRecentProperties = false;
  final addressError = ValueNotifier<String?>(null);
  final List<AutocompletePrediction> _predictions = [];
  late ScrollController _tabScrollController;
  late GooglePlace googlePlace;

  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(() {
      if (mounted) {
        setState(() {
          _showSuggestions =
              _searchFocusNode.hasFocus && _searchKeyword.trim().isNotEmpty;
        });
      }
    });
    propertyController = Get.put(PropertyServiceController());
    _propertyScrollController = ScrollController();
    googlePlace = GooglePlace("AIzaSyDpAwWixX0RpZRLKOibcQmEVS65XVVM_mY");
    _tabScrollController = ScrollController();

    final idToTabIndex = {1: 0, 2: 1, 3: 2, 4: 3};
    final initialIndex = idToTabIndex[widget.id] ?? 0;

    selectedtab = initialIndex;

    _tabController = TabController(
      length: 4,
      vsync: this,
      initialIndex: initialIndex,
    );

    // Listen to tab change
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      setState(() {
        selectedtab = _tabController.index;
        selectedCategory = 0;
        selectedCategoryId = "0";
      });

      _scrollToTab(_tabController.index);
    });

    // Setup scroll listener for pagination
    _propertyScrollController.addListener(() {
      if (_propertyScrollController.position.pixels ==
          _propertyScrollController.position.maxScrollExtent) {
        if (selectedtab == 0) {
          propertyController.fetchMoreProperties();
        }
      }
    });

    // Delay scroll to allow UI to build
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _scrollToTab(initialIndex);
      if (initialIndex == 0) {
        // Add a small delay to ensure the widget is fully built
        Future.delayed(const Duration(milliseconds: 100), () {
          _loadInitialProperties();
        });
      }

      if (Get.isRegistered<LocationController>()) {
        final loc = Get.find<LocationController>();
        await loc.isInitialized;
        if (!loc.hasUserSavedLocation) {
          await loc.fetchCurrentLocation();
          if (!loc.hasUserSavedLocation && mounted) {
            Future.delayed(const Duration(milliseconds: 600), () {
              if (mounted && !loc.hasUserSavedLocation) {
                showLocationPopup(
                  context: context,
                  googlePlace: googlePlace,
                  addressController: _addressController,
                  addressError: addressError,
                  predictions: _predictions,
                  updatePredictions: (newList) {
                    if (mounted) {
                      setState(() {
                        _predictions
                          ..clear()
                          ..addAll(newList);
                      });
                    }
                  },
                );
              }
            });
          }
        }
      }
    });
  }

  void _loadInitialProperties() {
    // Load initial properties with default filter (All)
    _applyPropertyFilter("0");
  }

  void _applyPropertyFilter(String categoryId) {
    Map<String, String> filters = {};

    // If not "All", add subcategory filter
    if (categoryId != "0") {
      filters['subcategory_id'] = categoryId;
    }

    propertyController.applyFilters(filters);
  }

  void _scrollToTab(int index) {
    double tabWidth = 80;
    double offset = (index * tabWidth) - 16;
    if (_tabScrollController.hasClients) {
      _tabScrollController.animateTo(
        offset < 0 ? 0 : offset,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  int get _sliderCategoryId {
    switch (selectedtab) {
      case 0:
        return 1; // Property
      case 1:
        return 2; // Electronics
      case 2:
        return 3; // Car
      case 3:
        return 4; // Bike
      default:
        return 1;
    }
  }

  List<ElectronicsPopularModel> electronisfreshRecommendation = [];
  List<CarFreshModel> carfreshRecommendation = [];
  List<CarDatarecent> carrecent = [];

  @override
  void dispose() {
    _propertyScrollController.dispose();
    _tabController.dispose();
    _tabScrollController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _navigateToSearchResults(String query) {
    _searchFocusNode.unfocus();
    setState(() {
      _showSuggestions = false;
    });
    Get.toNamed(
      RouterConts.searchResult,
      arguments: {'query': query.trim()},
    );
  }

  Widget _buildSearchSuggestions(WidgetRef ref) {
    final query = _searchKeyword.toLowerCase().trim();
    if (query.isEmpty) {
      return const SizedBox.shrink();
    }

    final List<Map<String, dynamic>> matchingSuggestions = [];

    if (query.isNotEmpty) {
      // Properties
      for (final p in propertyController.propertyList) {
        final title = (p.propertyName ?? '').toLowerCase();
        final addr = (p.address ?? '').toLowerCase();
        final city = (p.city ?? '').toLowerCase();
        if (title.contains(query) || addr.contains(query) || city.contains(query)) {
          matchingSuggestions.add({
            'title': p.propertyName ?? 'Property',
            'subtitle': p.city ?? p.district ?? p.subcategory ?? 'Property',
            'price': p.amount,
            'category': 'Property',
            'icon': Icons.home_work_rounded,
            'color': const Color(0xFF02487C),
            'actionSlug': p.actionSlug ?? '',
            'mobile': p.mobileNumber ?? '',
            'formtype': 'properties',
            'route': RouterConts.propertydescripiton,
          });
          if (matchingSuggestions.length >= 6) break;
        }
      }

      // Cars
      final cars = ref.watch(carfreshProvider(0)).asData?.value ?? [];
      for (final c in cars) {
        if (matchingSuggestions.length >= 6) break;
        final brand = (c.brand ?? '').toLowerCase();
        final model = (c.model ?? '').toLowerCase();
        final title = (c.title ?? '').toLowerCase();
        if (brand.contains(query) || model.contains(query) || title.contains(query)) {
          final carTitle = [c.brand, c.model].where((s) => s != null && s.isNotEmpty).join(' ');
          matchingSuggestions.add({
            'title': carTitle.isNotEmpty ? carTitle : (c.title ?? 'Car'),
            'subtitle': (c.year != null && c.year!.trim().isNotEmpty && c.year!.trim() != '0')
                ? c.year!.trim()
                : (c.city ?? 'Car'),
            'price': c.price,
            'category': 'Car',
            'icon': Icons.directions_car_rounded,
            'color': const Color(0xFF0D9488),
            'actionSlug': c.actionSlug ?? '',
            'mobile': c.mobileNumber ?? '',
            'formtype': 'gcar',
            'route': RouterConts.cardestails,
          });
        }
      }

      // Electronics
      final elec = ref.watch(electronicsPopularProvider(0)).asData?.value?.data ?? [];
      for (final e in elec) {
        if (matchingSuggestions.length >= 6) break;
        final title = (e.title ?? '').toLowerCase();
        final brand = (e.brand ?? '').toLowerCase();
        if (title.contains(query) || brand.contains(query)) {
          matchingSuggestions.add({
            'title': e.title ?? e.brand ?? 'Electronics',
            'subtitle': e.subcategory ?? e.brand ?? 'Electronics',
            'price': e.price,
            'category': 'Electronics',
            'icon': Icons.devices_other_rounded,
            'color': const Color(0xFFEA580C),
            'actionSlug': e.actionSlug ?? '',
            'mobile': e.mobileNumber ?? '',
            'formtype': 'gelectronics',
            'route': RouterConts.electroicsdestails,
          });
        }
      }

      // Bikes
      final bikes = ref.watch(bikefreshProvider(0)).asData?.value ?? [];
      for (final b in bikes) {
        if (matchingSuggestions.length >= 6) break;
        final brand = (b.brand ?? '').toLowerCase();
        final model = (b.model ?? '').toLowerCase();
        final title = (b.title ?? '').toLowerCase();
        if (brand.contains(query) || model.contains(query) || title.contains(query)) {
          final bikeTitle = [b.brand, b.model].where((s) => s != null && s.isNotEmpty).join(' ');
          matchingSuggestions.add({
            'title': bikeTitle.isNotEmpty ? bikeTitle : (b.title ?? 'Bike'),
            'subtitle': (b.year != null && b.year!.trim().isNotEmpty && b.year!.trim() != '0')
                ? b.year!.trim()
                : (b.city ?? 'Bike'),
            'price': b.price,
            'category': 'Bike',
            'icon': Icons.two_wheeler_rounded,
            'color': const Color(0xFF7C3AED),
            'actionSlug': b.actionSlug ?? '',
            'mobile': b.mobileNumber ?? '',
            'formtype': 'gbike',
            'route': RouterConts.bikedestails,
          });
        }
      }
    }

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.symmetric(vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Main Action: View All Results for query
          InkWell(
            onTap: () => _navigateToSearchResults(_searchKeyword),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(7.r),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0E7FF),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: const Icon(
                      Icons.search_rounded,
                      size: 16,
                      color: Color(0xFF02487C),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: TextSpan(
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: const Color(0xFF1E293B),
                            ),
                            children: [
                              const TextSpan(text: "Search for "),
                              TextSpan(
                                text: "\"$_searchKeyword\"",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF02487C),
                                ),
                              ),
                              const TextSpan(text: " in all products"),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          "Press Enter or tap to view all results",
                          style: TextStyle(
                            fontSize: 10.5.sp,
                            color: const Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 13,
                    color: Color(0xFF94A3B8),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),

          // Matching Products Preview List
          if (matchingSuggestions.isNotEmpty) ...[
            Padding(
              padding: EdgeInsets.fromLTRB(14.w, 8.h, 14.w, 4.h),
              child: Text(
                "MATCHING PRODUCTS",
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: const Color(0xFF94A3B8),
                ),
              ),
            ),
            ...matchingSuggestions.map((item) {
              return InkWell(
                onTap: () {
                  _searchFocusNode.unfocus();
                  setState(() => _showSuggestions = false);
                  Get.toNamed(
                    item['route'] as String,
                    arguments: {
                      'actionslug': item['actionSlug'] as String,
                      'formtype': item['formtype'] as String,
                      'mobile': item['mobile'] as String,
                    },
                  );
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: (item['color'] as Color).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Icon(
                          item['icon'] as IconData,
                          size: 14,
                          color: item['color'] as Color,
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['title'] as String,
                              style: TextStyle(
                                fontSize: 12.5.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF1E293B),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              "${item['category']} • ${item['subtitle']}",
                              style: TextStyle(
                                fontSize: 10.5.sp,
                                color: const Color(0xFF64748B),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      if (item['price'] != null)
                        Text(
                          "₹ ${item['price']}",
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF02487C),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Future<void> _handleRefresh() async {
    try {
      // 1. Refresh location
      if (Get.isRegistered<LocationController>()) {
        Get.find<LocationController>().fetchCurrentLocation();
      }
    } catch (_) {}

    try {
      // 2. Invalidate home data providers
      ref.invalidate(profileProvider);
      ref.invalidate(sliderProvider);
      ref.invalidate(sliderByCategoryProvider(1));
      ref.invalidate(sliderByCategoryProvider(2));
      ref.invalidate(sliderByCategoryProvider(3));
      ref.invalidate(sliderByCategoryProvider(4));
      ref.invalidate(propertyPopularProvider(0));
      ref.invalidate(mostorrecentProvider);
      ref.invalidate(electronicsPopularProvider(0));
      ref.invalidate(electronicsMostRecentProvider);
      ref.invalidate(carfreshProvider(0));
      ref.invalidate(carmostorrecentProvider);
      ref.invalidate(bikefreshProvider(0));
      ref.invalidate(bikemostorrecentProvider);
      ref.invalidate(propertySubDropdownProvider);
      ref.invalidate(notificationProvider);
      ref.invalidate(unreadChatCountProvider);

      // 3. Refresh GetX service controllers
      if (Get.isRegistered<PropertyServiceController>()) {
        Get.find<PropertyServiceController>().refreshProperties();
      }
      if (Get.isRegistered<ElectronicsServiceController>()) {
        Get.find<ElectronicsServiceController>().refreshElectronics();
      }
      if (Get.isRegistered<CarServiceController>()) {
        Get.find<CarServiceController>().refreshCars();
      }
      if (Get.isRegistered<BikeServiceController>()) {
        Get.find<BikeServiceController>().refreshBikes();
      }
    } catch (_) {}

    await Future.delayed(const Duration(milliseconds: 700));
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveUtils(context);
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final profileAsync = ref.watch(profileProvider);
    final isLargeScreen = screenWidth > 400;
    return WillPopScope(
        onWillPop: () async {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
            return false;
          }

          // No previous route, exit the app
          SystemNavigator.pop();
          return false;
        },
        child: Scaffold(
          key: _scaffoldKey,
          backgroundColor: Colors.white,
          body: SafeArea(
            child: RefreshIndicator(
              color: const Color(0xFF02487C),
              backgroundColor: Colors.white,
              displacement: 30.0,
              strokeWidth: 2.5,
              onRefresh: _handleRefresh,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  HomeWebHeader(
                    onMenuTap: () {
                      if (Get.isRegistered<MainDrawerController>()) {
                        Get.find<MainDrawerController>().openDrawer();
                      } else {
                        _scaffoldKey.currentState?.openDrawer();
                      }
                    },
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
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Web-style Functional Search Bar (Modern, Polished UI)
                        Padding(
                          padding: EdgeInsets.only(top: 6.h, bottom: 10.h),
                          child: Container(
                            height: 46.h,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(28.r),
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                                width: 1.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF0F172A).withOpacity(0.06),
                                  blurRadius: 10,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                SizedBox(width: 14.w),
                                const Icon(
                                  Icons.search_rounded,
                                  size: 21,
                                  color: Color(0xFF02487C),
                                ),
                                SizedBox(width: 10.w),
                                Expanded(
                                  child: TextField(
                                    controller: _searchController,
                                    focusNode: _searchFocusNode,
                                    textAlignVertical: TextAlignVertical.center,
                                    textInputAction: TextInputAction.search,
                                    onSubmitted: (value) => _navigateToSearchResults(value),
                                    onChanged: (value) {
                                      setState(() {
                                        _searchKeyword = value.trim();
                                        _showSuggestions = _searchKeyword.isNotEmpty;
                                      });
                                    },
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: const Color(0xFF1E293B),
                                      fontWeight: FontWeight.w500,
                                    ),
                                    decoration: InputDecoration(
                                      hintText:
                                          "Search Properties, Cars, Electronics, Bikes...",
                                      hintStyle: TextStyle(
                                        fontSize: 12.5.sp,
                                        color: const Color(0xFF94A3B8),
                                        fontWeight: FontWeight.w400,
                                      ),
                                      isDense: true,
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.zero,
                                    ),
                                  ),
                                ),
                                if (_searchKeyword.isNotEmpty)
                                  GestureDetector(
                                    onTap: () {
                                      _searchController.clear();
                                      setState(() {
                                        _searchKeyword = '';
                                        _showSuggestions = false;
                                      });
                                    },
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                                      child: Container(
                                        padding: EdgeInsets.all(4.r),
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFF1F5F9),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close_rounded,
                                          size: 14,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                    ),
                                  ),
                                // Search submit button
                                GestureDetector(
                                  onTap: () => _navigateToSearchResults(_searchController.text),
                                  child: Container(
                                    margin: EdgeInsets.only(left: 4.w, right: 8.w),
                                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF02487C),
                                      borderRadius: BorderRadius.circular(16.r),
                                    ),
                                    child: Text(
                                      "Search",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Live Suggestions Box
                        if (_showSuggestions &&
                            _searchFocusNode.hasFocus &&
                            _searchKeyword.isNotEmpty)
                          _buildSearchSuggestions(ref),

                        // ⭐ Banner Section placed below the search bar (3s auto-play, no counter numbers)
                        Consumer(
                          builder: (context, ref, _) {
                            final sliderAsync = ref.watch(
                                sliderByCategoryProvider(_sliderCategoryId));
                            return sliderAsync.when(
                              data: (sliderList) {
                                if (sliderList.isEmpty) {
                                  return const SizedBox.shrink();
                                }
                                FastCachedImage.precacheAll(
                                    sliderList.map((e) => e.imageUrl).toList());
                                return Padding(
                                  padding: EdgeInsets.only(bottom: 12.h),
                                  child: Column(
                                    children: [
                                      CarouselSlider.builder(
                                        itemCount: sliderList.length,
                                        itemBuilder:
                                            (context, index, realIndex) {
                                          return Container(
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(12.r),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withOpacity(0.05),
                                                  blurRadius: 8,
                                                  offset: const Offset(0, 2),
                                                ),
                                              ],
                                            ),
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(12.r),
                                              child: AspectRatio(
                                                aspectRatio: 16 / 9,
                                                child: FastCachedImage(
                                                  imageUrl:
                                                      sliderList[index].imageUrl,
                                                  width: double.infinity,
                                                  fit: BoxFit.cover,
                                                  cacheWidth: 650,
                                                  errorWidget: Container(
                                                    color: Colors.grey[200],
                                                    child: Center(
                                                      child: Image.asset(
                                                        AppAssets
                                                            .homepagesbanner,
                                                        fit: BoxFit.contain,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                        options: CarouselOptions(
                                          aspectRatio: 3 / 2,
                                          autoPlay: true,
                                          autoPlayInterval:
                                              const Duration(seconds: 3),
                                          autoPlayAnimationDuration:
                                              const Duration(milliseconds: 600),
                                          autoPlayCurve: Curves.fastOutSlowIn,
                                          enlargeCenterPage: false,
                                          viewportFraction: 1.0,
                                          onPageChanged: (index, reason) {
                                            setState(() => activeIndex = index);
                                          },
                                        ),
                                      ),
                                      SizedBox(height: 8.h),
                                      // Clean dots indicator without any numbers
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: List.generate(
                                          sliderList.length > 5
                                              ? 5
                                              : sliderList.length,
                                          (index) {
                                            final current = activeIndex %
                                                (sliderList.length > 5
                                                    ? 5
                                                    : sliderList.length);
                                            final isCur = current == index;
                                            return AnimatedContainer(
                                              duration: const Duration(
                                                  milliseconds: 250),
                                              width: isCur ? 18.w : 6.w,
                                              height: 5.h,
                                              margin: EdgeInsets.symmetric(
                                                  horizontal: 2.w),
                                              decoration: BoxDecoration(
                                                color: isCur
                                                    ? const Color(0xFF02487C)
                                                    : const Color(0xFFCBD5E1),
                                                borderRadius:
                                                    BorderRadius.circular(3.r),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              loading: () => Padding(
                                padding: EdgeInsets.only(bottom: 12.h),
                                child: AspectRatio(
                                  aspectRatio: 1536 / 1024,
                                  child: ShimmerContainer(
                                    width: double.infinity,
                                    height: double.infinity,
                                    borderRadius:
                                        BorderRadius.circular(12.r),
                                  ),
                                ),
                              ),
                              error: (_, __) => const SizedBox.shrink(),
                            );
                          },
                        ),
                    DefaultTabController(
                      length: 4,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Category Header with Menu Toggle button matching Web UI
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Explore Categories",
                                style: FontFamilies.poppinsBold.copyWith(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF1E293B),
                                ),
                              ),
                              InkWell(
                                onTap: () {
                                  if (Get.isRegistered<MainDrawerController>()) {
                                    Get.find<MainDrawerController>().openDrawer();
                                  } else {
                                    _scaffoldKey.currentState?.openDrawer();
                                  }
                                },
                                borderRadius: BorderRadius.circular(20.r),
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 10.w, vertical: 5.h),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF02487C).withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(20.r),
                                    border: Border.all(
                                      color: const Color(0xFF02487C).withOpacity(0.2),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        "All Categories",
                                        style: TextStyle(
                                          fontSize: 11.sp,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF02487C),
                                        ),
                                      ),
                                      SizedBox(width: 4.w),
                                      Icon(
                                        Icons.menu_rounded,
                                        size: 14.r,
                                        color: const Color(0xFF02487C),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),

                          // Web-Style Horizontal Quick Category Chips
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            controller: _tabScrollController,
                            child: Row(
                              children: [
                                _buildQuickCategoryChip(
                                  icon: AppAssets.homeproperty,
                                  label: "Properties",
                                  isSelected: selectedtab == 0,
                                  onTap: () {
                                    setState(() {
                                      selectedtab = 0;
                                      selectedCategory = 0;
                                      selectedCategoryId = "0";
                                      _tabController.animateTo(0);
                                    });
                                    _scrollToTab(0);
                                  },
                                ),
                                SizedBox(width: 8.w),
                                _buildQuickCategoryChip(
                                  icon: AppAssets.homeelectronics,
                                  label: "Electronics",
                                  isSelected: selectedtab == 1,
                                  onTap: () {
                                    setState(() {
                                      selectedtab = 1;
                                      selectedCategory = 0;
                                      selectedCategoryId = "0";
                                      _tabController.animateTo(1);
                                    });
                                    _scrollToTab(1);
                                  },
                                ),
                                SizedBox(width: 8.w),
                                _buildQuickCategoryChip(
                                  icon: AppAssets.homeCar,
                                  label: "Cars",
                                  isSelected: selectedtab == 2,
                                  onTap: () {
                                    setState(() {
                                      selectedtab = 2;
                                      selectedCategory = 0;
                                      selectedCategoryId = "0";
                                      _tabController.animateTo(2);
                                    });
                                    _scrollToTab(2);
                                  },
                                ),
                                SizedBox(width: 8.w),
                                _buildQuickCategoryChip(
                                  icon: AppAssets.homeBike,
                                  label: "Bikes",
                                  isSelected: selectedtab == 3,
                                  onTap: () {
                                    setState(() {
                                      selectedtab = 3;
                                      selectedCategory = 0;
                                      selectedCategoryId = "0";
                                      _tabController.animateTo(3);
                                    });
                                    _scrollToTab(3);
                                  },
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 16.h),

                          // Content based on selected tab
                          if (selectedtab == 0) ...[
                            // Property tab content with subcategories
                            Consumer(
                              builder: (context, ref, child) {
                                final subcategoriesAsync =
                                    ref.watch(propertySubDropdownProvider);

                                return subcategoriesAsync.when(
                                  data: (subcategories) {
                                    print(
                                        'API Data received: ${subcategories.length} items');

                                    // Build categories list
                                    List<String> categories = ["All"];
                                    List<String> categoryIds = ["0"];

                                    for (var subcat in subcategories) {
                                      categories.add(subcat.name);
                                      categoryIds.add(subcat.id.toString());
                                      print(
                                          'Subcategory: ${subcat.name}, ID: ${subcat.id}');
                                    }

                                    return SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: categories.map((category) {
                                          int categoryIndex =
                                              categories.indexOf(category);
                                          bool isSelected =
                                              selectedCategoryId == categoryIds[categoryIndex];
                                          return Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 4),
                                            child: GestureDetector(
                                              onTap: () {
                                                setState(() {
                                                  selectedCategory =
                                                      categoryIndex;
                                                  selectedCategoryId =
                                                      categoryIds[
                                                          categoryIndex];
                                                });
                                                _applyPropertyFilter(
                                                    selectedCategoryId);
                                              },
                                              child: Container(
                                                padding: EdgeInsets.symmetric(
                                                    vertical: 5.h,
                                                    horizontal: 20.w),
                                                decoration: BoxDecoration(
                                                  color: isSelected
                                                      ? AppColors.primary
                                                      : Colors.transparent,
                                                  borderRadius:
                                                      BorderRadius.circular(19),
                                                ),
                                                child: Text(
                                                  category,
                                                  style: TextStyle(
                                                    color: isSelected
                                                        ? Colors.white
                                                        : AppColors.black,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    );
                                  },
                                  loading: () => SizedBox(
                                    height: responsive.getValue(
                                        mobile: 35.h,
                                        tablet: 40.h,
                                        desktop: 45.h),
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      child: Row(
                                        children: [60.0, 95.0, 75.0, 110.0, 80.0]
                                            .map(
                                              (width) => Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 4),
                                                child: ShimmerContainer(
                                                  width: width.w,
                                                  height: responsive.getValue(
                                                      mobile: 35.h,
                                                      tablet: 40.h,
                                                      desktop: 45.h),
                                                  borderRadius:
                                                      BorderRadius.circular(19),
                                                ),
                                              ),
                                            )
                                            .toList(),
                                      ),
                                    ),
                                  ),
                                  error: (error, stackTrace) {
                                    print(
                                        'Error loading subcategories: $error');
                                    return SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Row(
                                        children: [
                                          GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                selectedCategory = 0;
                                                selectedCategoryId = "0";
                                              });
                                              _applyPropertyFilter("0");
                                            },
                                            child: Container(
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 5.h,
                                                  horizontal: 20.w),
                                              decoration: BoxDecoration(
                                                color: selectedCategory == 0
                                                    ? AppColors.primary
                                                    : Colors.transparent,
                                                borderRadius:
                                                    BorderRadius.circular(19),
                                              ),
                                              child: Text(
                                                "All",
                                                style: TextStyle(
                                                  color: selectedCategory == 0
                                                      ? Colors.white
                                                      : AppColors.black,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                            const SizedBox(height: 20),

                            // Property List from API
                            Obx(() {
                              if (propertyController.isLoading.value &&
                                  propertyController.propertyList.isEmpty) {
                                return const ProductHorizontalListSkeleton(
                                  height: 250,
                                );
                              }

                              final allProperties = propertyController.propertyList;
                              if (allProperties.isNotEmpty) {
                                FastCachedImage.precacheAll(allProperties
                                    .map((p) => p.imageUrl ?? '')
                                    .where((u) => u.isNotEmpty)
                                    .toList());
                              }
                              final displayProperties = _searchKeyword.isEmpty
                                  ? allProperties
                                  : allProperties.where((p) {
                                      final t = (p.propertyName ?? '').toLowerCase();
                                      final c = (p.categoryName ?? p.subcategory ?? '').toLowerCase();
                                      final ci = (p.city ?? p.district ?? '').toLowerCase();
                                      return t.contains(_searchKeyword) ||
                                          c.contains(_searchKeyword) ||
                                          ci.contains(_searchKeyword);
                                    }).toList();

                              if (displayProperties.isEmpty) {
                                return _buildNoProductsAvailable(
                                  categoryName: "Properties",
                                  searchKeyword: _searchKeyword,
                                );
                              }

                              return SizedBox(
                                height: responsive.getValue(
                                    mobile: 260.h,
                                    tablet: 280.h,
                                    desktop: 300.h),
                                child: ListView.builder(
                                  clipBehavior: Clip.none,
                                  controller: _propertyScrollController,
                                  scrollDirection: Axis.horizontal,
                                  itemCount: displayProperties.length +
                                      (propertyController.isMoreLoading.value &&
                                              _searchKeyword.isEmpty
                                          ? 1
                                          : 0),
                                  itemBuilder: (context, index) {
                                    if (index == displayProperties.length) {
                                      return const ProductHorizontalCardSkeleton(
                                        height: 240,
                                      );
                                    }

                                    final property = displayProperties[index];
                                    return GestureDetector(
                                      onTap: () {
                                        Get.toNamed(
                                          RouterConts.propertydescripiton,
                                          arguments: {
                                            'actionslug':
                                                property.actionSlug ?? '',
                                            'formtype': 'properties',
                                            'mobile':
                                                property.mobileNumber ?? '',
                                          },
                                        );
                                      },
                                      child: Container(
                                        width: responsive.cardWidth(
                                          mobilePercent: 45,
                                          tabletPercent: 35,
                                          desktopPercent: 25,
                                        ),
                                        margin: EdgeInsets.symmetric(
                                          vertical: responsive.getValue(
                                              mobile: 10.h,
                                              tablet: 12.h,
                                              desktop: 14.h),
                                          horizontal: responsive.getValue(
                                              mobile: 8.w,
                                              tablet: 10.w,
                                              desktop: 12.w),
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.white,
                                          borderRadius: BorderRadius.circular(
                                            responsive.borderRadius(
                                                mobile: 7.35,
                                                tablet: 8,
                                                desktop: 9),
                                          ),
                                          border: Border.all(
                                            color: const Color(0xFFE8E8E8),
                                            width: responsive.getValue(
                                                mobile: 0.67,
                                                tablet: 0.8,
                                                desktop: 1.0),
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(0.08),
                                              offset: Offset(
                                                0,
                                                responsive.getValue(
                                                    mobile: 2,
                                                    tablet: 2.5,
                                                    desktop: 3),
                                              ),
                                              blurRadius: responsive.getValue(
                                                  mobile: 6,
                                                  tablet: 7,
                                                  desktop: 8),
                                            ),
                                          ],
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            ClipRRect(
                                              borderRadius: BorderRadius.only(
                                                topLeft: Radius.circular(
                                                  responsive.borderRadius(
                                                      mobile: 7.35,
                                                      tablet: 8,
                                                      desktop: 9),
                                                ),
                                                topRight: Radius.circular(
                                                  responsive.borderRadius(
                                                      mobile: 7.35,
                                                      tablet: 8,
                                                      desktop: 9),
                                                ),
                                              ),
                                              child: (property.imageUrl !=
                                                          null &&
                                                      property
                                                          .imageUrl!.isNotEmpty)
                                                  ? FastCachedImage(
                                                      imageUrl:
                                                          property.imageUrl!,
                                                      width: double.infinity,
                                                      height:
                                                          responsive.getValue(
                                                        mobile: 130.h,
                                                        tablet: 140.h,
                                                        desktop: 150.h,
                                                      ),
                                                      fit: BoxFit.cover,
                                                      cacheWidth: 380,
                                                      errorWidget: Container(
                                                        width:
                                                            double.infinity,
                                                        height: responsive
                                                            .getValue(
                                                          mobile: 130.h,
                                                          tablet: 140.h,
                                                          desktop: 150.h,
                                                        ),
                                                        color:
                                                            Colors.grey[300],
                                                        child: Icon(
                                                          Icons.broken_image,
                                                          size: responsive
                                                              .getValue(
                                                                  mobile: 35,
                                                                  tablet: 40,
                                                                  desktop:
                                                                      45),
                                                          color: Colors.grey,
                                                        ),
                                                      ),
                                                    )
                                                  : Container(
                                                      width: double.infinity,
                                                      height:
                                                          responsive.getValue(
                                                        mobile: 130.h,
                                                        tablet: 140.h,
                                                        desktop: 150.h,
                                                      ),
                                                      color: Colors.grey[300],
                                                      child: Icon(
                                                        Icons.broken_image,
                                                        size:
                                                            responsive.getValue(
                                                                mobile: 35,
                                                                tablet: 40,
                                                                desktop: 45),
                                                        color: Colors.grey,
                                                      ),
                                                    ),
                                            ),
                                            Expanded(
                                              child: Padding(
                                                padding: responsive.padding(
                                                    mobile: 8,
                                                    tablet: 10,
                                                    desktop: 12),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        // Property Name
                                                        Text(
                                                          property.propertyName ??
                                                              "Property",
                                                          maxLines: 1,
                                                          overflow:
                                                              TextOverflow.ellipsis,
                                                          style: FontFamilies
                                                              .poppinsBold
                                                              .copyWith(
                                                            fontSize:
                                                                responsive.getValue(
                                                                    mobile: 14.sp,
                                                                    tablet: 15.sp,
                                                                    desktop: 16.sp),
                                                            color: AppColors.dark,
                                                          ),
                                                        ),
                                                        SizedBox(
                                                            height:
                                                                responsive.getValue(
                                                                    mobile: 3.h,
                                                                    tablet: 4.h,
                                                                    desktop: 5.h)),
                                                        // Description (2 lines)
                                                        Text(
                                                          (property.description != null &&
                                                                  property.description!.trim().isNotEmpty)
                                                              ? property.description!.trim()
                                                              : [property.district, property.city]
                                                                  .where((s) => s != null && s.isNotEmpty)
                                                                  .join(' • '),
                                                          maxLines: 2,
                                                          overflow:
                                                              TextOverflow.ellipsis,
                                                          style: FontFamilies
                                                              .poppinsRegular
                                                              .copyWith(
                                                            fontSize: responsive
                                                                .getValue(
                                                                    mobile: 12.sp,
                                                                    tablet: 13.sp,
                                                                    desktop: 14.sp),
                                                            color: AppColors.gray,
                                                            height: 1.25,
                                                          ),
                                                        ),
                                                        if ([property.district, property.city]
                                                                .where((s) => s != null && s.toString().trim().isNotEmpty)
                                                                .isNotEmpty) ...[
                                                          SizedBox(
                                                              height: responsive.getValue(
                                                                  mobile: 2.h,
                                                                  tablet: 3.h,
                                                                  desktop: 4.h)),
                                                          Row(
                                                            children: [
                                                              Icon(
                                                                Icons.location_on,
                                                                size: responsive.getValue(
                                                                    mobile: 13.r,
                                                                    tablet: 14.r,
                                                                    desktop: 15.r),
                                                                color: Colors.red,
                                                              ),
                                                              SizedBox(width: 2.w),
                                                              Flexible(
                                                                child: Text(
                                                                  [property.district, property.city]
                                                                      .where((s) => s != null && s.toString().trim().isNotEmpty)
                                                                      .join(', '),
                                                                  maxLines: 1,
                                                                  overflow: TextOverflow.ellipsis,
                                                                  style: FontFamilies.poppinsRegular.copyWith(
                                                                    fontSize: responsive.getValue(
                                                                        mobile: 11.sp,
                                                                        tablet: 12.sp,
                                                                        desktop: 13.sp),
                                                                    color: AppColors.gray,
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ],
                                                      ],
                                                    ),
                                                    // Price
                                                    Text(
                                                      formatToLakhs(
                                                          property.amount ?? 0),
                                                      textAlign:
                                                          TextAlign.start,
                                                      style: FontFamilies
                                                          .poppinsSemiBold
                                                          .copyWith(
                                                        fontSize:
                                                            responsive.getValue(
                                                                mobile:
                                                                    14.sp,
                                                                tablet: 15.sp,
                                                                desktop:
                                                                    16.sp),
                                                        color: Colors.black,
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
                                  },
                                ),
                              );
                            }),
                            SizedBox(height: 25.h),

                            Consumer(
                              builder: (context, ref, _) {
                                final popularAsync =
                                    ref.watch(propertyPopularProvider(0));

                                return popularAsync.when(
                                  data: (model) {
                                    if (model.data.isEmpty) {
                                      return const SizedBox();
                                    }
                                    FastCachedImage.precacheAll(model.data
                                        .map((e) => e.imageUrl ?? '')
                                        .where((u) => u.isNotEmpty)
                                        .toList());

                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Header Row
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: responsive.getValue(
                                                  mobile: 0.w,
                                                  tablet: 0.w,
                                                  desktop: 0.w)),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                "Popular Property",
                                                style: FontFamilies.poppinsBold
                                                    .copyWith(
                                                  fontSize: responsive.getValue(
                                                      mobile: 18.sp,
                                                      tablet: 20.sp,
                                                      desktop: 22.sp),
                                                  height: 40 / 25.22,
                                                  letterSpacing: 0,
                                                  color: Colors.black,
                                                ),
                                              ),
                                              GestureDetector(
                                                onTap: () => Get.toNamed(
                                                    '/propertylist'),
                                                child: Row(
                                                  children: [
                                                    Text(
                                                      "View all",
                                                      style: FontFamilies
                                                          .poppinsMedium
                                                          .copyWith(
                                                        fontSize:
                                                            responsive.getValue(
                                                                mobile: 16.sp,
                                                                tablet: 17.sp,
                                                                desktop: 18.sp),
                                                        height: 40 / 25.22,
                                                        letterSpacing: 0,
                                                        color:
                                                            AppColors.primary,
                                                      ),
                                                    ),
                                                    SizedBox(
                                                        width:
                                                            responsive.getValue(
                                                                mobile: 4.w,
                                                                tablet: 5.w,
                                                                desktop: 6.w)),
                                                    Icon(
                                                      Icons.arrow_forward_ios,
                                                      size: responsive.getValue(
                                                          mobile: 14,
                                                          tablet: 15,
                                                          desktop: 16),
                                                      color: AppColors.primary,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),

                                        SizedBox(
                                            height: responsive.spacing(
                                                mobile: 25.h,
                                                tablet: 28.h,
                                                desktop: 32.h)),

                                        // Properties List
                                        SingleChildScrollView(
                                          scrollDirection: Axis.vertical,
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          child: Column(
                                            children: model.data
                                                .take(3)
                                                .toList()
                                                .asMap()
                                                .entries
                                                .map((entry) {
                                              final index = entry.key;
                                              final item = entry.value;

                                              return GestureDetector(
                                                onTap: () {
                                                  Get.toNamed(
                                                    RouterConts
                                                        .propertydescripiton,
                                                    arguments: {
                                                      'actionslug':
                                                          item.actionSlug ?? '',
                                                      'formtype':
                                                          'properties',
                                                      'mobile':
                                                          item.mobileNumber ?? '',
                                                    },
                                                  );
                                                },
                                                child: Container(
                                                  width: double.infinity,
                                                  margin: EdgeInsets.symmetric(
                                                  vertical: responsive.getValue(
                                                      mobile: 6.h,
                                                      tablet: 8.h,
                                                      desktop: 10.h),
                                                ),
                                                decoration: BoxDecoration(
                                                  color: AppColors.white,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                    responsive.borderRadius(
                                                        mobile: 11,
                                                        tablet: 13,
                                                        desktop: 15),
                                                  ),
                                                  border: Border.all(
                                                    color:
                                                        const Color(0xFFE8E8E8),
                                                    width: responsive.getValue(
                                                        mobile: 1,
                                                        tablet: 1.2,
                                                        desktop: 1.5),
                                                  ),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: const Color(
                                                          0x66AEAEAE),
                                                      offset: Offset(
                                                          0,
                                                          responsive.getValue(
                                                              mobile: 2,
                                                              tablet: 2.5,
                                                              desktop: 3)),
                                                      blurRadius:
                                                          responsive.getValue(
                                                              mobile: 4,
                                                              tablet: 5,
                                                              desktop: 6),
                                                      spreadRadius:
                                                          responsive.getValue(
                                                              mobile: 0.5,
                                                              tablet: 0.6,
                                                              desktop: 0.7),
                                                    ),
                                                  ],
                                                ),
                                                child: Padding(
                                                  padding: EdgeInsets.all(
                                                      responsive.getValue(
                                                          mobile: 10.h,
                                                          tablet: 12.h,
                                                          desktop: 14.h)),
                                                  child: Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    children: [
                                                      // Image Container
                                                      ClipRRect(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(
                                                          responsive
                                                              .borderRadius(
                                                                  mobile:
                                                                      9.97.r,
                                                                  tablet: 11.r,
                                                                  desktop:
                                                                      12.r),
                                                        ),
                                                        child: Container(
                                                          width: responsive
                                                              .getValue(
                                                                  mobile:
                                                                      100.w,
                                                                  tablet: 115.w,
                                                                  desktop:
                                                                      130.w),
                                                          height: responsive
                                                              .getValue(
                                                                  mobile:
                                                                      100.h,
                                                                  tablet: 115.h,
                                                                  desktop:
                                                                      130.h),
                                                          color:
                                                              Colors.grey[200],
                                                          child: Stack(
                                                            children: [
                                                              if (item.imageUrl !=
                                                                      null &&
                                                                  item.imageUrl!
                                                                      .isNotEmpty)
                                                                FastCachedImage(
                                                                  imageUrl:
                                                                      item.imageUrl!,
                                                                  width: double
                                                                      .infinity,
                                                                  height: double
                                                                      .infinity,
                                                                  fit: BoxFit
                                                                      .cover,
                                                                  cacheWidth: 380,
                                                                  errorWidget:
                                                                      Container(
                                                                    color: Colors
                                                                            .grey[
                                                                        300],
                                                                    child:
                                                                        Center(
                                                                      child:
                                                                          Icon(
                                                                        Icons
                                                                            .broken_image,
                                                                        size: responsive.getValue(
                                                                            mobile: 40,
                                                                            tablet: 45,
                                                                            desktop: 50),
                                                                        color:
                                                                            Colors.grey,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                )
                                                              else
                                                                Center(
                                                                  child: Icon(
                                                                    Icons.image,
                                                                    size: responsive.getValue(
                                                                        mobile:
                                                                            40,
                                                                        tablet:
                                                                            45,
                                                                        desktop:
                                                                            50),
                                                                    color: Colors
                                                                        .grey,
                                                                  ),
                                                                ),

                                                              // Optional: Add a favorite button overlay
                                                              // Positioned(
                                                              //   top: 8,
                                                              //   right: 8,
                                                              //   child: Container(
                                                              //     padding: EdgeInsets.all(4),
                                                              //     decoration: BoxDecoration(
                                                              //       color: Colors.white,
                                                              //       borderRadius: BorderRadius.circular(20),
                                                              //     ),
                                                              //     child: Icon(Icons.favorite_border, size: 16),
                                                              //   ),
                                                              // ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),

                                                      SizedBox(
                                                          width: responsive
                                                              .getValue(
                                                                  mobile: 12.w,
                                                                  tablet: 14.w,
                                                                  desktop:
                                                                      16.w)),

                                                      // Property Details
                                                      Expanded(
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          mainAxisSize:
                                                              MainAxisSize.min,
                                                          children: [
                                                            // Property Name
                                                            Text(
                                                              item.propertyName ??
                                                                  "No Title",
                                                              style: FontFamilies
                                                                  .poppinsBold
                                                                  .copyWith(
                                                                fontSize:
                                                                    responsive
                                                                        .getValue(
                                                                  mobile: 15.sp,
                                                                  tablet: 16.sp,
                                                                  desktop: 17.sp,
                                                                ),
                                                                height: 1.2,
                                                                color: AppColors
                                                                    .dark,
                                                              ),
                                                              maxLines: 1,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                            ),
                                                            SizedBox(
                                                              height: responsive
                                                                  .getValue(
                                                                mobile: 3.h,
                                                                tablet: 4.h,
                                                                desktop: 5.h,
                                                             ),
                                                            ),
                                                            // Description (2 lines)
                                                            Text(
                                                              (item.description !=
                                                                          null &&
                                                                      item.description!
                                                                          .trim()
                                                                          .isNotEmpty)
                                                                  ? item
                                                                      .description!
                                                                      .trim()
                                                                  : [
                                                                      item.district,
                                                                      item.city
                                                                    ]
                                                                      .where((s) =>
                                                                          s !=
                                                                              null &&
                                                                          s.isNotEmpty)
                                                                      .join(' • '),
                                                              maxLines: 2,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              style: FontFamilies
                                                                  .poppinsRegular
                                                                  .copyWith(
                                                                fontSize:
                                                                    responsive
                                                                        .getValue(
                                                                  mobile: 12.sp,
                                                                  tablet: 13.sp,
                                                                  desktop: 14.sp,
                                                                ),
                                                                color: AppColors
                                                                    .gray,
                                                                height: 1.25,
                                                             ),
                                                            ),
                                                            if ([item.district, item.city]
                                                                    .where((s) => s != null && s.toString().trim().isNotEmpty)
                                                                    .isNotEmpty) ...[
                                                              SizedBox(
                                                                  height: responsive.getValue(
                                                                      mobile: 2.h,
                                                                      tablet: 3.h,
                                                                      desktop: 4.h)),
                                                              Row(
                                                                children: [
                                                                  Icon(
                                                                    Icons.location_on,
                                                                    size: responsive.getValue(
                                                                        mobile: 13.r,
                                                                        tablet: 14.r,
                                                                        desktop: 15.r),
                                                                    color: Colors.red,
                                                                  ),
                                                                  SizedBox(width: 2.w),
                                                                  Flexible(
                                                                    child: Text(
                                                                      [item.district, item.city]
                                                                          .where((s) => s != null && s.toString().trim().isNotEmpty)
                                                                          .join(', '),
                                                                      maxLines: 1,
                                                                      overflow: TextOverflow.ellipsis,
                                                                      style: FontFamilies.poppinsRegular.copyWith(
                                                                        fontSize: responsive.getValue(
                                                                            mobile: 11.sp,
                                                                            tablet: 12.sp,
                                                                            desktop: 13.sp),
                                                                        color: AppColors.gray,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ],
                                                            SizedBox(
                                                              height: responsive
                                                                  .getValue(
                                                                mobile: 4.h,
                                                                tablet: 5.h,
                                                                desktop: 6.h,
                                                             ),
                                                            ),
                                                            // Price and Button Row
                                                            Row(
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .spaceBetween,
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .center,
                                                              children: [
                                                                Expanded(
                                                                  child: Text(
                                                                    formatIndianCurrency(
                                                                        item.amount
                                                                            .toString()),
                                                                    style:
                                                                        FontFamilies
                                                                            .poppinsSemiBold
                                                                            .copyWith(
                                                                      fontSize:
                                                                          responsive
                                                                              .getValue(
                                                                        mobile:
                                                                            16.sp,
                                                                        tablet:
                                                                            17.sp,
                                                                        desktop:
                                                                            18.sp,
                                                                      ),
                                                                      color: Colors
                                                                          .black,
                                                                    ),
                                                                    overflow:
                                                                        TextOverflow
                                                                            .ellipsis,
                                                                  ),
                                                                ),
                                                                SizedBox(
                                                                  width: responsive
                                                                      .getValue(
                                                                    mobile: 6.w,
                                                                    tablet: 8.w,
                                                                    desktop:
                                                                        10.w,
                                                                  ),
                                                                ),
                                                                // Action Button
                                                                Container(
                                                                  width:
                                                                      responsive
                                                                          .getValue(
                                                                    mobile: 34,
                                                                    tablet: 38,
                                                                    desktop:
                                                                        42,
                                                                  ),
                                                                  height:
                                                                      responsive
                                                                          .getValue(
                                                                    mobile: 34,
                                                                    tablet: 38,
                                                                    desktop:
                                                                        42,
                                                                  ),
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    color:
                                                                        const Color(
                                                                            0xFF02487C),
                                                                    shape:
                                                                        BoxShape
                                                                            .circle,
                                                                    boxShadow: [
                                                                      BoxShadow(
                                                                        color: const Color(
                                                                                0xFF02487C)
                                                                            .withOpacity(
                                                                                0.25),
                                                                        blurRadius:
                                                                            responsive
                                                                                .getValue(
                                                                          mobile:
                                                                              4,
                                                                          tablet:
                                                                              5,
                                                                          desktop:
                                                                              6,
                                                                        ),
                                                                        offset: Offset(
                                                                            0,
                                                                            responsive
                                                                                .getValue(
                                                                              mobile:
                                                                                  2,
                                                                              tablet:
                                                                                  2.5,
                                                                              desktop:
                                                                                  3,
                                                                            )),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                  child:
                                                                      Material(
                                                                    color: Colors
                                                                        .transparent,
                                                                    shape:
                                                                        const CircleBorder(),
                                                                    child:
                                                                        InkWell(
                                                                      customBorder:
                                                                          const CircleBorder(),
                                                                      onTap:
                                                                          () {
                                                                        Get.toNamed(
                                                                          RouterConts
                                                                              .propertydescripiton,
                                                                          arguments: {
                                                                            'actionslug':
                                                                                item.actionSlug ?? '',
                                                                            'formtype':
                                                                                'properties',
                                                                            'mobile':
                                                                                item.mobileNumber ?? '',
                                                                          },
                                                                        );
                                                                      },
                                                                      child:
                                                                          Center(
                                                                        child:
                                                                            Icon(
                                                                          Icons
                                                                              .arrow_forward_ios_rounded,
                                                                          size:
                                                                              responsive
                                                                                  .getValue(
                                                                            mobile:
                                                                                13,
                                                                            tablet:
                                                                                15,
                                                                            desktop:
                                                                                16,
                                                                          ),
                                                                          color:
                                                                              Colors.white,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            );
                                            }).toList(),
                                          ),
                                        ),

                                        SizedBox(
                                            height: responsive.getValue(
                                                mobile: 8.h,
                                                tablet: 10.h,
                                                desktop: 12.h)),
                                      ],
                                    );
                                  },
                                  loading: () => const HomePropertyListSkeleton(itemCount: 3),
                                  error: (e, _) => Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(
                                          responsive.getValue(
                                              mobile: 40,
                                              tablet: 45,
                                              desktop: 50)),
                                      child: Column(
                                        children: [
                                          Icon(
                                            Icons.error_outline,
                                            size: responsive.getValue(
                                                mobile: 48,
                                                tablet: 52,
                                                desktop: 56),
                                            color: Colors.red,
                                          ),
                                          SizedBox(
                                              height: responsive.spacing(
                                                  mobile: 16,
                                                  tablet: 18,
                                                  desktop: 20)),
                                          Text(
                                            "Failed to load properties",
                                            style: FontFamilies.poppinsMedium
                                                .copyWith(
                                              fontSize: responsive.getValue(
                                                  mobile: 16.sp,
                                                  tablet: 17.sp,
                                                  desktop: 18.sp),
                                              color: AppColors.dark,
                                            ),
                                          ),
                                          SizedBox(
                                              height: responsive.spacing(
                                                  mobile: 8,
                                                  tablet: 10,
                                                  desktop: 12)),
                                          Text(
                                            "Please try again later",
                                            style: FontFamilies.poppinsRegular
                                                .copyWith(
                                              fontSize: responsive.getValue(
                                                  mobile: 14.sp,
                                                  tablet: 15.sp,
                                                  desktop: 16.sp),
                                              color: AppColors.gray,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),

                            SizedBox(
                              height: 25.h,
                            ),
                            const InFeedAdsSection(offset: 0, limit: 2),
                            Consumer(
                              builder: (context, ref, _) {
                                final propAsync = ref.watch(mostorrecentProvider);
                                final carAsync = ref.watch(carmostorrecentProvider);
                                final elecAsync = ref.watch(electronicsMostRecentProvider);
                                final bikeAsync = ref.watch(bikemostorrecentProvider);
                                final responsive = ResponsiveUtils(context);

                                final allProducts = _combineAllCategoryProducts(
                                  properties: propAsync.asData?.value ?? [],
                                  cars: carAsync.asData?.value ?? [],
                                  electronics: elecAsync.asData?.value ?? [],
                                  bikes: bikeAsync.asData?.value ?? [],
                                );

                                final allLoading = propAsync.isLoading &&
                                    carAsync.isLoading &&
                                    elecAsync.isLoading &&
                                    bikeAsync.isLoading;

                                if (allLoading && allProducts.isEmpty) {
                                  return const HomePropertyListSkeleton(itemCount: 3);
                                }

                                final allErrored = propAsync.hasError &&
                                    carAsync.hasError &&
                                    elecAsync.hasError &&
                                    bikeAsync.hasError;

                                if (allErrored && allProducts.isEmpty) {
                                  return Container(
                                    height: responsive.getValue(
                                        mobile: 450.h,
                                        tablet: 500.h,
                                        desktop: 550.h),
                                    padding: EdgeInsets.all(responsive.getValue(
                                        mobile: 40, tablet: 45, desktop: 50)),
                                    child: Center(
                                      child: Column(
                                        children: [
                                          Icon(
                                            Icons.error_outline,
                                            size: responsive.getValue(
                                                mobile: 48,
                                                tablet: 52,
                                                desktop: 56),
                                            color: Colors.red,
                                          ),
                                          SizedBox(
                                              height: responsive.spacing(
                                                  mobile: 16,
                                                  tablet: 18,
                                                  desktop: 20)),
                                          Text(
                                            "Failed to load products",
                                            style: FontFamilies.poppinsMedium
                                                .copyWith(
                                              fontSize: responsive.getValue(
                                                  mobile: 16.sp,
                                                  tablet: 17.sp,
                                                  desktop: 18.sp),
                                              color: AppColors.dark,
                                            ),
                                          ),
                                          SizedBox(
                                              height: responsive.spacing(
                                                  mobile: 8,
                                                  tablet: 10,
                                                  desktop: 12)),
                                          Text(
                                            "Please try again later",
                                            style: FontFamilies.poppinsRegular
                                                .copyWith(
                                              fontSize: responsive.getValue(
                                                  mobile: 14.sp,
                                                  tablet: 15.sp,
                                                  desktop: 16.sp),
                                              color: AppColors.gray,
                                            ),
                                          ),
                                          SizedBox(
                                              height: responsive.spacing(
                                                  mobile: 20,
                                                  tablet: 24,
                                                  desktop: 28)),
                                          ElevatedButton(
                                            onPressed: () {
                                              ref.refresh(mostorrecentProvider);
                                              ref.refresh(carmostorrecentProvider);
                                              ref.refresh(electronicsMostRecentProvider);
                                              ref.refresh(bikemostorrecentProvider);
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  AppColors.primary,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                  responsive.borderRadius(
                                                      mobile: 8,
                                                      tablet: 10,
                                                      desktop: 12),
                                                ),
                                              ),
                                              padding: EdgeInsets.symmetric(
                                                horizontal: responsive.getValue(
                                                    mobile: 24.w,
                                                    tablet: 28.w,
                                                    desktop: 32.w),
                                                vertical: responsive.getValue(
                                                    mobile: 12.h,
                                                    tablet: 14.h,
                                                    desktop: 16.h),
                                              ),
                                            ),
                                            child: Text(
                                              "Retry",
                                              style: FontFamilies.poppinsMedium
                                                  .copyWith(
                                                fontSize: responsive.getValue(
                                                    mobile: 14.sp,
                                                    tablet: 15.sp,
                                                    desktop: 16.sp),
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }

                                if (allProducts.isEmpty) {
                                  return const SizedBox();
                                }

                                FastCachedImage.precacheAll(allProducts
                                    .map((e) => e.imageUrl)
                                    .where((u) => u.isNotEmpty)
                                    .toList());

                                return Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    // Header
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "All Products",
                                          style: FontFamilies.poppinsBold
                                              .copyWith(
                                            fontSize: responsive.getValue(
                                              mobile: 18.sp,
                                              tablet: 20.sp,
                                              desktop: 22.sp,
                                            ),
                                            height: 40 / 25.22,
                                            color: Colors.black,
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: () => Get.toNamed(
                                            RouterConts.searchResult,
                                            arguments: {'query': ''},
                                          ),
                                          child: Row(
                                            children: [
                                              Text(
                                                "View all",
                                                style: FontFamilies
                                                    .poppinsMedium
                                                    .copyWith(
                                                  fontSize:
                                                      responsive.getValue(
                                                    mobile: 16.sp,
                                                    tablet: 17.sp,
                                                    desktop: 18.sp,
                                                  ),
                                                  height: 40 / 25.22,
                                                  color: AppColors.primary,
                                                ),
                                              ),
                                              SizedBox(
                                                  width:
                                                      responsive.getValue(
                                                mobile: 4.w,
                                                tablet: 5.w,
                                                desktop: 6.w,
                                              )),
                                              Icon(
                                                Icons.arrow_forward_ios,
                                                size: responsive.getValue(
                                                  mobile: 14,
                                                  tablet: 15,
                                                  desktop: 16,
                                                ),
                                                color: AppColors.primary,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),

                                    SizedBox(
                                        height: responsive.spacing(
                                      mobile: 25.h,
                                      tablet: 28.h,
                                      desktop: 32.h,
                                    )),

                                    // All Category Products Grid
                                    GridView.builder(
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      shrinkWrap: true,
                                      padding: EdgeInsets.symmetric(
                                        vertical: responsive.getValue(
                                            mobile: 10.h,
                                            tablet: 12.h,
                                            desktop: 14.h),
                                      ),
                                      gridDelegate:
                                          SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: responsive.getValue(
                                          mobile: 2,
                                          tablet: 3,
                                          desktop: 4,
                                        ),
                                        crossAxisSpacing:
                                            responsive.getValue(
                                          mobile: 15.w,
                                          tablet: 18.w,
                                          desktop: 20.w,
                                        ),
                                        mainAxisSpacing:
                                            responsive.getValue(
                                          mobile: 10.h,
                                          tablet: 12.h,
                                          desktop: 15.h,
                                        ),
                                        childAspectRatio:
                                            responsive.getValue(
                                          mobile: 0.65,
                                          tablet: 0.72,
                                          desktop: 0.76),
                                        mainAxisExtent: responsive.getValue(
                                          mobile: 232.h,
                                          tablet: 252.h,
                                          desktop: 272.h),
                                      ),
                                      itemCount: _showAllRecentProperties
                                          ? allProducts.length
                                          : (allProducts.length > 10
                                              ? 10
                                              : allProducts.length),
                                      itemBuilder: (context, index) {
                                        final item = allProducts[index];
                                        return GestureDetector(
                                          onTap: () {
                                            Get.toNamed(
                                              item.route,
                                              arguments: {
                                                'actionslug': item.actionSlug,
                                                'formtype': item.formtype,
                                                'mobile': item.mobile,
                                              },
                                              preventDuplicates: false,
                                            );
                                          },
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                responsive.borderRadius(
                                                  mobile: 11.r,
                                                  tablet: 13.r,
                                                  desktop: 15.r,
                                                ),
                                              ),
                                              border: Border.all(
                                                color:
                                                    const Color(0xFFE8E8E8),
                                                width: responsive.getValue(
                                                    mobile: 1.w,
                                                    tablet: 1.2,
                                                    desktop: 1.5),
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withOpacity(0.06),
                                                  offset: Offset(
                                                      0,
                                                      responsive.getValue(
                                                          mobile: 2.h,
                                                          tablet: 2.5.h,
                                                          desktop: 3.h)),
                                                  blurRadius:
                                                      responsive.getValue(
                                                          mobile: 6.r,
                                                          tablet: 7.r,
                                                          desktop: 8.r),
                                                ),
                                              ],
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                // Product Image
                                                ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.only(
                                                    topLeft:
                                                        Radius.circular(
                                                      responsive
                                                          .borderRadius(
                                                        mobile: 11.r,
                                                        tablet: 13.r,
                                                        desktop: 15.r,
                                                      ),
                                                    ),
                                                    topRight:
                                                        Radius.circular(
                                                      responsive
                                                          .borderRadius(
                                                        mobile: 11.r,
                                                        tablet: 13.r,
                                                        desktop: 15.r,
                                                      ),
                                                    ),
                                                  ),
                                                  child: Container(
                                                    width: double.infinity,
                                                    height:
                                                        responsive.getValue(
                                                      mobile: 115.h,
                                                      tablet: 125.h,
                                                      desktop: 135.h,
                                                    ),
                                                    color: Colors.grey[200],
                                                    child: item.imageUrl
                                                            .isNotEmpty
                                                        ? FastCachedImage(
                                                            imageUrl:
                                                                item.imageUrl,
                                                            width: double
                                                                .infinity,
                                                            height: double
                                                                .infinity,
                                                            fit: BoxFit
                                                                .cover,
                                                            cacheWidth: 380,
                                                            errorWidget:
                                                                Center(
                                                              child: Icon(
                                                                Icons
                                                                    .broken_image,
                                                                size: responsive.getValue(
                                                                    mobile:
                                                                        40,
                                                                    tablet:
                                                                        45,
                                                                    desktop:
                                                                        50),
                                                                color: Colors
                                                                    .grey,
                                                              ),
                                                            ),
                                                          )
                                                        : Center(
                                                            child: Icon(
                                                              Icons.image,
                                                              size: responsive
                                                                  .getValue(
                                                                      mobile:
                                                                          40,
                                                                      tablet:
                                                                          45,
                                                                      desktop:
                                                                          50),
                                                              color: Colors
                                                                  .grey,
                                                            ),
                                                          ),
                                                  ),
                                                ),

                                                // Product Details
                                                Expanded(
                                                  child: Padding(
                                                    padding: EdgeInsets.all(
                                                        responsive.getValue(
                                                      mobile: 10.w,
                                                      tablet: 12.w,
                                                      desktop: 14.w,
                                                    )),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          mainAxisSize:
                                                              MainAxisSize
                                                                  .min,
                                                          children: [
                                                            // Product Title
                                                            Text(
                                                              item.title,
                                                              style: FontFamilies
                                                                  .poppinsBold
                                                                  .copyWith(
                                                                fontSize:
                                                                    responsive
                                                                        .getValue(
                                                                  mobile: 14.sp,
                                                                  tablet: 15.sp,
                                                                  desktop:
                                                                      16.sp,
                                                                ),
                                                                height: 1.2,
                                                                color: Colors.black,
                                                              ),
                                                              maxLines: 1,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                            ),
                                                            SizedBox(
                                                              height: responsive
                                                                  .getValue(
                                                                mobile: 3.h,
                                                                tablet: 4.h,
                                                                desktop: 5.h,
                                                              ),
                                                            ),
                                                            // Subtitle / Description (2 lines)
                                                            Text(
                                                              item.subtitle,
                                                              maxLines: 2,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              style: FontFamilies
                                                                  .poppinsRegular
                                                                  .copyWith(
                                                                fontSize:
                                                                    responsive
                                                                        .getValue(
                                                                  mobile: 12.sp,
                                                                  tablet: 13.sp,
                                                                  desktop: 14.sp,
                                                                ),
                                                                color: AppColors
                                                                    .gray,
                                                                height: 1.25,
                                                              ),
                                                            ),
                                                            if (item.location.isNotEmpty) ...[
                                                              SizedBox(
                                                                  height: responsive.getValue(
                                                                      mobile: 2.h,
                                                                      tablet: 3.h,
                                                                      desktop: 4.h)),
                                                              Row(
                                                                children: [
                                                                  Icon(
                                                                    Icons.location_on,
                                                                    size: responsive.getValue(
                                                                        mobile: 13.r,
                                                                        tablet: 14.r,
                                                                        desktop: 15.r),
                                                                    color: Colors.red,
                                                                  ),
                                                                  SizedBox(width: 2.w),
                                                                  Flexible(
                                                                    child: Text(
                                                                      item.location,
                                                                      maxLines: 1,
                                                                      overflow: TextOverflow.ellipsis,
                                                                      style: FontFamilies.poppinsRegular.copyWith(
                                                                        fontSize: responsive.getValue(
                                                                            mobile: 11.sp,
                                                                            tablet: 12.sp,
                                                                            desktop: 13.sp),
                                                                        color: AppColors.gray,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ],
                                                          ],
                                                        ),
                                                        // Price
                                                        Text(
                                                          formatIndianCurrency(
                                                              item.price),
                                                          style: FontFamilies
                                                              .poppinsSemiBold
                                                              .copyWith(
                                                            fontSize:
                                                                responsive
                                                                    .getValue(
                                                              mobile:
                                                                  15.sp,
                                                              tablet:
                                                                  16.sp,
                                                              desktop:
                                                                  17.sp,
                                                            ),
                                                            color: Colors
                                                                .black,
                                                          ),
                                                          maxLines: 1,
                                                          overflow:
                                                              TextOverflow
                                                                  .ellipsis,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                    // View More Button (if there are more than 10 products)
                                    if (!_showAllRecentProperties &&
                                        allProducts.length > 10)
                                      Padding(
                                        padding: EdgeInsets.only(
                                          top: responsive.spacing(
                                              mobile: 20.h,
                                              tablet: 24.h,
                                              desktop: 28.h),
                                          bottom: responsive.spacing(
                                              mobile: 10.h,
                                              tablet: 12.h,
                                              desktop: 14.h),
                                        ),
                                        child: Center(
                                          child: ElevatedButton(
                                            onPressed: () {
                                              setState(() {
                                                _showAllRecentProperties =
                                                    true;
                                              });
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  AppColors.primary,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                  responsive.borderRadius(
                                                      mobile: 8,
                                                      tablet: 10,
                                                      desktop: 12),
                                                ),
                                              ),
                                              padding: EdgeInsets.symmetric(
                                                horizontal:
                                                    responsive.getValue(
                                                        mobile: 32.w,
                                                        tablet: 36.w,
                                                        desktop: 40.w),
                                                vertical:
                                                    responsive.getValue(
                                                        mobile: 12.h,
                                                        tablet: 14.h,
                                                        desktop: 16.h),
                                              ),
                                            ),
                                            child: Text(
                                              "View More Products",
                                              style: FontFamilies
                                                  .poppinsMedium
                                                  .copyWith(
                                                fontSize:
                                                    responsive.getValue(
                                                  mobile: 14.sp,
                                                  tablet: 15.sp,
                                                  desktop: 16.sp,
                                                ),
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                );
                              },
                            ),
                          ] else if (selectedtab == 1)
                            Consumer(
                              builder: (context, ref, _) {
                                final electronicFreshAsync =
                                    ref.watch(electronicsPopularProvider(0));
                                final electricAsync =
                                    ref.watch(electronicsMostRecentProvider);
                                final responsive = ResponsiveUtils(context);

                                final freshList =
                                    electronicFreshAsync.asData?.value.data ?? [];
                                final recentList =
                                    electricAsync.asData?.value ?? [];

                                final displayFresh = _searchKeyword.isEmpty
                                    ? freshList
                                    : freshList.where((item) {
                                        final t = (item.title ?? '').toLowerCase();
                                        final b = (item.brand ?? '').toLowerCase();
                                        final s = (item.subcategory ?? '').toLowerCase();
                                        return t.contains(_searchKeyword) ||
                                            b.contains(_searchKeyword) ||
                                            s.contains(_searchKeyword);
                                      }).toList();

                                final displayRecent = _searchKeyword.isEmpty
                                    ? recentList
                                    : recentList.where((item) {
                                        final t = (item.title ?? '').toLowerCase();
                                        final b = (item.brand ?? '').toLowerCase();
                                        final s = (item.subcategory ?? '').toLowerCase();
                                        return t.contains(_searchKeyword) ||
                                            b.contains(_searchKeyword) ||
                                            s.contains(_searchKeyword);
                                      }).toList();

                                final freshDone = !electronicFreshAsync.isLoading;
                                final recentDone = !electricAsync.isLoading;
                                if (freshDone &&
                                    recentDone &&
                                    displayFresh.isEmpty &&
                                    displayRecent.isEmpty) {
                                  return _buildNoProductsAvailable(
                                    categoryName: "Electronics",
                                    searchKeyword: _searchKeyword,
                                  );
                                }

                                return Column(
                                  mainAxisSize: MainAxisSize
                                      .min, // Prevents infinite height issue
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const InFeedAdsSection(offset: 2),
                                    Consumer(
                                      builder: (context, ref, _) {
                                    final electronicFreshAsync = ref
                                        .watch(electronicsPopularProvider(0));
                                    final responsive = ResponsiveUtils(context);

                                    return electronicFreshAsync.when(
                                      data: (electromicsfreshRecommendation) {
                                        final electronicsItems =
                                            electromicsfreshRecommendation
                                                    .data ??
                                                [];
                                        if (electronicsItems.isNotEmpty) {
                                          FastCachedImage.precacheAll(
                                              electronicsItems
                                                  .map((e) => e.imageUrl ?? '')
                                                  .where((u) => u.isNotEmpty)
                                                  .toList());
                                        }

                                        final displayElectronics = _searchKeyword.isEmpty
                                            ? electronicsItems
                                            : electronicsItems.where((item) {
                                                final t = (item.title ?? '').toLowerCase();
                                                final b = (item.brand ?? '').toLowerCase();
                                                final s = (item.subcategory ?? '').toLowerCase();
                                                return t.contains(_searchKeyword) ||
                                                    b.contains(_searchKeyword) ||
                                                    s.contains(_searchKeyword);
                                              }).toList();

                                        if (displayElectronics.isEmpty) {
                                          return const SizedBox();
                                        }

                                        return Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            // Header
                                            Padding(
                                              padding:
                                                  responsive.horizontalPadding(
                                                mobile: 16.w,
                                                tablet: 20.w,
                                                desktop: 24.w,
                                              ),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    "Fresh recommendation",
                                                    style: FontFamilies
                                                        .poppinsExtraBold
                                                        .copyWith(
                                                      fontSize:
                                                          responsive.getValue(
                                                        mobile: 18.sp,
                                                        tablet: 20.sp,
                                                        desktop: 22.sp,
                                                      ),
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      height: 25.26 / 18,
                                                      letterSpacing: 0,
                                                      color: Colors.black,
                                                    ),
                                                  ),
                                                  GestureDetector(
                                                    onTap: () {
                                                      // Navigate to electronics list page
                                                      Get.toNamed(
                                                        RouterConts
                                                            .listElectroics,
                                                        parameters: {'id': '2'},
                                                      );
                                                    },
                                                    child: Row(
                                                      children: [
                                                        Text(
                                                          "View all",
                                                          style: FontFamilies
                                                              .poppinsMedium
                                                              .copyWith(
                                                            fontSize: responsive
                                                                .getValue(
                                                              mobile: 15.sp,
                                                              tablet: 16.sp,
                                                              desktop: 17.sp,
                                                            ),
                                                            color: AppColors
                                                                .primary,
                                                          ),
                                                        ),
                                                        SizedBox(
                                                            width: responsive
                                                                .getValue(
                                                          mobile: 4.w,
                                                          tablet: 5.w,
                                                          desktop: 6.w,
                                                        )),
                                                        Icon(
                                                          Icons
                                                              .arrow_forward_ios,
                                                          size: responsive
                                                              .getValue(
                                                            mobile: 14,
                                                            tablet: 15,
                                                            desktop: 16,
                                                          ),
                                                          color:
                                                              AppColors.primary,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),

                                            SizedBox(
                                                height: responsive.spacing(
                                              mobile: 16.h,
                                              tablet: 18.h,
                                              desktop: 20.h,
                                            )),

                                            // Horizontal Scrollable Products
SizedBox(
  height: responsive.getValue(
    mobile: 236.h,
    tablet: 256.h,
    desktop: 276.h,
  ),
  child: ListView.builder(
    clipBehavior: Clip.none,
    scrollDirection: Axis.horizontal,
    padding: EdgeInsets.symmetric(
      horizontal: responsive.getValue(
        mobile: 16.w,
        tablet: 20.w,
        desktop: 24.w,
      ),
      vertical: responsive.getValue(
        mobile: 8.h,
        tablet: 8.h,
        desktop: 8.h,
      ),
    ),
    itemCount: displayElectronics.length,
    itemBuilder: (context, index) {
      final electronics = displayElectronics[index];

      return Container(
        width: responsive.cardWidth(
          mobilePercent: 45,
          tabletPercent: 35,
          desktopPercent: 28,
        ),
        // 👇 Fixed height so every card is identical regardless of content
        height: responsive.getValue(
          mobile: 220.h,
          tablet: 240.h,
          desktop: 260.h,
        ),
        margin: EdgeInsets.only(
          right: responsive.getValue(
            mobile: 15.w,
            tablet: 18.w,
            desktop: 20.w,
          ),
          top: responsive.getValue(
            mobile: 2.h,
            tablet: 2.h,
            desktop: 2.h,
          ),
          bottom: responsive.getValue(
            mobile: 6.h,
            tablet: 6.h,
            desktop: 6.h,
          ),
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(
            responsive.borderRadius(
              mobile: 11,
              tablet: 13,
              desktop: 15,
            ),
          ),
          border: Border.all(
            color: const Color(0xFFE8E8E8),
            width: responsive.getValue(
              mobile: 1,
              tablet: 1.2,
              desktop: 1.5,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: responsive.getValue(
                mobile: 8,
                tablet: 9,
                desktop: 10,
              ),
              spreadRadius: 0,
              offset: Offset(
                0,
                responsive.getValue(mobile: 3, tablet: 3.5, desktop: 4),
              ),
            ),
          ],
        ),
        child: GestureDetector(
          onTap: () {
            Get.toNamed(
              RouterConts.electroicsdestails,
              arguments: {
                'actionslug': electronics.actionSlug ?? '',
                'formtype': 'gelectronics',
                'mobile': electronics.mobileNumber ?? '',
              },
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Image (fixed height block, unaffected)
              ClipRRect(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(
                    responsive.borderRadius(
                      mobile: 11,
                      tablet: 13,
                      desktop: 15,
                    ),
                  ),
                  topRight: Radius.circular(
                    responsive.borderRadius(
                      mobile: 11,
                      tablet: 13,
                      desktop: 15,
                    ),
                  ),
                ),
                child: Container(
                  width: double.infinity,
                  height: responsive.getValue(
                    mobile: 115.h,
                    tablet: 125.h,
                    desktop: 135.h,
                  ),
                  color: Colors.grey[200],
                  child: electronics.imageUrl.isNotEmpty
                      ? FastCachedImage(
                          imageUrl: electronics.imageUrl,
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                          cacheWidth: 380,
                          errorWidget: Center(
                            child: Icon(
                              Icons.broken_image,
                              size: responsive.getValue(
                                mobile: 40,
                                tablet: 45,
                                desktop: 50,
                              ),
                              color: Colors.grey,
                            ),
                          ),
                        )
                      : Center(
                          child: Icon(
                            Icons.image_not_supported,
                            size: responsive.getValue(
                              mobile: 40,
                              tablet: 45,
                              desktop: 50,
                            ),
                            color: Colors.grey,
                          ),
                        ),
                ),
              ),

              // 👇 Details section now Expanded so it always fills
              // the remaining fixed card height, regardless of whether
              // the location row is present or not.
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(
                    responsive.getValue(
                      mobile: 10.w,
                      tablet: 12.w,
                      desktop: 14.w,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Product Title
                          Text(
                            electronics.title,
                            style: FontFamilies.poppinsBold.copyWith(
                              fontSize: responsive.getValue(
                                mobile: 14.sp,
                                tablet: 15.sp,
                                desktop: 16.sp,
                              ),
                              color: Colors.black,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(
                            height: responsive.getValue(
                              mobile: 3.h,
                              tablet: 4.h,
                              desktop: 5.h,
                            ),
                          ),
                          // Description (2 lines)
                          Text(
                            electronics.description.trim().isNotEmpty
                                ? electronics.description.trim()
                                : [electronics.brand, electronics.subcategory, electronics.district]
                                    .where((s) => s.isNotEmpty)
                                    .join(' • '),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: FontFamilies.poppinsRegular.copyWith(
                              fontSize: responsive.getValue(
                                mobile: 12.sp,
                                tablet: 13.sp,
                                desktop: 14.sp,
                              ),
                              color: AppColors.gray,
                              height: 1.25,
                            ),
                          ),
                          if ([electronics.district, electronics.city]
                                  .where((s) => s != null && s.toString().trim().isNotEmpty)
                                  .isNotEmpty) ...[
                            SizedBox(
                                height: responsive.getValue(
                                    mobile: 2.h,
                                    tablet: 3.h,
                                    desktop: 4.h)),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on,
                                  size: responsive.getValue(
                                      mobile: 13.r,
                                      tablet: 14.r,
                                      desktop: 15.r),
                                  color: Colors.red,
                                ),
                                SizedBox(width: 2.w),
                                Flexible(
                                  child: Text(
                                    [electronics.district, electronics.city]
                                        .where((s) => s != null && s.toString().trim().isNotEmpty)
                                        .join(', '),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: FontFamilies.poppinsRegular.copyWith(
                                      fontSize: responsive.getValue(
                                          mobile: 11.sp,
                                          tablet: 12.sp,
                                          desktop: 13.sp),
                                      color: AppColors.gray,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                      // Price Row
                      Text(
                        formatToLakhs(electronics.price),
                        style: FontFamilies.poppinsSemiBold.copyWith(
                          fontSize: responsive.getValue(
                            mobile: 14.sp,
                            tablet: 15.sp,
                            desktop: 16.sp,
                          ),
                          color: Colors.black,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  ),
),
                                            SizedBox(
                                                height: responsive.getValue(
                                              mobile: 8.h,
                                              tablet: 10.h,
                                              desktop: 12.h,
                                            )),
                                          ],
                                        );
                                      },
                                      loading: () => const ProductHorizontalListSkeleton(height: 250),
                                      error: (error, _) => Container(
                                        height: responsive.getValue(
                                          mobile: 260.h,
                                          tablet: 280.h,
                                          desktop: 300.h,
                                        ),
                                        padding: EdgeInsets.symmetric(
                                          horizontal: responsive.getValue(
                                            mobile: 16.w,
                                            tablet: 20.w,
                                            desktop: 24.w,
                                          ),
                                        ),
                                        child: Center(
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.error_outline,
                                                size: responsive.getValue(
                                                  mobile: 48,
                                                  tablet: 52,
                                                  desktop: 56,
                                                ),
                                                color: Colors.red,
                                              ),
                                              SizedBox(
                                                  height: responsive.spacing(
                                                mobile: 16,
                                                tablet: 18,
                                                desktop: 20,
                                              )),
                                              Text(
                                                "Failed to load recommendations",
                                                style: FontFamilies
                                                    .poppinsMedium
                                                    .copyWith(
                                                  fontSize: responsive.getValue(
                                                    mobile: 16.sp,
                                                    tablet: 17.sp,
                                                    desktop: 18.sp,
                                                  ),
                                                  color: AppColors.dark,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                              SizedBox(
                                                  height: responsive.spacing(
                                                mobile: 8,
                                                tablet: 10,
                                                desktop: 12,
                                              )),
                                              Text(
                                                error.toString(),
                                                style: FontFamilies
                                                    .poppinsRegular
                                                    .copyWith(
                                                  fontSize: responsive.getValue(
                                                    mobile: 12.sp,
                                                    tablet: 13.sp,
                                                    desktop: 14.sp,
                                                  ),
                                                  color: AppColors.gray,
                                                ),
                                                textAlign: TextAlign.center,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                Consumer(
                                  builder: (context, ref, _) {
                                    final electricAsync = ref
                                        .watch(electronicsMostRecentProvider);
                                    final responsive = ResponsiveUtils(context);

                                    return electricAsync.when(
                                      data: (electronics) {
                                        if (electronics.isEmpty) {
                                          return const SizedBox();
                                        }
                                        FastCachedImage.precacheAll(electronics
                                            .map((e) => e.imageUrl ?? '')
                                            .where((u) => u.isNotEmpty)
                                            .toList());

                                        return Padding(
                                          padding: EdgeInsets.only(
                                            top: responsive.getValue(
                                                mobile: 6.h,
                                                tablet: 8.h,
                                                desktop: 10.h),
                                            bottom: responsive.getValue(
                                                mobile: 16.h,
                                                tablet: 20.h,
                                                desktop: 24.h),
                                          ),
                                          child: Column(
                                            children: [
                                              // Header
                                              Padding(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal:
                                                      responsive.getValue(
                                                          mobile: 16.w,
                                                          tablet: 20.w,
                                                          desktop: 24.w),
                                                ),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Text(
                                                      "All Electronics Product",
                                                      style: FontFamilies
                                                          .poppinsExtraBold
                                                          .copyWith(
                                                        fontSize:
                                                            responsive.getValue(
                                                                mobile: 18.sp,
                                                                tablet: 20.sp,
                                                                desktop: 22.sp),
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        height: 25.26 / 18,
                                                        letterSpacing: 0,
                                                        color: Colors.black,
                                                      ),
                                                    ),
                                                    GestureDetector(
                                                      onTap: () {
                                                        Get.toNamed(
                                                          RouterConts
                                                              .listElectroics,
                                                          parameters: {
                                                            'id': '2'
                                                          },
                                                        );
                                                      },
                                                      child: Text(
                                                        "View All",
                                                        style: FontFamilies
                                                            .poppinsExtraBold
                                                            .copyWith(
                                                          fontSize: responsive
                                                              .getValue(
                                                                  mobile: 16.sp,
                                                                  tablet: 17.sp,
                                                                  desktop:
                                                                      18.sp),
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          height: 25.26 / 18,
                                                          letterSpacing: 0,
                                                          color: Colors.black,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),

                                              SizedBox(
                                                  height: responsive.getValue(
                                                      mobile: 25.h,
                                                      tablet: 28.h,
                                                      desktop: 32.h)),

                                              // Grid
                                              GridView.builder(
                                                shrinkWrap: true,
                                                physics:
                                                    const NeverScrollableScrollPhysics(),
                                                padding: EdgeInsets.symmetric(
                                                  vertical: responsive.getValue(
                                                      mobile: 10.h,
                                                      tablet: 12.h,
                                                      desktop: 14.h),
                                                ),
                                                gridDelegate:
                                                    SliverGridDelegateWithFixedCrossAxisCount(
                                                  crossAxisCount:
                                                      responsive.getValue(
                                                          mobile: 2,
                                                          tablet: 3,
                                                          desktop: 4),
                                                  crossAxisSpacing:
                                                      responsive.getValue(
                                                          mobile: 20.w,
                                                          tablet: 22.w,
                                                          desktop: 24.w),
                                                  mainAxisSpacing:
                                                      responsive.getValue(
                                                          mobile: 10.h,
                                                          tablet: 12.h,
                                                          desktop: 14.h),
                                                  childAspectRatio:
                                                      responsive.getValue(
                                                          mobile: 0.65,
                                                          tablet: 0.72,
                                                          desktop: 0.76),
                                                  mainAxisExtent:
                                                      responsive.getValue(
                                                          mobile: 232.h,
                                                          tablet: 252.h,
                                                          desktop: 272.h),
                                                ),
                                                itemCount:
                                                    electronics.length > 4
                                                        ? 4
                                                        : electronics.length,
                                                itemBuilder: (context, index) {
                                                  final item =
                                                      electronics[index];
                                                  return GestureDetector(
                                                    onTap: () {
                                                      Get.toNamed(
                                                        RouterConts
                                                            .electroicsdestails,
                                                        arguments: {
                                                          'actionslug':
                                                              item.actionSlug ??
                                                                  '',
                                                          'formtype':
                                                              'gelectronics',
                                                          'mobile':
                                                              item.mobileNumber ??
                                                                  '',
                                                        },
                                                      );
                                                    },
                                                    child: Container(
                                                      decoration: BoxDecoration(
                                                        color: Colors.white,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(
                                                          responsive.getValue(
                                                              mobile: 11.r,
                                                              tablet: 13.r,
                                                              desktop: 15.r),
                                                        ),
                                                        border: Border.all(
                                                          color: const Color(
                                                              0xFFE8E8E8),
                                                          width: responsive
                                                              .getValue(
                                                                  mobile: 1.w,
                                                                  tablet: 1.2.w,
                                                                  desktop:
                                                                      1.5.w),
                                                        ),
                                                        boxShadow: [
                                                          BoxShadow(
                                                            color: Colors.black
                                                                .withOpacity(0.06),
                                                            offset: Offset(
                                                                0,
                                                                responsive.getValue(
                                                                    mobile: 2.h,
                                                                    tablet:
                                                                        2.5.h,
                                                                    desktop:
                                                                        3.h)),
                                                            blurRadius:
                                                                responsive
                                                                    .getValue(
                                                                        mobile:
                                                                            6.r,
                                                                        tablet:
                                                                            7.r,
                                                                        desktop:
                                                                            8.r),
                                                          ),
                                                        ],
                                                      ),
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          // Image
                                                          ClipRRect(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                              responsive
                                                                  .getValue(
                                                                      mobile:
                                                                          9.97
                                                                              .r,
                                                                      tablet:
                                                                          11.r,
                                                                      desktop:
                                                                          12.r),
                                                            ),
                                                            child: item.imageUrl !=
                                                                        null &&
                                                                    item.imageUrl!
                                                                        .isNotEmpty
                                                                ? FastCachedImage(
                                                                    imageUrl:
                                                                        item.imageUrl!,
                                                                    width: double
                                                                        .infinity,
                                                                    height: responsive.getValue(
                                                                        mobile: 115.h,
                                                                        tablet: 125.h,
                                                                        desktop: 135.h),
                                                                    fit: BoxFit
                                                                        .cover,
                                                                    cacheWidth: 380,
                                                                    errorWidget:
                                                                        Container(
                                                                      width: double
                                                                          .infinity,
                                                                      height: responsive.getValue(
                                                                          mobile:
                                                                              115.h,
                                                                          tablet: 125.h,
                                                                          desktop: 135.h),
                                                                      color: Colors
                                                                          .grey[300],
                                                                      child:
                                                                          Icon(
                                                                        Icons
                                                                            .broken_image,
                                                                        size: responsive.getValue(
                                                                            mobile: 40,
                                                                            tablet: 45,
                                                                            desktop: 50),
                                                                        color:
                                                                            Colors.grey,
                                                                      ),
                                                                    ),
                                                                  )
                                                                : Container(
                                                                    width: double
                                                                        .infinity,
                                                                    height: responsive.getValue(
                                                                        mobile: 115.h,
                                                                        tablet: 125.h,
                                                                        desktop: 135.h),
                                                                    color: Colors
                                                                            .grey[
                                                                        300],
                                                                    child: Icon(
                                                                      Icons
                                                                          .image,
                                                                      size: responsive.getValue(
                                                                          mobile:
                                                                              40,
                                                                          tablet:
                                                                              45,
                                                                          desktop:
                                                                              50),
                                                                      color: Colors
                                                                          .grey,
                                                                    ),
                                                                  ),
                                                          ),

                                                          // Details
                                                          Expanded(
                                                            child: Padding(
                                                              padding:
                                                                  EdgeInsets
                                                                      .all(
                                                                responsive.getValue(
                                                                    mobile:
                                                                        10.w,
                                                                    tablet:
                                                                        12.w,
                                                                    desktop:
                                                                        14.w),
                                                              ),
                                                              child: Column(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .spaceBetween,
                                                                children: [
                                                                  Column(
                                                                    crossAxisAlignment:
                                                                        CrossAxisAlignment
                                                                            .start,
                                                                    mainAxisSize:
                                                                        MainAxisSize
                                                                            .min,
                                                                    children: [
                                                                      // Title
                                                                      Text(
                                                                        item.title.toString(),
                                                                        style: FontFamilies.poppinsBold.copyWith(
                                                                          fontSize: responsive.getValue(
                                                                              mobile: 14.sp,
                                                                              tablet: 15.sp,
                                                                              desktop: 16.sp),
                                                                          color: Colors.black,
                                                                        ),
                                                                        maxLines: 1,
                                                                        overflow: TextOverflow.ellipsis,
                                                                      ),
                                                                      SizedBox(
                                                                          height: responsive.getValue(
                                                                              mobile: 3.h,
                                                                              tablet: 4.h,
                                                                              desktop: 5.h)),
                                                                      // Description (2 lines)
                                                                      Text(
                                                                        item.description.trim().isNotEmpty
                                                                            ? item.description.trim()
                                                                            : [item.brand, item.subcategory, item.district]
                                                                                .where((s) => s.isNotEmpty)
                                                                                .join(' • '),
                                                                        maxLines: 2,
                                                                        overflow: TextOverflow.ellipsis,
                                                                        style: FontFamilies.poppinsRegular.copyWith(
                                                                          fontSize: responsive.getValue(
                                                                              mobile: 12.sp,
                                                                              tablet: 13.sp,
                                                                              desktop: 14.sp),
                                                                          color: AppColors.gray,
                                                                          height: 1.25,
                                                                        ),
                                                                      ),
                                                                      if ([item.district, item.city]
                                                                              .where((s) => s != null && s.toString().trim().isNotEmpty)
                                                                              .isNotEmpty) ...[
                                                                        SizedBox(
                                                                            height: responsive.getValue(
                                                                                mobile: 2.h,
                                                                                tablet: 3.h,
                                                                                desktop: 4.h)),
                                                                        Row(
                                                                          children: [
                                                                            Icon(
                                                                              Icons.location_on,
                                                                              size: responsive.getValue(
                                                                                  mobile: 13.r,
                                                                                  tablet: 14.r,
                                                                                  desktop: 15.r),
                                                                              color: Colors.red,
                                                                            ),
                                                                            SizedBox(width: 2.w),
                                                                            Flexible(
                                                                              child: Text(
                                                                                [item.district, item.city]
                                                                                    .where((s) => s != null && s.toString().trim().isNotEmpty)
                                                                                    .join(', '),
                                                                                maxLines: 1,
                                                                                overflow: TextOverflow.ellipsis,
                                                                                style: FontFamilies.poppinsRegular.copyWith(
                                                                                  fontSize: responsive.getValue(
                                                                                      mobile: 11.sp,
                                                                                      tablet: 12.sp,
                                                                                      desktop: 13.sp),
                                                                                  color: AppColors.gray,
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ],
                                                                    ],
                                                                  ),
                                                                  Text(
                                                                    formatToLakhs(item.price),
                                                                    overflow: TextOverflow.ellipsis,
                                                                    maxLines: 1,
                                                                    style: FontFamilies.poppinsSemiBold.copyWith(
                                                                      fontSize: responsive.getValue(
                                                                          mobile: 15.sp,
                                                                          tablet: 16.sp,
                                                                          desktop: 17.sp),
                                                                      color: Colors.black,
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
                                                },
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                      loading: () => const ProductListSkeleton(itemCount: 3, padding: EdgeInsets.symmetric(horizontal: 16)),
                                      error: (error, _) => SizedBox(
                                        height: responsive.getValue(
                                            mobile: 450.h,
                                            tablet: 500.h,
                                            desktop: 550.h),
                                        child: Center(
                                          child: Padding(
                                            padding: EdgeInsets.all(
                                                responsive.getValue(
                                                    mobile: 40,
                                                    tablet: 45,
                                                    desktop: 50)),
                                            child: Text(
                                              'Error: $error',
                                              style: TextStyle(
                                                fontSize: responsive.getValue(
                                                    mobile: 14.sp,
                                                    tablet: 15.sp,
                                                    desktop: 16.sp),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            );
                          },
                        )
                          else if (selectedtab == 2)
                            Consumer(
                              builder: (context, ref, _) {
                                final carFreshAsync =
                                    ref.watch(carfreshProvider(0));
                                final carAsync =
                                    ref.watch(carmostorrecentProvider);
                                final responsive = ResponsiveUtils(context);

                                final freshCars =
                                    carFreshAsync.asData?.value ?? [];
                                final recentCars =
                                    carAsync.asData?.value ?? [];

                                final displayFreshCars = _searchKeyword.isEmpty
                                    ? freshCars
                                    : freshCars.where((item) {
                                        final b = (item.brand ?? '').toLowerCase();
                                        final m = (item.model ?? '').toLowerCase();
                                        final f = (item.fuelType ?? '').toLowerCase();
                                        final c = (item.city ?? item.district ?? '').toLowerCase();
                                        return b.contains(_searchKeyword) ||
                                            m.contains(_searchKeyword) ||
                                            f.contains(_searchKeyword) ||
                                            c.contains(_searchKeyword);
                                      }).toList();

                                final displayRecentCars = _searchKeyword.isEmpty
                                    ? recentCars
                                    : recentCars.where((item) {
                                        final b = (item.brand ?? '').toLowerCase();
                                        final m = (item.model ?? '').toLowerCase();
                                        final f = (item.fuelType ?? '').toLowerCase();
                                        final c = (item.city ?? item.district ?? '').toLowerCase();
                                        return b.contains(_searchKeyword) ||
                                            m.contains(_searchKeyword) ||
                                            f.contains(_searchKeyword) ||
                                            c.contains(_searchKeyword);
                                      }).toList();

                                final freshDone = !carFreshAsync.isLoading;
                                final recentDone = !carAsync.isLoading;
                                if (freshDone &&
                                    recentDone &&
                                    displayFreshCars.isEmpty &&
                                    displayRecentCars.isEmpty) {
                                  return _buildNoProductsAvailable(
                                    categoryName: "Cars",
                                    searchKeyword: _searchKeyword,
                                  );
                                }

                                return Column(
                                  mainAxisSize: MainAxisSize
                                      .min, // Prevents infinite height issue
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Consumer(
                                      builder: (context, ref, _) {
                                    final carFreshAsync =
                                        ref.watch(carfreshProvider(0));
                                    final responsive = ResponsiveUtils(context);

                                    return carFreshAsync.when(
                                      data: (carfreshRecommendation) {
                                        if (carfreshRecommendation.isNotEmpty) {
                                          FastCachedImage.precacheAll(
                                              carfreshRecommendation
                                                  .map((e) => e.imageUrl ?? '')
                                                  .where((u) => u.isNotEmpty)
                                                  .toList());
                                        }
                                        final displayCars = _searchKeyword.isEmpty
                                            ? carfreshRecommendation
                                            : carfreshRecommendation.where((item) {
                                                final b = (item.brand ?? '').toLowerCase();
                                                final m = (item.model ?? '').toLowerCase();
                                                final f = (item.fuelType ?? '').toLowerCase();
                                                final c = (item.city ?? item.district ?? '').toLowerCase();
                                                return b.contains(_searchKeyword) ||
                                                    m.contains(_searchKeyword) ||
                                                    f.contains(_searchKeyword) ||
                                                    c.contains(_searchKeyword);
                                              }).toList();

                                        if (displayCars.isEmpty) {
                                          return const SizedBox();
                                        }

                                        return Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            // Header
                                            Padding(
                                              padding: EdgeInsets.symmetric(
                                                vertical: responsive.getValue(
                                                    mobile: 10.h,
                                                    tablet: 12.h,
                                                    desktop: 14.h),
                                                horizontal: responsive.getValue(
                                                    mobile: 16.w,
                                                    tablet: 20.w,
                                                    desktop: 24.w),
                                              ),
                                              child: Text(
                                                "Fresh recommendation",
                                                style: FontFamilies
                                                    .poppinsExtraBold
                                                    .copyWith(
                                                  fontSize: responsive.getValue(
                                                      mobile: 18.sp,
                                                      tablet: 20.sp,
                                                      desktop: 22.sp),
                                                  fontWeight: FontWeight.w600,
                                                  height: 25.26 / 18,
                                                  letterSpacing: 0,
                                                  color: Colors.black,
                                                ),
                                                textAlign: TextAlign.start,
                                              ),
                                            ),

                                            // Horizontal Scrollable Cars
                                            SizedBox(
                                              height: responsive.getValue(
                                                  mobile: 236.h,
                                                  tablet: 256.h,
                                                  desktop: 276.h),
                                              child: ListView.builder(
                                                clipBehavior: Clip.none,
                                                scrollDirection:
                                                    Axis.horizontal,
                                                padding: EdgeInsets.symmetric(
                                                  horizontal:
                                                      responsive.getValue(
                                                          mobile: 16.w,
                                                          tablet: 20.w,
                                                          desktop: 24.w),
                                                  vertical:
                                                      responsive.getValue(
                                                          mobile: 8.h,
                                                          tablet: 8.h,
                                                          desktop: 8.h),
                                                ),
                                                itemCount:
                                                    displayCars
                                                        .length,
                                                itemBuilder: (context, index) {
                                                  final car =
                                                      displayCars[
                                                          index];

                                                  return Container(
                                                    width: responsive.cardWidth(
                                                      mobilePercent: 45,
                                                      tabletPercent: 35,
                                                      desktopPercent: 28,
                                                    ),
                                                    height: responsive.getValue(
                                                      mobile: 220.h,
                                                      tablet: 240.h,
                                                      desktop: 260.h,
                                                    ),
                                                    margin: EdgeInsets.only(
                                                      right:
                                                          responsive.getValue(
                                                              mobile: 15.w,
                                                              tablet: 18.w,
                                                              desktop: 20.w),
                                                      top:
                                                          responsive.getValue(
                                                              mobile: 2.h,
                                                              tablet: 2.h,
                                                              desktop: 2.h),
                                                      bottom:
                                                          responsive.getValue(
                                                              mobile: 6.h,
                                                              tablet: 6.h,
                                                              desktop: 6.h),
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: Colors.white,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        responsive.borderRadius(
                                                            mobile: 11,
                                                            tablet: 13,
                                                            desktop: 15),
                                                      ),
                                                      border: Border.all(
                                                        color: const Color(
                                                            0xFFE8E8E8),
                                                        width:
                                                            responsive.getValue(
                                                                mobile: 1,
                                                                tablet: 1.2,
                                                                desktop: 1.5),
                                                      ),
                                                      boxShadow: [
                                                        BoxShadow(
                                                          color: Colors.black
                                                              .withOpacity(0.08),
                                                          blurRadius: responsive
                                                              .getValue(
                                                                  mobile: 8,
                                                                  tablet: 9,
                                                                  desktop: 10),
                                                          spreadRadius: 0,
                                                          offset: Offset(
                                                            0,
                                                            responsive.getValue(
                                                                mobile: 3,
                                                                tablet: 3.5,
                                                                desktop: 4),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    child: GestureDetector(
                                                      onTap: () {
                                                        Get.toNamed(
                                                          RouterConts
                                                              .cardestails,
                                                          arguments: {
                                                            'actionslug':
                                                                car.actionSlug ??
                                                                    '',
                                                            'formtype': 'gcar',
                                                            'mobile':
                                                                car.mobileNumber ??
                                                                    '',
                                                          },
                                                        );
                                                      },
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          // Car Image
                                                          ClipRRect(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .only(
                                                              topLeft: Radius
                                                                  .circular(
                                                                responsive
                                                                    .borderRadius(
                                                                        mobile:
                                                                            11,
                                                                        tablet:
                                                                            13,
                                                                        desktop:
                                                                            15),
                                                              ),
                                                              topRight: Radius
                                                                  .circular(
                                                                responsive
                                                                    .borderRadius(
                                                                        mobile:
                                                                            11,
                                                                        tablet:
                                                                            13,
                                                                        desktop:
                                                                            15),
                                                              ),
                                                            ),
                                                            child: Container(
                                                              width: double
                                                                  .infinity,
                                                              height: responsive
                                                                  .getValue(
                                                                      mobile:
                                                                          115.h,
                                                                      tablet:
                                                                          125.h,
                                                                      desktop:
                                                                          135.h),
                                                              color: Colors
                                                                  .grey[200],
                                                              child: car
                                                                      .imageUrl
                                                                      .isNotEmpty
                                                                  ? FastCachedImage(
                                                                      imageUrl:
                                                                          car.imageUrl,
                                                                      width: double
                                                                          .infinity,
                                                                      height: double
                                                                          .infinity,
                                                                      fit: BoxFit
                                                                          .cover,
                                                                      cacheWidth: 380,
                                                                      errorWidget: Center(
                                                                        child:
                                                                            Icon(
                                                                          Icons.broken_image,
                                                                          size: responsive.getValue(
                                                                              mobile: 40,
                                                                              tablet: 45,
                                                                              desktop: 50),
                                                                          color:
                                                                              Colors.grey,
                                                                        ),
                                                                      ),
                                                                    )
                                                                  : Center(
                                                                      child:
                                                                          Icon(
                                                                        Icons
                                                                            .image_not_supported,
                                                                        size: responsive.getValue(
                                                                            mobile:
                                                                                40,
                                                                            tablet:
                                                                                45,
                                                                            desktop:
                                                                                50),
                                                                        color: Colors
                                                                            .grey,
                                                                      ),
                                                                    ),
                                                            ),
                                                          ),

                                                          // Car Details
                                                          Expanded(
                                                            child: Padding(
                                                              padding:
                                                                  EdgeInsets
                                                                      .all(
                                                                responsive.getValue(
                                                                    mobile:
                                                                        10.w,
                                                                    tablet:
                                                                        12.w,
                                                                    desktop:
                                                                        14.w),
                                                              ),
                                                              child: Column(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .spaceBetween,
                                                                children: [
                                                                  Column(
                                                                    crossAxisAlignment:
                                                                        CrossAxisAlignment
                                                                            .start,
                                                                    mainAxisSize:
                                                                        MainAxisSize
                                                                            .min,
                                                                    children: [
                                                                      // Car Title
                                                                      Text(
                                                                        car.title,
                                                                        style: FontFamilies.poppinsBold.copyWith(
                                                                          fontSize: responsive.getValue(
                                                                            mobile: 14.sp,
                                                                            tablet: 15.sp,
                                                                            desktop: 16.sp,
                                                                          ),
                                                                          color: Colors.black,
                                                                        ),
                                                                        maxLines: 1,
                                                                        overflow: TextOverflow.ellipsis,
                                                                      ),
                                                                      SizedBox(
                                                                        height: responsive.getValue(
                                                                          mobile: 3.h,
                                                                          tablet: 4.h,
                                                                          desktop: 5.h,
                                                                        ),
                                                                      ),
                                                                      // Description (2 lines)
                                                                      Text(
                                                                        car.description.trim().isNotEmpty
                                                                            ? car.description.trim()
                                                                            : [car.brand, car.model, car.fuelType, car.transmission]
                                                                                .where((s) => s.isNotEmpty)
                                                                                .join(' • '),
                                                                        maxLines: 2,
                                                                        overflow: TextOverflow.ellipsis,
                                                                        style: FontFamilies.poppinsRegular.copyWith(
                                                                          fontSize: responsive.getValue(
                                                                            mobile: 12.sp,
                                                                            tablet: 13.sp,
                                                                            desktop: 14.sp,
                                                                          ),
                                                                          color: AppColors.gray,
                                                                          height: 1.25,
                                                                        ),
                                                                      ),
                                                                      if ([car.district, car.city]
                                                                              .where((s) => s != null && s.toString().trim().isNotEmpty)
                                                                              .isNotEmpty) ...[
                                                                        SizedBox(
                                                                            height: responsive.getValue(
                                                                                mobile: 2.h,
                                                                                tablet: 3.h,
                                                                                desktop: 4.h)),
                                                                        Row(
                                                                          children: [
                                                                            Icon(
                                                                              Icons.location_on,
                                                                              size: responsive.getValue(
                                                                                  mobile: 13.r,
                                                                                  tablet: 14.r,
                                                                                  desktop: 15.r),
                                                                              color: Colors.red,
                                                                            ),
                                                                            SizedBox(width: 2.w),
                                                                            Flexible(
                                                                              child: Text(
                                                                                [car.district, car.city]
                                                                                    .where((s) => s != null && s.toString().trim().isNotEmpty)
                                                                                    .join(', '),
                                                                                maxLines: 1,
                                                                                overflow: TextOverflow.ellipsis,
                                                                                style: FontFamilies.poppinsRegular.copyWith(
                                                                                  fontSize: responsive.getValue(
                                                                                      mobile: 11.sp,
                                                                                      tablet: 12.sp,
                                                                                      desktop: 13.sp),
                                                                                  color: AppColors.gray,
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ],
                                                                    ],
                                                                  ),
                                                                  // Price Row
                                                                  Text(
                                                                    formatToLakhs(car.price),
                                                                    style: FontFamilies.poppinsSemiBold.copyWith(
                                                                      fontSize: responsive.getValue(
                                                                        mobile: 14.sp,
                                                                        tablet: 15.sp,
                                                                        desktop: 16.sp,
                                                                      ),
                                                                      color: Colors.black,
                                                                    ),
                                                                    overflow: TextOverflow.ellipsis,
                                                                    maxLines: 1,
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),

                                            SizedBox(
                                                height: responsive.getValue(
                                              mobile: 8.h,
                                              tablet: 10.h,
                                              desktop: 12.h,
                                            )),
                                          ],
                                        );
                                      },
                                      loading: () => const ProductHorizontalListSkeleton(height: 250),
                                      error: (error, _) => Container(
                                        height: responsive.getValue(
                                            mobile: 260.h,
                                            tablet: 280.h,
                                            desktop: 300.h),
                                        padding: EdgeInsets.symmetric(
                                          horizontal: responsive.getValue(
                                              mobile: 16.w,
                                              tablet: 20.w,
                                              desktop: 24.w),
                                        ),
                                        child: Center(
                                          child: Text(
                                            error.toString(),
                                            style: TextStyle(
                                              fontSize: responsive.getValue(
                                                  mobile: 14.sp,
                                                  tablet: 15.sp,
                                                  desktop: 16.sp),
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                Consumer(
                                  builder: (context, ref, _) {
                                    final carAsync =
                                        ref.watch(carmostorrecentProvider);
                                    final responsive = ResponsiveUtils(context);

                                    return carAsync.when(
                                      data: (carfreshRecommendation) {
                                        if (carfreshRecommendation.isEmpty) {
                                          return const SizedBox();
                                        }
                                        FastCachedImage.precacheAll(
                                            carfreshRecommendation
                                                .map((e) => e.imageUrl ?? '')
                                                .where((u) => u.isNotEmpty)
                                                .toList());

                                        return Padding(
                                          padding: EdgeInsets.only(
                                            top: responsive.getValue(
                                                mobile: 6.h,
                                                tablet: 8.h,
                                                desktop: 10.h),
                                            bottom: responsive.getValue(
                                                mobile: 16.h,
                                                tablet: 20.h,
                                                desktop: 24.h),
                                          ),
                                          child: Column(
                                            children: [
                                              // Header
                                              Padding(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal:
                                                      responsive.getValue(
                                                          mobile: 0.w,
                                                          tablet: 0.w,
                                                          desktop: 0.w),
                                                ),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Text(
                                                      "All cars Product",
                                                      style: FontFamilies
                                                          .poppinsExtraBold
                                                          .copyWith(
                                                        fontSize:
                                                            responsive.getValue(
                                                                mobile: 18.sp,
                                                                tablet: 20.sp,
                                                                desktop: 22.sp),
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        height: 25.26 / 18,
                                                        letterSpacing: 0,
                                                        color: Colors.black,
                                                      ),
                                                    ),
                                                    GestureDetector(
                                                      onTap: () {
                                                        Get.toNamed(
                                                          RouterConts.listcar,
                                                          parameters: {
                                                            'id': '3'
                                                          },
                                                        );
                                                      },
                                                      child: Text(
                                                        "View All",
                                                        style: FontFamilies
                                                            .poppinsExtraBold
                                                            .copyWith(
                                                          fontSize: responsive
                                                              .getValue(
                                                                  mobile: 16.sp,
                                                                  tablet: 17.sp,
                                                                  desktop:
                                                                      18.sp),
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          height: 25.26 / 18,
                                                          letterSpacing: 0,
                                                          color: Colors.black,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),

                                              SizedBox(
                                                  height: responsive.getValue(
                                                      mobile: 25.h,
                                                      tablet: 28.h,
                                                      desktop: 32.h)),

                                              // Cars Grid
                                              GridView.builder(
                                                shrinkWrap: true,
                                                physics:
                                                    const NeverScrollableScrollPhysics(),
                                                padding: EdgeInsets.symmetric(
                                                  vertical: responsive.getValue(
                                                      mobile: 10.h,
                                                      tablet: 12.h,
                                                      desktop: 14.h),
                                                ),
                                                gridDelegate:
                                                    SliverGridDelegateWithFixedCrossAxisCount(
                                                  crossAxisCount:
                                                      responsive.getValue(
                                                          mobile: 2,
                                                          tablet: 3,
                                                          desktop: 4),
                                                  crossAxisSpacing:
                                                      responsive.getValue(
                                                          mobile: 20.w,
                                                          tablet: 22.w,
                                                          desktop: 24.w),
                                                  mainAxisSpacing:
                                                      responsive.getValue(
                                                          mobile: 10.h,
                                                          tablet: 12.h,
                                                          desktop: 14.h),
                                                  childAspectRatio:
                                                      responsive.getValue(
                                                          mobile: 0.65,
                                                          tablet: 0.72,
                                                          desktop: 0.76),
                                                  mainAxisExtent:
                                                      responsive.getValue(
                                                          mobile: 232.h,
                                                          tablet: 252.h,
                                                          desktop: 272.h),
                                                ),
                                                itemCount:
                                                    carfreshRecommendation
                                                                .length >
                                                            4
                                                        ? 4
                                                        : carfreshRecommendation
                                                            .length,
                                                itemBuilder: (context, index) {
                                                  final item =
                                                      carfreshRecommendation[
                                                          index];

                                                  return GestureDetector(
                                                    onTap: () {
                                                      Get.toNamed(
                                                        RouterConts.cardestails,
                                                        arguments: {
                                                          'actionslug':
                                                              item.actionSlug ??
                                                                  '',
                                                          'formtype': 'gcar',
                                                          'mobile':
                                                              item.mobileNumber ??
                                                                  '',
                                                        },
                                                      );
                                                    },
                                                    child: Container(
                                                      decoration: BoxDecoration(
                                                        color: Colors.white,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(
                                                          responsive.getValue(
                                                              mobile: 11.r,
                                                              tablet: 13.r,
                                                              desktop: 15.r),
                                                        ),
                                                        border: Border.all(
                                                          color: const Color(
                                                              0xFFE8E8E8),
                                                          width: responsive
                                                              .getValue(
                                                                  mobile: 1.w,
                                                                  tablet: 1.2.w,
                                                                  desktop:
                                                                      1.5.w),
                                                        ),
                                                        boxShadow: [
                                                          BoxShadow(
                                                            color: Colors.black
                                                                .withOpacity(0.06),
                                                            offset: Offset(
                                                                0,
                                                                responsive.getValue(
                                                                    mobile: 2.h,
                                                                    tablet:
                                                                        2.5.h,
                                                                    desktop:
                                                                        3.h)),
                                                            blurRadius:
                                                                responsive
                                                                    .getValue(
                                                                        mobile:
                                                                            6.r,
                                                                        tablet:
                                                                            7.r,
                                                                        desktop:
                                                                            8.r),
                                                          ),
                                                        ],
                                                      ),
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          // Car Image
                                                          ClipRRect(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .only(
                                                              topLeft: Radius
                                                                  .circular(
                                                                responsive.getValue(
                                                                    mobile:
                                                                        11.r,
                                                                    tablet:
                                                                        13.r,
                                                                    desktop:
                                                                        15.r),
                                                              ),
                                                              topRight: Radius
                                                                  .circular(
                                                                responsive.getValue(
                                                                    mobile:
                                                                        11.r,
                                                                    tablet:
                                                                        13.r,
                                                                    desktop:
                                                                        15.r),
                                                              ),
                                                            ),
                                                            child: Container(
                                                              width: double
                                                                  .infinity,
                                                              height: responsive
                                                                  .getValue(
                                                                      mobile:
                                                                          115.h,
                                                                      tablet:
                                                                          125.h,
                                                                      desktop:
                                                                          135.h),
                                                              color: Colors
                                                                  .grey[200],
                                                              child: item.imageUrl !=
                                                                          null &&
                                                                      item.imageUrl!
                                                                          .isNotEmpty
                                                                  ? FastCachedImage(
                                                                      imageUrl:
                                                                          item.imageUrl!,
                                                                      width: double
                                                                          .infinity,
                                                                      height: double
                                                                          .infinity,
                                                                      fit: BoxFit
                                                                          .cover,
                                                                      cacheWidth: 380,
                                                                      errorWidget: Center(
                                                                        child:
                                                                            Icon(
                                                                          Icons.broken_image,
                                                                          size: responsive.getValue(
                                                                              mobile: 40,
                                                                              tablet: 45,
                                                                              desktop: 50),
                                                                          color:
                                                                              Colors.grey,
                                                                        ),
                                                                      ),
                                                                    )
                                                                  : Center(
                                                                      child:
                                                                          Icon(
                                                                        Icons
                                                                            .broken_image,
                                                                        size: responsive.getValue(
                                                                            mobile:
                                                                                40,
                                                                            tablet:
                                                                                45,
                                                                            desktop:
                                                                                50),
                                                                        color: Colors
                                                                            .grey,
                                                                      ),
                                                                    ),
                                                            ),
                                                          ),

                                                          // Car Details
                                                          Expanded(
                                                            child: Padding(
                                                              padding:
                                                                  EdgeInsets
                                                                      .all(
                                                                responsive.getValue(
                                                                    mobile:
                                                                        10.w,
                                                                    tablet:
                                                                        12.w,
                                                                    desktop:
                                                                        14.w),
                                                              ),
                                                              child: Column(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .spaceBetween,
                                                                children: [
                                                                  Column(
                                                                    crossAxisAlignment:
                                                                        CrossAxisAlignment
                                                                            .start,
                                                                    mainAxisSize:
                                                                        MainAxisSize
                                                                            .min,
                                                                    children: [
                                                                      // Title
                                                                      Text(
                                                                        item.title.toString(),
                                                                        style: FontFamilies.poppinsBold.copyWith(
                                                                          fontSize: responsive.getValue(
                                                                              mobile: 14.sp,
                                                                              tablet: 15.sp,
                                                                              desktop: 16.sp),
                                                                          color: Colors.black,
                                                                        ),
                                                                        maxLines: 1,
                                                                        overflow: TextOverflow.ellipsis,
                                                                      ),
                                                                      SizedBox(
                                                                          height: responsive.getValue(
                                                                              mobile: 3.h,
                                                                              tablet: 4.h,
                                                                              desktop: 5.h)),
                                                                      // Description (2 lines)
                                                                      Text(
                                                                        item.description.trim().isNotEmpty
                                                                            ? item.description.trim()
                                                                            : [item.brand, item.model, item.district]
                                                                                .where((s) => s != null && s.isNotEmpty)
                                                                                .join(' • '),
                                                                        maxLines: 2,
                                                                        overflow: TextOverflow.ellipsis,
                                                                        style: FontFamilies.poppinsRegular.copyWith(
                                                                          fontSize: responsive.getValue(
                                                                              mobile: 12.sp,
                                                                              tablet: 13.sp,
                                                                              desktop: 14.sp),
                                                                          color: AppColors.gray,
                                                                          height: 1.25,
                                                                        ),
                                                                      ),
                                                                      if ([item.district, item.city]
                                                                              .where((s) => s != null && s.toString().trim().isNotEmpty)
                                                                              .isNotEmpty) ...[
                                                                        SizedBox(
                                                                            height: responsive.getValue(
                                                                                mobile: 2.h,
                                                                                tablet: 3.h,
                                                                                desktop: 4.h)),
                                                                        Row(
                                                                          children: [
                                                                            Icon(
                                                                              Icons.location_on,
                                                                              size: responsive.getValue(
                                                                                  mobile: 13.r,
                                                                                  tablet: 14.r,
                                                                                  desktop: 15.r),
                                                                              color: Colors.red,
                                                                            ),
                                                                            SizedBox(width: 2.w),
                                                                            Flexible(
                                                                              child: Text(
                                                                                [item.district, item.city]
                                                                                    .where((s) => s != null && s.toString().trim().isNotEmpty)
                                                                                    .join(', '),
                                                                                maxLines: 1,
                                                                                overflow: TextOverflow.ellipsis,
                                                                                style: FontFamilies.poppinsRegular.copyWith(
                                                                                  fontSize: responsive.getValue(
                                                                                      mobile: 11.sp,
                                                                                      tablet: 12.sp,
                                                                                      desktop: 13.sp),
                                                                                  color: AppColors.gray,
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ],
                                                                    ],
                                                                  ),
                                                                  Text(
                                                                    formatToLakhs(item.amount),
                                                                    style: FontFamilies.poppinsSemiBold.copyWith(
                                                                      fontSize: responsive.getValue(
                                                                          mobile: 15.sp,
                                                                          tablet: 16.sp,
                                                                          desktop: 17.sp),
                                                                      color: Colors.black,
                                                                    ),
                                                                    overflow: TextOverflow.ellipsis,
                                                                    maxLines: 1,
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                      loading: () => const ProductListSkeleton(itemCount: 3, padding: EdgeInsets.symmetric(horizontal: 16)),
                                      error: (error, _) => SizedBox(
                                        height: responsive.getValue(
                                            mobile: 450.h,
                                            tablet: 500.h,
                                            desktop: 550.h),
                                        child: Center(
                                          child: Padding(
                                            padding: EdgeInsets.all(
                                                responsive.getValue(
                                                    mobile: 40,
                                                    tablet: 45,
                                                    desktop: 50)),
                                            child: Text(
                                              'Error: $error',
                                              style: TextStyle(
                                                fontSize: responsive.getValue(
                                                    mobile: 14.sp,
                                                    tablet: 15.sp,
                                                    desktop: 16.sp),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            );
                          },
                        ),

                          if (selectedtab == 3) ...[
                            Consumer(
                              builder: (context, ref, _) {
                                final bikeFreshAsync =
                                    ref.watch(bikefreshProvider(0));
                                final bikeAsync =
                                    ref.watch(bikemostorrecentProvider);
                                final responsive = ResponsiveUtils(context);

                                final freshBikes =
                                    bikeFreshAsync.asData?.value ?? [];
                                final recentBikes =
                                    bikeAsync.asData?.value ?? [];

                                final displayFreshBikes = _searchKeyword.isEmpty
                                    ? freshBikes
                                    : freshBikes.where((item) {
                                        final b = (item.brand ?? '').toLowerCase();
                                        final m = (item.model ?? '').toLowerCase();
                                        final c = (item.city ?? item.district ?? '').toLowerCase();
                                        return b.contains(_searchKeyword) ||
                                            m.contains(_searchKeyword) ||
                                            c.contains(_searchKeyword);
                                      }).toList();

                                final displayRecentBikes = _searchKeyword.isEmpty
                                    ? recentBikes
                                    : recentBikes.where((item) {
                                        final b = (item.brand ?? '').toLowerCase();
                                        final m = (item.model ?? '').toLowerCase();
                                        final c = (item.city ?? item.district ?? '').toLowerCase();
                                        return b.contains(_searchKeyword) ||
                                            m.contains(_searchKeyword) ||
                                            c.contains(_searchKeyword);
                                      }).toList();

                                final freshDone = !bikeFreshAsync.isLoading;
                                final recentDone = !bikeAsync.isLoading;
                                if (freshDone &&
                                    recentDone &&
                                    displayFreshBikes.isEmpty &&
                                    displayRecentBikes.isEmpty) {
                                  return _buildNoProductsAvailable(
                                    categoryName: "Bikes",
                                    searchKeyword: _searchKeyword,
                                  );
                                }

                                return Column(
                                  mainAxisSize: MainAxisSize
                                      .min, // Prevents infinite height issue
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Consumer(
                                      builder: (context, ref, _) {
                                    final bikeFreshAsync =
                                        ref.watch(bikefreshProvider(0));
                                    final responsive = ResponsiveUtils(context);

                                    return bikeFreshAsync.when(
                                      data: (bikefreshRecommendation) {
                                        if (bikefreshRecommendation.isNotEmpty) {
                                          FastCachedImage.precacheAll(
                                              bikefreshRecommendation
                                                  .map((e) => e.imageUrl ?? '')
                                                  .where((u) => u.isNotEmpty)
                                                  .toList());
                                        }
                                        final displayBikes = _searchKeyword.isEmpty
                                            ? bikefreshRecommendation
                                            : bikefreshRecommendation.where((item) {
                                                final b = (item.brand ?? '').toLowerCase();
                                                final m = (item.model ?? '').toLowerCase();
                                                final c = (item.city ?? item.district ?? '').toLowerCase();
                                                return b.contains(_searchKeyword) ||
                                                    m.contains(_searchKeyword) ||
                                                    c.contains(_searchKeyword);
                                              }).toList();

                                        if (displayBikes.isEmpty) {
                                          return const SizedBox();
                                        }

                                        return Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            // Header
                                            Padding(
                                              padding: EdgeInsets.symmetric(
                                                vertical: responsive.getValue(
                                                    mobile: 10.h,
                                                    tablet: 12.h,
                                                    desktop: 14.h),
                                                horizontal: responsive.getValue(
                                                    mobile: 16.w,
                                                    tablet: 20.w,
                                                    desktop: 24.w),
                                              ),
                                              child: Text(
                                                "Fresh recommendation",
                                                style: FontFamilies
                                                    .poppinsExtraBold
                                                    .copyWith(
                                                  fontSize: responsive.getValue(
                                                      mobile: 18.sp,
                                                      tablet: 20.sp,
                                                      desktop: 22.sp),
                                                  fontWeight: FontWeight.w600,
                                                  height: 25.26 / 18,
                                                  letterSpacing: 0,
                                                  color: Colors.black,
                                                ),
                                                textAlign: TextAlign.start,
                                              ),
                                            ),

                                            // Horizontal Scrollable Bikes
                                            SizedBox(
                                              height: responsive.getValue(
                                                  mobile: 236.h,
                                                  tablet: 256.h,
                                                  desktop: 276.h),
                                              child: ListView.builder(
                                                clipBehavior: Clip.none,
                                                scrollDirection:
                                                    Axis.horizontal,
                                                padding: EdgeInsets.symmetric(
                                                  horizontal:
                                                      responsive.getValue(
                                                          mobile: 16.w,
                                                          tablet: 20.w,
                                                          desktop: 24.w),
                                                  vertical:
                                                      responsive.getValue(
                                                          mobile: 8.h,
                                                          tablet: 8.h,
                                                          desktop: 8.h),
                                                ),
                                                itemCount:
                                                    displayBikes
                                                        .length,
                                                itemBuilder: (context, index) {
                                                  final bike =
                                                      displayBikes[
                                                          index];

                                                  return Container(
                                                    width: responsive.cardWidth(
                                                      mobilePercent: 45,
                                                      tabletPercent: 35,
                                                      desktopPercent: 28,
                                                    ),
                                                    height: responsive.getValue(
                                                      mobile: 220.h,
                                                      tablet: 240.h,
                                                      desktop: 260.h,
                                                    ),
                                                    margin: EdgeInsets.only(
                                                      right:
                                                          responsive.getValue(
                                                              mobile: 15.w,
                                                              tablet: 18.w,
                                                              desktop: 20.w),
                                                      top:
                                                          responsive.getValue(
                                                              mobile: 2.h,
                                                              tablet: 2.h,
                                                              desktop: 2.h),
                                                      bottom:
                                                          responsive.getValue(
                                                              mobile: 6.h,
                                                              tablet: 6.h,
                                                              desktop: 6.h),
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: Colors.white,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        responsive.borderRadius(
                                                            mobile: 11,
                                                            tablet: 13,
                                                            desktop: 15),
                                                      ),
                                                      border: Border.all(
                                                        color: const Color(
                                                            0xFFE8E8E8),
                                                        width:
                                                            responsive.getValue(
                                                                mobile: 1,
                                                                tablet: 1.2,
                                                                desktop: 1.5),
                                                      ),
                                                      boxShadow: [
                                                        BoxShadow(
                                                          color: Colors.black
                                                              .withOpacity(0.08),
                                                          blurRadius: responsive
                                                              .getValue(
                                                                  mobile: 8,
                                                                  tablet: 9,
                                                                  desktop: 10),
                                                          spreadRadius: 0,
                                                          offset: Offset(
                                                            0,
                                                            responsive.getValue(
                                                                mobile: 3,
                                                                tablet: 3.5,
                                                                desktop: 4),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    child: GestureDetector(
                                                      onTap: () {
                                                        Get.toNamed(
                                                          RouterConts.bikedestails,
                                                          arguments: {
                                                            'actionslug':
                                                                bike.actionSlug ??
                                                                    '',
                                                            'formtype': 'gbike',
                                                            'mobile':
                                                                bike.mobileNumber ??
                                                                    '',
                                                          },
                                                          preventDuplicates: false,
                                                        );
                                                      },
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          // Bike Image
                                                          ClipRRect(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .only(
                                                              topLeft: Radius
                                                                  .circular(
                                                                responsive
                                                                    .borderRadius(
                                                                        mobile:
                                                                            11,
                                                                        tablet:
                                                                            13,
                                                                        desktop:
                                                                            15),
                                                              ),
                                                              topRight: Radius
                                                                  .circular(
                                                                responsive
                                                                    .borderRadius(
                                                                        mobile:
                                                                            11,
                                                                        tablet:
                                                                            13,
                                                                        desktop:
                                                                            15),
                                                              ),
                                                            ),
                                                            child: Container(
                                                              width: double
                                                                  .infinity,
                                                              height: responsive
                                                                  .getValue(
                                                                      mobile:
                                                                          115.h,
                                                                      tablet:
                                                                          125.h,
                                                                      desktop:
                                                                          135.h),
                                                              color: Colors
                                                                  .grey[200],
                                                              child: bike
                                                                      .imageUrl
                                                                      .isNotEmpty
                                                                  ? FastCachedImage(
                                                                      imageUrl:
                                                                          bike.imageUrl,
                                                                      width: double
                                                                          .infinity,
                                                                      height: double
                                                                          .infinity,
                                                                      fit: BoxFit
                                                                          .cover,
                                                                      cacheWidth: 380,
                                                                      errorWidget: Center(
                                                                        child:
                                                                            Icon(
                                                                          Icons.broken_image,
                                                                          size: responsive.getValue(
                                                                              mobile: 40,
                                                                              tablet: 45,
                                                                              desktop: 50),
                                                                          color:
                                                                              Colors.grey,
                                                                        ),
                                                                      ),
                                                                    )
                                                                  : Center(
                                                                      child:
                                                                          Icon(
                                                                        Icons
                                                                            .image_not_supported,
                                                                        size: responsive.getValue(
                                                                            mobile:
                                                                                40,
                                                                            tablet:
                                                                                45,
                                                                            desktop:
                                                                                50),
                                                                        color: Colors
                                                                            .grey,
                                                                      ),
                                                                    ),
                                                            ),
                                                          ),

                                                          // Bike Details
                                                          Expanded(
                                                            child: Padding(
                                                              padding:
                                                                  EdgeInsets
                                                                      .all(
                                                                responsive.getValue(
                                                                    mobile:
                                                                        10.w,
                                                                    tablet:
                                                                        12.w,
                                                                    desktop:
                                                                        14.w),
                                                              ),
                                                              child: Column(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .spaceBetween,
                                                                children: [
                                                                  Column(
                                                                    crossAxisAlignment:
                                                                        CrossAxisAlignment
                                                                            .start,
                                                                    mainAxisSize:
                                                                        MainAxisSize
                                                                            .min,
                                                                    children: [
                                                                      // Bike Title
                                                                      Text(
                                                                        bike.title,
                                                                        style: FontFamilies.poppinsBold.copyWith(
                                                                          fontSize: responsive.getValue(
                                                                            mobile: 14.sp,
                                                                            tablet: 15.sp,
                                                                            desktop: 16.sp,
                                                                          ),
                                                                          color: Colors.black,
                                                                        ),
                                                                        maxLines: 1,
                                                                        overflow: TextOverflow.ellipsis,
                                                                      ),
                                                                      SizedBox(
                                                                        height: responsive.getValue(
                                                                          mobile: 3.h,
                                                                          tablet: 4.h,
                                                                          desktop: 5.h,
                                                                        ),
                                                                      ),
                                                                      // Description (2 lines)
                                                                      Text(
                                                                        bike.description.trim().isNotEmpty
                                                                            ? bike.description.trim()
                                                                            : [bike.brand, bike.model, bike.engineCc]
                                                                                .where((s) => s.isNotEmpty)
                                                                                .join(' • '),
                                                                        maxLines: 2,
                                                                        overflow: TextOverflow.ellipsis,
                                                                        style: FontFamilies.poppinsRegular.copyWith(
                                                                          fontSize: responsive.getValue(
                                                                            mobile: 12.sp,
                                                                            tablet: 13.sp,
                                                                            desktop: 14.sp,
                                                                          ),
                                                                          color: AppColors.gray,
                                                                          height: 1.25,
                                                                        ),
                                                                      ),
                                                                      if ([bike.district, bike.city]
                                                                              .where((s) => s != null && s.toString().trim().isNotEmpty)
                                                                              .isNotEmpty) ...[
                                                                        SizedBox(
                                                                            height: responsive.getValue(
                                                                                mobile: 2.h,
                                                                                tablet: 3.h,
                                                                                desktop: 4.h)),
                                                                        Row(
                                                                          children: [
                                                                            Icon(
                                                                              Icons.location_on,
                                                                              size: responsive.getValue(
                                                                                  mobile: 13.r,
                                                                                  tablet: 14.r,
                                                                                  desktop: 15.r),
                                                                              color: Colors.red,
                                                                            ),
                                                                            SizedBox(width: 2.w),
                                                                            Flexible(
                                                                              child: Text(
                                                                                [bike.district, bike.city]
                                                                                    .where((s) => s != null && s.toString().trim().isNotEmpty)
                                                                                    .join(', '),
                                                                                maxLines: 1,
                                                                                overflow: TextOverflow.ellipsis,
                                                                                style: FontFamilies.poppinsRegular.copyWith(
                                                                                  fontSize: responsive.getValue(
                                                                                      mobile: 11.sp,
                                                                                      tablet: 12.sp,
                                                                                      desktop: 13.sp),
                                                                                  color: AppColors.gray,
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ],
                                                                    ],
                                                                  ),
                                                                  // Price Row
                                                                  Text(
                                                                    formatToLakhs(bike.price),
                                                                    style: FontFamilies.poppinsSemiBold.copyWith(
                                                                      fontSize: responsive.getValue(
                                                                        mobile: 14.sp,
                                                                        tablet: 15.sp,
                                                                        desktop: 16.sp,
                                                                      ),
                                                                      color: Colors.black,
                                                                    ),
                                                                    overflow: TextOverflow.ellipsis,
                                                                    maxLines: 1,
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),

                                            SizedBox(
                                                height: responsive.getValue(
                                              mobile: 8.h,
                                              tablet: 10.h,
                                              desktop: 12.h,
                                            )),
                                          ],
                                        );
                                      },
                                      loading: () => const ProductHorizontalListSkeleton(height: 250),
                                      error: (error, _) => Container(
                                        height: responsive.getValue(
                                            mobile: 260.h,
                                            tablet: 280.h,
                                            desktop: 300.h),
                                        padding: EdgeInsets.symmetric(
                                          horizontal: responsive.getValue(
                                              mobile: 16.w,
                                              tablet: 20.w,
                                              desktop: 24.w),
                                        ),
                                        child: Center(
                                          child: Text(
                                            error.toString(),
                                            style: TextStyle(
                                              fontSize: responsive.getValue(
                                                  mobile: 14.sp,
                                                  tablet: 15.sp,
                                                  desktop: 16.sp),
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                Consumer(
                                  builder: (context, ref, _) {
                                    final bikeAsync =
                                        ref.watch(bikemostorrecentProvider);

                                    return bikeAsync.when(
                                      data: (bikemostRecommendation) {
                                        if (bikemostRecommendation.isEmpty) {
                                          return const SizedBox();
                                        }
                                        FastCachedImage.precacheAll(
                                            bikemostRecommendation
                                                .map((e) => e.imageUrl ?? '')
                                                .where((u) => u.isNotEmpty)
                                                .toList());

                                        return Padding(
                                          padding: EdgeInsets.only(
                                            top: responsive.getValue(
                                                mobile: 6.h,
                                                tablet: 8.h,
                                                desktop: 10.h),
                                            bottom: responsive.getValue(
                                                mobile: 16.h,
                                                tablet: 20.h,
                                                desktop: 24.h),
                                          ),
                                          child: Column(
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    "All Bike Product",
                                                    style: FontFamilies
                                                        .poppinsExtraBold
                                                        .copyWith(
                                                      fontSize: 18.sp,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      height: 25.26 / 18,
                                                      letterSpacing: 0,
                                                      color: Colors.black,
                                                    ),
                                                  ),
                                                  GestureDetector(
                                                    onTap: () {
                                                      Get.toNamed(
                                                        RouterConts.listbike,
                                                        parameters: {
                                                          'id':
                                                              '4', // pass the value as string
                                                        },
                                                      );
                                                    },
                                                    child: Text(
                                                      "view All",
                                                      style: FontFamilies
                                                          .poppinsExtraBold
                                                          .copyWith(
                                                        fontSize: 16.sp,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        height: 25.26 / 18,
                                                        letterSpacing: 0,
                                                        color: Colors.black,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              SizedBox(height: 25.h),
                                              LayoutBuilder(
                                                builder:
                                                    (context, constraints) {
                                                  return GridView.builder(
                                                    shrinkWrap: true,
                                                    physics:
                                                        const NeverScrollableScrollPhysics(),
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                            vertical: responsive.getValue(
                                                                mobile: 10.h,
                                                                tablet: 12.h,
                                                                desktop: 14.h)),
                                                    gridDelegate:
                                                        SliverGridDelegateWithFixedCrossAxisCount(
                                                      crossAxisCount: responsive.getValue(
                                                          mobile: 2,
                                                          tablet: 3,
                                                          desktop: 4),
                                                      crossAxisSpacing: responsive.getValue(
                                                          mobile: 20.w,
                                                          tablet: 22.w,
                                                          desktop: 24.w),
                                                      mainAxisSpacing: responsive.getValue(
                                                          mobile: 10.h,
                                                          tablet: 12.h,
                                                          desktop: 14.h),
                                                      childAspectRatio: responsive.getValue(
                                                          mobile: 0.65,
                                                          tablet: 0.72,
                                                          desktop: 0.76),
                                                      mainAxisExtent: responsive.getValue(
                                                          mobile: 232.h,
                                                          tablet: 252.h,
                                                          desktop: 272.h),
                                                    ),
                                                    itemCount:
                                                        bikemostRecommendation
                                                                    .length >
                                                                4
                                                            ? 4
                                                            : bikemostRecommendation
                                                                .length,
                                                    itemBuilder:
                                                        (context, index) {
                                                      var item =
                                                          bikemostRecommendation[
                                                              index];

                                                      // ✅ Direct string, no .where() needed
                                                      final imageUrl = item
                                                              .imageUrl
                                                              .isNotEmpty
                                                          ? item.imageUrl
                                                          : '';

                                                      return GestureDetector(
                                                        onTap: () {
                                                          Get.toNamed(
                                                            RouterConts
                                                                .bikedestails,
                                                            arguments: {
                                                              'actionslug':
                                                                  item.actionSlug ??
                                                                      '',
                                                              'formtype':
                                                                  'gbike',
                                                              'mobile':
                                                                  item.mobileNumber ??
                                                                      '',
                                                            },
                                                            preventDuplicates: false,
                                                          );
                                                        },
                                                        child: Container(
                                                          decoration:
                                                              BoxDecoration(
                                                            color: Colors.white,
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        responsive.getValue(
                                                                            mobile: 11.r,
                                                                            tablet: 13.r,
                                                                            desktop: 15.r)),
                                                            border: Border.all(
                                                              color: const Color(
                                                                  0xFFE8E8E8),
                                                              width: responsive.getValue(
                                                                  mobile: 1.w,
                                                                  tablet: 1.2.w,
                                                                  desktop: 1.5.w),
                                                            ),
                                                            boxShadow: [
                                                              BoxShadow(
                                                                color: Colors.black
                                                                    .withOpacity(0.06),
                                                                offset: Offset(
                                                                    0,
                                                                    responsive.getValue(
                                                                        mobile: 2.h,
                                                                        tablet: 2.5.h,
                                                                        desktop: 3.h)),
                                                                blurRadius:
                                                                    responsive
                                                                        .getValue(
                                                                            mobile: 6.r,
                                                                            tablet: 7.r,
                                                                            desktop: 8.r),
                                                              ),
                                                            ],
                                                          ),
                                                          child: Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              // ✅ Bike image
                                                              ClipRRect(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .only(
                                                                    topLeft: Radius
                                                                        .circular(
                                                                            responsive.getValue(
                                                                                mobile: 11.r,
                                                                                tablet: 13.r,
                                                                                desktop: 15.r)),
                                                                    topRight: Radius
                                                                        .circular(
                                                                            responsive.getValue(
                                                                                mobile: 11.r,
                                                                                tablet: 13.r,
                                                                                desktop: 15.r)),
                                                                  ),
                                                                  child: FastCachedImage(
                                                                    imageUrl:
                                                                        imageUrl,
                                                                    width: double
                                                                        .infinity,
                                                                    height: responsive.getValue(
                                                                        mobile: 115.h,
                                                                        tablet: 125.h,
                                                                        desktop: 135.h),
                                                                    fit: BoxFit
                                                                        .cover,
                                                                    cacheWidth: 380,
                                                                    errorWidget:
                                                                        Container(
                                                                      width: double
                                                                          .infinity,
                                                                      height: responsive.getValue(
                                                                          mobile: 115.h,
                                                                          tablet: 125.h,
                                                                          desktop: 135.h),
                                                                      color: Colors
                                                                          .grey[200],
                                                                      child:
                                                                          Icon(
                                                                        Icons
                                                                            .image_not_supported,
                                                                        size: responsive.getValue(
                                                                            mobile: 40,
                                                                            tablet: 45,
                                                                            desktop: 50),
                                                                        color:
                                                                            Colors.grey,
                                                                      ),
                                                                    ),
                                                                  )),

                                                              // ✅ Info section
                                                              Expanded(
                                                                child: Padding(
                                                                  padding:
                                                                      EdgeInsets
                                                                          .all(responsive.getValue(
                                                                              mobile: 10.w,
                                                                              tablet: 12.w,
                                                                              desktop: 14.w)),
                                                                  child: Column(
                                                                    crossAxisAlignment:
                                                                        CrossAxisAlignment
                                                                            .start,
                                                                    mainAxisAlignment:
                                                                        MainAxisAlignment
                                                                            .spaceBetween,
                                                                    children: [
                                                                      Column(
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment
                                                                                .start,
                                                                        mainAxisSize:
                                                                            MainAxisSize
                                                                                .min,
                                                                        children: [
                                                                          Text(
                                                                            item.title,
                                                                            style: FontFamilies.poppinsBold.copyWith(
                                                                              fontSize: responsive.getValue(
                                                                                  mobile: 14.sp,
                                                                                  tablet: 15.sp,
                                                                                  desktop: 16.sp),
                                                                              color: Colors.black,
                                                                            ),
                                                                            maxLines: 1,
                                                                            overflow: TextOverflow.ellipsis,
                                                                          ),
                                                                          SizedBox(height: responsive.getValue(
                                                                              mobile: 3.h,
                                                                              tablet: 4.h,
                                                                              desktop: 5.h)),
                                                                          // Description (2 lines)
                                                                          Text(
                                                                            item.description.trim().isNotEmpty
                                                                                ? item.description.trim()
                                                                                : [item.brand, item.model, item.district]
                                                                                    .where((s) => s != null && s.isNotEmpty)
                                                                                    .join(' • '),
                                                                            maxLines: 2,
                                                                            overflow: TextOverflow.ellipsis,
                                                                            style: FontFamilies.poppinsRegular.copyWith(
                                                                              fontSize: responsive.getValue(
                                                                                  mobile: 12.sp,
                                                                                  tablet: 13.sp,
                                                                                  desktop: 14.sp),
                                                                              color: AppColors.gray,
                                                                              height: 1.25,
                                                                            ),
                                                                          ),
                                                                          if ([item.district, item.city]
                                                                                  .where((s) => s != null && s.toString().trim().isNotEmpty)
                                                                                  .isNotEmpty) ...[
                                                                            SizedBox(
                                                                                height: responsive.getValue(
                                                                                    mobile: 2.h,
                                                                                    tablet: 3.h,
                                                                                    desktop: 4.h)),
                                                                            Row(
                                                                              children: [
                                                                                Icon(
                                                                                  Icons.location_on,
                                                                                  size: responsive.getValue(
                                                                                      mobile: 13.r,
                                                                                      tablet: 14.r,
                                                                                      desktop: 15.r),
                                                                                  color: Colors.red,
                                                                                ),
                                                                                SizedBox(width: 2.w),
                                                                                Flexible(
                                                                                  child: Text(
                                                                                    [item.district, item.city]
                                                                                        .where((s) => s != null && s.toString().trim().isNotEmpty)
                                                                                        .join(', '),
                                                                                    maxLines: 1,
                                                                                    overflow: TextOverflow.ellipsis,
                                                                                    style: FontFamilies.poppinsRegular.copyWith(
                                                                                      fontSize: responsive.getValue(
                                                                                          mobile: 11.sp,
                                                                                          tablet: 12.sp,
                                                                                          desktop: 13.sp),
                                                                                      color: AppColors.gray,
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ],
                                                                        ],
                                                                      ),
                                                                      Text(
                                                                        formatToLakhs(item.price),
                                                                        overflow: TextOverflow.ellipsis,
                                                                        maxLines: 1,
                                                                        style: FontFamilies.poppinsSemiBold.copyWith(
                                                                          fontSize: responsive.getValue(
                                                                              mobile: 15.sp,
                                                                              tablet: 16.sp,
                                                                              desktop: 17.sp),
                                                                          color: Colors.black,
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
                                                    },
                                                  );
                                                },
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                      loading: () => const ProductListSkeleton(itemCount: 3, padding: EdgeInsets.symmetric(horizontal: 16)),
                                      error: (error, _) => SizedBox(
                                          height: responsive.getValue(
                                              mobile: 250.h,
                                              tablet: 280.h,
                                              desktop: 300.h),
                                          child: Center(
                                              child: Text('Error: $error'))),
                                    );
                                  },
                                ),
                              ],
                            );
                          },
                        ),
                        SizedBox(height: 25.h),
                      ],
                        ],
                      ),
                    ),
                    SizedBox(height: 80.h),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  ),
);
  }

  Widget _buildNoProductsAvailable({String? categoryName, String? searchKeyword}) {
    final hasSearch = searchKeyword != null && searchKeyword.trim().isNotEmpty;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 40.h, horizontal: 24.w),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 68.r,
              height: 68.r,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
              ),
              child: Icon(
                hasSearch ? Icons.search_off_rounded : Icons.inventory_2_outlined,
                size: 34.r,
                color: const Color(0xFF94A3B8),
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              hasSearch ? "No Products Found" : "No Products Available",
              style: FontFamilies.poppinsSemiBold.copyWith(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1E293B),
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              hasSearch
                  ? "No products match '$searchKeyword'"
                  : (categoryName != null
                      ? "No products available in $categoryName at the moment."
                      : "No products available in this category."),
              textAlign: TextAlign.center,
              style: FontFamilies.poppinsRegular.copyWith(
                fontSize: 13.sp,
                color: const Color(0xFF64748B),
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickCategoryChip({
    required String icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF02487C) : Colors.white,
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF02487C)
                : const Color(0xFFE2E8F0),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? const Color(0xFF02487C).withOpacity(0.2)
                  : Colors.black.withOpacity(0.04),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              icon,
              width: 18.r,
              height: 18.r,
              fit: BoxFit.contain,
            ),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String formatToLakhs(dynamic amount) {
    return formatIndianCurrency(amount);
  }

  String formatIndianCurrency(dynamic amountVal) {
    if (amountVal == null) {
      return '₹0';
    }
    final amountStr = amountVal.toString().trim();
    if (amountStr.isEmpty) {
      return '₹0';
    }

    // Remove commas from API string like "500,000.00"
    final cleaned = amountStr.replaceAll(',', '');

    final amount = double.tryParse(cleaned);
    if (amount == null) {
      return '₹0';
    }

    final format =
        NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    return format.format(amount);
  }

  /// Combines and interleaves products from all 4 categories (Properties, Cars,
  /// Electronics, Bikes) so every category is represented in the home grid.
  List<_HomeCategoryProduct> _combineAllCategoryProducts({
    required List<MostRecentData> properties,
    required List<CarDatarecent> cars,
    required List<ElectronicsDatamost> electronics,
    required List<BikeMostData> bikes,
  }) {
    final propItems = properties.map((p) {
      final loc = [p.district, p.city]
          .where((s) => s.trim().isNotEmpty)
          .join(', ');
      final sub = p.description.trim().isNotEmpty
          ? p.description.trim()
          : (loc.isNotEmpty ? loc : p.subcategory);
      return _HomeCategoryProduct(
        title: p.propertyName.isNotEmpty ? p.propertyName : 'Property',
        subtitle: sub,
        location: loc,
        price: p.amount,
        imageUrl: p.imageUrl ?? '',
        categoryLabel: 'Property',
        route: RouterConts.propertydescripiton,
        actionSlug: p.actionSlug,
        formtype: 'properties',
        mobile: p.mobileNumber,
      );
    }).toList();

    final carItems = cars.map((c) {
      final brandModel = [c.brand, c.model]
          .where((s) => s != null && s.trim().isNotEmpty)
          .join(' ');
      final title = c.title.trim().isNotEmpty
          ? c.title.trim()
          : (brandModel.isNotEmpty ? brandModel : 'Car');
      final loc = [c.district, c.city]
          .where((s) => s.trim().isNotEmpty)
          .join(', ');
      final sub = c.description.trim().isNotEmpty
          ? c.description.trim()
          : [c.year, c.subcategory].where((s) => s.trim().isNotEmpty).join(' • ');
      return _HomeCategoryProduct(
        title: title,
        subtitle: sub,
        location: loc,
        price: c.amount,
        imageUrl: c.imageUrl,
        categoryLabel: 'Car',
        route: RouterConts.cardestails,
        actionSlug: c.actionSlug,
        formtype: 'gcar',
        mobile: c.mobileNumber,
      );
    }).toList();

    final elecItems = electronics.map((e) {
      final title = e.title.trim().isNotEmpty
          ? e.title.trim()
          : (e.brand.trim().isNotEmpty ? e.brand.trim() : 'Electronics');
      final loc = [e.district, e.city]
          .where((s) => s.trim().isNotEmpty)
          .join(', ');
      final sub = e.description.trim().isNotEmpty
          ? e.description.trim()
          : [e.brand, e.subcategory].where((s) => s.trim().isNotEmpty).join(' • ');
      return _HomeCategoryProduct(
        title: title,
        subtitle: sub,
        location: loc,
        price: e.price,
        imageUrl: e.imageUrl,
        categoryLabel: 'Electronics',
        route: RouterConts.electroicsdestails,
        actionSlug: e.actionSlug,
        formtype: 'gelectronics',
        mobile: e.mobileNumber,
      );
    }).toList();

    final bikeItems = bikes.map((b) {
      final brandModel = [b.brand, b.model]
          .where((s) => s != null && s.trim().isNotEmpty)
          .join(' ');
      final title = b.title.trim().isNotEmpty
          ? b.title.trim()
          : (brandModel.isNotEmpty ? brandModel : 'Bike');
      final loc = [b.district, b.city]
          .where((s) => s != null && s.trim().isNotEmpty)
          .join(', ');
      final sub = b.description.trim().isNotEmpty
          ? b.description.trim()
          : [b.year, b.subcategory]
              .where((s) => s != null && s.trim().isNotEmpty)
              .join(' • ');
      return _HomeCategoryProduct(
        title: title,
        subtitle: sub,
        location: loc,
        price: b.price,
        imageUrl: b.imageUrl,
        categoryLabel: 'Bike',
        route: RouterConts.bikedestails,
        actionSlug: b.actionSlug ?? '',
        formtype: 'gbike',
        mobile: b.mobileNumber,
      );
    }).toList();

    final lists = [propItems, carItems, elecItems, bikeItems];
    final combined = <_HomeCategoryProduct>[];
    final maxLen = lists.fold<int>(0, (m, l) => l.length > m ? l.length : m);
    for (int i = 0; i < maxLen; i++) {
      for (final list in lists) {
        if (i < list.length) {
          combined.add(list[i]);
        }
      }
    }
    return combined;
  }
}

class _HomeCategoryProduct {
  final String title;
  final String subtitle;
  final String location;
  final dynamic price;
  final String imageUrl;
  final String categoryLabel;
  final String route;
  final String actionSlug;
  final String formtype;
  final String mobile;

  const _HomeCategoryProduct({
    required this.title,
    required this.subtitle,
    required this.location,
    required this.price,
    required this.imageUrl,
    required this.categoryLabel,
    required this.route,
    required this.actionSlug,
    required this.formtype,
    required this.mobile,
  });
}

