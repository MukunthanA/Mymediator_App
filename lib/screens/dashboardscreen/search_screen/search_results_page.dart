import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/fonts_family.dart';
import 'package:mymediator/conts/page_nation.dart';
import 'package:mymediator/models/bike_fresh_model.dart';
import 'package:mymediator/models/car_fresh_model.dart';
import 'package:mymediator/models/electronics_popular_model.dart';
import 'package:mymediator/models/property_service_model.dart';
import 'package:mymediator/providers/api_controller.dart';
import 'package:mymediator/widgets/fast_cached_image.dart';
import 'package:mymediator/conts/facebook_analytics_service.dart';

enum SearchCategoryFilter { all, property, car, electronics, bike }

class UnifiedSearchResult {
  final String id;
  final String title;
  final String? subtitle;
  final String price;
  final String? imageUrl;
  final String? location;
  final String actionSlug;
  final String mobileNumber;
  final String formType;
  final SearchCategoryFilter category;
  final String categoryName;
  final IconData categoryIcon;
  final Color categoryColor;

  UnifiedSearchResult({
    required this.id,
    required this.title,
    this.subtitle,
    required this.price,
    this.imageUrl,
    this.location,
    required this.actionSlug,
    required this.mobileNumber,
    required this.formType,
    required this.category,
    required this.categoryName,
    required this.categoryIcon,
    required this.categoryColor,
  });
}

class SearchResultsPage extends ConsumerStatefulWidget {
  final String initialQuery;
  final SearchCategoryFilter initialCategory;

  const SearchResultsPage({
    super.key,
    this.initialQuery = '',
    this.initialCategory = SearchCategoryFilter.all,
  });

  @override
  ConsumerState<SearchResultsPage> createState() => _SearchResultsPageState();
}

class _SearchResultsPageState extends ConsumerState<SearchResultsPage> {
  late TextEditingController _searchController;
  late FocusNode _searchFocusNode;
  late SearchCategoryFilter _selectedCategory;
  String _currentQuery = '';

