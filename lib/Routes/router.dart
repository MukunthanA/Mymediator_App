import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_navigation/src/routes/get_route.dart';
import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/screens/Auth/Otp_screen.dart';
import 'package:mymediator/screens/Auth/forgot_otp_screen.dart';
import 'package:mymediator/screens/Auth/forgot_pass_mobile_screen.dart';
import 'package:mymediator/screens/Auth/forgot_password_screen.dart';
import 'package:mymediator/screens/Auth/login_screen.dart';
import 'package:mymediator/screens/Auth/signup_screen.dart';
import 'package:mymediator/screens/Introscreens/Flash_screen.dart';
import 'package:mymediator/screens/dashboardscreen/Enqurie_form/enqurie_form.dart';

import 'package:mymediator/screens/dashboardscreen/bike_post_details.dart';

import 'package:mymediator/screens/dashboardscreen/car_details.dart';
import 'package:mymediator/screens/dashboardscreen/bike_descripition.dart';
import 'package:mymediator/screens/dashboardscreen/car_post_details.dart';
import 'package:mymediator/screens/dashboardscreen/list_items/list_bike.dart';
import 'package:mymediator/screens/dashboardscreen/list_items/list_car.dart';
import 'package:mymediator/screens/dashboardscreen/profile_screens/change_password.dart';
import 'package:mymediator/screens/dashboardscreen/profile_screens/terms_screen.dart';
import 'package:mymediator/screens/dashboardscreen/profile_screens/user_guide.dart';
import 'package:mymediator/screens/dashboardscreen/subcatorgies_screen.dart';
import 'package:mymediator/screens/dashboardscreen/electroics_details.dart';
import 'package:mymediator/screens/dashboardscreen/list_items/list_electroics.dart';
import 'package:mymediator/screens/dashboardscreen/list_items/list_property.dart';
import 'package:mymediator/screens/dashboardscreen/package/package_screen.dart';
import 'package:mymediator/screens/dashboardscreen/post_profile.dart';
import 'package:mymediator/screens/dashboardscreen/profile_screens/enquiry_list.dart';
import 'package:mymediator/screens/dashboardscreen/profile_screens/my_details_page.dart';
import 'package:mymediator/screens/dashboardscreen/profile_screens/notification_page.dart';
import 'package:mymediator/screens/dashboardscreen/profile_screens/privacy_policy_page.dart';
import 'package:mymediator/screens/dashboardscreen/profile_screens/profile_main_page.dart';
import 'package:mymediator/screens/dashboardscreen/profile_screens/property_details.dart';
import 'package:mymediator/screens/dashboardscreen/profile_screens/subscription_history_page.dart';
import 'package:mymediator/screens/dashboardscreen/property_details.dart';

import 'package:mymediator/screens/dashboardscreen/sell_screen/Bikes_forms/bike_form_pages1.dart';

import 'package:mymediator/screens/dashboardscreen/sell_screen/Electronics_forms/electronics_form_page.dart';
import 'package:mymediator/screens/dashboardscreen/sell_screen/cars_form/cars_form_page.dart';
import 'package:mymediator/screens/dashboardscreen/dashboard_screen.dart';
import 'package:mymediator/screens/dashboardscreen/homepage_screen.dart';
import 'package:mymediator/screens/dashboardscreen/maincontainer.dart';

import 'package:mymediator/screens/dashboardscreen/sell_screen/map_picker_screen.dart';
import 'package:mymediator/screens/dashboardscreen/sell_screen/sell_subcategory_page.dart';
import 'package:mymediator/screens/dashboardscreen/sell_screen/sell_screen_dashbord.dart';

import 'package:mymediator/screens/dashboardscreen/sell_screen/property_forms/property_forms.dart';
import 'package:mymediator/screens/dashboardscreen/search_screen/search_results_page.dart';
import 'package:mymediator/screens/dashboardscreen/wishlist.dart';
import 'package:mymediator/screens/electronics_post_details.dart';
import 'package:mymediator/screens/chat/chat_inbox_screen.dart';
import 'package:mymediator/screens/chat/chat_detail_screen.dart';
import 'package:mymediator/widgets/no_internet_widget.dart';

