import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/app_assets.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/models/catgories_model.dart';
import 'package:mymediator/models/subcatorgies_model.dart';
import 'package:mymediator/providers/api_controller.dart';
import 'package:mymediator/widgets/fast_cached_image.dart';

class HomeMenuDrawer extends ConsumerStatefulWidget {
  final String userName;
  final String? profileImage;
  final int selectedTab;
  final Function(int tabIndex, {String? subcategoryId}) onSelectCategory;

  const HomeMenuDrawer({
    super.key,
    required this.userName,
    this.profileImage,
    required this.selectedTab,
    required this.onSelectCategory,
  });

  @override
  ConsumerState<HomeMenuDrawer> createState() => _HomeMenuDrawerState();
}

class _HomeMenuDrawerState extends ConsumerState<HomeMenuDrawer> {
  final Map<int, ExpansionTileController> _controllers = {};
  int? _expandedCategoryId;

  ExpansionTileController _getController(int id) {
    return _controllers.putIfAbsent(id, () => ExpansionTileController());
  }

  void _handleExpansion(int id, bool isExpanded) {
    if (isExpanded) {
      // Accordion effect: Close any already open category
      for (final entry in _controllers.entries) {
        if (entry.key != id) {
          try {
            if (entry.value.isExpanded) {
              entry.value.collapse();
            }
          } catch (_) {}
        }
      }
      setState(() {
        _expandedCategoryId = id;
      });
    } else {
      if (_expandedCategoryId == id) {
        setState(() {
          _expandedCategoryId = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 270.w,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            // ─── Drawer Header ─────────────────────────────────────────────
            Container(
              padding: EdgeInsets.fromLTRB(16.w, 50.h, 16.w, 18.h),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF02487C), Color(0xFF012A48)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 38.r,
                    height: 38.r,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    padding: EdgeInsets.all(4.r),
                    alignment: Alignment.center,
                    child: Image.asset(
                      "assets/images/mymediatorlogo.png",
                      fit: BoxFit.contain,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "MyMediator Menu",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          "Browse categories & listings",
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      padding: EdgeInsets.all(6.r),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ─── Scrollable Menu Content ───────────────────────────────────
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                children: [
                  // User Profile Card
                  InkWell(
                    onTap: () {
                      Navigator.of(context).pop();
                      if (widget.onSelectCategory != null) {
                        widget.onSelectCategory!(4);
                      } else {
                        Get.offAllNamed(RouterConts.profilemainpage);
                      }
                    },
                    borderRadius: BorderRadius.circular(12.r),
                    child: Container(
                      padding: EdgeInsets.all(12.r),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 36.r,
                            height: 36.r,
                            decoration: const BoxDecoration(
                              color: Color(0xFFEFF6FF),
                              shape: BoxShape.circle,
                            ),
                            child: ClipOval(
                              child: (widget.profileImage != null &&
                                      widget.profileImage!.trim().isNotEmpty)
                                  ? FastCachedImage(
                                      imageUrl: widget.profileImage!.trim(),
                                      width: 36.r,
                                      height: 36.r,
                                      fit: BoxFit.cover,
                                      placeholder: Center(
                                        child: Icon(
                                          Icons.person,
                                          size: 20.r,
                                          color: const Color(0xFF02487C),
                                        ),
                                      ),
                                      errorWidget: Center(
                                        child: Icon(
                                          Icons.person,
                                          size: 20.r,
                                          color: const Color(0xFF02487C),
                                        ),
                                      ),
                                    )
                                  : Center(
                                      child: Icon(
                                        Icons.person,
                                        size: 20.r,
                                        color: const Color(0xFF02487C),
                                      ),
                                    ),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.userName.isNotEmpty
                                      ? widget.userName
                                      : "Welcome!",
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.black,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  "Manage profile & listings",
                                  style: TextStyle(
                                    fontSize: 10.sp,
                                    color: Colors.black45,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: Colors.black38,
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 12.h),

                  // Quick Action Buttons (Sell / User Guide)
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.of(context).pop();
                            if (widget.onSelectCategory != null) {
                              widget.onSelectCategory!(2);
                            } else {
                              Get.offAllNamed(RouterConts.sell);
                            }
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 9.h),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF59E0B),
                              borderRadius: BorderRadius.circular(10.r),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.06),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.add_circle_outline,
                                  size: 15,
                                  color: Colors.black87,
                                ),
                                SizedBox(width: 5.w),
                                Text(
                                  "Post Free Ad",
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.of(context).pop();
                            Get.toNamed(RouterConts.userguide);
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 9.h),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(10.r),
                              border: Border.all(
                                  color: const Color(0xFFBFDBFE)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.help_outline_rounded,
                                  size: 15,
                                  color: Color(0xFF02487C),
                                ),
                                SizedBox(width: 5.w),
                                Text(
                                  "User Guide",
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF02487C),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 16.h),

                  // ─── CATEGORIES HEADER ─────────────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "CATEGORIES",
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                          color: Colors.black45,
                        ),
                      ),
                      Text(
                        "Tap to switch",
                        style: TextStyle(
                          fontSize: 10.sp,
                          color: const Color(0xFF02487C),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 8.h),

                  // Dynamic categories from DB
                  ..._buildDynamicCategories(),

                  SizedBox(height: 16.h),

                  // ─── Additional Quick Links ────────────────────────────
                  const Divider(color: Color(0xFFF1F5F9)),
                  SizedBox(height: 6.h),

                  _buildDrawerLink(
                    icon: Icons.person_outline_rounded,
                    title: "My Profile",
                    onTap: () {
                      Navigator.of(context).pop();
                      if (widget.onSelectCategory != null) {
                        widget.onSelectCategory!(4);
                      } else {
                        Get.offAllNamed(RouterConts.profilemainpage);
                      }
                    },
                  ),
                  _buildDrawerLink(
                    icon: Icons.favorite_border_rounded,
                    title: "My Wishlist",
                    onTap: () {
                      Navigator.of(context).pop();
                      if (widget.onSelectCategory != null) {
                        widget.onSelectCategory!(1);
                      } else {
                        Get.offAllNamed(RouterConts.Wishlist);
                      }
                    },
                  ),
                  _buildDrawerLink(
                    icon: Icons.card_membership_rounded,
                    title: "Subscription Packages",
                    onTap: () {
                      Navigator.of(context).pop();
                      if (widget.onSelectCategory != null) {
                        widget.onSelectCategory!(3);
                      } else {
                        Get.offAllNamed(RouterConts.packagescreen);
                      }
                    },
                  ),
                  _buildDrawerLink(
                    icon: Icons.shield_outlined,
                    title: "Privacy Policy",
                    onTap: () {
                      Navigator.of(context).pop();
                      Get.toNamed(RouterConts.profilePrivacypolicy);
                    },
                  ),
                  _buildDrawerLink(
                    icon: Icons.description_outlined,
                    title: "Terms & Conditions",
                    onTap: () {
                      Navigator.of(context).pop();
                      Get.toNamed(RouterConts.profileterms);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildDynamicCategories() {
    final categoriesAsync = ref.watch(catgoriesProvider);
    final defaultCategories = [
      CategoryData(id: 1, name: "Property", image: ""),
      CategoryData(id: 2, name: "Electronics", image: ""),
      CategoryData(id: 3, name: "Cars", image: ""),
      CategoryData(id: 4, name: "Bikes", image: ""),
    ];

    final categories = (categoriesAsync.value != null && categoriesAsync.value!.isNotEmpty)
        ? categoriesAsync.value!
        : defaultCategories;

    final widgets = <Widget>[];
    for (int i = 0; i < categories.length; i++) {
      if (i > 0) {
        widgets.add(SizedBox(height: 6.h));
      }
      widgets.add(_buildDynamicCategoryTile(categories[i], i));
    }
    return widgets;
  }

  Widget _buildDynamicCategoryTile(CategoryData category, int index) {
    final isSelected = _isCategorySelected(category, index);
    final iconAsset = _getCategoryIcon(category.name);
    final controller = _getController(category.id);

    return Container(
      decoration: BoxDecoration(
        color: isSelected
            ? const Color(0xFF02487C).withOpacity(0.04)
            : Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: isSelected
              ? const Color(0xFF02487C).withOpacity(0.3)
              : const Color(0xFFE2E8F0),
        ),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          controller: controller,
          initiallyExpanded: isSelected,
          onExpansionChanged: (expanded) => _handleExpansion(category.id, expanded),
          tilePadding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 0),
          leading: Container(
            width: 32.r,
            height: 32.r,
            padding: EdgeInsets.all(5.r),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFF02487C).withOpacity(0.1)
                  : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Image.asset(iconAsset, fit: BoxFit.contain),
          ),
          title: Text(
            category.name,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
              color: isSelected ? const Color(0xFF02487C) : AppColors.black,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isSelected)
                Container(
                  margin: EdgeInsets.only(right: 6.w),
                  padding:
                      EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFF02487C),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Text(
                    "Active",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 8.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              Icon(
                _expandedCategoryId == category.id
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: Colors.black45,
              ),
            ],
          ),
          children: [
            Container(
              padding: EdgeInsets.fromLTRB(14.w, 4.h, 14.w, 8.h),
              decoration: const BoxDecoration(
                color: Color(0xFFF8FAFC),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                ),
              ),
              child: Column(
                children: [
                  // Main Category Tap
                  InkWell(
                    onTap: () => _navigateCategory(category),
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 6.h),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.grid_view_rounded,
                            size: 14,
                            color: Color(0xFF02487C),
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            "View All ${category.name}",
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF02487C),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(color: Color(0xFFE2E8F0), height: 8),
                  Consumer(
                    builder: (context, subRef, _) {
                      final subAsync = subRef.watch(subcatgoriesProvider(category.id));
                      return subAsync.when(
                        data: (subcategories) {
                          final subsToShow = subcategories.isNotEmpty
                              ? subcategories
                              : _getFallbackSubcategoryObjects(category.name);

                          if (subsToShow.isEmpty) {
                            return Padding(
                              padding: EdgeInsets.symmetric(vertical: 8.h),
                              child: Text(
                                "No subcategories",
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: Colors.black45,
                                ),
                              ),
                            );
                          }

                          return Column(
                            children: subsToShow.map(
                              (sub) => InkWell(
                                onTap: () => _navigateSubcategory(category, sub.id.toString()),
                                child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 6.h),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          sub.name,
                                          style: TextStyle(
                                            fontSize: 11.5.sp,
                                            color: Colors.black87,
                                          ),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.arrow_forward_ios_rounded,
                                        size: 10,
                                        color: Colors.black26,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ).toList(),
                          );
                        },
                        loading: () => Padding(
                          padding: EdgeInsets.symmetric(vertical: 10.h),
                          child: const Center(
                            child: SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        ),
                        error: (_, __) {
                          final fallbackSubs = _getFallbackSubcategoryObjects(category.name);
                          return Column(
                            children: fallbackSubs.map(
                              (sub) => InkWell(
                                onTap: () => _navigateSubcategory(category, sub.id.toString()),
                                child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 6.h),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          sub.name,
                                          style: TextStyle(
                                            fontSize: 11.5.sp,
                                            color: Colors.black87,
                                          ),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.arrow_forward_ios_rounded,
                                        size: 10,
                                        color: Colors.black26,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ).toList(),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isCategorySelected(CategoryData category, int index) {
    if (widget.selectedTab == index) return true;
    final lower = category.name.toLowerCase();
    if (widget.selectedTab == 0 && lower.contains("property")) return true;
    if (widget.selectedTab == 1 && lower.contains("electronic")) return true;
    if (widget.selectedTab == 2 && lower.contains("car")) return true;
    if (widget.selectedTab == 3 && lower.contains("bike")) return true;
    return false;
  }

  String _getCategoryIcon(String title) {
    final lower = title.toLowerCase();
    if (lower.contains("property")) return AppAssets.homeproperty;
    if (lower.contains("electronic")) return AppAssets.homeelectronics;
    if (lower.contains("car")) return AppAssets.homeCar;
    if (lower.contains("bike")) return AppAssets.homeBike;
    return AppAssets.homeproperty;
  }

  List<SubcategoryData> _getFallbackSubcategoryObjects(String title) {
    final lower = title.toLowerCase();
    if (lower.contains("property")) {
      return [
        SubcategoryData(id: 1, name: "For Sale: Houses & Apartments", slug: "for-sale-houses-apartments", formtype: "", category: null, imageUrl: ""),
        SubcategoryData(id: 2, name: "For Rent: Houses & Apartments", slug: "for-rent-houses-apartments", formtype: "", category: null, imageUrl: ""),
        SubcategoryData(id: 3, name: "Lands & Plots", slug: "lands-plots", formtype: "", category: null, imageUrl: ""),
        SubcategoryData(id: 4, name: "For Rent: Shops & Offices", slug: "for-rent-shops-offices", formtype: "", category: null, imageUrl: ""),
        SubcategoryData(id: 5, name: "For Sale: Shops & Offices", slug: "for-sale-shops-offices", formtype: "", category: null, imageUrl: ""),
      ];
    } else if (lower.contains("electronic")) {
      return [
        SubcategoryData(id: 1, name: "Mobiles & Tablets", slug: "mobiles-tablets", formtype: "", category: null, imageUrl: ""),
        SubcategoryData(id: 2, name: "Laptops & Computers", slug: "laptops-computers", formtype: "", category: null, imageUrl: ""),
        SubcategoryData(id: 3, name: "TVs, Video & Audio", slug: "tvs-video-audio", formtype: "", category: null, imageUrl: ""),
      ];
    } else if (lower.contains("car")) {
      return [
        SubcategoryData(id: 1, name: "Cars for Sale", slug: "cars-for-sale", formtype: "", category: null, imageUrl: ""),
        SubcategoryData(id: 2, name: "Commercial Vehicles", slug: "commercial-vehicles", formtype: "", category: null, imageUrl: ""),
      ];
    } else if (lower.contains("bike")) {
      return [
        SubcategoryData(id: 1, name: "Motorcycles", slug: "motorcycles", formtype: "", category: null, imageUrl: ""),
        SubcategoryData(id: 2, name: "Scooters", slug: "scooters", formtype: "", category: null, imageUrl: ""),
        SubcategoryData(id: 3, name: "Bicycles", slug: "bicycles", formtype: "", category: null, imageUrl: ""),
        SubcategoryData(id: 20, name: "Electric Bikes", slug: "electric-bikes", formtype: "", category: null, imageUrl: ""),
      ];
    }
    return [];
  }

  void _navigateCategory(CategoryData category) {
    Navigator.of(context).pop();
    final lower = category.name.toLowerCase();
    if (lower.contains("property")) {
      Get.toNamed(RouterConts.propertylist);
    } else if (lower.contains("electronic")) {
      Get.toNamed(RouterConts.listElectroics, parameters: {'id': category.id.toString()});
    } else if (lower.contains("car")) {
      Get.toNamed(RouterConts.listcar, parameters: {'id': category.id.toString()});
    } else if (lower.contains("bike")) {
      Get.toNamed(RouterConts.listbike, parameters: {'id': category.id.toString()});
    } else {
      Get.toNamed(RouterConts.propertylist);
    }
  }

  void _navigateSubcategory(CategoryData category, String subId) {
    Navigator.of(context).pop();
    final lower = category.name.toLowerCase();
    if (lower.contains("property")) {
      Get.toNamed(RouterConts.propertylist, arguments: {'subcategory_id': subId});
    } else if (lower.contains("electronic")) {
      Get.toNamed(RouterConts.listElectroics, parameters: {'id': category.id.toString()}, arguments: {'subcategory_id': subId});
    } else if (lower.contains("car")) {
      Get.toNamed(RouterConts.listcar, parameters: {'id': category.id.toString()}, arguments: {'subcategory_id': subId});
    } else if (lower.contains("bike")) {
      Get.toNamed(RouterConts.listbike, parameters: {'id': category.id.toString()}, arguments: {'subcategory_id': subId});
    } else {
      Get.toNamed(RouterConts.propertylist, arguments: {'subcategory_id': subId});
    }
  }

  Widget _buildDrawerLink({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 4.h),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8.r),
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: 8.h,
            horizontal: 6.w,
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: Colors.black54),
              SizedBox(width: 12.w),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12.5.sp,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: Colors.black26,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
