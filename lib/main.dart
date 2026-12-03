import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';


import 'firebase_options.dart';
import 'Routes/router.dart';
import 'Routes/Router_conts.dart';
import 'conts/location_controller.dart';
import 'conts/network_controller.dart';
import 'widgets/no_internet_widget.dart';
import 'widgets/fast_cached_image.dart';
import 'conts/facebook_analytics_service.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'widgets/ads_widgets.dart';

/// 🔔 GLOBAL NOTIFICATION PLUGIN
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

/// 🔔 Background Message Handler
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  debugPrint("🔔 Background Message: ${message.notification?.title}");
}

/// 🔔 Create Notification Channel
Future<void> setupNotificationChannel() async {
  const AndroidNotificationChannel channel = AndroidNotificationChannel(
    "mymediator_channel",
    "MyMediator Notifications",
    description: "Default notification channel for MyMediator",
    importance: Importance.max,
  );

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);
}

void main() async {
  HttpOverrides.global = MyHttpOverrides();
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  PaintingBinding.instance.imageCache.maximumSize = 2500;
  PaintingBinding.instance.imageCache.maximumSizeBytes = 250 << 20; // 250 MB
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // ⚡ Warm up disk cache directory early so home & banner images load in 0ms
  FastCachedImage.getCacheDir();


  /// 1️⃣ Firebase initialize
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  /// 2️⃣ Initialize Local Notifications
  const AndroidInitializationSettings initSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initSettings =
      InitializationSettings(android: initSettingsAndroid);

  await flutterLocalNotificationsPlugin.initialize(initSettings);

  /// 3️⃣ Create Notification Channel
  await setupNotificationChannel();

  /// 4️⃣ Background handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  /// 5️⃣ Register LocationController globally 🔥🔥🔥
  if (!Get.isRegistered<LocationController>()) {
    Get.put(LocationController(), permanent: true);
  }

  /// 6️⃣ Register NetworkController globally 🔥🔥🔥
  if (!Get.isRegistered<NetworkController>()) {
    Get.put(NetworkController(), permanent: true);
  }

  /// 6️⃣ App orientation & UI setup
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  /// 7️⃣ Initialize Facebook / Meta Analytics
  await FacebookAnalyticsService.initialize();

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  @override
  void initState() {
    super.initState();
    _initFCM();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkForUpdate();
    });
  }

  Future<void> _checkForUpdate() async {
    if (!Platform.isAndroid) return;
    try {
      debugPrint("🔔 In-App Update (RemoteConfig): Checking for updates...");
      
      final FirebaseRemoteConfig remoteConfig = FirebaseRemoteConfig.instance;
      
      // Set settings (short fetch interval for testing updates instantly)
      await remoteConfig.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval: const Duration(seconds: 10),
      ));

      // Fetch and activate values from Firebase Remote Config
      await remoteConfig.fetchAndActivate();

      // Retrieve min_version_code parameter (defaults to 0 if not set)
      final int minVersionCode = remoteConfig.getInt('min_version_code');
      debugPrint("🔔 In-App Update (RemoteConfig): Minimum required version code is $minVersionCode");

      // Get current app version code
      final PackageInfo packageInfo = await PackageInfo.fromPlatform();
      final int currentVersionCode = int.tryParse(packageInfo.buildNumber) ?? 0;
      debugPrint("🔔 In-App Update (RemoteConfig): Current installed version code is $currentVersionCode");

      // Compare and trigger update if current < minVersionCode
      if (currentVersionCode < minVersionCode) {
        debugPrint("🔔 In-App Update (RemoteConfig): Update required!");
        _showUpdateDialog();
      } else {
        debugPrint("🔔 In-App Update (RemoteConfig): App is up to date.");
      }
    } catch (e) {
      debugPrint("🔔 In-App Update (RemoteConfig) Error: $e");
    }
  }

  void _showUpdateDialog() {
    Get.defaultDialog(
      title: "Update Required",
      titleStyle: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 18,
      ),
      contentPadding: const EdgeInsets.all(20),
      barrierDismissible: false,
      onWillPop: () async => false, // Prevent dismissal using back button on Android
      content: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.system_update_rounded,
            size: 60,
            color: Colors.blue,
          ),
          SizedBox(height: 16),
          Text(
            "A new version of the app is available. Please update to the latest version to continue.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14),
          ),
        ],
      ),
      confirm: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: () async {
            final Uri playStoreUri = Uri.parse(
              "https://play.google.com/store/apps/details?id=com.amrithaa.mymediator"
            );
            if (await canLaunchUrl(playStoreUri)) {
              await launchUrl(playStoreUri, mode: LaunchMode.externalApplication);
            } else {
              debugPrint("Could not launch Play Store URL");
            }
          },
          child: const Text("UPDATE NOW"),
        ),
      ),
    );
  }

  /// 🔔 FCM INITIALIZATION
  Future<void> _initFCM() async {
    // Permissions
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    debugPrint('🔔 Permission Status: ${settings.authorizationStatus}');

  
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      RemoteNotification? notification = message.notification;
      AndroidNotification? android = message.notification?.android;

      if (notification != null && android != null) {
        flutterLocalNotificationsPlugin.show(
          notification.hashCode,
          notification.title,
          notification.body,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              "mymediator_channel",
              "MyMediator Notifications",
              importance: Importance.max,
              priority: Priority.high,
              icon: '@mipmap/ic_launcher',
            ),
          ),
        );
      }
    });

    /// 🔔 Notification Click (App in background)
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      debugPrint("📲 Notification Clicked: ${message.data}");
    });
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          initialRoute: RouterConts.flashScreen,
          getPages: AppRoutes.routes,
          defaultTransition: Transition.fadeIn,
          builder: (context, child) {
            return Stack(
              children: [
                child ?? const SizedBox.shrink(),
                Obx(() {
                  final networkController = Get.isRegistered<NetworkController>()
                      ? Get.find<NetworkController>()
                      : null;
                  if (networkController != null &&
                      !networkController.isConnected.value) {
                    return Positioned.fill(
                      child: Material(
                        color: Colors.white,
                        child: NoInternetScreen(
                          onRetryAsync: () async {
                            final connected =
                                await networkController.checkConnectionNow();
                            if (!connected) {
                              Fluttertoast.showToast(
                                msg: "Still offline. Please check your internet connection.",
                                toastLength: Toast.LENGTH_SHORT,
                                gravity: ToastGravity.BOTTOM,
                                backgroundColor: const Color(0xFF1E293B),
                                textColor: Colors.white,
                              );
                            }
                          },
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }),
              ],
            );
          },
        );
      },
    );
  }
}

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..userAgent =
          'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36';
  }
}
