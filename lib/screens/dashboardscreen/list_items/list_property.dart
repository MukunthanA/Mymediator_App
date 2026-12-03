import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_place/google_place.dart';
import 'package:intl/intl.dart';
import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/app_assets.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/comman_headers.dart';
import 'package:mymediator/conts/comman_location.dart';
import 'package:mymediator/conts/fonts_family.dart';
import 'package:mymediator/conts/page_nation.dart';
import 'package:mymediator/providers/api_controller.dart';
import 'package:mymediator/providers/drop_down_api/drop_down_api_controller.dart';

import 'package:mymediator/models/property_service_model.dart';
import 'package:mymediator/widgets/fast_cached_image.dart';
import 'package:mymediator/conts/shimmer.dart';
import 'package:mymediator/widgets/ads_widgets.dart';

class ListPropertyScreen extends ConsumerStatefulWidget {
  const ListPropertyScreen({super.key});

  @override
  ConsumerState<ListPropertyScreen> createState() => _ListPropertyScreenState();
}

class _ListPropertyScreenState extends ConsumerState<ListPropertyScreen> {
  int selectedCategory = 0;
  final PropertyServiceController propertyController = Get.put(
    PropertyServiceController(),
  );
  final ScrollController _scrollController = ScrollController();
  final _addressController = TextEditingController();
  final addressError = ValueNotifier<String?>(null);
  final List<AutocompletePrediction> _predictions = [];
  List<AdItem> _highlightedAds = [];

