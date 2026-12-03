import 'package:mymediator/models/drop_down_models/flitter_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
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
import 'package:mymediator/conts/page_nation.dart';
import 'package:mymediator/models/electronics_service_model.dart';
import 'package:mymediator/providers/api_controller.dart';
import 'package:mymediator/providers/drop_down_api/drop_down_api_controller.dart';

import 'package:mymediator/widgets/fast_cached_image.dart';
import 'package:mymediator/conts/shimmer.dart';
import 'package:mymediator/widgets/ads_widgets.dart';

class ListElectroics extends ConsumerStatefulWidget {
  final int id;
  const ListElectroics({super.key, required this.id});

  @override
  ConsumerState<ListElectroics> createState() => _ListElectroicsState();
}

class _ListElectroicsState extends ConsumerState<ListElectroics> {
  int selectedCategory = 0;
  final ElectronicsServiceController electrocisController =
      Get.put(ElectronicsServiceController());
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
  }

  Future<void> _loadHighlightedAds() async {
    final ads = await AdService.fetchAds(category: 'electronics');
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
      electrocisController.fetchMoreElectronics();
    }
  }

  final List<String> filters = [
    'By Subcategory', // index 0
    'By Brand',
    'By Model',
    'By Year',
    'By Price',
  ];

  // Define filterOptions as a class property
  final List<List<String>?> filterOptions = [];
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
                  "Electronics for Sale",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  "Explore phones, gadgets, laptops, TVs & appliances",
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
                                            electrocisController.search(value);
                                          },
                                          onSubmitted: (value) {
                                            electrocisController.search(value);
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
                                            hintText: "Search electronics, TVs, phones...",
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
                                              electrocisController.search('');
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
                    ],
                  ),
                ),
              ),

              // Electronics list section
              Obx(() {
                if (electrocisController.isLoading.value &&
                    electrocisController.electronicsList.isEmpty) {
                  return SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => const ProductListItemSkeleton(),
                        childCount: 6,
                      ),
                    ),
                  );
                }

                if (electrocisController.electronicsList.isEmpty) {
                  return SliverFillRemaining(
                    child: Center(child: Text('No electronics found')),
                  );
                }

                return SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        if (index >=
                            electrocisController.electronicsList.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 4.0),
                            child: ProductListItemSkeleton(),
                          );
                        }

                        final electronic =
                            electrocisController.electronicsList[index];
                        final adsToShow = adsForProductIndex(
                            _highlightedAds,
                            index,
                            electrocisController.electronicsList.length);
                        return Column(
                          children: [
                            ElectronicItemWidget(electronics: electronic),
                            if (adsToShow.isNotEmpty)
                              AdsBannerList(ads: adsToShow),
                          ],
                        );
                      },
                      childCount: electrocisController.electronicsList.length +
                          (electrocisController.isMoreLoading.value ? 1 : 0),
                    ),
                  ),
                );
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

  static const List<String> _electronicsStorageOptions = [
    "32 GB",
    "64 GB",
    "128 GB",
    "256 GB",
    "512 GB",
    "1 TB",
    "2 TB",
  ];

  Map<String, dynamic> _persistentElectronicsFilters = {
    'subcategory_id': <int>{},
    'brand_id': <int>{},
    'model_id': <int>{},
    'storage': <String>{},
    'year_range': <String>{},
    'price_range': <String>{},
  };

  int get _activeFiltersCount {
    int count = 0;
    _persistentElectronicsFilters.forEach((key, value) {
      if (value is Set && value.isNotEmpty) {
        count += value.length;
      }
    });
    return count;
  }

  void showFilterBottomSheet(BuildContext context) {
    int selectedIndex = 0;
    String searchQuery = "";
    final TextEditingController searchController = TextEditingController();

    // Deep copy persistent filters to avoid mutating them if user dismisses
    Map<String, dynamic> selectedFilters = {
      'subcategory_id':
          Set<int>.from(_persistentElectronicsFilters['subcategory_id'] ?? {}),
      'brand_id':
          Set<int>.from(_persistentElectronicsFilters['brand_id'] ?? {}),
      'model_id':
          Set<int>.from(_persistentElectronicsFilters['model_id'] ?? {}),
      'storage':
          Set<String>.from(_persistentElectronicsFilters['storage'] ?? {}),
      'year_range':
          Set<String>.from(_persistentElectronicsFilters['year_range'] ?? {}),
      'price_range':
          Set<String>.from(_persistentElectronicsFilters['price_range'] ?? {}),
    };

    final List<String> filters = [
      "Subcategory",
      "Brand",
      "Model",
      "Storage",
      "Year",
      "Price",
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
                    final int categoryId = widget.id > 0 ? widget.id : 2;

                    final selectedSubIds =
                        (selectedFilters['subcategory_id'] as Set<int>?) ??
                            <int>{};
                    final selectedBrandIds =
                        (selectedFilters['brand_id'] as Set<int>?) ?? <int>{};
                    final selectedModelIds =
                        (selectedFilters['model_id'] as Set<int>?) ?? <int>{};
                    final selectedStorage =
                        (selectedFilters['storage'] as Set<String>?) ??
                            <String>{};
                    final selectedYearRanges =
                        (selectedFilters['year_range'] as Set<String>?) ??
                            <String>{};
                    final selectedPriceRanges =
                        (selectedFilters['price_range'] as Set<String>?) ??
                            <String>{};

                    final totalSelectedCount = selectedSubIds.length +
                        selectedBrandIds.length +
                        selectedModelIds.length +
                        selectedStorage.length +
                        selectedYearRanges.length +
                        selectedPriceRanges.length;

                    int getCategoryCount(int index) {
                      switch (index) {
                        case 0:
                          return selectedSubIds.length;
                        case 1:
                          return selectedBrandIds.length;
                        case 2:
                          return selectedModelIds.length;
                        case 3:
                          return selectedStorage.length;
                        case 4:
                          return selectedYearRanges.length;
                        case 5:
                          return selectedPriceRanges.length;
                        default:
                          return 0;
                      }
                    }

                    int? asInt(dynamic val) {
                      if (val == null) return null;
                      if (val is int) return val;
                      return int.tryParse(val.toString());
                    }

                    final subcategoriesData =
                        ref.watch(subcatgoriesProvider(categoryId));

                    final brandData = ref.watch(
                      fetchflitterelectroicsBrandProvider(selectedSubIds.join(',')),
                    );

                    final sortedBrandKey =
                        (selectedBrandIds.toList()..sort()).join(',');
                    final modelData = selectedBrandIds.isNotEmpty
                        ? ref.watch(fetchelectriosflitterModelProvider(sortedBrandKey))
                        : const AsyncValue.data(<FlitterModel>[]);

                    final priceData = ref.watch(flitterpriceProvider);
                    final yearData = ref.watch(flitterelectrociyearProvider);

                    List<_FilterOptionItem> allOptions = [];
                    bool isLoading = false;
                    String? infoMessage;

                    if (selectedIndex == 0) {
                      isLoading = subcategoriesData.isLoading;
                      subcategoriesData.when(
                        data: (list) {
                          allOptions = list
                              .map((e) => _FilterOptionItem(
                                  id: e.id, label: (e.name ?? '').toString()))
                              .toList();
                          if (allOptions.isEmpty) {
                            infoMessage = "No subcategories available";
                          }
                        },
                        loading: () {},
                        error: (err, _) =>
                            infoMessage = "Error loading subcategories",
                      );
                    } else if (selectedIndex == 1) {
                      isLoading = brandData.isLoading;
                      brandData.when(
                        data: (list) {
                          allOptions = list
                              .map((e) => _FilterOptionItem(
                                  id: e.id, label: (e.name ?? '').toString()))
                              .toList();
                          if (allOptions.isEmpty) {
                            infoMessage = "No brands available";
                          }
                        },
                        loading: () {},
                        error: (err, _) => infoMessage = "Error loading brands",
                      );
                    } else if (selectedIndex == 2) {
                      if (selectedBrandIds.isEmpty) {
                        infoMessage = "Please select at least one brand first";
                      } else {
                        isLoading = modelData.isLoading;
                        modelData.when(
                          data: (list) {
                            allOptions = list
                                .map((e) => _FilterOptionItem(
                                    id: e.id, label: (e.name ?? '').toString()))
                                .toList();
                            if (allOptions.isEmpty) {
                              infoMessage =
                                  "No models available for selected brand(s)";
                            }
                          },
                          loading: () {},
                          error: (err, _) =>
                              infoMessage = "Error loading models",
                        );
                      }
                    } else if (selectedIndex == 3) {
                      allOptions = _electronicsStorageOptions
                          .map((e) => _FilterOptionItem(id: e, label: e))
                          .toList();
                    } else if (selectedIndex == 4) {
                      isLoading = yearData.isLoading;
                      yearData.when(
                        data: (list) {
                          allOptions = list
                              .map((e) => _FilterOptionItem(
                                  id: e.value,
                                  label: (e.label ?? '').toString()))
                              .toList();
                          if (allOptions.isEmpty) {
                            infoMessage = "No year options available";
                          }
                        },
                        loading: () {},
                        error: (err, _) => infoMessage = "Error loading years",
                      );
                    } else if (selectedIndex == 5) {
                      isLoading = priceData.isLoading;
                      priceData.when(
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
                        error: (err, _) => infoMessage = "Error loading prices",
                      );
                    }

                    final displayedOptions = searchQuery.trim().isEmpty
                        ? allOptions
                        : allOptions
                            .where((opt) => opt.label
                                .toLowerCase()
                                .contains(searchQuery.trim().toLowerCase()))
                            .toList();

                    bool isOptionSelected(dynamic optId) {
                      if (selectedIndex == 0) {
                        final id = asInt(optId);
                        return id != null && selectedSubIds.contains(id);
                      } else if (selectedIndex == 1) {
                        final id = asInt(optId);
                        return id != null && selectedBrandIds.contains(id);
                      } else if (selectedIndex == 2) {
                        final id = asInt(optId);
                        return id != null && selectedModelIds.contains(id);
                      } else if (selectedIndex == 3) {
                        return selectedStorage.contains(optId.toString());
                      } else if (selectedIndex == 4) {
                        return selectedYearRanges.contains(optId.toString());
                      } else if (selectedIndex == 5) {
                        return selectedPriceRanges.contains(optId.toString());
                      }
                      return false;
                    }

                    void toggleOption(dynamic optId) {
                      setModalState(() {
                        if (selectedIndex == 0) {
                          final id = asInt(optId);
                          if (id != null) {
                            if (selectedSubIds.contains(id)) {
                              selectedSubIds.remove(id);
                            } else {
                              selectedSubIds.add(id);
                            }
                            selectedBrandIds.clear();
                            selectedModelIds.clear();
                            selectedFilters['subcategory_id'] = selectedSubIds;
                            selectedFilters['brand_id'] = selectedBrandIds;
                            selectedFilters['model_id'] = selectedModelIds;
                          }
                        } else if (selectedIndex == 1) {
                          final id = asInt(optId);
                          if (id != null) {
                            if (selectedBrandIds.contains(id)) {
                              selectedBrandIds.remove(id);
                            } else {
                              selectedBrandIds.add(id);
                            }
                            if (selectedBrandIds.isEmpty) {
                              selectedModelIds.clear();
                            }
                            selectedFilters['brand_id'] = selectedBrandIds;
                            selectedFilters['model_id'] = selectedModelIds;
                          }
                        } else if (selectedIndex == 2) {
                          final id = asInt(optId);
                          if (id != null) {
                            if (selectedModelIds.contains(id)) {
                              selectedModelIds.remove(id);
                            } else {
                              selectedModelIds.add(id);
                            }
                            selectedFilters['model_id'] = selectedModelIds;
                          }
                        } else if (selectedIndex == 3) {
                          final strId = optId.toString();
                          if (selectedStorage.contains(strId)) {
                            selectedStorage.remove(strId);
                          } else {
                            selectedStorage.add(strId);
                          }
                          selectedFilters['storage'] = selectedStorage;
                        } else if (selectedIndex == 4) {
                          final strId = optId.toString();
                          if (selectedYearRanges.contains(strId)) {
                            selectedYearRanges.remove(strId);
                          } else {
                            selectedYearRanges.add(strId);
                          }
                          selectedFilters['year_range'] = selectedYearRanges;
                        } else if (selectedIndex == 5) {
                          final strId = optId.toString();
                          if (selectedPriceRanges.contains(strId)) {
                            selectedPriceRanges.remove(strId);
                          } else {
                            selectedPriceRanges.add(strId);
                          }
                          selectedFilters['price_range'] = selectedPriceRanges;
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
                                "Filter Electronics",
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
                                      selectedFilters = {
                                        'subcategory_id': <int>{},
                                        'brand_id': <int>{},
                                        'model_id': <int>{},
                                        'storage': <String>{},
                                        'year_range': <String>{},
                                        'price_range': <String>{},
                                      };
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
                                width: 125.w,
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
                                        if (index == 2 &&
                                            selectedBrandIds.isEmpty) {
                                          Fluttertoast.showToast(
                                            msg: "Please select a brand first",
                                            backgroundColor:
                                                const Color(0xFF334155),
                                            textColor: Colors.white,
                                          );
                                          return;
                                        }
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
                                            horizontal: 12.w, vertical: 13.h),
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
                                              style: TextStyle(
                                                fontFamily: 'Poppins',
                                                fontWeight: isCurrentTab
                                                    ? FontWeight.w700
                                                    : FontWeight.w500,
                                                fontSize: 12.5.sp,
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
                                                  "$count selected",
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
                                          if (displayedOptions.isNotEmpty)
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

                                      // Search Bar for Brand, Model, or long lists
                                      if (selectedIndex == 1 ||
                                          selectedIndex == 2 ||
                                          (selectedIndex == 0 &&
                                              allOptions.length > 8)) ...[
                                        Container(
                                          height: 38.h,
                                          margin: EdgeInsets.only(bottom: 8.h),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF1F5F9),
                                            borderRadius:
                                                BorderRadius.circular(8.r),
                                            border: Border.all(
                                                color: const Color(0xFFE2E8F0)),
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
                                                color: const Color(0xFF94A3B8),
                                              ),
                                              prefixIcon: Icon(
                                                Icons.search_rounded,
                                                size: 18.r,
                                                color: const Color(0xFF94A3B8),
                                              ),
                                              prefixIconConstraints:
                                                  BoxConstraints(minWidth: 32.w),
                                              suffixIcon: searchQuery.isNotEmpty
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
                                                  BoxConstraints(minWidth: 28.w),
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
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                              horizontal: 16.w),
                                                      child: Column(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        children: [
                                                          Icon(
                                                            selectedIndex == 2
                                                                ? Icons
                                                                    .devices_other_rounded
                                                                : Icons
                                                                    .info_outline_rounded,
                                                            size: 36.r,
                                                            color: const Color(
                                                                0xFF94A3B8),
                                                          ),
                                                          SizedBox(
                                                              height: 8.h),
                                                          Text(
                                                            infoMessage!,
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
                                                          searchQuery.isNotEmpty
                                                              ? "No results matching \"$searchQuery\""
                                                              : "No options available",
                                                          textAlign: TextAlign
                                                              .center,
                                                          style: TextStyle(
                                                            fontFamily:
                                                                'Poppins',
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            fontSize: 12.sp,
                                                            color: const Color(
                                                                0xFF94A3B8),
                                                          ),
                                                        ),
                                                      )
                                                    : ListView.separated(
                                                        itemCount:
                                                            displayedOptions
                                                                .length,
                                                        separatorBuilder:
                                                            (_, __) => SizedBox(
                                                                height: 7.h),
                                                        itemBuilder:
                                                            (context, optIdx) {
                                                          final item =
                                                              displayedOptions[
                                                                  optIdx];
                                                          final isSelected =
                                                              isOptionSelected(
                                                                  item.id);

                                                          return InkWell(
                                                            onTap: () =>
                                                                toggleOption(
                                                                    item.id),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        8.r),
                                                            child:
                                                                AnimatedContainer(
                                                              duration:
                                                                  const Duration(
                                                                      milliseconds:
                                                                          150),
                                                              padding:
                                                                  EdgeInsets
                                                                      .symmetric(
                                                                horizontal:
                                                                    10.w,
                                                                vertical: 10.h,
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
                                                                  width: isSelected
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
                                                                            size:
                                                                                12.r,
                                                                            color:
                                                                                Colors.white,
                                                                          )
                                                                        : null,
                                                                  ),
                                                                  SizedBox(
                                                                      width:
                                                                          10.w),
                                                                  Expanded(
                                                                    child: Text(
                                                                      item.label,
                                                                      style:
                                                                          TextStyle(
                                                                        fontFamily:
                                                                            'Poppins',
                                                                        fontWeight:
                                                                            isSelected ? FontWeight.w600 : FontWeight.w400,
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
                                        selectedFilters = {
                                          'subcategory_id': <int>{},
                                          'brand_id': <int>{},
                                          'model_id': <int>{},
                                          'storage': <String>{},
                                          'year_range': <String>{},
                                          'price_range': <String>{},
                                        };
                                        _persistentElectronicsFilters =
                                            Map.from(selectedFilters);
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
                                      queryParams['type'] = 'electronics';

                                      if (selectedSubIds.isNotEmpty) {
                                        queryParams['subcategory_id'] =
                                            selectedSubIds.join(',');
                                      }
                                      if (selectedBrandIds.isNotEmpty) {
                                        queryParams['brand_id'] =
                                            selectedBrandIds.join(',');
                                      }
                                      if (selectedModelIds.isNotEmpty) {
                                        queryParams['model_id'] =
                                            selectedModelIds.join(',');
                                      }
                                      if (selectedStorage.isNotEmpty) {
                                        queryParams['storage'] =
                                            selectedStorage.join(',');
                                      }
                                      if (selectedPriceRanges.isNotEmpty) {
                                        queryParams['price_range'] =
                                            selectedPriceRanges.join(',');
                                      }
                                      if (selectedYearRanges.isNotEmpty) {
                                        queryParams['year_range'] =
                                            selectedYearRanges.join(',');
                                      }

                                      _persistentElectronicsFilters = {
                                        'subcategory_id':
                                            Set<int>.from(selectedSubIds),
                                        'brand_id':
                                            Set<int>.from(selectedBrandIds),
                                        'model_id':
                                            Set<int>.from(selectedModelIds),
                                        'storage':
                                            Set<String>.from(selectedStorage),
                                        'year_range': Set<String>.from(
                                            selectedYearRanges),
                                        'price_range': Set<String>.from(
                                            selectedPriceRanges),
                                      };

                                      if (electrocisController.currentFilters
                                          .containsKey('name')) {
                                        queryParams['name'] =
                                            electrocisController
                                                .currentFilters['name']!;
                                      }
                                      if (electrocisController.currentFilters
                                          .containsKey('search')) {
                                        queryParams['search'] =
                                            electrocisController
                                                .currentFilters['search']!;
                                      }

                                      electrocisController.applyFilters(queryParams);
                                      Navigator.pop(bottomSheetContext);
                                      this.setState(() {});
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

class ElectronicItemWidget extends StatelessWidget {
  final ElectronicsService electronics;

  const ElectronicItemWidget({super.key, required this.electronics});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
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
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.41.r),
          border: Border.all(
            color: const Color(0xFFE9E9E9),
            width: 0.84.w,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0x40A1A1A1),
              offset: Offset(0, 1.68.h),
              blurRadius: 3.36.r,
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(6.w, 6.h, 12.w, 6.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              /// Image
              ClipRRect(
                borderRadius: BorderRadius.circular(6.r),
                child: electronics.imageUrl != null &&
                        electronics.imageUrl!.isNotEmpty
                    ? FastCachedImage(
                        imageUrl: electronics.imageUrl!,
                        width: 126.w,
                        height: 120.h,
                        fit: BoxFit.cover,
                        cacheWidth: 300,
                        errorWidget: Container(
                          width: 126.w,
                          height: 120.h,
                          color: Colors.grey[300],
                          child: Icon(Icons.image_not_supported, size: 24.r),
                        ),
                      )
                    : Container(
                        width: 126.w,
                        height: 120.h,
                        color: Colors.grey[300],
                        child: Icon(Icons.image_not_supported, size: 24.r),
                      ),
              ),

              SizedBox(width: 12.w),

              /// Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "₹${double.tryParse(electronics.price?.replaceAll(',', '') ?? '0')?.toInt() ?? electronics.price ?? '-'}",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'SF UI Display',
                        fontWeight: FontWeight.w600,
                        fontSize: 18.55.sp,
                        height: 26.3 / 18.55,
                        letterSpacing: 0,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Builder(
                      builder: (context) {
                        final brandName = (electronics.brandName?.trim().isNotEmpty == true)
                            ? electronics.brandName!.trim()
                            : (electronics.brand?.trim() ?? '');
                        final modelName = (electronics.modelName?.trim().isNotEmpty == true)
                            ? electronics.modelName!.trim()
                            : (electronics.model?.trim() ?? '');
                        String titleText = '';
                        if (brandName.isNotEmpty && modelName.isNotEmpty) {
                          titleText = modelName.toLowerCase().startsWith(brandName.toLowerCase())
                              ? modelName
                              : '$brandName $modelName';
                        } else if (modelName.isNotEmpty) {
                          titleText = modelName;
                        } else if (brandName.isNotEmpty) {
                          titleText = brandName;
                        } else {
                          titleText = electronics.title?.trim() ?? 'Electronics';
                        }

                        final specs = <String>[];
                        if (electronics.postYear != null && electronics.postYear!.trim().isNotEmpty) {
                          specs.add(electronics.postYear!.trim());
                        }
                        final subtitleText = specs.isNotEmpty
                            ? specs.join(' • ')
                            : (electronics.subcategory ?? '');

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              titleText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w600,
                                fontSize: 15.14.sp,
                                height: 16 / 15.14,
                                letterSpacing: 0,
                                color: Colors.black87,
                              ),
                            ),
                            if (subtitleText.isNotEmpty) ...[
                              SizedBox(height: 6.h),
                              Text(
                                subtitleText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w500,
                                  fontSize: 11.61.sp,
                                  height: 22.73 / 11.61,
                                  letterSpacing: 0,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                    SizedBox(height: 6.h),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 14.r,
                          color: Colors.red,
                        ),
                        SizedBox(width: 4.w),
                        Expanded(
                          child: Text(
                            [electronics.district, electronics.city]
                                .where((s) =>
                                    s != null && s.toString().trim().isNotEmpty)
                                .join(', '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w500,
                              fontSize: 13.sp,
                              height: 22.73 / 13,
                              letterSpacing: 0,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        if (electronics.postDate != null &&
                            electronics.postDate!.trim().isNotEmpty) ...[
                          SizedBox(width: 8.w),
                          Text(
                            electronics.postDate!.trim(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w400,
                              fontSize: 11.5.sp,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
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
  }
}

class _FilterOptionItem {
  final dynamic id;
  final String label;
  const _FilterOptionItem({required this.id, required this.label});
}
