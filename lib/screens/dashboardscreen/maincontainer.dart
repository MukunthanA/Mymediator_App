import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mymediator/widgets/curved_u_tab_bar.dart';
import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/location_controller.dart';
import 'package:mymediator/conts/responsive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mymediator/providers/api_controller.dart';
import 'package:mymediator/providers/drop_down_api/drop_down_api_controller.dart';
import 'package:mymediator/screens/dashboardscreen/sell_screen/property_forms/whatsapp_float_button.dart';
import 'package:mymediator/screens/dashboardscreen/home_menu_drawer.dart';
import 'package:mymediator/widgets/ads_widgets.dart';

class MainDrawerController extends GetxController {
  final List<GlobalKey<ScaffoldState>> _scaffoldKeys = [];

  void registerKey(GlobalKey<ScaffoldState> key) {
    _scaffoldKeys.remove(key);
    _scaffoldKeys.add(key);
  }

  void unregisterKey(GlobalKey<ScaffoldState> key) {
    _scaffoldKeys.remove(key);
  }

  bool openDrawer() {
    for (int i = _scaffoldKeys.length - 1; i >= 0; i--) {
      final state = _scaffoldKeys[i].currentState;
      if (state != null && state.mounted) {
        state.openDrawer();
        return true;
      }
    }
    return false;
  }
}

class MainContainer extends ConsumerStatefulWidget {
  final Widget child;

  const MainContainer({super.key, required this.child});

  @override
  ConsumerState<MainContainer> createState() => _MainContainerState();
}

class _MainContainerState extends ConsumerState<MainContainer> {
  late final GlobalKey<ScaffoldState> _scaffoldKey;
  int _currentIndex = 0;

  final List<String> _routes = [
    RouterConts.dashboard,
    RouterConts.Wishlist,
    RouterConts.sell,
    RouterConts.packagescreen,
    RouterConts.profilemainpage
  ];

  final List<String> _labels = [
    "Home",
    "Wishlist",
    "Sell",
    "Package",
    "Profile"
  ];

