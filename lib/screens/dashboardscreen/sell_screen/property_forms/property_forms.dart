// rent_shops_form_page.dart
// ignore_for_file: use_build_context_synchronously, depend_on_referenced_packages, prefer_final_fields

import 'dart:convert';
import 'dart:io';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fluttertoast/fluttertoast.dart' show Fluttertoast, Toast;
import 'package:get/get.dart';
import 'package:google_place/google_place.dart';

import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:geocoding/geocoding.dart';
import 'package:mymediator/conts/location_controller.dart';
import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/app_assets.dart';

import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/comman_headers.dart';
import 'package:mymediator/utils/video_compressor_helper.dart';
import 'package:mymediator/conts/comman_location.dart';
import 'package:mymediator/conts/places_service.dart';
import 'package:mymediator/conts/fonts_family.dart';
import 'package:mymediator/conts/shimmer.dart';
import 'package:mymediator/models/drop_down_models/bhk.dart';
import 'package:mymediator/models/drop_down_models/building_direction.dart';
import 'package:mymediator/models/drop_down_models/city.dart';
import 'package:mymediator/models/drop_down_models/constructionstatus.dart';
import 'package:mymediator/models/drop_down_models/district.dart';
import 'package:mymediator/models/drop_down_models/furnished.dart';
import 'package:mymediator/models/drop_down_models/listedby.dart';
import 'package:mymediator/models/drop_down_models/maintance.dart';
import 'package:mymediator/models/drop_down_models/states.dart';
import 'package:mymediator/models/property_edit_model.dart';
import 'package:mymediator/providers/api_controller.dart';
import 'package:mymediator/providers/api_conts.dart';
import 'package:mymediator/providers/drop_down_api/drop_down_api_controller.dart';
import 'package:http/http.dart' as http;
import 'package:mymediator/screens/dashboardscreen/Enqurie_form/comman_popup.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:mymediator/widgets/video_player_widget.dart';

class PropertyForms extends ConsumerStatefulWidget {
  final int id;
  final String tittle;
  final String slug;
  final String form;
  final bool edit;
  final int subid;
  const PropertyForms(
      {super.key,
      required this.id,
      required this.tittle,
      required this.slug,
      required this.edit,
      required this.subid,
      required this.form});

  @override
  ConsumerState<PropertyForms> createState() => _PropertyFormsPageState();
}

