import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/location_controller.dart';
import 'package:mymediator/providers/api_controller.dart';

class HomeWebHeader extends ConsumerStatefulWidget {
  final VoidCallback onMenuTap;
  final VoidCallback onLocationTap;

  const HomeWebHeader({
    super.key,
    required this.onMenuTap,
    required this.onLocationTap,
  });

  @override
  ConsumerState<HomeWebHeader> createState() => _HomeWebHeaderState();
}

class _HomeWebHeaderState extends ConsumerState<HomeWebHeader>
    with SingleTickerProviderStateMixin {
  late AnimationController _bellShakeController;
  late Animation<double> _bellRotation;

  @override
  void initState() {
    super.initState();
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locationController = Get.find<LocationController>();
    final notificationAsync = ref.watch(notificationProvider);

    int notificationCount = 0;
    notificationAsync.whenData((data) {
      notificationCount = data.unreadCount ?? 0;
    });

    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      child: Row(
        children: [
          // ─── Hamburger Menu Button ────────────────────────────────────
          GestureDetector(
            onTap: widget.onMenuTap,
            child: Container(
              width: 38.r,
              height: 38.r,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Icon(
                Icons.menu_rounded,
                color: Color(0xFF02487C),
                size: 20,
              ),
            ),
          ),

          SizedBox(width: 8.w),

          // ─── Brand Logo & Name ────────────────────────────────────────
          Row(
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

          SizedBox(width: 8.w),

          // ─── Location Selector Pill ───────────────────────────────────
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: widget.onLocationTap,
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

          // ─── Notification Bell with Badge ──────────────────────────────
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
