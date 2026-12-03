class ConstsApi {
  static const String baseUrl = "https://backend.mymediator.in/api";
//   static const String baseUrl = "http://10.0.2.2:8001/api";

  // Example endpoints
  static const String login = "$baseUrl/login";
  static const String register = "$baseUrl/register";
  static const String catgories = "$baseUrl/categories/app";
  static const String subcatgories = "$baseUrl/categories";
  static const String dropdownstate = "$baseUrl/states";
  static const String dropdowndistrict = "$baseUrl/get-districts";
  static const String dropdowncity = "$baseUrl/get-cities";
  static const String dropdownfurunished = "$baseUrl/furnishing-types";
  static const String dropdownlistedby = "$baseUrl/listed-by";
  static const String dropdownbuildingdirections =
      "$baseUrl/building-directions";
  static const String dropdownbathroom = "$baseUrl/property/getbathrooms";
  static const String dropdownbhk = "$baseUrl/get-bhk";
  static const String dropdownPropertySubcategories =
      "$baseUrl/subcategories/filter";
  static const String dropdowngetprice = "$baseUrl/property/getprice/range";
  static const String dropdowngetelectronicsprice =
      "$baseUrl/electronic/getprice/range";
  static const String dropdowngetbikeprice = "$baseUrl/bike/get/getprice/range";
  static const String dropdowngetcarprice = "$baseUrl/car/get/getprice/range";
  static const String dropdowngetelectronicsyear =
      "$baseUrl/electronic/year-ranges";
  static const String dropdowngetcaryear = "$baseUrl/car/get/year-ranges";
  static const String dropdowngetbikeyear = "$baseUrl/bike/get/year-ranges";
  static const String dropdownconstructionstatus =
      "$baseUrl/construction-statuses";
  static const String dropdowndbrand = "$baseUrl/car/brands";
  static const String dropdowndbikebrand = "$baseUrl/bike/brands";
  static const String dropdowndelectroincsmodel =
      "$baseUrl/electronics/models/by-brand";
  static const String dropdowndelectroincsfittermodel =
      "$baseUrl/electronic/models/by-brand";
  static const String dropdowndelcarfittermodel =
      "$baseUrl/car/get/models/by-brand";
  static const String dropdowndelbikefittermodel =
      "$baseUrl/bike/get/models/by-brand";
  static const String dropdowndbikemodel = "$baseUrl/bike/models/by-brand";
  static const String dropdowndelectroicsbrand = "$baseUrl/electronics/brands";
  static const String dropdowndelectroincbrand = "$baseUrl/electronic/brands";
  static const String dropdowndelcarbrand = "$baseUrl/car/get/brands";
  static const String dropdowndelbikebrand = "$baseUrl/bike/get/brands";
  static const String dropdowndmodel = "$baseUrl/car/models/by-brand";
  static const String dropdowndfueltype = "$baseUrl/car/fuel-types";
  static const String dropdowndtransmission = "$baseUrl/car/transmissions";
  static const String dropdownOwner = "$baseUrl/car/owners";
  static const String dropdownbedrooms = "$baseUrl/property/getbedrooms";

  static const String dropdownmaintenance = "$baseUrl/maintenance-frequencies";
  static const String uploadform = "$baseUrl/upload-form";
  static const String propertieslist = "$baseUrl/properties/list/vendor";
  static const String carlist = "$baseUrl/car/vendorlist";
  static const String electronicslist = "$baseUrl/electronics/vendorlist";
  static const String bikelist = "$baseUrl/bike/list";
  static const String propertyedit = "$baseUrl/property";
  static const String porpertyupdate = "$baseUrl/upload/update";

  static const String caredit = "$baseUrl/car";
  static const String electronicedit = "$baseUrl/electronics";
  static const String bikeedit = "$baseUrl/bike";

  // homepage apis
  static const String popularList = "$baseUrl/properties/populer/list";
  static const String mostorrecentList = "$baseUrl/properties/populer/list";
  static const String carfreshList = "$baseUrl/gcar/populer/list";
  static const String carmostorrecentList = "$baseUrl/gcar/recent/list";
  static const String electronicsfreshList =
      "$baseUrl/gelectronics/populer/list";

  static const String electronicsmostorrecentList =
      "$baseUrl/gelectronics/recent/list";
  static const String bikefreshList = "$baseUrl/gbike/populer/list";
  static const String bikemostorrecentList = "$baseUrl/gbike/recent/list";
  static const String slider = "$baseUrl/sliderimage";
  static const String advertisements = "$baseUrl/advertisements";
  static const String popupAd = "$baseUrl/popup-ad";
  static const String enqurieupload = "$baseUrl/enquiry/store";
  static const String rating = "$baseUrl/rating";
  static const String enquriylistuser = "$baseUrl/enquiries/user";

  static const String enquriylistvendor = "$baseUrl/enquiries/vendor";
  static const String wislistproperty = "$baseUrl/wishlist";
  static const String postproperty = "$baseUrl/properties/list/foruser";
  static const String proifleupload = "$baseUrl/profile/update";
  static const String proifleget = "$baseUrl/getuser/profile";
  static const String propertyserivce = "$baseUrl/filter";
  static const String logout = "$baseUrl/logout";
  static const String delete = "$baseUrl/deleteacount";
  static const String deleteAccountRequest = "$baseUrl/delete-account-request";
  static const String subscription = "$baseUrl/plans";
  static const String notification = "$baseUrl/notifications";
  static const String readnotification = "$baseUrl/notification/read";
  static const String subcrifictionhistory = "$baseUrl/subscribe/history";
  static const String terms = "$baseUrl/terms";
  static const String privacy = "$baseUrl/privacy";
  static const String sendotp = "$baseUrl/send-otp";
  static const String verfiyotp = "$baseUrl/verify-otp";
  static const String forgotpassword = "$baseUrl/forget-password";
  static const String subscribe = "$baseUrl/subscribe";
  static const String verifyPayment = "$baseUrl/verify_payment";
  static const String report = "$baseUrl/report";
  static const String chatSend = "$baseUrl/chat/send";

  static String get domainUrl => baseUrl.replaceAll('/api', '');
}