  @override
  void initState() {
    super.initState();
    _currentQuery = widget.initialQuery.trim();
    _selectedCategory = widget.initialCategory;
    _searchController = TextEditingController(text: _currentQuery);
    _searchFocusNode = FocusNode();

    if (_currentQuery.isNotEmpty) {
      FacebookAnalyticsService.logSearch(
        query: _currentQuery,
        category: _selectedCategory.name,
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  String _formatPrice(dynamic rawPrice) {
    if (rawPrice == null) return "₹ 0";
    String priceStr = rawPrice.toString().replaceAll(',', '').trim();
    final parsed = double.tryParse(priceStr);
    if (parsed != null) {
      final formatter = NumberFormat.currency(
        locale: 'en_IN',
        symbol: '₹ ',
        decimalDigits: 0,
      );
      return formatter.format(parsed);
    }
    return priceStr.startsWith('₹') ? priceStr : '₹ $priceStr';
  }

  List<UnifiedSearchResult> _collectAndFilterResults(WidgetRef ref) {
    final List<UnifiedSearchResult> allItems = [];

    // 1. Properties from GetX Controller & Riverpod popular provider
    if (Get.isRegistered<PropertyServiceController>()) {
      final propCtrl = Get.find<PropertyServiceController>();
      for (final p in propCtrl.propertyList) {
        allItems.add(UnifiedSearchResult(
          id: p.id.toString(),
          title: p.propertyName ?? 'Property',
          subtitle: p.subcategory ?? 'Real Estate',
          price: _formatPrice(p.amount),
          imageUrl: p.imageUrl,
          location: p.city ?? p.district ?? p.address,
          actionSlug: p.actionSlug ?? '',
          mobileNumber: p.mobileNumber ?? '',
          formType: 'properties',
          category: SearchCategoryFilter.property,
          categoryName: 'Property',
          categoryIcon: Icons.home_work_rounded,
          categoryColor: const Color(0xFF02487C),
        ));
      }
    }

    final propPopular = ref.watch(propertyPopularProvider(0)).asData?.value;
    if (propPopular != null && propPopular.data.isNotEmpty) {
      for (final p in propPopular.data) {
        if (!allItems.any((item) => item.id == p.id.toString() && item.category == SearchCategoryFilter.property)) {
          allItems.add(UnifiedSearchResult(
            id: p.id.toString(),
            title: p.propertyName ?? 'Property',
            subtitle: p.subcategory ?? 'Property',
            price: _formatPrice(p.amount),
            imageUrl: p.imageUrl,
            location: p.city ?? p.district ?? p.address,
            actionSlug: p.actionSlug ?? '',
            mobileNumber: p.mobileNumber ?? '',
            formType: 'properties',
            category: SearchCategoryFilter.property,
            categoryName: 'Property',
            categoryIcon: Icons.home_work_rounded,
            categoryColor: const Color(0xFF02487C),
          ));
        }
      }
    }

    // 2. Cars from Riverpod carfreshProvider
    final carFresh = ref.watch(carfreshProvider(0)).asData?.value ?? [];
    for (final c in carFresh) {
      final carTitle = [c.brand, c.model].where((s) => s != null && s.isNotEmpty).join(' ');
      final carSpecs = [c.year, c.fuelType].where((s) => s != null && s.isNotEmpty).join(' • ');
      allItems.add(UnifiedSearchResult(
        id: c.id.toString(),
        title: carTitle.isNotEmpty ? carTitle : (c.title ?? 'Car'),
        subtitle: carSpecs.isNotEmpty ? carSpecs : 'Pre-owned Car',
        price: _formatPrice(c.price),
        imageUrl: c.imageUrl.isNotEmpty ? c.imageUrl : null,
        location: c.city ?? c.district ?? c.address,
        actionSlug: c.actionSlug ?? '',
        mobileNumber: c.mobileNumber ?? '',
        formType: 'gcar',
        category: SearchCategoryFilter.car,
        categoryName: 'Car',
        categoryIcon: Icons.directions_car_rounded,
        categoryColor: const Color(0xFF0D9488),
      ));
    }

    // 3. Electronics from Riverpod electronicsPopularProvider
    final elecData = ref.watch(electronicsPopularProvider(0)).asData?.value?.data ?? [];
    for (final e in elecData) {
      allItems.add(UnifiedSearchResult(
        id: e.id.toString(),
        title: e.title ?? ([e.brand, e.model].where((s) => s != null && s.isNotEmpty).join(' ')),
        subtitle: e.subcategory ?? e.brand ?? 'Electronics',
        price: _formatPrice(e.price),
        imageUrl: e.imageUrl.isNotEmpty ? e.imageUrl : null,
        location: e.city ?? e.district ?? e.address,
        actionSlug: e.actionSlug ?? '',
        mobileNumber: e.mobileNumber ?? '',
        formType: 'gelectronics',
        category: SearchCategoryFilter.electronics,
        categoryName: 'Electronics',
        categoryIcon: Icons.devices_other_rounded,
        categoryColor: const Color(0xFFEA580C),
      ));
    }

    // 4. Bikes from Riverpod bikefreshProvider
    final bikeFresh = ref.watch(bikefreshProvider(0)).asData?.value ?? [];
    for (final b in bikeFresh) {
      final bikeTitle = [b.brand, b.model].where((s) => s != null && s.isNotEmpty).join(' ');
      final isElectric =
          (b.subcategory != null && b.subcategory!.toLowerCase().contains('electric')) ||
              b.subcategoryId == 20;
      final engineOrBattery = b.engineCc != null && b.engineCc!.isNotEmpty
          ? (isElectric ? '${b.engineCc} kWh' : '${b.engineCc} cc')
          : null;
      final bikeSpecs = [b.year, engineOrBattery].where((s) => s != null && s.isNotEmpty).join(' • ');
      allItems.add(UnifiedSearchResult(
        id: b.id.toString(),
        title: bikeTitle.isNotEmpty ? bikeTitle : (b.title ?? 'Bike'),
        subtitle: bikeSpecs.isNotEmpty ? bikeSpecs : 'Two Wheeler',
        price: _formatPrice(b.price),
        imageUrl: b.imageUrl.isNotEmpty ? b.imageUrl : null,
        location: b.city ?? b.district ?? b.address,
        actionSlug: b.actionSlug ?? '',
        mobileNumber: b.mobileNumber ?? '',
        formType: 'gbike',
        category: SearchCategoryFilter.bike,
        categoryName: 'Bike',
        categoryIcon: Icons.two_wheeler_rounded,
        categoryColor: const Color(0xFF7C3AED),
      ));
    }

    // Filter by query
    final query = _currentQuery.toLowerCase();
    return allItems.where((item) {
      final matchesCategory = _selectedCategory == SearchCategoryFilter.all || item.category == _selectedCategory;
      if (!matchesCategory) return false;

      if (query.isEmpty) return true;

      final t = item.title.toLowerCase();
      final s = (item.subtitle ?? '').toLowerCase();
      final l = (item.location ?? '').toLowerCase();
      final c = item.categoryName.toLowerCase();

      return t.contains(query) || s.contains(query) || l.contains(query) || c.contains(query);
    }).toList();
  }

  void _onItemTapped(UnifiedSearchResult item) {
    switch (item.category) {
      case SearchCategoryFilter.property:
        Get.toNamed(
          RouterConts.propertydescripiton,
          arguments: {
            'actionslug': item.actionSlug,
            'formtype': 'properties',
            'mobile': item.mobileNumber,
          },
        );
        break;
      case SearchCategoryFilter.car:
        Get.toNamed(
          RouterConts.cardestails,
          arguments: {
            'actionslug': item.actionSlug,
            'formtype': 'gcar',
            'mobile': item.mobileNumber,
          },
        );
        break;
      case SearchCategoryFilter.electronics:
        Get.toNamed(
          RouterConts.electroicsdestails,
          arguments: {
            'actionslug': item.actionSlug,
            'formtype': 'gelectronics',
            'mobile': item.mobileNumber,
          },
        );
        break;
      case SearchCategoryFilter.bike:
        Get.toNamed(
          RouterConts.bikedestails,
          arguments: {
            'actionslug': item.actionSlug,
            'formtype': 'gbike',
            'mobile': item.mobileNumber,
          },
        );
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredResults = _collectAndFilterResults(ref);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            // ── Top Search Header Bar ──────────────────────────────────────────
            Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: Colors.white,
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
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      padding: EdgeInsets.all(8.r),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                        color: Color(0xFF02487C),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Container(
                      height: 44.h,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(22.r),
                        border: Border.all(
                          color: const Color(0xFFE2E8F0),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          SizedBox(width: 12.w),
                          const Icon(
                            Icons.search_rounded,
                            size: 20,
                            color: Color(0xFF02487C),
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              focusNode: _searchFocusNode,
                              textAlignVertical: TextAlignVertical.center,
                              textInputAction: TextInputAction.search,
                              onSubmitted: (value) {
                                setState(() {
                                  _currentQuery = value.trim();
                                });
                                if (_currentQuery.isNotEmpty) {
                                  FacebookAnalyticsService.logSearch(
                                    query: _currentQuery,
                                    category: _selectedCategory.name,
                                  );
                                }
                              },
                              onChanged: (value) {
                                setState(() {
                                  _currentQuery = value.trim();
                                });
                              },
                              style: TextStyle(
                                fontSize: 13.5.sp,
                                color: const Color(0xFF1E293B),
                                fontWeight: FontWeight.w500,
                              ),
                              decoration: InputDecoration(
                                hintText: "Search in all products...",
                                hintStyle: TextStyle(
                                  fontSize: 13.sp,
                                  color: const Color(0xFF94A3B8),
                                ),
                                isDense: true,
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                          if (_currentQuery.isNotEmpty)
                            GestureDetector(
                              onTap: () {
                                _searchController.clear();
                                setState(() {
                                  _currentQuery = '';
                                });
                              },
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 8.w),
                                child: Container(
                                  padding: EdgeInsets.all(4.r),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFCBD5E1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.close_rounded,
                                    size: 14,
                                    color: Colors.white,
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
            ),

            // ── Category Filter Pills ──────────────────────────────────────────
            Container(
              height: 48.h,
              padding: EdgeInsets.symmetric(vertical: 8.h),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1),
                ),
              ),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 14.w),
                children: [
                  _buildCategoryChip("All", SearchCategoryFilter.all, Icons.dashboard_rounded),
                  _buildCategoryChip("Properties", SearchCategoryFilter.property, Icons.home_work_rounded),
                  _buildCategoryChip("Cars", SearchCategoryFilter.car, Icons.directions_car_rounded),
                  _buildCategoryChip("Electronics", SearchCategoryFilter.electronics, Icons.devices_other_rounded),
                  _buildCategoryChip("Bikes", SearchCategoryFilter.bike, Icons.two_wheeler_rounded),
                ],
              ),
            ),

            // ── Results Summary Bar ────────────────────────────────────────────
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      _currentQuery.isEmpty
                          ? "All Products (${filteredResults.length})"
                          : "Results for '$_currentQuery' (${filteredResults.length})",
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF475569),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (_currentQuery.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _searchController.clear();
                        setState(() {
                          _currentQuery = '';
                        });
                      },
                      child: Text(
                        "Clear",
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: const Color(0xFF02487C),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // ── Product Grid or Empty State ────────────────────────────────────
            Expanded(
              child: filteredResults.isEmpty
                  ? _buildEmptyState()
                  : GridView.builder(
                      padding: EdgeInsets.fromLTRB(14.w, 4.h, 14.w, 20.h),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 2,
                        childAspectRatio: 0.68,
                        crossAxisSpacing: 10.w,
                        mainAxisSpacing: 12.h,
                      ),
                      itemCount: filteredResults.length,
                      itemBuilder: (context, index) {
                        final item = filteredResults[index];
                        return _buildProductCard(item);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String label, SearchCategoryFilter category, IconData icon) {
    final isSelected = _selectedCategory == category;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategory = category;
        });
      },
      child: Container(
        margin: EdgeInsets.only(right: 8.w),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF02487C) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isSelected ? const Color(0xFF02487C) : const Color(0xFFE2E8F0),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? Colors.white : const Color(0xFF64748B),
            ),
            SizedBox(width: 5.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5.sp,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? Colors.white : const Color(0xFF334155),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(UnifiedSearchResult item) {
    return GestureDetector(
      onTap: () => _onItemTapped(item),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A).withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with Category Badge
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(11.r)),
                  child: Container(
                    height: 120.h,
                    width: double.infinity,
                    color: const Color(0xFFF1F5F9),
                    child: (item.imageUrl != null && item.imageUrl!.isNotEmpty)
                        ? FastCachedImage(
                            imageUrl: item.imageUrl!,
                            fit: BoxFit.cover,
                            cacheWidth: 400,
                            errorWidget: Center(
                              child: Icon(item.categoryIcon, size: 36, color: const Color(0xFFCBD5E1)),
                            ),
                          )
                        : Center(
                            child: Icon(item.categoryIcon, size: 36, color: const Color(0xFFCBD5E1)),
                          ),
                  ),
                ),
                Positioned(
                  top: 7.h,
                  left: 7.w,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
                    decoration: BoxDecoration(
                      color: item.categoryColor.withOpacity(0.92),
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(item.categoryIcon, size: 10, color: Colors.white),
                        SizedBox(width: 3.w),
                        Text(
                          item.categoryName,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9.5.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Content
            Padding(
              padding: EdgeInsets.all(9.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Price
                  Text(
                    item.price,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF02487C),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 2.h),

                  // Title
                  Text(
                    item.title,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1E293B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  // Subtitle / Specs
                  if (item.subtitle != null && item.subtitle!.isNotEmpty) ...[
                    SizedBox(height: 2.h),
                    Text(
                      item.subtitle!,
                      style: TextStyle(
                        fontSize: 10.5.sp,
                        color: const Color(0xFF64748B),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],

                  // Location
                  if (item.location != null && item.location!.isNotEmpty) ...[
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 12,
                          color: Color(0xFF94A3B8),
                        ),
                        SizedBox(width: 2.w),
                        Expanded(
                          child: Text(
                            item.location!,
                            style: TextStyle(
                              fontSize: 10.sp,
                              color: const Color(0xFF94A3B8),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 30.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80.r,
              height: 80.r,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0).withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.search_off_rounded,
                size: 42,
                color: Color(0xFF94A3B8),
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              "No Products Found",
              style: TextStyle(
                fontSize: 17.sp,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1E293B),
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              _currentQuery.isNotEmpty
                  ? "We couldn't find any results matching '$_currentQuery'.\nTry checking the spelling or using broader search terms."
                  : "No products available in this category.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5.sp,
                color: const Color(0xFF64748B),
                height: 1.4,
              ),
            ),
            SizedBox(height: 20.h),
            ElevatedButton.icon(
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _currentQuery = '';
                  _selectedCategory = SearchCategoryFilter.all;
                });
              },
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text("View All Products"),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF02487C),
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.r),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