class _PropertyFormsPageState extends ConsumerState<PropertyForms> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  List<XFile> _images = [];
  List<XFile> _videos = [];
  double? _lat;
  double? _lng;
  final imageError = ValueNotifier<String?>(null);
  List<int> _deletedImageIds = [];
  List<int> _deletedvideoIds = [];
  late GooglePlace googlePlace;
  List<AutocompletePrediction> predictions = [];
  Future<void> _pickMultipleImages() async {
    try {
      final ImagePicker picker = ImagePicker();
      showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel: 'image_picker_dialog',
        barrierColor: Colors.black54,
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (context, anim1, anim2) => const SizedBox.shrink(),
        transitionBuilder: (context, anim1, anim2, child) {
          final curve = CurvedAnimation(parent: anim1, curve: Curves.easeOutBack);
          return ScaleTransition(
            scale: Tween<double>(begin: 0.85, end: 1.0).animate(curve),
            child: FadeTransition(
              opacity: anim1,
              child: AlertDialog(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.r),
                ),
                contentPadding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 24.w),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Upload Photo",
                      style: FontFamilies.poppinsBold.copyWith(
                        fontSize: 18.sp,
                        color: AppColors.primary,
                      ),
                    ),
                    SizedBox(height: 20.h),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              Navigator.pop(context);
                              final XFile? photo = await picker.pickImage(
                                source: ImageSource.camera,
                                imageQuality: 85,
                              );
                              if (photo != null) {
                                setState(() {
                                  _images.add(photo);
                                });
                              }
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 16.h),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.camera_alt, size: 32.h, color: AppColors.primary),
                                  SizedBox(height: 8.h),
                                  Text(
                                    "Camera",
                                    style: FontFamilies.poppinsSemiBold.copyWith(
                                      fontSize: 14.sp,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              Navigator.pop(context);
                              final List<XFile>? selectedImages = await picker.pickMultiImage();
                              if (selectedImages != null && selectedImages.isNotEmpty) {
                                setState(() {
                                  _images.addAll(selectedImages);
                                });
                              }
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 16.h),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.photo_library, size: 32.h, color: AppColors.primary),
                                  SizedBox(height: 8.h),
                                  Text(
                                    "Gallery",
                                    style: FontFamilies.poppinsSemiBold.copyWith(
                                      fontSize: 14.sp,
                                      color: Colors.black87,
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
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        "Cancel",
                        style: FontFamilies.poppinsMedium.copyWith(
                          fontSize: 14.sp,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    } catch (e) {
      print('Error picking images: $e');
    }
  }

  Future<void> _pickMultipleVideos() async {
    try {
      final pickedFile =
          await ImagePicker().pickVideo(source: ImageSource.gallery);
      if (pickedFile != null) {
        final processed =
            await VideoCompressorHelper.processPickedVideo(context, pickedFile);
        if (processed == null) return;

        setState(() {
          _videos.add(processed);
        });
      }
    } catch (e) {
      print("Error picking video: $e");
    }
  }

  // Helper functions to check field visibility
  bool get isLandsPlots =>
      widget.slug.contains('lands-plots') ||
      widget.slug.contains('land-plot') ||
      widget.tittle.toLowerCase().contains('land') ||
      widget.tittle.toLowerCase().contains('plot');
  bool get isSaleHouseApartment =>
      widget.slug.contains('for-sale-houses-apartments') ||
      (widget.tittle.toLowerCase().contains('sale') &&
          (widget.tittle.toLowerCase().contains('house') ||
              widget.tittle.toLowerCase().contains('apartment')));
  bool get isRentHouseApartment =>
      widget.slug.contains('for-rent-houses-apartments') ||
      (widget.tittle.toLowerCase().contains('rent') &&
          (widget.tittle.toLowerCase().contains('house') ||
              widget.tittle.toLowerCase().contains('apartment')));
  bool get isShopsOffices =>
      widget.slug.contains('for-sale-shops-offices') ||
      widget.slug.contains('for-rent-shops-offices') ||
      widget.slug.contains('shops-offices') ||
      widget.slug.contains('shop') ||
      widget.slug.contains('office') ||
      widget.tittle.toLowerCase().contains('shop') ||
      widget.tittle.toLowerCase().contains('office');
  bool get defalut => widget.slug.contains('default');

  // Text Controllers
  final _propertyNameController = TextEditingController();
  final _mobileNumberController = TextEditingController();
  final _addressController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _bathroomController = TextEditingController();
  final _bedroomController = TextEditingController();
  final _superBuildAreaController = TextEditingController();
  final _carpetAreaController = TextEditingController();
  final _floorNumberController = TextEditingController();
  final _totalFloorController = TextEditingController();
  final _bikeParkingController = TextEditingController();
  final _carParkingController = TextEditingController();
  final _washRoomController = TextEditingController();
  final _plotAreaController = TextEditingController();
  final _centController = TextEditingController();
  final _lengthController = TextEditingController();
  final _breathController = TextEditingController();
  final _amountController = TextEditingController();

  final _propertyNameFocus = FocusNode();
  final _mobileNumberFocus = FocusNode();
  final _addressFocus = FocusNode();
  final _descriptionFocus = FocusNode();
  final _bathroomFocus = FocusNode();
  final _bedroomFocus = FocusNode();
  final _superBuildAreaFocus = FocusNode();
  final _carpetAreaFocus = FocusNode();
  final _floorNumberFocus = FocusNode();
  final _totalFloorFocus = FocusNode();
  final _bikeParkingFocus = FocusNode();
  final _carParkingFocus = FocusNode();
  final _washRoomFocus = FocusNode();
  final _plotAreaFocus = FocusNode();
  final _centFocus = FocusNode();
  final _lengthFocus = FocusNode();
  final _breathFocus = FocusNode();
  final _amountFocus = FocusNode();

  // API-based Selected Values with IDs
  States? selectedState;
  District? selectedDistrict;
  // City? selectedCity;
  FurnishedData? selectedFurnished;
  ListedBy? selectedListedBy;
  BuildingDirection? selectedBuildingDirection;
  Bhk? selectedBhk;
  ConstructionStatus? selectedConstructionStatus;
  Maintenance? selectedMaintenance;
  final List<AutocompletePrediction> _predictions = [];
  // Other dropdown values
  String? selectedBachelor;

  // Static Dropdown Options
  List<String> bachelorOptions = ["yes", "no"];
  List<PropertyImage> _existingImages = [];
  List<PropertyVideo> _existingVideo = [];

  // Error Notifiers for dropdowns
  final stateError = ValueNotifier<String?>(null);
  final districtError = ValueNotifier<String?>(null);
  // final cityError = ValueNotifier<String?>(null);
  final furnishedError = ValueNotifier<String?>(null);
  final listedByError = ValueNotifier<String?>(null);
  final buildingDirectionError = ValueNotifier<String?>(null);
  final bhkError = ValueNotifier<String?>(null);
  final constructionStatusError = ValueNotifier<String?>(null);
  final maintenanceError = ValueNotifier<String?>(null);
  final bachelorError = ValueNotifier<String?>(null);

  // Error Notifiers for text fields
  final propertyNameError = ValueNotifier<String?>(null);
  final mobileNumberError = ValueNotifier<String?>(null);
  final addressError = ValueNotifier<String?>(null);
  final descriptionError = ValueNotifier<String?>(null);
  final bathroomError = ValueNotifier<String?>(null);
  final bedroomError = ValueNotifier<String?>(null);
  final superBuildAreaError = ValueNotifier<String?>(null);
  final carpetAreaError = ValueNotifier<String?>(null);
  final floorNumberError = ValueNotifier<String?>(null);
  final totalFloorError = ValueNotifier<String?>(null);
  final bikeParkingError = ValueNotifier<String?>(null);
  final carParkingError = ValueNotifier<String?>(null);
  final washRoomError = ValueNotifier<String?>(null);
  final plotAreaError = ValueNotifier<String?>(null);
  final centError = ValueNotifier<String?>(null);
  final lengthError = ValueNotifier<String?>(null);
  final breathError = ValueNotifier<String?>(null);
  final amountError = ValueNotifier<String?>(null);
  void autoCompleteSearch(String value) async {
    final query = value.trim();
    if (query.isNotEmpty) {
      final results = await PlacesService.getAutocompletePredictions(
        query,
        apiKey: googlePlace.apiKEY,
      );
      if (mounted) {
        setState(() {
          predictions = results;
        });
      }
    } else {
      if (mounted) {
        setState(() {
          predictions = [];
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    googlePlace = GooglePlace("AIzaSyDpAwWixX0RpZRLKOibcQmEVS65XVVM_mY");
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Only fetch and pre-fill if in edit mode
      if (widget.edit == true) {
        ref.invalidate(propertyListProvider);

        ref.read(propertyEditProvider(widget.id).future).then((result) {
          _prefillForm(result.data);
        }).catchError((e) {
          print("Error pre-filling form: $e");
          // Optionally show error to user
          Fluttertoast.showToast(msg: "Failed to load property data");
        });
      }
    });
  }

  void _prefillForm(PropertyData data) {
    // Wait for all dropdown data to be loaded before setting values
    Future.wait([
      ref.read(fetchStatesProvider.future),
      ref.read(fetchDistrictProvider(data.stateId).future),
      // ref.read(fetchCityProvider(data.districtId).future),
      ref.read(listedProvider.future),
      ref.read(furnishedProvider.future),
      ref.read(buildingDirectionProvider.future),
      ref.read(bhkProvider.future),
      ref.read(constructionStatusProvider.future),
      ref.read(maintenanceProvider.future),
    ]).then((results) {
      final statesList = results[0] as List<States>;
      final districtList = results[1] as List<District>;
      // final cityList = results[2] as List<City>;
      final listedByList = results[2] as List<ListedBy>;
      final furnishedList = results[3] as List<FurnishedData>;
      final buildingDirectionList = results[4] as List<BuildingDirection>;
      final bhkList = results[5] as List<Bhk>;
      final constructionStatusList = results[6] as List<ConstructionStatus>;
      final maintenanceList = results[7] as List<Maintenance>;

      setState(() {
        // Set ALL text controllers
        _propertyNameController.text = data.propertyName;
        _mobileNumberController.text = data.mobileNumber;
        _addressController.text = data.address;
        _descriptionController.text = data.description;
        _amountController.text = data.amount?.toString() ?? '';
        _plotAreaController.text = data.plotArea?.toString() ?? '';
        _centController.text = data.cent ?? '';
        _lengthController.text = data.length?.toString() ?? '';
        _breathController.text = data.breadth?.toString() ?? '';
        _bathroomController.text = data.bathroom?.toString() ?? '';
        _bedroomController.text = data.bedrooms?.toString() ?? '';

        // Add these missing text field assignments
        _superBuildAreaController.text = data.superBuiltupArea.toString();
        _carpetAreaController.text = data.carpetArea?.toString() ?? '';
        _floorNumberController.text = data.floorNo.toString();
        _totalFloorController.text = data.totalFloors?.toString() ?? '';
        _bikeParkingController.text = data.bikeParking?.toString() ?? '';
        _carParkingController.text = data.carParking?.toString() ?? '';
        _washRoomController.text = data.washRoom?.toString() ?? '';

        // Set dropdown values - find by ID and set the actual object
        try {
          selectedState = statesList.firstWhere(
            (state) => state.id == data.stateId,
          );
        } catch (e) {
          selectedState = null;
          print('State with ID ${data.stateId} not found');
        }

        try {
          selectedDistrict = districtList.firstWhere(
            (district) => district.id == data.districtId,
          );
        } catch (e) {
          selectedDistrict = null;
          print('District with ID ${data.districtId} not found');
        }

        // try {
        //   selectedCity = cityList.firstWhere(
        //     (city) => city.id == data.cityId,
        //   );
        // } catch (e) {
        //   selectedCity = null;
        //   print('City with ID ${data.cityId} not found');
        // }

        try {
          selectedListedBy = listedByList.firstWhere(
            (item) => item.id == data.listedBy,
          );
        } catch (e) {
          selectedListedBy = null;
          print('ListedBy with ID ${data.listedBy} not found');
        }

        // Add missing dropdown selections
        try {
          selectedFurnished = furnishedList.firstWhere(
            (item) => item.id == data.furnishedId,
          );
        } catch (e) {
          selectedFurnished = null;
          print('Furnished with ID ${data.furnishedId} not found');
        }

        try {
          selectedBuildingDirection = buildingDirectionList.firstWhere(
            (item) => item.id == data.buildingDirectionId,
          );
        } catch (e) {
          selectedBuildingDirection = null;
          print(
              'BuildingDirection with ID ${data.buildingDirectionId} not found');
        }

        try {
          selectedBhk = bhkList.firstWhere(
            (item) => item.id == data.bhkId,
          );
        } catch (e) {
          selectedBhk = null;
          print('BHK with ID ${data.bhkId} not found');
        }

        try {
          selectedConstructionStatus = constructionStatusList.firstWhere(
            (item) => item.id == data.constructionStatusId,
          );
        } catch (e) {
          selectedConstructionStatus = null;
          print(
              'ConstructionStatus with ID ${data.constructionStatusId} not found');
        }

        try {
          selectedMaintenance = maintenanceList.firstWhere(
            (item) => item.id == data.maintenanceId,
          );
        } catch (e) {
          selectedMaintenance = null;
          print('Maintenance with ID ${data.maintenanceId} not found');
        }

        // Set bachelor selection (static dropdown)
        selectedBachelor = data.bachelor;

        // If you have images/videos in the data, set them too
        _existingImages = data.images;

        _existingVideo = data.videos;
        _lat = data.latitude;
        _lng = data.longitude;
      });
    }).catchError((error) {
      print('Error loading dropdown data: $error');
      Fluttertoast.showToast(msg: "Failed to load dropdown data");
    });
  }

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

  Widget _buildFormBanner() {
    return Container(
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
              Icons.real_estate_agent_rounded,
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
                  widget.tittle,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  "Enter property details to publish your listing",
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
    // Watch states from API
    final statesAsync = ref.watch(fetchStatesProvider);
    // Watch districts based on selected state
    final districtsAsync = selectedState != null
        ? ref.watch(fetchDistrictProvider(selectedState!.id))
        : const AsyncValue<List<District>>.data([]);

    final furnishedAsync = ref.watch(furnishedProvider);
    final listedByAsync = ref.watch(listedProvider);
    final buildingDirectionAsync = ref.watch(buildingDirectionProvider);

    // Watch API-based dropdowns
    final bhkAsync = ref.watch(bhkProvider);
    final constructionStatusAsync = ref.watch(constructionStatusProvider);
    final maintenanceAsync = ref.watch(maintenanceProvider);
    final profileAsync = ref.watch(profileProvider);
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Edge-to-edge CommonHeader
              profileAsync.when(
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

              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 750),
                  child: Form(
                    key: _formKey,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFormBanner(),
                      SizedBox(height: 16.h),
                  SizedBox(height: 30.h),
                  // Form Fields
                  // 1. Property Name
                  _buildTextFormField(
                      label: 'Property Name',
                      hint: 'Enter property name',
                      controller: _propertyNameController,
                      errorNotifier: propertyNameError,
                      focusNode: _propertyNameFocus),
                  SizedBox(height: 23.h),

                  // 2. Mobile Number
                  _buildTextFormField(
                      label: 'Mobile Number',
                      hint: 'Enter mobile number',
                      keyboardType: TextInputType.phone,
                      controller: _mobileNumberController,
                      errorNotifier: mobileNumberError,
                      focusNode: _mobileNumberFocus),
                  SizedBox(height: 23.h),

                  // 3. Address
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTextFormField(
                        label: 'Address',
                        hint: 'Search address',
                        controller: _addressController,
                        errorNotifier: addressError,
                        focusNode: _addressFocus,
                        onChanged: (value) {
                          autoCompleteSearch(value);
                        },
                      ),
                      if (predictions.isNotEmpty)
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: predictions.length,
                            itemBuilder: (context, index) {
                              return ListTile(
                                title:
                                    Text(predictions[index].description ?? ''),
                                onTap: () async {
                                  final description =
                                      predictions[index].description ?? '';
                                  final placeId = predictions[index].placeId;

                                  _addressController.text = description;
                                  addressError.value =
                                      null; // ✅ clear validation error

                                  setState(() {
                                    predictions.clear(); // clear suggestions
                                  });

                                  if (placeId != null) {
                                    try {
                                      final details = await PlacesService.getPlaceDetails(
                                        placeId,
                                        apiKey: googlePlace.apiKEY,
                                      );
                                      _lat = (details?['lat'] as double?) ?? 0.0;
                                      _lng = (details?['lng'] as double?) ?? 0.0;
                                    } catch (e) {
                                      print("Error fetching place details: $e");
                                    }
                                  }
                                },
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () async {
                        final result = await Get.toNamed(
                          RouterConts.mappicker,
                          arguments: {
                            'address': _addressController.text,
                            'lat': _lat,
                            'lng': _lng,
                          },
                        );
                        if (result != null && result is Map<String, dynamic>) {
                          setState(() {
                            _addressController.text = result['address'];
                            _lat = result['lat'];
                            _lng = result['lng'];
                            addressError.value = null;
                          });
                        }
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.location_on,
                              color: AppColors.red, size: 18.sp),
                          SizedBox(width: 4.w),
                          Text(
                            "Pin your location",
                            style: FontFamilies.poppinsMedium.copyWith(
                              fontSize: 14.sp,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 23.h),

                  // 4. State (API-based)
                  _buildApiDropdown<States>(
                    label: "State",
                    selectedValue: selectedState,
                    asyncValue: statesAsync,
                    hint: "Select State",
                    displayText: (state) => state.name,
                    getId: (state) => state.id, // Add this line
                    onChanged: (state) {
                      setState(() {
                        selectedState = state;
                        selectedDistrict = null;
                        // selectedCity = null;
                      });
                      stateError.value = null;
                      districtError.value = null;
                      // cityError.value = null;
                    },
                    errorNotifier: stateError,
                  ),
                  SizedBox(height: 23.h),

                  // District Dropdown
                  _buildApiDropdown<District>(
                    label: "District",
                    selectedValue: selectedDistrict,
                    asyncValue: districtsAsync,
                    hint: selectedState == null
                        ? "Select State first"
                        : "Select District",
                    displayText: (district) => district.name,
                    getId: (district) => district.id, // Add this line
                    onChanged: selectedState == null
                        ? null
                        : (district) {
                            setState(() {
                              selectedDistrict = district;
                              // selectedCity = null;
                            });
                            districtError.value = null;
                            // cityError.value = null;
                          },
                    errorNotifier: districtError,
                  ),
                  SizedBox(height: 23.h),

                  // City Dropdown
                  // _buildApiDropdown<City>(
                  //   label: "City",
                  //   selectedValue: selectedCity,
                  //   asyncValue: citiesAsync,
                  //   hint: selectedDistrict == null
                  //       ? "Select District first"
                  //       : "Select City",
                  //   displayText: (city) => city.name!,
                  //   getId: (city) => city.id, // Add this line
                  //   onChanged: selectedDistrict == null
                  //       ? null
                  //       : (city) {
                  //           setState(() {
                  //             selectedCity = city;
                  //           });
                  //           cityError.value = null;
                  //         },
                  //   errorNotifier: cityError,
                  // ),
                  SizedBox(height: 23.h),

                  // 7. Description
                  _buildTextFormField(
                      label: 'Description',
                      hint: 'Enter description',
                      controller: _descriptionController,
                      keyboardType: TextInputType.multiline,
                      isMultiline: true,
                      errorNotifier: descriptionError,
                      focusNode: _descriptionFocus),
                  SizedBox(height: 23.h),

                  // 8. Bathroom - Hidden for lands-plots, shops and offices
                  if (!isLandsPlots && !defalut && !isShopsOffices) ...[
                    _buildTextFormField(
                        label: 'Bathroom',
                        hint: 'Enter number of bathrooms',
                        keyboardType: TextInputType.number,
                        controller: _bathroomController,
                        errorNotifier: bathroomError,
                        focusNode: _bathroomFocus),
                    SizedBox(height: 23.h),
                  ],


                  // 10. Furnished - Hidden for lands-plots
                  if (!isLandsPlots && !defalut) ...[
                    _buildApiDropdown<FurnishedData>(
                      label: "Furnished",
                      selectedValue: selectedFurnished,
                      asyncValue: furnishedAsync,
                      hint: "Select furnished type",
                      displayText: (furnished) => furnished.name,
                      getId: (furnished) => furnished.id, // Add this line
                      onChanged: (furnished) {
                        setState(() {
                          selectedFurnished = furnished;
                        });
                        furnishedError.value = null;
                      },
                      errorNotifier: furnishedError,
                    ),
                    SizedBox(height: 23.h),
                  ],

                  // // 11. Listed By (API-based)
                  // _buildApiDropdown<ListedBy>(
                  //   label: "Listed By",
                  //   selectedValue: selectedListedBy,
                  //   asyncValue: listedByAsync,
                  //   hint: "Select listing type",
                  //   displayText: (listedBy) => listedBy.name,
                  //   getId: (listedBy) => listedBy.id, // Add this line
                  //   onChanged: (listedBy) {
                  //     setState(() {
                  //       selectedListedBy = listedBy;
                  //     });
                  //     listedByError.value = null;
                  //   },
                  //   errorNotifier: listedByError,
                  // ),
                  // SizedBox(height: 23.h),

                  // 12. Super Build Area - Hidden for lands-plots
                  if (!isLandsPlots && !defalut) ...[
                    _buildTextFormField(
                        label: 'Super Build Area (Sq.Ft)',
                        hint: 'Enter super build area',
                        keyboardType: TextInputType.number,
                        controller: _superBuildAreaController,
                        errorNotifier: superBuildAreaError,
                        focusNode: _superBuildAreaFocus),
                    SizedBox(height: 23.h),
                  ],

                  // 13. Carpet Area - Hidden for lands-plots
                  if (!isLandsPlots && !defalut) ...[
                    _buildTextFormField(
                        label: 'Carpet Area (Sq.Ft)',
                        hint: 'Enter carpet area',
                        keyboardType: TextInputType.number,
                        controller: _carpetAreaController,
                        errorNotifier: carpetAreaError,
                        focusNode: _carpetAreaFocus),
                    SizedBox(height: 23.h),
                  ],

                  // 14. Building Direction

                  _buildApiDropdown<BuildingDirection>(
                    label: isLandsPlots ? "Direction" : "Building Direction",
                    selectedValue: selectedBuildingDirection,
                    asyncValue: buildingDirectionAsync,
                    hint: isLandsPlots
                        ? "Select direction"
                        : "Select building direction",
                    displayText: (direction) => direction.name,
                    getId: (direction) => direction.id, // Add this line
                    onChanged: (direction) {
                      setState(() {
                        selectedBuildingDirection = direction;
                      });
                      buildingDirectionError.value = null;
                    },
                    errorNotifier: buildingDirectionError,
                  ),
                  SizedBox(height: 23.h),

                  // 15. Floor Number - Hidden for lands-plots
                  if (!isLandsPlots && !defalut) ...[
                    _buildTextFormField(
                        label: 'Floor Number',
                        hint: 'Enter floor number',
                        keyboardType: TextInputType.number,
                        controller: _floorNumberController,
                        errorNotifier: floorNumberError,
                        focusNode: _floorNumberFocus),
                    SizedBox(height: 23.h),
                  ],

                  // 16. Total Floor - Hidden for lands-plots
                  if (!isLandsPlots && !defalut) ...[
                    _buildTextFormField(
                        label: 'Total Floor',
                        hint: 'Enter total floors in building',
                        keyboardType: TextInputType.number,
                        controller: _totalFloorController,
                        errorNotifier: totalFloorError,
                        focusNode: _totalFloorFocus),
                    SizedBox(height: 23.h),
                  ],

                  // 17. Bike Parking - Hidden for lands-plots
                  if (!isLandsPlots && !defalut) ...[
                    _buildTextFormField(
                        label: 'Bike Parking',
                        hint: 'Enter the number bike parking spaces',
                        keyboardType: TextInputType.number,
                        controller: _bikeParkingController,
                        errorNotifier: bikeParkingError,
                        focusNode: _bikeParkingFocus),
                    SizedBox(height: 23.h),
                  ],

                  // 18. Car Parking - Hidden for lands-plots
                  if (!isLandsPlots && !defalut) ...[
                    _buildTextFormField(
                        label: 'Car Parking',
                        hint: 'Enter the number car parking spaces',
                        keyboardType: TextInputType.number,
                        controller: _carParkingController,
                        errorNotifier: carParkingError,
                        focusNode: _carParkingFocus),
                    SizedBox(height: 23.h),
                  ],

                  // 19. BHK - Hidden for lands-plots, shops and offices
                  if (!isLandsPlots && !defalut && !isShopsOffices) ...[
                    _buildApiDropdown<Bhk>(
                      label: "BHK",
                      selectedValue: selectedBhk,
                      asyncValue: bhkAsync,
                      hint: "Select BHK type",
                      displayText: (bhk) => bhk.name,
                      getId: (bhk) => bhk.id, // Add this line
                      onChanged: (bhk) {
                        setState(() {
                          selectedBhk = bhk;
                        });
                        bhkError.value = null;
                      },
                      errorNotifier: bhkError,
                    ),
                    SizedBox(height: 23.h),
                  ],

                  // 20. Construction Status - Hidden for lands-plots
                  if (!isLandsPlots && !defalut) ...[
                    _buildApiDropdown<ConstructionStatus>(
                      label: "Construction Status",
                      selectedValue: selectedConstructionStatus,
                      asyncValue: constructionStatusAsync,
                      hint: "Select construction status",
                      displayText: (status) => status.name,
                      getId: (status) => status.id, // Add this line
                      onChanged: (status) {
                        setState(() {
                          selectedConstructionStatus = status;
                        });
                        constructionStatusError.value = null;
                      },
                      errorNotifier: constructionStatusError,
                    ),
                    SizedBox(height: 23.h),
                  ],

                  // 21. Maintenance - Hidden for lands-plots
                  if (!isLandsPlots && !defalut) ...[
                    _buildApiDropdown<Maintenance>(
                      label: "Maintenance",
                      selectedValue: selectedMaintenance,
                      asyncValue: maintenanceAsync,
                      hint: "Select maintenance type",
                      displayText: (maintenance) => maintenance.name,
                      getId: (maintenance) => maintenance.id, // Add this line
                      onChanged: (maintenance) {
                        setState(() {
                          selectedMaintenance = maintenance;
                        });
                        maintenanceError.value = null;
                      },
                      errorNotifier: maintenanceError,
                    ),
                    SizedBox(height: 23.h),
                  ],
                  // 22. Bachelor - Hidden for lands-plots, sale house & apartment, shops and offices
                  if (!isLandsPlots &&
                      !isSaleHouseApartment &&
                      !defalut &&
                      !isShopsOffices) ...[
                    _buildStaticDropdown(
                      label: "Bachelor",
                      selectedValue: selectedBachelor,
                      items: bachelorOptions,
                      hint: "Select bachelor preference",
                      onChanged: (value) {
                        setState(() {
                          selectedBachelor = value;
                        });
                      },
                      errorNotifier: bachelorError,
                    ),
                    SizedBox(height: 23.h),
                  ],

                  // 23. Wash Room - For shops and offices
                  if (isShopsOffices) ...[
                    _buildTextFormField(
                        label: 'Wash Room',
                        hint: 'Enter number of wash rooms',
                        keyboardType: TextInputType.number,
                        controller: _washRoomController,
                        errorNotifier: washRoomError,
                        focusNode: _washRoomFocus),
                    SizedBox(height: 23.h),
                  ],

                  // 25. Length - Hidden for sale house & apartment, rent house & apartment, shops and offices
                  if (!isSaleHouseApartment &&
                      !isRentHouseApartment &&
                      !defalut &&
                      !isShopsOffices) ...[
                    _buildTextFormField(
                      label: 'Length (Ft)',
                      hint: 'Enter length',
                      keyboardType: TextInputType.number,
                      controller: _lengthController,
                      errorNotifier: lengthError,
                      focusNode: _lengthFocus,
                      onChanged: (value) {
                        if (lengthError.value != null) {
                          lengthError.value = null;
                        }
                        _calculatePlotArea();
                      },
                    ),
                    SizedBox(height: 23.h),
                  ],

                  // 26. Breadth - Hidden for sale house & apartment, rent house & apartment, shops and offices
                  if (!isSaleHouseApartment &&
                      !isRentHouseApartment &&
                      !defalut &&
                      !isShopsOffices) ...[
                    _buildTextFormField(
                      label: 'Breadth (Ft)',
                      hint: 'Enter breadth',
                      keyboardType: TextInputType.number,
                      controller: _breathController,
                      errorNotifier: breathError,
                      focusNode: _breathFocus,
                      onChanged: (value) {
                        if (breathError.value != null) {
                          breathError.value = null;
                        }
                        _calculatePlotArea();
                      },
                    ),
                    SizedBox(height: 23.h),
                  ],
                  if (!isSaleHouseApartment &&
                      !isRentHouseApartment &&
                      !defalut &&
                      !isShopsOffices) ...[
                    _buildTextFormField(
                      label: 'Plot Area (Sq.Ft)',
                      hint: 'Auto-calculated from Length × Breadth',
                      keyboardType: TextInputType.number,
                      controller: _plotAreaController,
                      errorNotifier: plotAreaError,
                      focusNode: _plotAreaFocus,
                      isReadOnly: true,
                    ),
                    SizedBox(height: 23.h),
                  ],

                  // Cent (all property types)
                  _buildTextFormField(
                      label: 'Cent',
                      hint: 'Enter cent (e.g. 5.5)',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      controller: _centController,
                      errorNotifier: centError,
                      focusNode: _centFocus),
                  SizedBox(height: 23.h),

                  // 27. Amount
                  _buildTextFormField(
                      label: 'Amount (₹)',
                      hint: 'Enter rent amount',
                      keyboardType: TextInputType.number,
                      controller: _amountController,
                      errorNotifier: amountError,
                      focusNode: _amountFocus),
                  SizedBox(height: 30.h),

                  // 28. Image Upload
                  // 28. Image Upload
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Image Upload',
                        style: FontFamilies.poppinsSemiBold.copyWith(
                          fontSize: 17.sp,
                          height: 1.0,
                          letterSpacing: -0.42,
                          color: Colors.black,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 10.h),

                      // 👇 ERROR HANDLING ADDED
                      ValueListenableBuilder<String?>(
                        valueListenable: imageError,
                        builder: (context, errorText, _) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GestureDetector(
                                onTap: _pickMultipleImages,
                                child: Container(
                                  width: double.infinity,
                                  height: 142,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    border: Border.all(
                                      color: errorText != null
                                          ? Colors.red
                                          : const Color(0xFFEDEDED),
                                      width: 1,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.image,
                                            size: 32, color: Colors.grey),
                                        SizedBox(height: 8),
                                        Text('Upload images'),
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                              // 🔴 ERROR TEXT BELOW BOX
                              if (errorText != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    errorText,
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontSize: 12.sp,
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),

                      // 🔹 IMAGE PREVIEW (UNCHANGED)
                      if (_images.isNotEmpty || _existingImages.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 100,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _existingImages.length + _images.length,
                            itemBuilder: (context, index) {
                              if (index < _existingImages.length) {
                                final image = _existingImages[index];
                                return Padding(
                                  padding: const EdgeInsets.only(right: 10),
                                  child: Stack(
                                    children: [
                                      Container(
                                        width: 90,
                                        height: 90,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          image: DecorationImage(
                                            image: NetworkImage(image.url),
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        top: 0,
                                        right: 0,
                                        child: GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              _deletedImageIds
                                                  .add(image.mediaImageId);
                                              _existingImages.removeAt(index);
                                            });
                                          },
                                          child: _closeIcon(),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              } else {
                                final fileIndex =
                                    index - _existingImages.length;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 10),
                                  child: Stack(
                                    children: [
                                      Container(
                                        width: 90,
                                        height: 90,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          image: DecorationImage(
                                            image: kIsWeb
                                                ? NetworkImage(_images[fileIndex].path) as ImageProvider
                                                : FileImage(File(_images[fileIndex].path)),
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        top: 0,
                                        right: 0,
                                        child: GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              _images.removeAt(fileIndex);
                                            });
                                          },
                                          child: _closeIcon(),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                      ],
                    ],
                  ),

                  SizedBox(height: 30.h),

                  // 29. Video Upload
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Video Upload',
                        style: FontFamilies.poppinsSemiBold.copyWith(
                          fontSize: 17.sp,
                          height: 1.0,
                          letterSpacing: -0.42,
                          color: Colors.black,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      _buildUploadVideo(), // Your video picker function
                      const VideoCompressionProgressBar(),
                      if (_videos.isNotEmpty || _existingVideo.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 100,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _existingVideo.length + _videos.length,
                            itemBuilder: (context, index) {
                              if (index < _existingVideo.length) {
                                final video = _existingVideo[index];
                                return Padding(
                                  padding: const EdgeInsets.only(right: 10),
                                  child: Stack(
                                    children: [
                                      InkWell(
                                        onTap: () {
                                          Get.to(() => VideoPlayerScreen(
                                              videoUrl: video.url));
                                        },
                                        child: Container(
                                          width: 90,
                                          height: 90,
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(16),
                                            color: Colors.grey[200],
                                            border: Border.all(
                                              color: Colors.grey[300]!,
                                              width: 1,
                                            ),
                                          ),
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              const Icon(Icons.video_file,
                                                  color: Colors.blue, size: 30),
                                              const SizedBox(height: 4),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 4),
                                                child: Text(
                                                  video.url.split('/').last,
                                                  style: const TextStyle(
                                                      fontSize: 8,
                                                      color: Colors.grey),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  textAlign: TextAlign.center,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        top: 0,
                                        right: 0,
                                        child: GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              _deletedvideoIds
                                                  .add(video.mediaVideoId);
                                              _existingVideo.removeAt(index);
                                            });
                                          },
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                                milliseconds: 200),
                                            curve: Curves.easeInOut,
                                            width: 20,
                                            height: 18,
                                            decoration: BoxDecoration(
                                              color:
                                                  Colors.red.withOpacity(0.8),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Center(
                                              child: Icon(Icons.close,
                                                  color: Colors.white,
                                                  size: 13),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              } else {
                                final fileIndex = index - _existingVideo.length;
                                final fileName =
                                    _videos[fileIndex].name;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 10),
                                  child: Stack(
                                    children: [
                                      Container(
                                        width: 90,
                                        height: 90,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          color: Colors.grey[200],
                                          border: Border.all(
                                            color: Colors.grey[300]!,
                                            width: 1,
                                          ),
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            const Icon(Icons.video_file,
                                                color: Colors.blue, size: 30),
                                            const SizedBox(height: 4),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 4),
                                              child: Text(
                                                fileName,
                                                style: const TextStyle(
                                                    fontSize: 8,
                                                    color: Colors.grey),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Positioned(
                                        top: 0,
                                        right: 0,
                                        child: GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              _videos.removeAt(fileIndex);
                                            });
                                          },
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                                milliseconds: 200),
                                            curve: Curves.easeInOut,
                                            width: 20,
                                            height: 18,
                                            decoration: BoxDecoration(
                                              color:
                                                  Colors.red.withOpacity(0.8),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Center(
                                              child: Icon(Icons.close,
                                                  color: Colors.white,
                                                  size: 13),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                      ],
                    ],
                  ),

                  SizedBox(height: 30.h),

                  // Submit Button
                  Align(
                    alignment: Alignment.center,
                    child: ElevatedButton(
                      onPressed: _isLoading
                          ? null
                          : () {
                              if (widget.edit == true) {
                                _validateAndSubmit1();
                              } else {
                                _validateAndSubmit();
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF02487C),
                        disabledBackgroundColor:
                            const Color(0xFF02487C).withOpacity(0.6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(32.96),
                        ),
                        padding: EdgeInsets.symmetric(
                            horizontal: _isLoading ? 30 : 60, vertical: 12),
                      ),
                      child: _isLoading
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  widget.edit == true
                                      ? "Updating..."
                                      : "Submitting...",
                                  style: TextStyle(
                                    fontFamily: 'Sarala',
                                    fontWeight: FontWeight.w400,
                                    fontSize: 18.sp,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            )
                          : Text(
                              "Submit",
                              style: TextStyle(
                                fontFamily: 'Sarala',
                                fontWeight: FontWeight.w400,
                                fontSize: 20.sp,
                                height: 31.18 / 19.78,
                                letterSpacing: -0.78,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
        ],
      ),
    ),
  ),
);
}

  // New method for API-based dropdowns - Fixed error handling
  Widget _buildApiDropdown<T>({
    required String label,
    required T? selectedValue,
    required AsyncValue<List<T>> asyncValue,
    required String hint,
    required String Function(T) displayText,
    required ValueChanged<T?>? onChanged,
    required ValueNotifier<String?> errorNotifier,
    required dynamic Function(T) getId,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: FontFamilies.poppinsSemiBold.copyWith(
            fontSize: 17.sp,
            height: 1.0,
            letterSpacing: -0.42,
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 10.h),
        ValueListenableBuilder<String?>(
          valueListenable: errorNotifier,
          builder: (context, errorText, child) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 52.14,
                  width: double.infinity, // Fixed width
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: errorText != null
                          ? Colors.red
                          : const Color(0xFFE3E3E3),
                      width: 0.84,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: asyncValue.when(
                      data: (items) {
                        T? validSelectedValue;
                        if (selectedValue != null) {
                          for (final item in items) {
                            if (getId(item) == getId(selectedValue)) {
                              validSelectedValue = item;
                              break;
                            }
                          }
                          if (validSelectedValue == null) {
                            print(
                                'Selected value for $label not found in items list');
                          }
                        }

                        return DropdownButtonFormField2<T>(
                          isExpanded: true,
                          value: validSelectedValue,
                          decoration: const InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                            border: InputBorder.none,
                          ),
                          buttonStyleData: ButtonStyleData(
                            height: 52.14,
                            padding: EdgeInsets.only(left: 10.w, right: 6.w),
                            decoration: const BoxDecoration(
                              color: Colors.transparent,
                            ),
                          ),
                          iconStyleData: const IconStyleData(
                            icon: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: Color(0xFF64748B),
                              size: 24,
                            ),
                            openMenuIcon: Icon(
                              Icons.keyboard_arrow_up_rounded,
                              color: Color(0xFF02487C),
                              size: 24,
                            ),
                          ),
                          dropdownStyleData: DropdownStyleData(
                            maxHeight: 260.h,
                            elevation: 4,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14.r),
                              color: Colors.white,
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.08),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                  spreadRadius: 0,
                                ),
                              ],
                            ),
                            offset: const Offset(0, 4),
                          ),
                          menuItemStyleData: MenuItemStyleData(
                            height: 46.h,
                            padding: EdgeInsets.symmetric(
                              horizontal: 6.w,
                              vertical: 2.h,
                            ),
                          ),
                          hint: Text(
                            hint,
                            style: FontFamilies.poppinsRegular.copyWith(
                              color: const Color(0xFF94A3B8),
                              fontSize: 14.sp,
                            ),
                          ),
                          selectedItemBuilder: (context) {
                            return items.map((item) {
                              return Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  displayText(item),
                                  style: FontFamilies.poppinsMedium.copyWith(
                                    fontSize: 14.sp,
                                    color: const Color(0xFF1E293B),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList();
                          },
                          items: items.map((item) {
                            final bool isSelected = validSelectedValue != null &&
                                getId(item) == getId(validSelectedValue);
                            return DropdownMenuItem<T>(
                              value: item,
                              child: Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10.w,
                                  vertical: 8.h,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFF02487C).withOpacity(0.08)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        displayText(item),
                                        style:
                                            FontFamilies.poppinsRegular.copyWith(
                                          fontSize: 14.sp,
                                          fontWeight: isSelected
                                              ? FontWeight.w600
                                              : FontWeight.w400,
                                          color: isSelected
                                              ? const Color(0xFF02487C)
                                              : const Color(0xFF1F2937),
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (isSelected)
                                      Icon(
                                        Icons.check_rounded,
                                        color: const Color(0xFF02487C),
                                        size: 18.sp,
                                      ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            onChanged?.call(value);
                            errorNotifier.value = null;
                          },
                          validator: (value) => value == null ? '' : null,
                        );
                      },
                      loading: () => const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
                        child: ShimmerContainer(
                          width: double.infinity,
                          height: double.infinity,
                          borderRadius: BorderRadius.all(Radius.circular(6)),
                        ),
                      ),
                      error: (error, stack) {
                        print('Error loading $label: $error');
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            'Error loading $label',
                            style:
                                TextStyle(color: Colors.red, fontSize: 12.sp),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                if (errorText != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Text(
                      errorText,
                      style: TextStyle(color: Colors.red, fontSize: 12.sp),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildUploadImage() {
    return GestureDetector(
      onTap: _pickMultipleImages,
      child: Container(
        width: double.infinity,
        height: 142,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFEDEDED)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.image, size: 32, color: Colors.grey),
              SizedBox(height: 8),
              Text('Upload images'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextFormField({
    required String label,
    String? hint,
    bool obscureText = false,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    bool isMultiline = false,
    required ValueNotifier<String?> errorNotifier,
    Function(String)? onChanged, // Add this parameter
    bool isReadOnly = false, // Add this parameter
    FocusNode? focusNode,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: FontFamilies.poppinsSemiBold.copyWith(
            fontSize: 17.sp,
            height: 1.0,
            letterSpacing: -0.42,
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 10.h),
        ValueListenableBuilder<String?>(
          valueListenable: errorNotifier,
          builder: (context, errorText, child) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  height: isMultiline ? 120.h : 52.14,
                  decoration: BoxDecoration(
                    color: isReadOnly
                        ? Colors.grey[100]
                        : Colors.white, // Different color for read-only
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: errorText != null
                          ? Colors.red
                          : const Color(0xFFE3E3E3),
                      width: 0.84,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 20, right: 8),
                    child: TextFormField(
                      controller: controller,
                      focusNode: focusNode, // Add this line
                      obscureText: obscureText,
                      keyboardType: keyboardType,
                      textAlign: TextAlign.left,
                      maxLines: isMultiline ? 5 : 1,
                      readOnly: isReadOnly, // Add read-only support
                      onChanged: onChanged ??
                          (value) {
                            if (errorNotifier.value != null) {
                              errorNotifier.value = null;
                            }
                          },
                      style: TextStyle(
                        color: isReadOnly
                            ? Colors.grey[600]
                            : Colors
                                .black, // Different text color for read-only
                      ),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: hint,
                        hintStyle: TextStyle(
                          color: Colors.grey,
                          fontSize: 14.sp,
                        ),
                      ),
                    ),
                  ),
                ),
                if (errorText != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Text(
                      errorText,
                      style: TextStyle(color: Colors.red, fontSize: 12.sp),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildUploadVideo() {
    return GestureDetector(
      onTap: _pickMultipleVideos,
      child: Container(
        width: double.infinity,
        height: 142,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFEDEDED)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.video_library, size: 32, color: Colors.grey),
              SizedBox(height: 8),
              Text('Upload videos'),
              SizedBox(height: 4),
              Text(
                'Upload video below 20MB',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _calculatePlotArea() {
    final lengthText = _lengthController.text.trim();
    final breadthText = _breathController.text.trim();

    if (lengthText.isNotEmpty && breadthText.isNotEmpty) {
      try {
        final length = double.parse(lengthText);
        final breadth = double.parse(breadthText);
        final plotArea = length * breadth;

        // Update plot area field with calculated value
        _plotAreaController.text = plotArea.toStringAsFixed(2);

        // Clear any existing error for plot area
        plotAreaError.value = null;
      } catch (e) {
        // Handle parsing errors - invalid number format
        // ignore: avoid_print
        print('Error calculating plot area: $e');
      }
    } else {
      // Clear plot area if either length or breadth is empty
      _plotAreaController.text = '';
    }
  }

  // Keep the original dropdown method for static dropdowns
  Widget _buildStaticDropdown({
    required String label,
    required String? selectedValue,
    required List<String> items,
    required String hint,
    required ValueChanged<String?> onChanged,
    required ValueNotifier<String?> errorNotifier,
  }) {
    String? validSelectedValue;
    if (selectedValue != null) {
      for (final item in items) {
        if (item.toLowerCase() == selectedValue.toLowerCase()) {
          validSelectedValue = item.toLowerCase();
          break;
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: FontFamilies.poppinsSemiBold.copyWith(
            fontSize: 17.sp,
            height: 1.0,
            letterSpacing: -0.42,
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 10.h),
        ValueListenableBuilder<String?>(
          valueListenable: errorNotifier,
          builder: (context, errorText, child) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 52.14,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: errorText != null
                          ? Colors.red
                          : const Color(0xFFE3E3E3),
                      width: 0.84,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: DropdownButtonFormField2<String>(
                      isExpanded: true,
                      value: validSelectedValue,
                      decoration: const InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                        border: InputBorder.none,
                      ),
                      buttonStyleData: ButtonStyleData(
                        height: 52.14,
                        padding: EdgeInsets.only(left: 10.w, right: 6.w),
                        decoration: const BoxDecoration(
                          color: Colors.transparent,
                        ),
                      ),
                      iconStyleData: const IconStyleData(
                        icon: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Color(0xFF64748B),
                          size: 24,
                        ),
                        openMenuIcon: Icon(
                          Icons.keyboard_arrow_up_rounded,
                          color: Color(0xFF02487C),
                          size: 24,
                        ),
                      ),
                      dropdownStyleData: DropdownStyleData(
                        maxHeight: 260.h,
                        elevation: 4,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14.r),
                          color: Colors.white,
                          border: Border.all(
                            color: const Color(0xFFE2E8F0),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                              spreadRadius: 0,
                            ),
                          ],
                        ),
                        offset: const Offset(0, 4),
                      ),
                      menuItemStyleData: MenuItemStyleData(
                        height: 46.h,
                        padding: EdgeInsets.symmetric(
                          horizontal: 6.w,
                          vertical: 2.h,
                        ),
                      ),
                      hint: Text(
                        hint,
                        style: FontFamilies.poppinsRegular.copyWith(
                          color: const Color(0xFF94A3B8),
                          fontSize: 14.sp,
                        ),
                      ),
                      selectedItemBuilder: (context) {
                        return items.map((item) {
                          final display = item.isNotEmpty
                              ? item[0].toUpperCase() + item.substring(1)
                              : item;
                          return Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              display,
                              style: FontFamilies.poppinsMedium.copyWith(
                                fontSize: 14.sp,
                                color: const Color(0xFF1E293B),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList();
                      },
                      items: items.map((item) {
                        final String val = item.toLowerCase();
                        final bool isSelected = validSelectedValue == val;
                        final String display = item.isNotEmpty
                            ? item[0].toUpperCase() + item.substring(1)
                            : item;
                        return DropdownMenuItem<String>(
                          value: val,
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 8.h,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF02487C).withOpacity(0.08)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    display,
                                    style:
                                        FontFamilies.poppinsRegular.copyWith(
                                      fontSize: 14.sp,
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                      color: isSelected
                                          ? const Color(0xFF02487C)
                                          : const Color(0xFF1F2937),
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (isSelected)
                                  Icon(
                                    Icons.check_rounded,
                                    color: const Color(0xFF02487C),
                                    size: 18.sp,
                                  ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        onChanged(value);
                        errorNotifier.value = null;
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) return '';
                        return null;
                      },
                    ),
                  ),
                ),
                if (errorText != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Text(
                      errorText,
                      style: TextStyle(color: Colors.red, fontSize: 12.sp),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  @override
  void dispose() {
    // Dispose all text controllers
    _propertyNameController.dispose();
    _mobileNumberController.dispose();
    _addressController.dispose();
    _descriptionController.dispose();
    _bathroomController.dispose();
    _bedroomController.dispose();
    _superBuildAreaController.dispose();
    _carpetAreaController.dispose();
    _floorNumberController.dispose();
    _totalFloorController.dispose();
    _bikeParkingController.dispose();
    _carParkingController.dispose();
    _washRoomController.dispose();
    _plotAreaController.dispose();
    _centController.dispose();
    _lengthController.dispose();
    _breathController.dispose();
    _amountController.dispose();

    // Dispose error notifiers for dropdowns
    stateError.dispose();
    districtError.dispose();
    // cityError.dispose();
    furnishedError.dispose();
    listedByError.dispose();
    buildingDirectionError.dispose();
    bhkError.dispose();
    constructionStatusError.dispose();
    maintenanceError.dispose();
    bachelorError.dispose();

    // Dispose error notifiers for text fields
    propertyNameError.dispose();
    mobileNumberError.dispose();
    addressError.dispose();
    descriptionError.dispose();
    bathroomError.dispose();
    bedroomError.dispose();
    superBuildAreaError.dispose();
    carpetAreaError.dispose();
    floorNumberError.dispose();
    totalFloorError.dispose();
    bikeParkingError.dispose();
    carParkingError.dispose();
    washRoomError.dispose();
    plotAreaError.dispose();
    centError.dispose();
    lengthError.dispose();
    breathError.dispose();
    amountError.dispose();

    _propertyNameFocus.dispose();
    _mobileNumberFocus.dispose();
    _addressFocus.dispose();
    _descriptionFocus.dispose();
    _bathroomFocus.dispose();
    _bedroomFocus.dispose();
    _superBuildAreaFocus.dispose();
    _carpetAreaFocus.dispose();
    _floorNumberFocus.dispose();
    _totalFloorFocus.dispose();
    _bikeParkingFocus.dispose();
    _carParkingFocus.dispose();
    _washRoomFocus.dispose();
    _plotAreaFocus.dispose();
    _centFocus.dispose();
    _lengthFocus.dispose();
    _breathFocus.dispose();
    _amountFocus.dispose();

    super.dispose();
  }

  Future<void> _ensureCoordinates() async {
    if ((_lat == null || _lng == null) &&
        _addressController.text.trim().isNotEmpty) {
      try {
        final locations =
            await locationFromAddress(_addressController.text.trim());
        if (locations.isNotEmpty) {
          _lat = locations.first.latitude;
          _lng = locations.first.longitude;
        }
      } catch (e) {
        print("Geocoding fallback error: $e");
      }
    }
    if ((_lat == null || _lng == null) &&
        Get.isRegistered<LocationController>()) {
      final loc = Get.find<LocationController>();
      if (loc.latitude.value != 0.0) {
        _lat = loc.latitude.value;
        _lng = loc.longitude.value;
      }
    }
  }

  void _validateAndSubmit() async {
    if (_isLoading) return;
    bool isValid = true;
    FocusNode? firstErrorFocusNode;

    // Clear all previous errors
    propertyNameError.value = null;
    mobileNumberError.value = null;
    addressError.value = null;
    descriptionError.value = null;
    amountError.value = null;
    bedroomError.value = null;
    bathroomError.value = null;
    superBuildAreaError.value = null;
    carpetAreaError.value = null;
    floorNumberError.value = null;
    totalFloorError.value = null;
    bikeParkingError.value = null;
    carParkingError.value = null;
    washRoomError.value = null;
    plotAreaError.value = null;
    centError.value = null;
    lengthError.value = null;
    breathError.value = null;
    stateError.value = null;
    districtError.value = null;
    // cityError.value = null;
    furnishedError.value = null;
    buildingDirectionError.value = null;
    bhkError.value = null;
    constructionStatusError.value = null;
    maintenanceError.value = null;
    bachelorError.value = null;

    // Validate text fields
    if (_propertyNameController.text.trim().isEmpty) {
      propertyNameError.value = "Property name is required";
      firstErrorFocusNode ??= _propertyNameFocus;
      isValid = false;
    }

    if (_mobileNumberController.text.trim().isEmpty) {
      mobileNumberError.value = "Mobile number is required";
      firstErrorFocusNode ??= _mobileNumberFocus;
      isValid = false;
    } else if (_mobileNumberController.text.trim().length != 10) {
      mobileNumberError.value = "Mobile number must be 10 digits";
      firstErrorFocusNode ??= _mobileNumberFocus;
      isValid = false;
    }

    if (_addressController.text.trim().isEmpty) {
      addressError.value = "Address is required";
      firstErrorFocusNode ??= _addressFocus;
      isValid = false;
    }

    if (_descriptionController.text.trim().isEmpty) {
      descriptionError.value = "Description is required";
      firstErrorFocusNode ??= _descriptionFocus;
      isValid = false;
    }

    if (_amountController.text.trim().isEmpty) {
      amountError.value = "Amount is required";
      firstErrorFocusNode ??= _amountFocus;
      isValid = false;
    }

    if (_centController.text.trim().isNotEmpty) {
      final parsedCent = double.tryParse(_centController.text.trim());
      if (parsedCent == null || parsedCent <= 0) {
        centError.value = "Cent must be a valid positive number";
        firstErrorFocusNode ??= _centFocus;
        isValid = false;
      }
    }

    if (!isLandsPlots &&
        !defalut &&
        !isShopsOffices &&
        _bathroomController.text.trim().isEmpty) {
      bathroomError.value = "Bathroom count is required";
      firstErrorFocusNode ??= _bathroomFocus;
      isValid = false;
    }


    if (!isLandsPlots &&
        !defalut &&
        _superBuildAreaController.text.trim().isEmpty) {
      superBuildAreaError.value = "Super build area is required";
      firstErrorFocusNode ??= _superBuildAreaFocus;
      isValid = false;
    }

    final totalImages = _images.length + _existingImages.length;
    if (totalImages < 3) {
      imageError.value = "Please upload at least 3 images";
      isValid = false;
    } else {
      imageError.value = null;
    }

    if (!isLandsPlots &&
        !defalut &&
        _carpetAreaController.text.trim().isEmpty) {
      carpetAreaError.value = "Carpet area is required";
      firstErrorFocusNode ??= _carpetAreaFocus;
      isValid = false;
    }

    if (!isLandsPlots &&
        !defalut &&
        _floorNumberController.text.trim().isEmpty) {
      floorNumberError.value = "Floor number is required";
      firstErrorFocusNode ??= _floorNumberFocus;
      isValid = false;
    }

    if (!isLandsPlots &&
        !defalut &&
        _totalFloorController.text.trim().isEmpty) {
      totalFloorError.value = "Total floor is required";
      firstErrorFocusNode ??= _totalFloorFocus;
      isValid = false;
    }

    if (!isLandsPlots &&
        !defalut &&
        _bikeParkingController.text.trim().isEmpty) {
      bikeParkingError.value = "Bike parking is required";
      firstErrorFocusNode ??= _bikeParkingFocus;
      isValid = false;
    }

    if (!isLandsPlots &&
        !defalut &&
        _carParkingController.text.trim().isEmpty) {
      carParkingError.value = "Car parking is required";
      firstErrorFocusNode ??= _carParkingFocus;
      isValid = false;
    }

    if (isShopsOffices && _washRoomController.text.trim().isEmpty) {
      washRoomError.value = "Wash room count is required";
      firstErrorFocusNode ??= _washRoomFocus;
      isValid = false;
    }

    if (!isSaleHouseApartment &&
        !isRentHouseApartment &&
        !isShopsOffices &&
        !defalut &&
        _plotAreaController.text.trim().isEmpty) {
      plotAreaError.value = "Plot area is required";
      firstErrorFocusNode ??= _plotAreaFocus;
      isValid = false;
    }

    if (!isSaleHouseApartment &&
        !isRentHouseApartment &&
        !isShopsOffices &&
        !defalut &&
        _lengthController.text.trim().isEmpty) {
      lengthError.value = "Length is required";
      firstErrorFocusNode ??= _lengthFocus;
      isValid = false;
    }

    if (!isSaleHouseApartment &&
        !isRentHouseApartment &&
        !isShopsOffices &&
        !defalut &&
        _breathController.text.trim().isEmpty) {
      breathError.value = "Breadth is required";
      firstErrorFocusNode ??= _breathFocus;
      isValid = false;
    }

    // Dropdown validations
    if (selectedState == null) {
      stateError.value = "State is required";
      isValid = false;
    }

    if (selectedDistrict == null) {
      districtError.value = "District is required";
      isValid = false;
    }

    // if (selectedCity == null) {
    //   cityError.value = "City is required";
    //   isValid = false;
    // }

    if (!isLandsPlots && !defalut && selectedFurnished == null) {
      furnishedError.value = "Furnished option is required";
      isValid = false;
    }

    if (selectedBuildingDirection == null) {
      buildingDirectionError.value = isLandsPlots
          ? "Direction is required"
          : "Building direction is required";
      isValid = false;
    }

    if (!isLandsPlots && !defalut && !isShopsOffices && selectedBhk == null) {
      bhkError.value = "BHK is required";
      isValid = false;
    }

    if (!isLandsPlots && !defalut && selectedConstructionStatus == null) {
      constructionStatusError.value = "Construction status is required";
      isValid = false;
    }

    if (!isLandsPlots && !defalut && selectedMaintenance == null) {
      maintenanceError.value = "Maintenance is required";
      isValid = false;
    }

    if (!isLandsPlots &&
        !isSaleHouseApartment &&
        !defalut &&
        !isShopsOffices &&
        selectedBachelor == null) {
      bachelorError.value = "Bachelor preference is required";
      isValid = false;
    }

    // If any validation failed, focus the first invalid field
    if (!isValid) {
      if (firstErrorFocusNode != null) {
        FocusScope.of(context).requestFocus(firstErrorFocusNode);
      }
      Fluttertoast.showToast(msg: "Please fill all required fields");
    } else {
      setState(() {
        _isLoading = true;
      });
      await _ensureCoordinates();
      _submitToApi();
    }
  }

  Future<void> _submitToApi() async {

    const secureStorage = FlutterSecureStorage();

    try {
      // Collect form data
      Map<String, dynamic> formData = _collectFormData();

      formData.forEach((key, value) {
        print('$key: $value');
      });

      // Prepare multipart request
      var request =
          http.MultipartRequest('POST', Uri.parse(ConstsApi.uploadform));

      // Add form fields
      formData.forEach((key, value) {
        if (value != null) {
          request.fields[key] = value.toString();
        }
      });

      // Handle images
      for (final img in _images) {
        if (kIsWeb) {
          final bytes = await img.readAsBytes();
          request.files.add(http.MultipartFile.fromBytes(
            'images[]',
            bytes,
            filename: img.name,
            contentType: MediaType(
              'image',
              lookupMimeType(img.name)?.split('/')[1] ?? 'jpeg',
            ),
          ));
        } else {
          request.files.add(await http.MultipartFile.fromPath(
            'images[]',
            img.path,
            contentType: MediaType(
              'image',
              lookupMimeType(img.path)?.split('/')[1] ?? 'jpeg',
            ),
          ));
        }
      }

      // Handle videos
      for (final vid in _videos) {
        if (kIsWeb) {
          final bytes = await vid.readAsBytes();
          request.files.add(http.MultipartFile.fromBytes(
            'videos[]',
            bytes,
            filename: vid.name,
            contentType: MediaType(
              'video',
              lookupMimeType(vid.name)?.split('/')[1] ?? 'mp4',
            ),
          ));
        } else {
          request.files.add(await http.MultipartFile.fromPath(
            'videos[]',
            vid.path,
            contentType: MediaType(
              'video',
              lookupMimeType(vid.path)?.split('/')[1] ?? 'mp4',
            ),
          ));
        }
      }

      // Add authorization
      final token = await secureStorage.read(key: 'auth_token');
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
        request.headers['Accept'] = 'application/json';
      }

      // Send request
      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      print('Status Code: ${response.statusCode}');
      print('Response Body: $responseBody');

      // ✅ SUCCESS
      if (response.statusCode == 200) {
        CommonPopup.showSubmissionSuccess(
          context,
          itemName: _propertyNameController.text,
          onOk: () {
            ref.invalidate(propertyListProvider);
            ref.invalidate(enquiryListUserPropertyProvider);
            ref.invalidate(enquiryListvendorPropertyProvider);
            clear();
            Get.back();
          },
        );
      }

      // ⚠️ VALIDATION ERROR (422)
      else if (response.statusCode == 422) {
        final errorJson = json.decode(responseBody);
        final errors = errorJson['errors'] as Map<String, dynamic>?;

        String errorMessage = "Validation failed";

        if (errors != null && errors.isNotEmpty) {
          final firstKey = errors.keys.first;
          final firstMessages = errors[firstKey];
          if (firstMessages is List && firstMessages.isNotEmpty) {
            errorMessage = firstMessages.first.toString();
          }
        }

        CommonPopup.show(
          context,
          title: "Validation Error",
          message: errorMessage,
          isSuccess: false,
        );
      }

      // ❌ OTHER ERRORS
      else {
        final errorJson = json.decode(responseBody);
        final message = errorJson['message'] ?? 'An unknown error occurred.';

        CommonPopup.show(
          context,
          title: "Error",
          message: message,
          isSuccess: false,
        );
      }
    } catch (e) {
      CommonPopup.show(
        context,
        title: "Exception",
        message: e.toString(),
        isSuccess: false,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<File?> _downloadFile(String url, String fileName) async {
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final dir = await getTemporaryDirectory();
        final filePath = path.join(dir.path, fileName); // ✅ Correct usage
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);
        return file;
      }
    } catch (e) {
      // ignore: avoid_print
      print('⚠ Download error: $e');
    }
    return null;
  }

  Map<String, dynamic> _collectFormData() {
    Map<String, dynamic> formData = {
      // Basic Information
      'property_name': _propertyNameController.text.trim(),
      'mobile_number': _mobileNumberController.text.trim(),
      'address': _addressController.text.trim(),
      'description': _descriptionController.text.trim(),
      // Normalize amount input to ensure APIs get plain numbers, not formatted strings
      'amount': _amountController.text.trim().replaceAll(',', ''),
      'status': 'available',
      'action_id': 1,
      'url_id': widget.id,

      // Location (API-based IDs)
      'state_id': selectedState?.id,
      'district_id': selectedDistrict?.id,
      'latitude': _lat,
      'longitude': _lng,

      // API-based dropdown IDs
      'building_direction_id': selectedBuildingDirection?.id,
      if (_centController.text.trim().isNotEmpty)
        'cent': _centController.text.trim(),
    };

    // Conditional fields based on property type

    // Fields hidden for lands-plots
    if (!isLandsPlots && !defalut) {
      formData.addAll({
        'furnished_id': selectedFurnished?.id,
        'super_builtup_area': _superBuildAreaController.text.trim(),
        'carpet_area': _carpetAreaController.text.trim(),
        'floor_no': _floorNumberController.text.trim(),
        'total_floors': _totalFloorController.text.trim(),
        'bike_parking': _bikeParkingController.text.trim(),
        'car_parking': _carParkingController.text.trim(),
        'construction_status_id': selectedConstructionStatus?.id,
        'maintenance_id': selectedMaintenance?.id,
      });

      if (!isShopsOffices) {
        formData.addAll({
          'bathroom': _bathroomController.text.trim(),
          'bedrooms': _bedroomController.text.trim().isNotEmpty
              ? _bedroomController.text.trim()
              : (selectedBhk?.name.replaceAll(RegExp(r'[^0-9]'), '') ?? ''),
          'bhk_id': selectedBhk?.id,
        });
      }
    }

    // Bachelor field - Hidden for lands-plots, sale house & apartment, shops and offices
    if (!isLandsPlots && !defalut && !isSaleHouseApartment && !isShopsOffices) {
      formData['bachelor'] = selectedBachelor;
    }

    // Wash Room - For shops and offices
    if (isShopsOffices) {
      formData['wash_room'] = _washRoomController.text.trim();
    }

    // Plot related fields - Hidden for sale house & apartment, rent house & apartment, shops and offices
    if (!isSaleHouseApartment &&
        !defalut &&
        !isRentHouseApartment &&
        !isShopsOffices) {
      formData.addAll({
        'plot_area': _plotAreaController.text.trim(),
        'length': _lengthController.text.trim(),
        'breadth': _breathController.text
            .trim(), // Note: Fixed spelling from "breath" to "breadth"
      });
    }

    // Additional metadata
    formData.addAll({'subcategory_id': widget.id, 'form_type': widget.form});

    return formData;
  }

  void clear() {
    setState(() {
      // Clear controllers
      _propertyNameController.clear();
      _mobileNumberController.clear();
      _addressController.clear();
      _descriptionController.clear();
      _amountController.clear();
      _bathroomController.clear();
      _bedroomController.clear();
      _superBuildAreaController.clear();
      _carpetAreaController.clear();
      _floorNumberController.clear();
      _totalFloorController.clear();
      _bikeParkingController.clear();
      _carParkingController.clear();
      _washRoomController.clear();
      _plotAreaController.clear();
      _centController.clear();
      _lengthController.clear();
      _breathController.clear();

      // Clear dropdown values
      selectedState = null;
      selectedDistrict = null;
      // selectedCity = null;
      selectedFurnished = null;
      selectedListedBy = null;
      selectedBuildingDirection = null;
      selectedBhk = null;
      selectedConstructionStatus = null;
      selectedMaintenance = null;
      _lat = null;
      _lng = null;

      // Clear image/video list
      _images.clear();
      _videos.clear();

      // Clear error messages
      propertyNameError.value = null;
      mobileNumberError.value = null;
      addressError.value = null;
      descriptionError.value = null;
      amountError.value = null;
      bathroomError.value = null;
      bedroomError.value = null;
      superBuildAreaError.value = null;
      carpetAreaError.value = null;
      floorNumberError.value = null;
      totalFloorError.value = null;
      bikeParkingError.value = null;
      carParkingError.value = null;
      washRoomError.value = null;
      plotAreaError.value = null;
      centError.value = null;
      lengthError.value = null;
      breathError.value = null;
      stateError.value = null;
      districtError.value = null;
      // cityError.value = null;
      furnishedError.value = null;
      listedByError.value = null;
      buildingDirectionError.value = null;
      bhkError.value = null;
      constructionStatusError.value = null;
      maintenanceError.value = null;
      bachelorError.value = null;
    });
  }

  void _validateAndSubmit1() async {
    if (_isLoading) return;
    bool isValid = true;
    FocusNode? firstErrorFocusNode;

    // Clear all previous errors
    propertyNameError.value = null;
    mobileNumberError.value = null;
    addressError.value = null;
    descriptionError.value = null;
    amountError.value = null;
    bedroomError.value = null;
    bathroomError.value = null;
    superBuildAreaError.value = null;
    carpetAreaError.value = null;
    floorNumberError.value = null;
    totalFloorError.value = null;
    bikeParkingError.value = null;
    carParkingError.value = null;
    washRoomError.value = null;
    plotAreaError.value = null;
    centError.value = null;
    lengthError.value = null;
    breathError.value = null;
    stateError.value = null;
    districtError.value = null;
    // cityError.value = null;
    furnishedError.value = null;
    buildingDirectionError.value = null;
    bhkError.value = null;
    constructionStatusError.value = null;
    maintenanceError.value = null;
    bachelorError.value = null;

    // Validate text fields
    if (_propertyNameController.text.trim().isEmpty) {
      propertyNameError.value = "Property name is required";
      firstErrorFocusNode ??= _propertyNameFocus;
      isValid = false;
    }

    if (_mobileNumberController.text.trim().isEmpty) {
      mobileNumberError.value = "Mobile number is required";
      firstErrorFocusNode ??= _mobileNumberFocus;
      isValid = false;
    } else if (_mobileNumberController.text.trim().length != 10) {
      mobileNumberError.value = "Mobile number must be 10 digits";
      firstErrorFocusNode ??= _mobileNumberFocus;
      isValid = false;
    }

    if (_addressController.text.trim().isEmpty) {
      addressError.value = "Address is required";
      firstErrorFocusNode ??= _addressFocus;
      isValid = false;
    }

    if (_descriptionController.text.trim().isEmpty) {
      descriptionError.value = "Description is required";
      firstErrorFocusNode ??= _descriptionFocus;
      isValid = false;
    }

    if (_amountController.text.trim().isEmpty) {
      amountError.value = "Amount is required";
      firstErrorFocusNode ??= _amountFocus;
      isValid = false;
    }

    if (_centController.text.trim().isNotEmpty) {
      final parsedCent = double.tryParse(_centController.text.trim());
      if (parsedCent == null || parsedCent <= 0) {
        centError.value = "Cent must be a valid positive number";
        firstErrorFocusNode ??= _centFocus;
        isValid = false;
      }
    }

    if (!isLandsPlots &&
        !defalut &&
        !isShopsOffices &&
        _bathroomController.text.trim().isEmpty) {
      bathroomError.value = "Bathroom count is required";
      firstErrorFocusNode ??= _bathroomFocus;
      isValid = false;
    }


    if (!isLandsPlots &&
        !defalut &&
        _superBuildAreaController.text.trim().isEmpty) {
      superBuildAreaError.value = "Super build area is required";
      firstErrorFocusNode ??= _superBuildAreaFocus;
      isValid = false;
    }

    final totalImages = _images.length + _existingImages.length;
    if (totalImages < 3) {
      imageError.value = "Please upload at least 3 images";
      isValid = false;
    } else {
      imageError.value = null;
    }

    if (!isLandsPlots &&
        !defalut &&
        _carpetAreaController.text.trim().isEmpty) {
      carpetAreaError.value = "Carpet area is required";
      firstErrorFocusNode ??= _carpetAreaFocus;
      isValid = false;
    }

    if (!isLandsPlots &&
        !defalut &&
        _floorNumberController.text.trim().isEmpty) {
      floorNumberError.value = "Floor number is required";
      firstErrorFocusNode ??= _floorNumberFocus;
      isValid = false;
    }

    if (!isLandsPlots &&
        !defalut &&
        _totalFloorController.text.trim().isEmpty) {
      totalFloorError.value = "Total floor is required";
      firstErrorFocusNode ??= _totalFloorFocus;
      isValid = false;
    }

    if (!isLandsPlots &&
        !defalut &&
        _bikeParkingController.text.trim().isEmpty) {
      bikeParkingError.value = "Bike parking is required";
      firstErrorFocusNode ??= _bikeParkingFocus;
      isValid = false;
    }

    if (!isLandsPlots &&
        !defalut &&
        _carParkingController.text.trim().isEmpty) {
      carParkingError.value = "Car parking is required";
      firstErrorFocusNode ??= _carParkingFocus;
      isValid = false;
    }

    if (isShopsOffices && _washRoomController.text.trim().isEmpty) {
      washRoomError.value = "Wash room count is required";
      firstErrorFocusNode ??= _washRoomFocus;
      isValid = false;
    }

    if (!isSaleHouseApartment &&
        !isRentHouseApartment &&
        !isShopsOffices &&
        !defalut &&
        _plotAreaController.text.trim().isEmpty) {
      plotAreaError.value = "Plot area is required";
      firstErrorFocusNode ??= _plotAreaFocus;
      isValid = false;
    }

    if (!isSaleHouseApartment &&
        !isRentHouseApartment &&
        !isShopsOffices &&
        !defalut &&
        _lengthController.text.trim().isEmpty) {
      lengthError.value = "Length is required";
      firstErrorFocusNode ??= _lengthFocus;
      isValid = false;
    }

    if (!isSaleHouseApartment &&
        !isRentHouseApartment &&
        !isShopsOffices &&
        !defalut &&
        _breathController.text.trim().isEmpty) {
      breathError.value = "Breadth is required";
      firstErrorFocusNode ??= _breathFocus;
      isValid = false;
    }

    // Dropdown validations
    if (selectedState == null) {
      stateError.value = "State is required";
      isValid = false;
    }

    if (selectedDistrict == null) {
      districtError.value = "District is required";
      isValid = false;
    }

    // if (selectedCity == null) {
    //   cityError.value = "City is required";
    //   isValid = false;
    // }

    if (!isLandsPlots && !defalut && selectedFurnished == null) {
      furnishedError.value = "Furnished option is required";
      isValid = false;
    }

    if (selectedBuildingDirection == null) {
      buildingDirectionError.value = isLandsPlots
          ? "Direction is required"
          : "Building direction is required";
      isValid = false;
    }

    if (!isLandsPlots && !defalut && !isShopsOffices && selectedBhk == null) {
      bhkError.value = "BHK is required";
      isValid = false;
    }

    if (!isLandsPlots && !defalut && selectedConstructionStatus == null) {
      constructionStatusError.value = "Construction status is required";
      isValid = false;
    }

    if (!isLandsPlots && !defalut && selectedMaintenance == null) {
      maintenanceError.value = "Maintenance is required";
      isValid = false;
    }

    if (!isLandsPlots &&
        !isSaleHouseApartment &&
        !defalut &&
        !isShopsOffices &&
        selectedBachelor == null) {
      bachelorError.value = "Bachelor preference is required";
      isValid = false;
    }

    // If any validation failed, focus the first invalid field
    if (!isValid) {
      if (firstErrorFocusNode != null) {
        FocusScope.of(context).requestFocus(firstErrorFocusNode);
      }
      Fluttertoast.showToast(msg: "Please fill all required fields");
    } else {
      setState(() {
        _isLoading = true;
      });
      await _ensureCoordinates();
      _submitToApiupdate();
    }
  }

  Future<void> _submitToApiupdate() async {
    const secureStorage = FlutterSecureStorage();

    try {
      // Collect form data
      Map<String, dynamic> formData = _collectFormData1();

      formData.forEach((key, value) {
        print('$key: $value');
      });

      // Prepare multipart request
      var request =
          http.MultipartRequest('POST', Uri.parse(ConstsApi.porpertyupdate));

      // Add form fields
      formData.forEach((key, value) {
        if (value != null) {
          request.fields[key] = value.toString();
        }
      });

      if (_deletedImageIds.isNotEmpty || _deletedvideoIds.isNotEmpty) {
        final combined = [..._deletedImageIds, ..._deletedvideoIds];
        request.fields['media_to_delete'] = combined.join(',');
      }

      // 🖼 Images
      for (final img in _images) {
        if (kIsWeb) {
          final bytes = await img.readAsBytes();
          request.files.add(http.MultipartFile.fromBytes(
            'images[]',
            bytes,
            filename: img.name,
            contentType: MediaType(
              'image',
              lookupMimeType(img.name)?.split('/')[1] ?? 'jpeg',
            ),
          ));
        } else {
          request.files.add(await http.MultipartFile.fromPath(
            'images[]',
            img.path,
            contentType: MediaType(
              'image',
              lookupMimeType(img.path)?.split('/')[1] ?? 'jpeg',
            ),
          ));
        }
      }

      // 🎞 Videos
      for (final vid in _videos) {
        if (kIsWeb) {
          final bytes = await vid.readAsBytes();
          request.files.add(http.MultipartFile.fromBytes(
            'videos[]',
            bytes,
            filename: vid.name,
            contentType: MediaType(
              'video',
              lookupMimeType(vid.name)?.split('/')[1] ?? 'mp4',
            ),
          ));
        } else {
          request.files.add(await http.MultipartFile.fromPath(
            'videos[]',
            vid.path,
            contentType: MediaType(
              'video',
              lookupMimeType(vid.path)?.split('/')[1] ?? 'mp4',
            ),
          ));
        }
      }

      // 🔐 Authorization
      final token = await secureStorage.read(key: 'auth_token');
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
        request.headers['Accept'] = 'application/json';
      }

      // 🚀 Send request
      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      print('Status Code: ${response.statusCode}');
      print('Response Body: $responseBody');

      // ✅ SUCCESS
      if (response.statusCode == 200) {
        CommonPopup.showSubmissionSuccess(
          context,
          itemName: _propertyNameController.text,
          isUpdate: true,
          onOk: () {
            ref.invalidate(propertyListProvider);
            ref.invalidate(propertyEditProvider(widget.id));
            ref.invalidate(enquiryListUserPropertyProvider);
            ref.invalidate(enquiryListvendorPropertyProvider);
            clear();
            Get.back();
          },
        );
      }

      // ⚠️ VALIDATION ERROR
      else if (response.statusCode == 422) {
        final errorJson = json.decode(responseBody);
        final errors = errorJson['errors'] as Map<String, dynamic>?;

        String errorMessage = "Validation failed";

        if (errors != null && errors.isNotEmpty) {
          final firstKey = errors.keys.first;
          final messages = errors[firstKey];
          if (messages is List && messages.isNotEmpty) {
            errorMessage = messages.first.toString();
          }
        }

        CommonPopup.show(
          context,
          title: "Validation Error",
          message: errorMessage,
          isSuccess: false,
        );
      }

      // ❌ OTHER ERRORS
      else {
        final errorJson = json.decode(responseBody);
        final message = errorJson['message'] ?? 'An unknown error occurred.';

        CommonPopup.show(
          context,
          title: "Error",
          message: message,
          isSuccess: false,
        );
      }
    } catch (e) {
      CommonPopup.show(
        context,
        title: "Exception",
        message: e.toString(),
        isSuccess: false,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<File?> _downloadFile1(String url, String fileName) async {
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final dir = await getTemporaryDirectory();
        final filePath = path.join(dir.path, fileName); // ✅ Correct usage
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);
        return file;
      }
    } catch (e) {
      // ignore: avoid_print
      print('⚠ Download error: $e');
    }
    return null;
  }

  Map<String, dynamic> _collectFormData1() {
    final combinedMediaIds = [..._deletedImageIds, ..._deletedvideoIds];
    Map<String, dynamic> formData = {
      // Basic Information
      'property_name': _propertyNameController.text.trim(),
      'mobile_number': _mobileNumberController.text.trim(),
      'address': _addressController.text.trim(),
      'description': _descriptionController.text.trim(),
      'amount': _amountController.text.trim(),
      'status': 'available',
      'action_id': 1,
      'url_id': widget.id,

      // Location (API-based IDs)
      'state_id': selectedState?.id,
      'district_id': selectedDistrict?.id,
      'latitude': _lat,
      'longitude': _lng,

      // ✅ Combined image + video deletions
      'media_to_delete': combinedMediaIds.join(','),
    };

    // Conditional fields based on property type
    if (_centController.text.trim().isNotEmpty) {
      formData['cent'] = _centController.text.trim();
    }
    if (selectedBuildingDirection?.id != null) {
      formData['building_direction_id'] = selectedBuildingDirection!.id;
    }
    // Fields hidden for lands-plots
    if (!isLandsPlots && !defalut) {
      formData.addAll({
        'furnished_id': selectedFurnished?.id,
        'super_builtup_area': _superBuildAreaController.text.trim(),
        'carpet_area': _carpetAreaController.text.trim(),
        'floor_no': _floorNumberController.text.trim(),
        'total_floors': _totalFloorController.text.trim(),
        'bike_parking': _bikeParkingController.text.trim(),
        'car_parking': _carParkingController.text.trim(),
        'construction_status_id': selectedConstructionStatus?.id,
        'maintenance_id': selectedMaintenance?.id,
      });

      if (!isShopsOffices) {
        formData.addAll({
          'bathroom': _bathroomController.text.trim(),
          'bedrooms': _bedroomController.text.trim().isNotEmpty
              ? _bedroomController.text.trim()
              : (selectedBhk?.name.replaceAll(RegExp(r'[^0-9]'), '') ?? ''),
          'bhk_id': selectedBhk?.id,
        });
      }
    }

    // Bachelor field - Hidden for lands-plots, sale house & apartment, shops and offices
    if (!isLandsPlots && !defalut && !isSaleHouseApartment && !isShopsOffices) {
      formData['bachelor'] = selectedBachelor;
    }

    // Wash Room - For shops and offices
    if (isShopsOffices) {
      formData['wash_room'] = _washRoomController.text.trim();
    }

    // Plot related fields - Hidden for sale house & apartment, rent house & apartment, shops and offices
    if (!isSaleHouseApartment &&
        !defalut &&
        !isRentHouseApartment &&
        !isShopsOffices) {
      formData.addAll({
        'plot_area': _plotAreaController.text.trim(),
        'length': _lengthController.text.trim(),
        'breadth': _breathController.text
            .trim(), // Note: Fixed spelling from "breath" to "breadth"
      });
    }

    // Additional metadata
    formData.addAll({
      'action_id': widget.id,
      'subcategory_id': widget.subid,
      'form_type': widget.form.toLowerCase()
    });

    return formData;
  }

  Widget _closeIcon() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 20,
      height: 18,
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.8),
        shape: BoxShape.circle,
      ),
      child: const Center(
        child: Icon(Icons.close, color: Colors.white, size: 13),
      ),
    );
  }
}