  @override
  void initState() {
    super.initState();
    _scaffoldKey = GlobalKey<ScaffoldState>();
    if (!Get.isRegistered<MainDrawerController>()) {
      Get.put(MainDrawerController(), permanent: true);
    }
    Get.find<MainDrawerController>().registerKey(_scaffoldKey);
    _updateCurrentIndex();
    PopupAdScheduler.schedulePopupAd();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) {
        ref.invalidate(profileProvider);
      }
      if (Get.isRegistered<LocationController>()) {
        final loc = Get.find<LocationController>();
        await loc.isInitialized;
        if (!loc.hasUserSavedLocation) {
          loc.fetchCurrentLocation();
        }
      }
    });
  }

  @override
  void dispose() {
    if (Get.isRegistered<MainDrawerController>()) {
      Get.find<MainDrawerController>().unregisterKey(_scaffoldKey);
    }
    super.dispose();
  }

  void _updateCurrentIndex() {
    String currentRoute = Get.currentRoute;
    int index = _routes.indexOf(currentRoute);

    if (index != -1) {
      if (_currentIndex != index) {
        setState(() {
          _currentIndex = index;
        });
      }
    } else {
      final routeLower = currentRoute.toLowerCase();
      int newIndex = 0;
      if (routeLower.contains('sell') ||
          currentRoute == RouterConts.sellsubcat ||
          currentRoute == RouterConts.electronicsform ||
          currentRoute == RouterConts.saleform ||
          currentRoute == RouterConts.rentform ||
          currentRoute == RouterConts.landform ||
          currentRoute == RouterConts.rentshopform ||
          currentRoute == RouterConts.saleshopsform ||
          currentRoute == RouterConts.carsform ||
          currentRoute == RouterConts.sellbikesub1 ||
          currentRoute == RouterConts.bikeform1 ||
          currentRoute == RouterConts.bikeform2 ||
          currentRoute == RouterConts.bikeform3) {
        newIndex = 2;
      } else if (routeLower.contains('profile') ||
          currentRoute == RouterConts.profilemydetails ||
          currentRoute == RouterConts.profilepropertydetails ||
          currentRoute == RouterConts.profilesubcription ||
          currentRoute == RouterConts.profilePrivacypolicy ||
          currentRoute == RouterConts.profilenotification ||
          currentRoute == RouterConts.userguide ||
          currentRoute == RouterConts.profileenquirylist) {
        newIndex = 4;
      } else if (routeLower.contains('wishlist')) {
        newIndex = 1;
      } else if (routeLower.contains('package')) {
        newIndex = 3;
      } else {
        newIndex = 0;
      }
      if (_currentIndex != newIndex) {
        setState(() {
          _currentIndex = newIndex;
        });
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateCurrentIndex();
  }

  @override
  void didUpdateWidget(covariant MainContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateCurrentIndex();
  }

  bool get _isDetailPage {
    final route = Get.currentRoute.toLowerCase();
    if (route.contains('descripion') ||
        route.contains('cardestails') ||
        route.contains('bikedestails') ||
        route.contains('electroicsdestails') ||
        route.contains('propertydescripion')) {
      return true;
    }
    final childName = widget.child.runtimeType.toString().toLowerCase();
    if (childName.contains('propertydetails') ||
        childName.contains('cardetails') ||
        childName.contains('bikedetails') ||
        childName.contains('electronicsdetails')) {
      return true;
    }
    return false;
  }

  void navigateToTabAndRefresh(int index) {
    if (index == _currentIndex &&
        index < _routes.length &&
        Get.currentRoute == _routes[index]) {
      return;
    }

    setState(() {
      _currentIndex = index;
    });

    // Invalidate providers to refetch API
    ref.invalidate(profileProvider);
    ref.invalidate(propertyPopularProvider(0));
    ref.invalidate(mostorrecentProvider);
    ref.invalidate(electronicsPopularProvider(0));
    ref.invalidate(electronicsMostRecentProvider);
    ref.invalidate(carfreshProvider(0));
    ref.invalidate(carmostorrecentProvider);
    ref.invalidate(bikefreshProvider(0));
    ref.invalidate(bikemostorrecentProvider);
    ref.invalidate(propertyListProvider);
    ref.invalidate(carListProvider);
    ref.invalidate(bikeListProvider);
    ref.invalidate(elecronicsListProvider);
    ref.invalidate(sliderProvider);
    ref.invalidate(sliderByCategoryProvider(1));
    ref.invalidate(sliderByCategoryProvider(2));
    ref.invalidate(sliderByCategoryProvider(3));
    ref.invalidate(sliderByCategoryProvider(4));
    ref.invalidate(fetchbikeBrandProvider);
    ref.invalidate(fetchbikeModelProvider);
    ref.invalidate(enquiryListUserPropertyProvider);
    ref.invalidate(enquiryListUserelectronicProvider);
    ref.invalidate(enquiryListUsercarProvider);
    ref.invalidate(enquiryListUserbikeProvider);
    ref.invalidate(enquiryListvendorbikeProvider);
    ref.invalidate(enquiryListvendorPropertyProvider);
    ref.invalidate(enquiryListvendorelectronicProvider);
    ref.invalidate(enquiryListvendorcarProvider);
    ref.invalidate(notificationProvider);
    ref.invalidate(subscriptionProvider);
    ref.invalidate(subscriptionHistoryProvider);

    // Allow MotionTabBar to finish its smooth wave sliding animation (~280ms)
    // before executing the route transition
    Future.delayed(const Duration(milliseconds: 280), () {
      if (!mounted) return;
      if (index < _routes.length) {
        Get.offAllNamed(_routes[index]);
      }

      // Check location only if user hasn't selected/saved a location
      if (Get.isRegistered<LocationController>()) {
        final loc = Get.find<LocationController>();
        if (!loc.hasUserSavedLocation) {
          loc.fetchCurrentLocation();
        }
      }
    });
  }

  void navigateToHomeAndRefresh() {
    navigateToTabAndRefresh(0);
  }

  @override
  Widget build(BuildContext context) {
    if (Get.isRegistered<MainDrawerController>()) {
      Get.find<MainDrawerController>().registerKey(_scaffoldKey);
    }
    return WillPopScope(
      onWillPop: () async {
        String currentRoute = Get.currentRoute;

        // If the user is on the base route of a tab (other than Dashboard),
        // intercept the back button and navigate them to the Dashboard/Home tab.
        if (_routes.contains(currentRoute) &&
            currentRoute != RouterConts.dashboard) {
          navigateToHomeAndRefresh();
          return false;
        }

        // Otherwise (user is on a sub-page like profile details, or on Dashboard itself),
        // allow the default back button behavior (pop the current screen or exit app).
        return true;
      },
      child: Scaffold(
        key: _scaffoldKey,
        drawer: Consumer(
          builder: (context, ref, _) {
            final profileAsync = ref.watch(profileProvider);
            return HomeMenuDrawer(
              userName: profileAsync.value?.name ?? "User",
              profileImage: (profileAsync.value?.imageUrl.isNotEmpty ?? false)
                  ? profileAsync.value?.imageUrl
                  : null,
              selectedTab: _currentIndex,
              onSelectCategory: (tabIndex, {subcategoryId}) {
                Navigator.of(context).pop();
                navigateToTabAndRefresh(tabIndex);
              },
            );
          },
        ),
        body: Stack(
          children: [
            Row(
              children: [
                if (Responsive.isTablet(context) ||
                    Responsive.isDesktop(context))
                  NavigationRail(
                    selectedIndex: _currentIndex,
                    onDestinationSelected: (index) {
                      navigateToTabAndRefresh(index);
                    },
                    backgroundColor: const Color(0xff02487C),
                    selectedIconTheme:
                        const IconThemeData(color: Colors.white, size: 38),
                    unselectedIconTheme:
                        const IconThemeData(color: Colors.white70, size: 30),
                    labelType: NavigationRailLabelType.all,
                    destinations: const [
                      NavigationRailDestination(
                        icon: Icon(Icons.home_filled),
                        selectedIcon: Icon(Icons.home_filled),
                        label: Text("Home"),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.favorite),
                        selectedIcon: Icon(Icons.favorite),
                        label: Text("Wishlist"),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.add_circle),
                        selectedIcon: Icon(Icons.add_circle),
                        label: Text("Sell"),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.credit_card),
                        selectedIcon: Icon(Icons.credit_card),
                        label: Text("Package"),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.person),
                        selectedIcon: Icon(Icons.person),
                        label: Text("Profile"),
                      ),
                    ],
                  ),
                Expanded(child: widget.child),
              ],
            ),

            // Floating Chat Button (Option 3: Branded bubble with white border) - opens My Chats inbox
            // Hidden on all product detail pages per user requirement
            if (!_isDetailPage)
              Positioned(
                bottom: 95,
                right: 16,
                child: Consumer(
                  builder: (context, ref, _) {
                    final unreadCount =
                        ref.watch(unreadChatCountProvider).value ?? 0;
                    return GestureDetector(
                      onTap: () {
                        Get.toNamed(RouterConts.chatInbox);
                      },
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color(0xFF02487C),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.25),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.center,
                          children: [
                            const Icon(
                              Icons.forum_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                            if (unreadCount > 0)
                              Positioned(
                                top: 0,
                                right: 0,
                                child: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE53935),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: Colors.white, width: 1.5),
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

            // Animated WhatsApp floating icon - shows on every page
            const Positioned(
              bottom: 30,
              right: 16,
              child: WhatsAppFloatButton(
                phoneNumber: "917502065825",
                message: "Hello! 👋 How can we help you today?",
              ),
            ),
          ],
        ),
        bottomNavigationBar: Responsive.isMobile(context)
            ? CurvedUNavBar(
                currentIndex: _currentIndex,
                icons: const [
                  Icons.home,
                  Icons.favorite,
                  Icons.add_circle,
                  Icons.credit_card,
                  Icons.person,
                ],
                barColor: const Color(0xFF02487C),
                activeIconColor: const Color(0xFF02487C),
                activeRingColor: const Color(0xFF02487C),
                inactiveIconColor: Colors.white,
                barHeight: 64.0,
                onTap: (index) {
                  navigateToTabAndRefresh(index);
                },
              )
            : null,
      ),
    );
  }
}