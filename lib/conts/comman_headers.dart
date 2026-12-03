import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_place/google_place.dart';
import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/comman_location.dart';
import 'package:mymediator/conts/location_controller.dart';
import 'package:mymediator/providers/api_controller.dart';
import 'package:mymediator/screens/dashboardscreen/home_menu_drawer.dart';
import 'package:mymediator/screens/dashboardscreen/maincontainer.dart';

class CommonHeader extends ConsumerStatefulWidget {
  final String? userName;
  final String? profileImage;
  final VoidCallback? onLocationTap;
  final VoidCallback? onBackTap;
  final VoidCallback? onMenuTap;
  final bool? showBack;
  final String? pageTitle;

  const CommonHeader({
    super.key,
    this.userName,
    this.onLocationTap,
    this.profileImage,
    this.onBackTap,
    this.onMenuTap,
    this.showBack,
    this.pageTitle,
  });

  @override
  ConsumerState<CommonHeader> createState() => _CommonHeaderState();
}

class _CommonHeaderState extends ConsumerState<CommonHeader>
    with SingleTickerProviderStateMixin {
  late AnimationController _bellShakeController;
  late Animation<double> _bellRotation;

  // Fallback location variables if onLocationTap is not provided
  late GooglePlace _googlePlace;
  final TextEditingController _addressController = TextEditingController();
  final ValueNotifier<String?> _addressError = ValueNotifier<String?>(null);
  final List<AutocompletePrediction> _predictions = [];

  @override
  void initState() {
    super.initState();
    _googlePlace = GooglePlace("AIzaSyDpAwWixX0RpZRLKOibcQmEVS65XVVM_mY");

    _bellShakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _bellRotation = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.1), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 0.1, end: -0.1), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -0.1, end: 0.08), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 0.08, end: -0.05), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -0.05, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(
      parent: _bellShakeController,
      curve: Curves.easeInOut,
    ));

    // Periodic bell shake
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) _bellShakeController.forward();
    });
  }

  @override
  void dispose() {
    _bellShakeController.dispose();
    _addressController.dispose();
    _addressError.dispose();
    super.dispose();
  }

  void _handleLocationTap() {
    if (widget.onLocationTap != null) {
      widget.onLocationTap!();
    } else {
      showLocationPopup(
        context: context,
        googlePlace: _googlePlace,
        addressController: _addressController,
        addressError: _addressError,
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
  }

  void _openMenuDrawer(BuildContext context) {
    if (widget.onMenuTap != null) {
      widget.onMenuTap!();
      return;
    }

    final scaffold = Scaffold.maybeOf(context);
    if (scaffold != null && scaffold.hasDrawer) {
      scaffold.openDrawer();
      return;
    }

    if (Get.isRegistered<MainDrawerController>()) {
      final opened = Get.find<MainDrawerController>().openDrawer();
      if (opened) return;
    }

    // Open HomeMenuDrawer if the current page Scaffold has no drawer
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'MenuDrawer',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (ctx, anim1, anim2) {
        return Align(
          alignment: Alignment.centerLeft,
          child: Material(
            color: Colors.transparent,
            child: Consumer(
              builder: (consumerContext, consumerRef, _) {
                final profileAsync = consumerRef.watch(profileProvider);
                final name =
                    widget.userName ?? profileAsync.value?.name ?? "User";
                final image = widget.profileImage ??
                    ((profileAsync.value?.imageUrl.isNotEmpty ?? false)
                        ? profileAsync.value?.imageUrl
                        : null);

                return HomeMenuDrawer(
                  userName: name,
                  profileImage: image,
                  selectedTab: 0,
                  onSelectCategory: (tabIndex, {subcategoryId}) {
                    Navigator.of(ctx).pop();
                    Get.offAllNamed(RouterConts.dashboard);
                  },
                );
              },
            ),
          ),
        );
      },
      transitionBuilder: (ctx, anim1, anim2, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(-1.0, 0.0),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: anim1,
            curve: Curves.easeOutCubic,
          )),
          child: child,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final locationController = Get.find<LocationController>();
    final notificationAsync = ref.watch(notificationProvider);

    int notificationCount = 0;
    notificationAsync.whenData((data) {
      notificationCount = data.unreadCount ?? 0;
    });

    final String cleanRoute = Get.currentRoute.split('?').first;
    final bool isMainTabRoute = cleanRoute == RouterConts.dashboard ||
        cleanRoute == RouterConts.home ||
        cleanRoute == RouterConts.Wishlist ||
        cleanRoute == RouterConts.sell ||
        cleanRoute == RouterConts.packagescreen ||
        cleanRoute == RouterConts.profilemainpage;

    final bool canGoBack = widget.showBack ??
        (widget.onBackTap != null || (!isMainTabRoute && Navigator.of(context).canPop()));

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1),
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      child: Row(
        children: [
          // ─── Leading Button (Back or Menu) ──────────────────────────
          GestureDetector(
            onTap: () {
              if (widget.onBackTap != null) {
                widget.onBackTap!();
              } else if (canGoBack) {
                final modalRoute = ModalRoute.of(context);
                final bool canSafelyPop = (modalRoute != null && !modalRoute.isFirst) &&
                    (Navigator.of(context).canPop() || (Get.key.currentState?.canPop() ?? false));

                if (canSafelyPop &&
                    Get.previousRoute.isNotEmpty &&
                    Get.previousRoute != RouterConts.flashScreen &&
                    Get.previousRoute != RouterConts.loginScreen) {
                  Get.back();
                } else {
                  Get.offAllNamed(RouterConts.dashboard);
                }
              } else if (widget.onMenuTap != null) {
                widget.onMenuTap!();
              } else {
                _openMenuDrawer(context);
              }
            },
            child: Container(
              width: 38.r,
              height: 38.r,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Icon(
                canGoBack ? Icons.arrow_back_ios_new_rounded : Icons.menu_rounded,
                color: const Color(0xFF02487C),
                size: canGoBack ? 18 : 20,
              ),
            ),
          ),

          SizedBox(width: 8.w),

          // ─── Brand Logo & Name ──────────────────────────────────────
          GestureDetector(
            onTap: () {
              // Clicking logo navigates to dashboard home
              Get.offAllNamed(RouterConts.dashboard);
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  "assets/images/mymediatorlogo.png",
                  width: 28.r,
                  height: 28.r,
                  fit: BoxFit.contain,
                ),
                SizedBox(width: 6.w),
                Text(
                  "MyMediator",
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: const Color(0xFF02487C),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(width: 8.w),

          // ─── Location Selector Pill ─────────────────────────────────
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: _handleLocationTap,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: Color(0xFF02487C),
                        size: 13,
                      ),
                      SizedBox(width: 3.w),
                      Flexible(
                        child: Obx(() {
                          final address =
                              locationController.currentAddress.value;
                          final isPlaceholder = address.isEmpty ||
                              address.contains("Permission") ||
                              address.contains("denied") ||
                              address.contains("Failed");
                          final isLoading =
                              address == "Getting your location...";

                          final display = isLoading
                              ? "Locating..."
                              : isPlaceholder
                                  ? "Location"
                                  : address;

                          return Text(
                            display,
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          );
                        }),
                      ),
                      SizedBox(width: 2.w),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 13,
                        color: Colors.black45,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SizedBox(width: 8.w),

          // ─── Notification Bell with Badge ────────────────────────────
          GestureDetector(
            onTap: () {
              _bellShakeController.reset();
              _bellShakeController.forward();
              Future.delayed(const Duration(milliseconds: 250), () {
                Get.toNamed(RouterConts.profilenotification);
              });
            },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedBuilder(
                  animation: _bellRotation,
                  builder: (context, child) {
                    return Transform.rotate(
                      angle: _bellRotation.value,
                      alignment: Alignment.topCenter,
                      child: child,
                    );
                  },
                  child: Container(
                    width: 38.r,
                    height: 38.r,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: const Icon(
                      Icons.notifications_outlined,
                      size: 20,
                      color: Color(0xFF02487C),
                    ),
                  ),
                ),
                if (notificationCount > 0)
                  Positioned(
                    top: -2,
                    right: -2,
                    child: Container(
                      padding: const EdgeInsets.all(3.5),
                      decoration: const BoxDecoration(
                        color: Color(0xFFEF4444),
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        notificationCount > 99
                            ? "99+"
                            : notificationCount.toString(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 8.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          height: 1.0,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