  late GooglePlace googlePlace;
  @override
  void initState() {
    super.initState();
    googlePlace = GooglePlace("AIzaSyDpAwWixX0RpZRLKOibcQmEVS65XVVM_mY");
    _scrollController.addListener(_scrollListener);
    _loadHighlightedAds();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = Get.arguments as Map<String, dynamic>?;
      final subId =
          args?['subcategory_id'] ?? Get.parameters['subcategory_id'];
      if (subId != null && subId.toString() != "0") {
        final filters =
            Map<String, String>.from(propertyController.currentFilters);
        filters['subcategory_id'] = subId.toString();
        _persistentPropertyFilters['subcategory_id'] = {'selected': subId};
        propertyController.applyFilters(filters);
      } else {
        _persistentPropertyFilters['subcategory_id']?.clear();
        final filters =
            Map<String, String>.from(propertyController.currentFilters);
        filters.remove('subcategory_id');
        propertyController.applyFilters(filters);
      }
    });
  }

  Future<void> _loadHighlightedAds() async {
    final ads = await AdService.fetchAds(category: 'property');
    if (mounted) {
      setState(() => _highlightedAds = ads);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      propertyController.fetchMoreProperties();
    }
  }

  final List<String> filters = [
    "By Property Type",
    "By Bedrooms",
    "By Price Per SQ. FT",
    "By Furnishing",
    "By Bathroom",
    "Building Directions",
    "By Construction Status",
    "By Super Buildup Area",
    "By maintenance",
  ];

  // Define filterOptions as a class property
  final List<List<String>?> filterOptions = [
    ["Apartment", "Villa", "Independent House", "Farm House"],
    ["1 BHK", "2 BHK", "3 BHK", "4+ BHK"],
    null,
    null,
    ["1 Bathroom", "2 Bathrooms", "3+ Bathrooms"],
    null,
    null,
    ["Below 1000 SQFT", "1000 - 2000 SQFT", "Above 2000 SQFT"],
    null,
  ];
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
              Icons.home_work_rounded,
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
                  "Properties for Sale & Rent",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  "Discover apartments, houses, plots & commercial spaces",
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
    final screenWidth = MediaQuery.of(context).size.width;
    final isLargeScreen = screenWidth > 400;
    final profileAsync = ref.watch(profileProvider);
    final propertySubcategories = ref.watch(propertySubDropdownProvider);

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          context.push(RouterConts.home);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: CustomScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Full-width edge-to-edge CommonHeader
              SliverToBoxAdapter(
                child: profileAsync.when(
                  loading: () => CommonHeader(
                    userName: "User",
                    profileImage: null,
                    onLocationTap: _openLocationPopup,
                  ),
                  error: (err, stack) => CommonHeader(
                    userName: "User",
                    profileImage: null,
                    onLocationTap: _openLocationPopup,
                  ),
                  data: (profile) => CommonHeader(
                    userName: profile.name,
                    profileImage:
                        profile.imageUrl.isEmpty ? null : profile.imageUrl,
                    onLocationTap: _openLocationPopup,
                  ),
                ),
              ),

              // Header section with search and filters
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 12.h),
                      _buildBanner(),
                      SizedBox(height: 16.h),
                      Row(
                        children: [
                          Expanded(
                            child: SearchAnchor(
                              builder: (context, controller) {
                                return Container(
                                  height: isLargeScreen ? 58.h : 48.h,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12.r),
                                    border: Border.all(
                                      color: const Color(0xFFE2E8F0),
                                      width: 1.2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.04),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                                        child: Icon(
                                          Icons.search_rounded,
                                          size: 22.r,
                                          color: const Color(0xFF02487C),
                                        ),
                                      ),
                                      Expanded(
                                        child: TextField(
                                          controller: controller,
                                          onChanged: (value) {
                                            propertyController.search(value);
                                          },
                                          onSubmitted: (value) {
                                            propertyController.search(value);
                                          },
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 13.sp,
                                            fontWeight: FontWeight.w500,
                                            color: const Color(0xFF0F172A),
                                          ),
                                          decoration: InputDecoration(
                                            isDense: true,
                                            border: InputBorder.none,
                                            hintText: "Search properties, locations...",
                                            hintStyle: TextStyle(
                                              fontFamily: 'Poppins',
                                              fontSize: 12.5.sp,
                                              color: const Color(0xFF94A3B8),
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                        ),
                                      ),
                                      ValueListenableBuilder<TextEditingValue>(
                                        valueListenable: controller,
                                        builder: (context, value, _) {
                                          if (value.text.isEmpty) return const SizedBox.shrink();
                                          return GestureDetector(
                                            onTap: () {
                                              controller.clear();
                                              propertyController.search('');
                                            },
                                            child: Padding(
                                              padding: EdgeInsets.symmetric(horizontal: 10.w),
                                              child: Icon(
                                                Icons.close_rounded,
                                                size: 18.r,
                                                color: const Color(0xFF94A3B8),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                );
                              },
                              suggestionsBuilder: (context, controller) {
                                return [];
                              },
                            ),
                          ),
                          SizedBox(width: 10.w),
                          GestureDetector(
                            onTap: () => showFilterBottomSheet(context),
                            child: Container(
                              height: isLargeScreen ? 58.h : 48.h,
                              width: isLargeScreen ? 58.w : 48.w,
                              decoration: BoxDecoration(
                                color: const Color(0xFF02487C),
                                borderRadius: BorderRadius.circular(12.r),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF02487C).withOpacity(0.28),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                clipBehavior: Clip.none,
                                children: [
                                  Icon(
                                    Icons.tune_rounded,
                                    size: 22.r,
                                    color: Colors.white,
                                  ),
                                  if (_activeFiltersCount > 0)
                                    Positioned(
                                      top: -3,
                                      right: -3,
                                      child: Container(
                                        padding: EdgeInsets.all(4.r),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEF4444),
                                          shape: BoxShape.circle,
                                          border: Border.all(color: Colors.white, width: 1.5),
                                        ),
                                        constraints: BoxConstraints(
                                          minWidth: 18.r,
                                          minHeight: 18.r,
                                        ),
                                        child: Center(
                                          child: Text(
                                            '$_activeFiltersCount',
                                            style: TextStyle(
                                              fontFamily: 'Poppins',
                                              color: Colors.white,
                                              fontSize: 9.sp,
                                              fontWeight: FontWeight.bold,
                                              height: 1,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 25.h),

                      /// Dynamic category filter
                      propertySubcategories.when(
                        data: (list) {
                          final allCategories = [
                            {"id": 0, "name": "All"},
                            ...list.map((e) => {"id": e.id, "name": e.name}),
                          ];

                          return SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: allCategories.asMap().entries.map((
                                entry,
                              ) {
                                final index = entry.key;
                                final category = entry.value;
                                final selectedSubMap =
                                    _persistentPropertyFilters['subcategory_id'];
                                final isSelected = (selectedSubMap == null ||
                                        selectedSubMap.isEmpty)
                                    ? (index == 0)
                                    : (selectedSubMap
                                            .containsValue(category['id']) ||
                                        selectedSubMap.containsKey(
                                            category['name'].toString()));

                                return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      selectedCategory = index;
                                      if (index == 0) {
                                        _persistentPropertyFilters[
                                                'subcategory_id']
                                            ?.clear();
                                      } else {
                                        _persistentPropertyFilters[
                                            'subcategory_id'] = {
                                          category['name'].toString():
                                              category['id'],
                                        };
                                      }
                                    });
                                    final filters = Map<String, String>.from(
                                        propertyController.currentFilters);
                                    if (index == 0) {
                                      filters.remove('subcategory_id');
                                    } else {
                                      filters['subcategory_id'] =
                                          category['id'].toString();
                                    }
                                    propertyController.applyFilters(filters);
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    padding: EdgeInsets.symmetric(
                                      vertical: 4.h,
                                      horizontal: 20.w,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.primary
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(19),
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.primary
                                            : AppColors.gray,
                                      ),
                                    ),
                                    child: Text(
                                      category["name"].toString(),
                                      style: TextStyle(
                                        color: isSelected
                                            ? Colors.white
                                            : AppColors.black,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          );
                        },
                        loading: () => SizedBox(
                          height: 40.h,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: 4,
                            itemBuilder: (context, i) => Padding(
                              padding: EdgeInsets.only(right: 8.w),
                              child: ShimmerContainer(
                                width: 80.w,
                                height: 35.h,
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                            ),
                          ),
                        ),
                        error: (err, _) =>
                            Center(child: Text('Error loading categories')),
                      ),
                      SizedBox(height: 20.h),
                    ],
                  ),
                ),
              ),

              // Property list section
              Obx(() {
                if (propertyController.isLoading.value &&
                    propertyController.propertyList.isEmpty) {
                  return SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 250.w,
                        mainAxisSpacing: 14.h,
                        crossAxisSpacing: 14.w,
                        mainAxisExtent: 220.h,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => const PropertyItemSkeleton(),
                        childCount: 6,
                      ),
                    ),
                  );
                }

                if (propertyController.propertyList.isEmpty) {
                  return const SliverFillRemaining(
                    child: Center(child: Text('No properties found')),
                  );
                }

                double screenWidth = MediaQuery.of(context).size.width;
                int crossAxisCount = screenWidth > 600
                    ? 2
                    : 2; // Switch to grid for wide screens

                return SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    sliver: crossAxisCount == 1
                        ? SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                if (index >=
                                    propertyController.propertyList.length) {
                                  return const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 4.0),
                                    child: PropertyItemSkeleton(),
                                  );
                                }

                                final property =
                                    propertyController.propertyList[index];
                                final adsToShow = adsForProductIndex(
                                    _highlightedAds,
                                    index,
                                    propertyController.propertyList.length);
                                return Column(
                                  children: [
                                    PropertyItemWidget(property: property),
                                    if (adsToShow.isNotEmpty)
                                      AdsBannerList(ads: adsToShow),
                                  ],
                                );
                              },
                              childCount:
                                  propertyController.propertyList.length +
                                      (propertyController.isMoreLoading.value
                                          ? 1
                                          : 0),
                            ),
                          )
                        : SliverMainAxisGroup(
                            slivers: [
                              for (int start = 0;
                                  start < propertyController.propertyList.length;
                                  start += 10) ...[
                                SliverGrid(
                                  gridDelegate:
                                      SliverGridDelegateWithMaxCrossAxisExtent(
                                    maxCrossAxisExtent: 250.w,
                                    mainAxisSpacing: 14.h,
                                    crossAxisSpacing: 14.w,
                                    mainAxisExtent: 220.h,
                                  ),
                                  delegate: SliverChildBuilderDelegate(
                                    (context, offset) {
                                      final property = propertyController
                                          .propertyList[start + offset];
                                      return PropertyItemWidget(
                                          property: property);
                                    },
                                    childCount: (start + 10 <=
                                            propertyController
                                                .propertyList.length)
                                        ? 10
                                        : propertyController
                                                .propertyList.length -
                                            start,
                                  ),
                                ),
                                if (_highlightedAds.isNotEmpty) ...[
                                  if (start + 10 <=
                                          propertyController
                                              .propertyList.length &&
                                      _highlightedAds
                                          .skip((start ~/ 10) * 2)
                                          .take(2)
                                          .isNotEmpty)
                                    SliverToBoxAdapter(
                                      child: AdsBannerList(
                                          ads: _highlightedAds
                                              .skip((start ~/ 10) * 2)
                                              .take(2)
                                              .toList()),
                                    )
                                  else if (start + 10 <
                                      propertyController.propertyList.length)
                                    SliverToBoxAdapter(
                                      child: SizedBox(height: 14.h),
                                    ),
                                  if (start + 10 >=
                                          propertyController
                                              .propertyList.length &&
                                      _highlightedAds
                                          .skip((propertyController
                                                      .propertyList.length ~/
                                                  10) *
                                              2)
                                          .isNotEmpty)
                                    SliverToBoxAdapter(
                                      child: AdsBannerList(
                                          ads: _highlightedAds
                                              .skip((propertyController
                                                          .propertyList
                                                          .length ~/
                                                      10) *
                                                  2)
                                              .toList()),
                                    ),
                                ] else if (start + 10 <
                                    propertyController.propertyList.length)
                                  SliverToBoxAdapter(
                                    child: SizedBox(height: 14.h),
                                  ),
                              ],
                              if (propertyController.isMoreLoading.value) ...[
                                SliverToBoxAdapter(
                                  child: SizedBox(height: 14.h),
                                ),
                                SliverGrid(
                                  gridDelegate:
                                      SliverGridDelegateWithMaxCrossAxisExtent(
                                    maxCrossAxisExtent: 250.w,
                                    mainAxisSpacing: 14.h,
                                    crossAxisSpacing: 14.w,
                                    mainAxisExtent: 220.h,
                                  ),
                                  delegate: SliverChildBuilderDelegate(
                                    (context, index) =>
                                        const PropertyItemSkeleton(),
                                    childCount: 2,
                                  ),
                                ),
                              ],
                            ],
                          ));
              }),
              SliverToBoxAdapter(
                child: SizedBox(height: 130.h),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Persistent filters grouped by query parameter key
  Map<String, Map<String, dynamic>> _persistentPropertyFilters = {
    'subcategory_id': {},
    'bhk_id': {},
    'price_range': {},
    'furnished_id': {},
    'bathroom_min': {},
    'building_direction_id': {},
    'construction_status_id': {},
    'maintenance_id': {},
  };
  RangeValues _persistentSuperBuildupRange = const RangeValues(0, 1000000);

  int get _activeFiltersCount {
    int count = 0;
    _persistentPropertyFilters.forEach((key, value) {
      if (value.isNotEmpty) {
        count += value.length;
      }
    });
    if (_persistentSuperBuildupRange.start > 0 ||
        _persistentSuperBuildupRange.end < 1000000) {
      count += 1;
    }
    return count;
  }

  String _getFilterKey(int index) {
    switch (index) {
      case 0:
        return 'subcategory_id';
      case 1:
        return 'bhk_id';
      case 2:
        return 'price_range';
      case 3:
        return 'furnished_id';
      case 4:
        return 'bathroom_min';
      case 5:
        return 'building_direction_id';
      case 6:
        return 'construction_status_id';
      case 8:
        return 'maintenance_id';
      default:
        return '';
    }
  }

  void showFilterBottomSheet(BuildContext context) {
    int selectedIndex = 0;
    String searchQuery = "";
    final TextEditingController searchController = TextEditingController();

    // Deep copy persistent filters to avoid mutating them if user dismisses
    Map<String, Map<String, dynamic>> selectedFilters = {
      for (var entry in _persistentPropertyFilters.entries)
        entry.key: Map<String, dynamic>.from(entry.value),
    };
    RangeValues superBuildupRange = _persistentSuperBuildupRange;

    final List<String> filters = [
      "Property Type",
      "Bedrooms",
      "Price / SQFT",
      "Furnishing",
      "Bathroom",
      "Building Facing",
      "Construction Status",
      "Super Buildup Area",
      "Maintenance",
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 20,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: StatefulBuilder(
              builder: (context, setModalState) {
                return Consumer(
                  builder: (context, ref, _) {
                    final constructionStatusData =
                        ref.watch(constructionStatusProvider);
                    final furnishedData = ref.watch(furnishedProvider);
                    final buildingDirectiondata =
                        ref.watch(buildingDirectionProvider);
                    final bedroomsdata = ref.watch(bedroomsProvider);
                    final maintancedata = ref.watch(maintenanceProvider);
                    final pricedata = ref.watch(priceProvider);
                    final bathroomdata = ref.watch(bathroomProvider);
                    final propertySubDropdownData =
                        ref.watch(propertySubDropdownProvider);

                    int totalSelectedCount = 0;
                    selectedFilters.forEach((key, map) {
                      totalSelectedCount += map.length;
                    });
                    if (superBuildupRange.start > 0 ||
                        superBuildupRange.end < 1000000) {
                      totalSelectedCount += 1;
                    }

                    int getCategoryCount(int index) {
                      if (index == 7) {
                        return (superBuildupRange.start > 0 ||
                                superBuildupRange.end < 1000000)
                            ? 1
                            : 0;
                      }
                      final key = _getFilterKey(index);
                      return selectedFilters[key]?.length ?? 0;
                    }

                    List<_FilterOptionItem> allOptions = [];
                    bool isLoading = false;
                    String? infoMessage;

                    if (selectedIndex == 0) {
                      isLoading = propertySubDropdownData.isLoading;
                      propertySubDropdownData.when(
                        data: (list) {
                          allOptions = list
                              .map((e) => _FilterOptionItem(
                                  id: e.id,
                                  label: (e.name ?? '').toString()))
                              .toList();
                          if (allOptions.isEmpty) {
                            infoMessage = "No property types available";
                          }
                        },
                        loading: () {},
                        error: (err, _) =>
                            infoMessage = "Error loading property types",
                      );
                    } else if (selectedIndex == 1) {
                      isLoading = bedroomsdata.isLoading;
                      bedroomsdata.when(
                        data: (list) {
                          allOptions = list
                              .map((e) => _FilterOptionItem(
                                  id: e.value,
                                  label: (e.label ?? '').toString()))
                              .toList();
                          if (allOptions.isEmpty) {
                            infoMessage = "No bedroom options available";
                          }
                        },
                        loading: () {},
                        error: (err, _) =>
                            infoMessage = "Error loading bedrooms",
                      );
                    } else if (selectedIndex == 2) {
                      isLoading = pricedata.isLoading;
                      pricedata.when(
                        data: (list) {
                          allOptions = list
                              .map((e) => _FilterOptionItem(
                                  id: e.value,
                                  label: (e.label ?? '').toString()))
                              .toList();
                          if (allOptions.isEmpty) {
                            infoMessage = "No price options available";
                          }
                        },
                        loading: () {},
                        error: (err, _) =>
                            infoMessage = "Error loading prices",
                      );
                    } else if (selectedIndex == 3) {
                      isLoading = furnishedData.isLoading;
                      furnishedData.when(
                        data: (list) {
                          allOptions = list
                              .map((e) => _FilterOptionItem(
                                  id: e.id,
                                  label: (e.name ?? '').toString()))
                              .toList();
                          if (allOptions.isEmpty) {
                            infoMessage = "No furnishing options available";
                          }
                        },
                        loading: () {},
                        error: (err, _) =>
                            infoMessage = "Error loading furnishing options",
                      );
                    } else if (selectedIndex == 4) {
                      isLoading = bathroomdata.isLoading;
                      bathroomdata.when(
                        data: (list) {
                          allOptions = list
                              .map((e) => _FilterOptionItem(
                                  id: e.value,
                                  label: (e.label ?? '').toString()))
                              .toList();
                          if (allOptions.isEmpty) {
                            infoMessage = "No bathroom options available";
                          }
                        },
                        loading: () {},
                        error: (err, _) =>
                            infoMessage = "Error loading bathrooms",
                      );
                    } else if (selectedIndex == 5) {
                      isLoading = buildingDirectiondata.isLoading;
                      buildingDirectiondata.when(
                        data: (list) {
                          allOptions = list
                              .map((e) => _FilterOptionItem(
                                  id: e.id,
                                  label: (e.name ?? '').toString()))
                              .toList();
                          if (allOptions.isEmpty) {
                            infoMessage = "No building directions available";
                          }
                        },
                        loading: () {},
                        error: (err, _) =>
                            infoMessage = "Error loading directions",
                      );
                    } else if (selectedIndex == 6) {
                      isLoading = constructionStatusData.isLoading;
                      constructionStatusData.when(
                        data: (list) {
                          allOptions = list
                              .map((e) => _FilterOptionItem(
                                  id: e.id,
                                  label: (e.name ?? '').toString()))
                              .toList();
                          if (allOptions.isEmpty) {
                            infoMessage = "No construction statuses available";
                          }
                        },
                        loading: () {},
                        error: (err, _) =>
                            infoMessage = "Error loading construction statuses",
                      );
                    } else if (selectedIndex == 8) {
                      isLoading = maintancedata.isLoading;
                      maintancedata.when(
                        data: (list) {
                          allOptions = list
                              .map((e) => _FilterOptionItem(
                                  id: e.id,
                                  label: (e.name ?? '').toString()))
                              .toList();
                          if (allOptions.isEmpty) {
                            infoMessage = "No maintenance options available";
                          }
                        },
                        loading: () {},
                        error: (err, _) =>
                            infoMessage = "Error loading maintenance options",
                      );
                    }

                    final displayedOptions = searchQuery.trim().isEmpty
                        ? allOptions
                        : allOptions
                            .where((opt) => opt.label
                                .toLowerCase()
                                .contains(searchQuery.trim().toLowerCase()))
                            .toList();

                    bool isOptionSelected(String label) {
                      final currentKey = _getFilterKey(selectedIndex);
                      return selectedFilters[currentKey]?.containsKey(label) ??
                          false;
                    }

                    void toggleOption(_FilterOptionItem item) {
                      setModalState(() {
                        final currentKey = _getFilterKey(selectedIndex);
                        if (currentKey.isEmpty) return;
                        selectedFilters[currentKey] ??= {};
                        if (selectedFilters[currentKey]!
                            .containsKey(item.label)) {
                          selectedFilters[currentKey]!.remove(item.label);
                        } else {
                          selectedFilters[currentKey]![item.label] = item.id;
                        }
                      });
                    }

                    return Column(
                      children: [
                        // Drag Handle
                        Center(
                          child: Container(
                            margin: EdgeInsets.only(top: 10.h, bottom: 6.h),
                            width: 44.w,
                            height: 4.5.h,
                            decoration: BoxDecoration(
                              color: const Color(0xFFCBD5E1),
                              borderRadius: BorderRadius.circular(3.r),
                            ),
                          ),
                        ),

                        // Header Bar
                        Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 16.w, vertical: 8.h),
                          child: Row(
                            children: [
                              Text(
                                "Filter Properties",
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w700,
                                  fontSize: 17.sp,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              if (totalSelectedCount > 0) ...[
                                SizedBox(width: 8.w),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 8.w, vertical: 2.h),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEFF6FF),
                                    borderRadius: BorderRadius.circular(12.r),
                                    border: Border.all(
                                        color: const Color(0xFFBFDBFE)),
                                  ),
                                  child: Text(
                                    "$totalSelectedCount active",
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontWeight: FontWeight.w600,
                                      fontSize: 11.sp,
                                      color: const Color(0xFF02487C),
                                    ),
                                  ),
                                ),
                              ],
                              const Spacer(),
                              if (totalSelectedCount > 0)
                                TextButton(
                                  onPressed: () {
                                    setModalState(() {
                                      selectedFilters.clear();
                                      for (var key in [
                                        'subcategory_id',
                                        'bhk_id',
                                        'price_range',
                                        'furnished_id',
                                        'bathroom_min',
                                        'building_direction_id',
                                        'construction_status_id',
                                        'maintenance_id',
                                      ]) {
                                        selectedFilters[key] = {};
                                      }
                                      superBuildupRange =
                                          const RangeValues(0, 1000000);
                                    });
                                  },
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 8.w, vertical: 4.h),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(
                                    "Reset All",
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13.sp,
                                      color: Colors.red.shade600,
                                    ),
                                  ),
                                ),
                              SizedBox(width: 4.w),
                              GestureDetector(
                                onTap: () =>
                                    Navigator.pop(bottomSheetContext),
                                child: Container(
                                  padding: EdgeInsets.all(6.r),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFF1F5F9),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.close_rounded,
                                    size: 18.r,
                                    color: const Color(0xFF64748B),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Divider(
                            height: 1,
                            thickness: 1,
                            color: Color(0xFFE2E8F0)),

                        // Body Row: Left Categories + Right Options
                        Expanded(
                          child: Row(
                            children: [
                              // Left panel (Categories)
                              Container(
                                width: 130.w,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFF8FAFC),
                                  border: Border(
                                    right: BorderSide(
                                        color: Color(0xFFE2E8F0), width: 1),
                                  ),
                                ),
                                child: ListView.builder(
                                  padding: EdgeInsets.symmetric(vertical: 6.h),
                                  itemCount: filters.length,
                                  itemBuilder: (context, index) {
                                    final isCurrentTab =
                                        selectedIndex == index;
                                    final count = getCategoryCount(index);
                                    return GestureDetector(
                                      onTap: () {
                                        setModalState(() {
                                          selectedIndex = index;
                                          searchQuery = "";
                                          searchController.clear();
                                        });
                                      },
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 160),
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 10.w, vertical: 12.h),
                                        decoration: BoxDecoration(
                                          color: isCurrentTab
                                              ? Colors.white
                                              : Colors.transparent,
                                          border: Border(
                                            left: BorderSide(
                                              color: isCurrentTab
                                                  ? const Color(0xFF02487C)
                                                  : Colors.transparent,
                                              width: 3.5.w,
                                            ),
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              filters[index],
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontFamily: 'Poppins',
                                                fontWeight: isCurrentTab
                                                    ? FontWeight.w700
                                                    : FontWeight.w500,
                                                fontSize: 12.sp,
                                                color: isCurrentTab
                                                    ? const Color(0xFF02487C)
                                                    : const Color(0xFF64748B),
                                              ),
                                            ),
                                            if (count > 0) ...[
                                              SizedBox(height: 3.h),
                                              Container(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 6.w,
                                                    vertical: 1.h),
                                                decoration: BoxDecoration(
                                                  color: isCurrentTab
                                                      ? const Color(0xFF02487C)
                                                      : const Color(0xFF94A3B8),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          10.r),
                                                ),
                                                child: Text(
                                                  index == 7
                                                      ? "Active"
                                                      : "$count selected",
                                                  style: TextStyle(
                                                    fontFamily: 'Poppins',
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 9.sp,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),

                              // Right panel (Options)
                              Expanded(
                                child: Container(
                                  color: Colors.white,
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 14.w, vertical: 10.h),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Right subheader
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            filters[selectedIndex],
                                            style: TextStyle(
                                              fontFamily: 'Poppins',
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13.5.sp,
                                              color: const Color(0xFF0F172A),
                                            ),
                                          ),
                                          if (selectedIndex != 7 &&
                                              displayedOptions.isNotEmpty)
                                            Text(
                                              "${displayedOptions.length} items",
                                              style: TextStyle(
                                                fontFamily: 'Poppins',
                                                fontWeight: FontWeight.w500,
                                                fontSize: 11.sp,
                                                color: const Color(0xFF94A3B8),
                                              ),
                                            ),
                                        ],
                                      ),
                                      SizedBox(height: 8.h),

                                      // Super Buildup Area Slider (Index 7)
                                      if (selectedIndex == 7) ...[
                                        Expanded(
                                          child: SingleChildScrollView(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                SizedBox(height: 12.h),
                                                Container(
                                                  padding:
                                                      EdgeInsets.all(14.r),
                                                  decoration: BoxDecoration(
                                                    color:
                                                        const Color(0xFFF8FAFC),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12.r),
                                                    border: Border.all(
                                                        color: const Color(
                                                            0xFFE2E8F0)),
                                                  ),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        "Selected Range",
                                                        style: TextStyle(
                                                          fontFamily: 'Poppins',
                                                          fontSize: 11.sp,
                                                          color: const Color(
                                                              0xFF64748B),
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                      SizedBox(height: 4.h),
                                                      Text(
                                                        "${formatArea(superBuildupRange.start)} - ${formatArea(superBuildupRange.end)} SQFT",
                                                        style: TextStyle(
                                                          fontFamily: 'Poppins',
                                                          fontSize: 15.sp,
                                                          color: const Color(
                                                              0xFF02487C),
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                SizedBox(height: 24.h),
                                                RangeSlider(
                                                  values: superBuildupRange,
                                                  min: 0,
                                                  max: 1000000,
                                                  divisions: 100,
                                                  activeColor:
                                                      const Color(0xFF02487C),
                                                  inactiveColor:
                                                      const Color(0xFFCBD5E1),
                                                  labels: RangeLabels(
                                                    '${(superBuildupRange.start / 1000).toStringAsFixed(1)}K SQFT',
                                                    '${(superBuildupRange.end / 1000).toStringAsFixed(1)}K SQFT',
                                                  ),
                                                  onChanged:
                                                      (RangeValues values) {
                                                    setModalState(() {
                                                      superBuildupRange =
                                                          values;
                                                    });
                                                  },
                                                ),
                                                SizedBox(height: 12.h),
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Text(
                                                      'Min: ${formatArea(superBuildupRange.start)} SQFT',
                                                      style: TextStyle(
                                                        fontFamily: 'Poppins',
                                                        fontSize: 11.5.sp,
                                                        color: const Color(
                                                            0xFF64748B),
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                    Text(
                                                      'Max: ${formatArea(superBuildupRange.end)} SQFT',
                                                      style: TextStyle(
                                                        fontFamily: 'Poppins',
                                                        fontSize: 11.5.sp,
                                                        color: const Color(
                                                            0xFF64748B),
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                if (superBuildupRange.start >
                                                        0 ||
                                                    superBuildupRange.end <
                                                        1000000) ...[
                                                  SizedBox(height: 20.h),
                                                  Center(
                                                    child: OutlinedButton(
                                                      onPressed: () {
                                                        setModalState(() {
                                                          superBuildupRange =
                                                              const RangeValues(
                                                                  0, 1000000);
                                                        });
                                                      },
                                                      style: OutlinedButton
                                                          .styleFrom(
                                                        side: const BorderSide(
                                                            color: Color(
                                                                0xFFCBD5E1)),
                                                        shape:
                                                            RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      8.r),
                                                        ),
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                                horizontal:
                                                                    16.w,
                                                                vertical: 6.h),
                                                      ),
                                                      child: Text(
                                                        "Reset Area",
                                                        style: TextStyle(
                                                          fontFamily: 'Poppins',
                                                          fontSize: 12.sp,
                                                          color: Colors
                                                              .red.shade600,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                        ),
                                      ] else ...[
                                        // Search Bar for options
                                        if (allOptions.length > 5) ...[
                                          Container(
                                            height: 38.h,
                                            margin:
                                                EdgeInsets.only(bottom: 8.h),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF1F5F9),
                                              borderRadius:
                                                  BorderRadius.circular(8.r),
                                              border: Border.all(
                                                  color:
                                                      const Color(0xFFE2E8F0)),
                                            ),
                                            child: TextField(
                                              controller: searchController,
                                              onChanged: (val) {
                                                setModalState(() {
                                                  searchQuery = val;
                                                });
                                              },
                                              style: TextStyle(
                                                fontFamily: 'Poppins',
                                                fontSize: 12.sp,
                                                color: const Color(0xFF1E293B),
                                              ),
                                              decoration: InputDecoration(
                                                contentPadding:
                                                    EdgeInsets.symmetric(
                                                        horizontal: 8.w,
                                                        vertical: 8.h),
                                                isDense: true,
                                                border: InputBorder.none,
                                                hintText:
                                                    "Search ${filters[selectedIndex].toLowerCase()}...",
                                                hintStyle: TextStyle(
                                                  fontFamily: 'Poppins',
                                                  fontSize: 11.5.sp,
                                                  color:
                                                      const Color(0xFF94A3B8),
                                                ),
                                                prefixIcon: Icon(
                                                  Icons.search_rounded,
                                                  size: 18.r,
                                                  color:
                                                      const Color(0xFF94A3B8),
                                                ),
                                                prefixIconConstraints:
                                                    BoxConstraints(
                                                        minWidth: 32.w),
                                                suffixIcon: searchQuery
                                                        .isNotEmpty
                                                    ? GestureDetector(
                                                        onTap: () {
                                                          setModalState(() {
                                                            searchQuery = "";
                                                            searchController
                                                                .clear();
                                                          });
                                                        },
                                                        child: Icon(
                                                          Icons.close_rounded,
                                                          size: 16.r,
                                                          color: const Color(
                                                              0xFF94A3B8),
                                                        ),
                                                      )
                                                    : null,
                                                suffixIconConstraints:
                                                    BoxConstraints(
                                                        minWidth: 28.w),
                                              ),
                                            ),
                                          ),
                                        ],

                                        // Options List
                                        Expanded(
                                          child: isLoading
                                              ? ListView.builder(
                                                  itemCount: 6,
                                                  itemBuilder: (context, _) =>
                                                      Padding(
                                                    padding: EdgeInsets.only(
                                                        bottom: 8.h),
                                                    child: ShimmerContainer(
                                                      height: 42.h,
                                                      width: double.infinity,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8.r),
                                                    ),
                                                  ),
                                                )
                                              : infoMessage != null
                                                  ? Center(
                                                      child: Padding(
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                                horizontal:
                                                                    16.w),
                                                        child: Column(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          children: [
                                                            Icon(
                                                              Icons
                                                                  .home_work_outlined,
                                                              size: 36.r,
                                                              color:
                                                                  const Color(
                                                                      0xFF94A3B8),
                                                            ),
                                                            SizedBox(
                                                                height: 8.h),
                                                            Text(
                                                              infoMessage!,
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              style: TextStyle(
                                                                fontFamily:
                                                                    'Poppins',
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                                fontSize:
                                                                    12.sp,
                                                                color: const Color(
                                                                    0xFF64748B),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    )
                                                  : displayedOptions.isEmpty
                                                      ? Center(
                                                          child: Text(
                                                            searchQuery
                                                                    .isNotEmpty
                                                                ? "No results matching \"$searchQuery\""
                                                                : "No options available",
                                                            textAlign: TextAlign
                                                                .center,
                                                            style: TextStyle(
                                                              fontFamily:
                                                                  'Poppins',
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                              fontSize: 12.sp,
                                                              color:
                                                                  const Color(
                                                                      0xFF94A3B8),
                                                            ),
                                                          ),
                                                        )
                                                      : ListView.separated(
                                                          itemCount:
                                                              displayedOptions
                                                                  .length,
                                                          separatorBuilder:
                                                              (_, __) =>
                                                                  SizedBox(
                                                                      height:
                                                                          7.h),
                                                          itemBuilder:
                                                              (context, optIdx) {
                                                            final item =
                                                                displayedOptions[
                                                                    optIdx];
                                                            final isSelected =
                                                                isOptionSelected(
                                                                    item.label);

                                                            return InkWell(
                                                              onTap: () =>
                                                                  toggleOption(
                                                                      item),
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          8.r),
                                                              child:
                                                                  AnimatedContainer(
                                                                duration: const Duration(
                                                                    milliseconds:
                                                                        150),
                                                                padding:
                                                                    EdgeInsets
                                                                        .symmetric(
                                                                  horizontal:
                                                                      10.w,
                                                                  vertical:
                                                                      10.h,
                                                                ),
                                                                decoration:
                                                                    BoxDecoration(
                                                                  color: isSelected
                                                                      ? const Color(
                                                                          0xFFEFF6FF)
                                                                      : const Color(
                                                                          0xFFFAFAFA),
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              8.r),
                                                                  border:
                                                                      Border.all(
                                                                    color: isSelected
                                                                        ? const Color(
                                                                            0xFF02487C)
                                                                        : const Color(
                                                                            0xFFE2E8F0),
                                                                    width:
                                                                        isSelected
                                                                            ? 1.2
                                                                            : 1,
                                                                  ),
                                                                ),
                                                                child: Row(
                                                                  children: [
                                                                    Container(
                                                                      width:
                                                                          18.r,
                                                                      height:
                                                                          18.r,
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        shape: BoxShape
                                                                            .circle,
                                                                        color: isSelected
                                                                            ? const Color(
                                                                                0xFF02487C)
                                                                            : Colors
                                                                                .white,
                                                                        border:
                                                                            Border.all(
                                                                          color: isSelected
                                                                              ? const Color(0xFF02487C)
                                                                              : const Color(0xFFCBD5E1),
                                                                          width:
                                                                              1.5,
                                                                        ),
                                                                      ),
                                                                      child: isSelected
                                                                          ? Icon(
                                                                              Icons.check_rounded,
                                                                              size: 12.r,
                                                                              color: Colors.white,
                                                                            )
                                                                          : null,
                                                                    ),
                                                                    SizedBox(
                                                                        width:
                                                                            10.w),
                                                                    Expanded(
                                                                      child:
                                                                          Text(
                                                                        item.label,
                                                                        style: TextStyle(
                                                                          fontFamily:
                                                                              'Poppins',
                                                                          fontWeight: isSelected
                                                                              ? FontWeight.w600
                                                                              : FontWeight.w400,
                                                                          fontSize:
                                                                              12.sp,
                                                                          color: isSelected
                                                                              ? const Color(0xFF02487C)
                                                                              : const Color(0xFF1E293B),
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
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Bottom Action Bar
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 16.w, vertical: 12.h),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: const Border(
                              top: BorderSide(
                                  color: Color(0xFFE2E8F0), width: 1),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                offset: const Offset(0, -3),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 1,
                                child: SizedBox(
                                  height: 44.h,
                                  child: OutlinedButton(
                                    onPressed: () {
                                      setModalState(() {
                                        selectedFilters.clear();
                                        for (var key in [
                                          'subcategory_id',
                                          'bhk_id',
                                          'price_range',
                                          'furnished_id',
                                          'bathroom_min',
                                          'building_direction_id',
                                          'construction_status_id',
                                          'maintenance_id',
                                        ]) {
                                          selectedFilters[key] = {};
                                        }
                                        superBuildupRange =
                                            const RangeValues(0, 1000000);
                                        _persistentPropertyFilters.clear();
                                        for (var key in selectedFilters.keys) {
                                          _persistentPropertyFilters[key] = {};
                                        }
                                        _persistentSuperBuildupRange =
                                            const RangeValues(0, 1000000);
                                      });
                                    },
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(
                                          color: Color(0xFFCBD5E1),
                                          width: 1.2),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(10.r),
                                      ),
                                      padding: EdgeInsets.zero,
                                    ),
                                    child: Text(
                                      "Clear all",
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13.sp,
                                        color: const Color(0xFF475569),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                flex: 2,
                                child: SizedBox(
                                  height: 44.h,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      Map<String, String> queryParams = {};
                                      queryParams['type'] = 'property';

                                      for (var entry
                                          in selectedFilters.entries) {
                                        if (entry.value.isNotEmpty) {
                                          queryParams[entry.key] = entry
                                              .value.values
                                              .map((v) => v.toString())
                                              .join(',');
                                        }
                                      }

                                      if (superBuildupRange.start > 0 ||
                                          superBuildupRange.end < 1000000) {
                                        final areaRange =
                                            '${superBuildupRange.start.toInt()}-${superBuildupRange.end.toInt()}';
                                        queryParams['super_built_area'] =
                                            areaRange;
                                        queryParams['super_builtup_area'] =
                                            areaRange;
                                      }

                                      // Save the filters to persistent storage before closing
                                      _persistentPropertyFilters = {
                                        for (var entry in selectedFilters.entries)
                                          entry.key: Map<String, dynamic>.from(
                                              entry.value),
                                      };
                                      _persistentSuperBuildupRange =
                                          superBuildupRange;

                                      if (propertyController.currentFilters
                                          .containsKey('name')) {
                                        queryParams['name'] =
                                            propertyController
                                                .currentFilters['name']!;
                                      }
                                      if (propertyController.currentFilters
                                          .containsKey('search')) {
                                        queryParams['search'] =
                                            propertyController
                                                .currentFilters['search']!;
                                      }

                                      // Sync selectedCategory on parent screen
                                      final selectedSubMap =
                                          selectedFilters['subcategory_id'];
                                      if (selectedSubMap == null ||
                                          selectedSubMap.isEmpty) {
                                        this.setState(() {
                                          selectedCategory = 0;
                                        });
                                      } else {
                                        this.setState(() {});
                                      }

                                      propertyController.applyFilters(
                                        queryParams,
                                      );
                                      Navigator.pop(bottomSheetContext);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF02487C),
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(10.r),
                                      ),
                                      padding: EdgeInsets.zero,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          "Apply Filters",
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13.5.sp,
                                            color: Colors.white,
                                          ),
                                        ),
                                        if (totalSelectedCount > 0) ...[
                                          SizedBox(width: 8.w),
                                          Container(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 7.w,
                                                vertical: 2.h),
                                            decoration: BoxDecoration(
                                              color: Colors.white
                                                  .withOpacity(0.22),
                                              borderRadius:
                                                  BorderRadius.circular(10.r),
                                            ),
                                            child: Text(
                                              "$totalSelectedCount",
                                              style: TextStyle(
                                                fontFamily: 'Poppins',
                                                fontWeight: FontWeight.bold,
                                                fontSize: 11.sp,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  String formatArea(double value) {
    if (value >= 100000) {
      return '${(value / 100000).toStringAsFixed(1)}L';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}K ';
    }
    return '${value.round()} ';
  }
}

class PropertyItemWidget extends StatelessWidget {
  final PropertyService property;

  const PropertyItemWidget({super.key, required this.property});

  @override
  Widget build(BuildContext context) {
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
          borderRadius: BorderRadius.circular(11.r),
          border: Border.all(color: const Color(0xFFE8E8E8), width: 1.w),
          boxShadow: [
            BoxShadow(
              color: const Color(0x66AEAEAE),
              offset: Offset(0, 2.h),
              blurRadius: 4.r,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
              child: property.imageUrl != null && property.imageUrl!.isNotEmpty
                  ? FastCachedImage(
                      imageUrl: property.imageUrl!,
                      width: double.infinity,
                      height: 100.h,
                      fit: BoxFit.cover,
                      cacheWidth: 400,
                      errorWidget: Container(
                        width: double.infinity,
                        height: 100.h,
                        color: Colors.grey[300],
                        child: const Icon(Icons.image, size: 40),
                      ),
                    )
                  : Container(
                      width: double.infinity,
                      height: 100.h,
                      color: Colors.grey[300],
                      child: const Icon(Icons.image, size: 40),
                    ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(10.w, 8.h, 10.w, 10.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          property.propertyName.toString(),
                          style: FontFamilies.poppinsBold.copyWith(
                            fontSize: 14.5.sp,
                            height: 1.2,
                            color: AppColors.dark,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 3.h),
                        // Description (2 lines)
                        if ((property.description != null &&
                                property.description!.trim().isNotEmpty) ||
                            (property.subcategory != null &&
                                property.subcategory!.trim().isNotEmpty)) ...[
                          Text(
                            (property.description != null &&
                                    property.description!.trim().isNotEmpty)
                                ? property.description!.trim()
                                : (property.subcategory ?? ''),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: FontFamilies.poppinsRegular.copyWith(
                              fontSize: 11.5.sp,
                              color: AppColors.gray,
                              height: 1.25,
                            ),
                          ),
                          SizedBox(height: 4.h),
                        ],
                        // Location with icon
                        Builder(
                          builder: (context) {
                            final locStr = [property.district, property.city]
                                .where((s) =>
                                    s != null && s.toString().trim().isNotEmpty)
                                .join(', ');
                            final displayLoc = locStr.isNotEmpty
                                ? locStr
                                : (property.address?.trim() ?? '');
                            if (displayLoc.isEmpty) {
                              return const SizedBox.shrink();
                            }

                            return Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.location_on,
                                  size: 13.r,
                                  color: Colors.red,
                                ),
                                SizedBox(width: 4.w),
                                Expanded(
                                  child: Text(
                                    displayLoc,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontWeight: FontWeight.w500,
                                      fontSize: 12.sp,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                    // Price
                    Text(
                      formatIndianCurrency(property.amount.toString()),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: FontFamilies.poppinsSemiBold.copyWith(
                        fontSize: 15.5.sp,
                        height: 1.2,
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
  }

  String formatIndianCurrency(String? amountStr) {
    if (amountStr == null || amountStr.isEmpty) {
      return '₹0';
    }

    // Remove commas from API string like "500,000.00"
    final cleaned = amountStr.replaceAll(',', '');

    final amount = double.tryParse(cleaned);
    if (amount == null) {
      return '₹0';
    }

    final format = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    );
    return format.format(amount);
  }
}

class _FilterOptionItem {
  final dynamic id;
  final String label;
  const _FilterOptionItem({required this.id, required this.label});
}