class AppRoutes {
  static final routes = [
    // Auth Routes
    GetPage(
      name: RouterConts.flashScreen,
      page: () => const FlashScreen(),
    ),
    GetPage(
      name: RouterConts.loginScreen,
      page: () => const LoginPage(),
    ),
    GetPage(
      name: RouterConts.signupScreen,
      page: () => const SignupPage(),
    ),
    GetPage(
      name: RouterConts.otpScreen,
      page: () => const OtpScreen(),
    ),
    GetPage(
      name: RouterConts.forgototpScreen,
      page: () => const ForgotOtpScreen(),
    ),
    GetPage(
      name: RouterConts.forgotpassword,
      page: () => const ForgotPasswordScreen(),
    ),
    GetPage(
      name: RouterConts.forgotPassmobileScreen,
      page: () => const ForgotPassMobileScreen(),
    ),
    // Dashboard Routes with MainContainer wrapper
    GetPage(
      name: RouterConts.dashboard,
      page: () => const MainContainer(child: HomeScreen(id: 0)),
    ),

    GetPage(
      name: RouterConts.subcatorgiesScreen,
      page: () {
        final arguments = Get.arguments as Map<String, dynamic>?;

        final int categoryId = arguments?['id'] ?? 0;
        final String categoryName = arguments?['name'] ?? '';

        return MainContainer(
          child: SubcatorgiesScreen(
            id: categoryId,
            catcategoryName: categoryName,
          ),
        );
      },
    ),

    GetPage(
      name: RouterConts.home,
      page: () {
        final categoryId = Get.arguments ?? 0;
        return MainContainer(child: HomeScreen(id: categoryId));
      },
    ),

    GetPage(
      name: RouterConts.propertylist,
      page: () => const MainContainer(child: ListPropertyScreen()),
    ),
      GetPage(
      name: RouterConts.userguide,
      page: () => const MainContainer(child: UserGuide()),
    ),
    // e.g., "/list-electronics/:id/:subcategoryId"
    GetPage(
      name: RouterConts.listElectroics, // should match your named route
      page: () {
        final rawId = int.parse(Get.parameters['id'] ?? '2');
        final id = rawId > 0 ? rawId : 2;

        return MainContainer(
          child: ListElectroics(
            id: id,
          ),
        );
      },
    ),
    GetPage(
      name: RouterConts.listcar, // should match your named route
      page: () {
        final rawId = int.parse(Get.parameters['id'] ?? '3');
        final id = rawId > 0 ? rawId : 3;

        return MainContainer(
          child: ListCar(
            id: id,
          ),
        );
      },
    ),
    GetPage(
      name: RouterConts.listbike, // should match your named route
      page: () {
        final rawId = int.parse(Get.parameters['id'] ?? '4');
        final id = rawId > 0 ? rawId : 4;

        return MainContainer(
          child: ListBike(
            id: id,
          ),
        );
      },
    ),
    GetPage(
      name: RouterConts.propertydescripiton,
      page: () {
        final args = Get.arguments as Map<String, dynamic>?;

        final actionslug = args?['actionslug']?.toString() ?? '';
        final formtype = args?['formtype']?.toString() ?? '';
        final mobile = args?['mobile']?.toString() ?? '';

        return MainContainer(
          child: PropertyDetails(
            actionslug: actionslug,
            formtype: formtype,
            mobilenumber: mobile,
          ),
        );
      },
    ),

    GetPage(
        name: RouterConts.cardestails,
        page: () {
          final args = Get.arguments as Map<String, dynamic>?;

          final actionslug = args?['actionslug']?.toString() ?? '';
          final formtype = args?['formtype']?.toString() ?? '';
          final mobile = args?['mobile']?.toString() ?? '';

          return MainContainer(
              child: CarDetails(
            actionslug: actionslug,
            formtype: formtype,
            mobilenumber: mobile,
          ));
        }),
    GetPage(
        name: RouterConts.bikedestails,
        page: () {
          final args = Get.arguments as Map<String, dynamic>?;

          final actionslug = args?['actionslug']?.toString() ?? '';
          final formtype = args?['formtype']?.toString() ?? '';
          final mobile = args?['mobile']?.toString() ?? '';

          return MainContainer(
              child: BikeDescripition(
            actionslug: actionslug,
            formtype: formtype,
            mobilenumber: mobile,
          ));
        }),
    GetPage(
        name: RouterConts.electroicsdestails,
        page: () {
          final args = Get.arguments as Map<String, dynamic>?;

          final actionslug = args?['actionslug']?.toString() ?? '';
          final formtype = args?['formtype']?.toString() ?? '';
          final mobile = args?['mobile']?.toString() ?? '';

          return MainContainer(
              child: ElectroicsDetails(
            actionslug: actionslug,
            formtype: formtype,
            mobilenumber: mobile,
          ));
        }),
    GetPage(
      name: RouterConts.postprofile,
      transition: Transition.noTransition,
      transitionDuration: Duration.zero,
      page: () {
        final int vendorId = Get.arguments ?? 0;
        return MainContainer(
          child: PostProfile(vendorid: vendorId),
        );
      },
    ),
    GetPage(
      name: RouterConts.electronicpost,
      transition: Transition.noTransition,
      transitionDuration: Duration.zero,
      page: () {
        final int vendorId = Get.arguments ?? 0;
        return MainContainer(
          child: ElectronicsPostDetails(vendorid: vendorId),
        );
      },
    ),
    GetPage(
      name: RouterConts.bikepost,
      transition: Transition.noTransition,
      transitionDuration: Duration.zero,
      page: () {
        final int vendorId = Get.arguments ?? 0;
        return MainContainer(
          child: BikePostDetails(vendorid: vendorId),
        );
      },
    ),

    GetPage(
      name: RouterConts.carpost,
      transition: Transition.noTransition,
      transitionDuration: Duration.zero,
      page: () {
        final int vendorId = Get.arguments ?? 0;
        return MainContainer(
          child: CarPostDetails(vendorid: vendorId),
        );
      },
    ),
    GetPage(
      name: RouterConts.enqurieform,
      page: () {
        final args = Get.arguments as Map<String, dynamic>? ?? {};
        return MainContainer(
          child: EnquirynowPage(
            formtype: args['formtype']?.toString() ?? '',
            id: args['id'] is int
                ? args['id'] as int
                : int.tryParse(args['id']?.toString() ?? '0') ?? 0,
            initialMessage: args['message'] as String?,
          ),
        );
      },
    ),

    GetPage(
      name: RouterConts.Wishlist,
      page: () => const MainContainer(child: Wishlist()),
    ),
    GetPage(
      name: RouterConts.sell,
      page: () => const MainContainer(child: SellScreenDashbord()),
    ),

    GetPage(
      name: RouterConts.sellsubcat,
      page: () {
        // Get the arguments with null safety
        final arguments = Get.arguments as Map<String, dynamic>?;
        final int categoryId = arguments?['id'] ?? 0;
        final String categoryName = arguments?['name'] ?? '';

        return MainContainer(
          child: SellSubcategoryPage(
            id: categoryId,
            categoryName: categoryName,
          ),
        );
      },
    ),

    GetPage(
      name: RouterConts.rentshopform,
      page: () {
        final arguments = Get.arguments as Map<String, dynamic>? ?? {};
        return MainContainer(
          child: PropertyForms(
            id: arguments['id'] ?? 0, // default value if null

            slug: arguments['slug'] ?? '',
            tittle: arguments['title'] ?? '',
            form: arguments['Form'] ?? '',
            subid: arguments['subcategory_id'] ?? 0,
            edit: arguments['edit'] ?? false, // default value if null
          ),
        );
      },
    ),

    GetPage(
      name: RouterConts.carsform,
      page: () {
        final arguments = Get.arguments as Map<String, dynamic>? ?? {};
        return MainContainer(
          child: CarsFormPage(
            id: arguments['id'] ?? 0, // default value if null

            tittle: arguments['title'] ?? '',
            form: arguments['form_type'] ?? '',
            subid: arguments['subcategory_id'] ?? 0,
            edit: arguments['edit'] ?? false, // default value if null
          ),
        );
      },
    ),

    GetPage(
      name: RouterConts.electronicsform,
      page: () {
        final arguments = Get.arguments as Map<String, dynamic>? ?? {};
        return MainContainer(
          child: ElectronicsFormPage(
            id: arguments['id'] ?? 0, // default value if null

            tittle: arguments['title'] ?? '',
            form: arguments['form_type'] ?? '',
            subid: arguments['subcategory_id'] ?? 0,
            edit: arguments['edit'] ?? false, // default value if null
          ),
        );
      },
    ),

    GetPage(
      name: RouterConts.bikeform1,
      page: () {
        final arguments = Get.arguments as Map<String, dynamic>? ?? {};
        return MainContainer(
          child: BikeFormPages1(
            id: arguments['id'] ?? 0, // default value if null
            slug: arguments['slug'] ?? '',
            tittle: arguments['title'] ?? '',
            form: arguments['form_type'] ?? '',
            subid: arguments['subcategory_id'] ?? 0,
            edit: arguments['edit'] ?? false, // default value if null
          ),
        );
      },
    ),

    GetPage(
      name: RouterConts.packagescreen,
      page: () => const MainContainer(child: PackageScreen()),
    ),
    GetPage(
      name: RouterConts.profilemainpage,
      page: () => const MainContainer(child: ProfileMainPage()),
    ),
    GetPage(
      name: RouterConts.profilemydetails,
      page: () => const MainContainer(child: MyDetailsPage()),
    ),
    GetPage(
      name: RouterConts.profilepropertydetails,
      page: () => const MainContainer(child: myPropertyDetails()),
    ),
    GetPage(
      name: RouterConts.profilesubcription,
      page: () => const MainContainer(child: SubscriptionHistoryPage()),
    ),
    GetPage(
      name: RouterConts.profileterms,
      page: () => const MainContainer(child: TermsScreen()),
    ),
    GetPage(
      name: RouterConts.profilePrivacypolicy,
      page: () => const MainContainer(child: PrivacyPolicyPage()),
    ),
    GetPage(
      name: RouterConts.profilechangepassword,
      page: () => const MainContainer(child: ChangePassword()),
    ),
    GetPage(
      name: RouterConts.profilenotification,
      page: () => const MainContainer(child: NotificationPage()),
    ),
    GetPage(
      name: RouterConts.profileenquirylist,
      page: () => const MainContainer(child: EnquiryList()),
    ),
    GetPage(
      name: RouterConts.mappicker,
      page: () {
        final args = Get.arguments as Map<String, dynamic>?;
        return MapPickerScreen(
          initialLat: args?['lat'],
          initialLng: args?['lng'],
          initialAddress: args?['address'],
        );
      },
    ),
    GetPage(
      name: RouterConts.chatInbox,
      page: () => const MainContainer(child: ChatInboxScreen()),
    ),
    GetPage(
      name: RouterConts.chatDetail,
      page: () {
        final args = Get.arguments as Map<String, dynamic>?;
        final int partnerId = args?['partnerId'] ?? 0;
        final String partnerName = args?['partnerName'] ?? 'User';
        final String? propertyId = args?['propertyId']?.toString();
        final String? propertyTitle = args?['propertyTitle'];
        final String? propertyImage = args?['propertyImage']?.toString();
        final String? propertyPrice = args?['propertyPrice']?.toString();
        final String? propertyUrl = args?['propertyUrl']?.toString();
        final String? initialMessage = args?['initialMessage']?.toString();
        return ChatDetailScreen(
          partnerId: partnerId,
          partnerName: partnerName,
          propertyId: propertyId,
          propertyTitle: propertyTitle,
          propertyImage: propertyImage,
          propertyPrice: propertyPrice,
          propertyUrl: propertyUrl,
          initialMessage: initialMessage,
        );
      },
    ),
    GetPage(
      name: RouterConts.searchResult,
      page: () {
        final args = Get.arguments as Map<String, dynamic>?;
        final String query = args?['query']?.toString() ?? '';
        return MainContainer(
          child: SearchResultsPage(initialQuery: query),
        );
      },
    ),
    GetPage(
      name: RouterConts.noInternet,
      page: () {
        final args = Get.arguments as Map<String, dynamic>?;
        final onRetry = args?['onRetry'] as void Function()?;
        return NoInternetScreen(
          onRetry: onRetry ?? () => Get.back(),
          showAppBar: true,
        );
      },
    ),
  ];
}

