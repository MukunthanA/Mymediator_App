import 'dart:convert';
import 'dart:io';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:google_place/google_place.dart';
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:geocoding/geocoding.dart';
import 'package:mymediator/conts/location_controller.dart';
import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/comman_headers.dart';
import 'package:mymediator/utils/video_compressor_helper.dart';
import 'package:mymediator/conts/comman_location.dart';
import 'package:mymediator/conts/places_service.dart';
import 'package:mymediator/conts/fonts_family.dart';
import 'package:mymediator/conts/shimmer.dart';
import 'package:mymediator/models/bike_edit_model.dart';
import 'package:mymediator/models/drop_down_models/brand.dart';
import 'package:mymediator/models/drop_down_models/city.dart';
import 'package:mymediator/models/drop_down_models/district.dart';
import 'package:mymediator/models/drop_down_models/fueltype.dart';
import 'package:mymediator/models/drop_down_models/model.dart';
import 'package:mymediator/models/drop_down_models/noofowners.dart';
import 'package:mymediator/models/drop_down_models/states.dart';
import 'package:mymediator/providers/api_controller.dart';
import 'package:mymediator/providers/api_conts.dart';
import 'package:http/http.dart' as http;
import 'package:mymediator/providers/drop_down_api/drop_down_api_controller.dart';
import 'package:mymediator/screens/dashboardscreen/Enqurie_form/comman_popup.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:mymediator/widgets/video_player_widget.dart';

class BikeFormPages1 extends ConsumerStatefulWidget {
  final int id;
  final String tittle;
  final String slug;
  final String form;
  final bool edit;
  final int subid;
  const BikeFormPages1(
      {super.key,
      required this.edit,
      required this.id,
      required this.form,
      required this.slug,
      required this.subid,
      required this.tittle});

  @override
  ConsumerState<BikeFormPages1> createState() => _BikeFormPages1State();
}

class _BikeFormPages1State extends ConsumerState<BikeFormPages1> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  List<XFile> _images = [];
  List<XFile> _videos = [];
  double? _lat;
  double? _lng;

  List<int> _deletedImageIds = [];
  List<int> _deletedvideoIds = [];
  List<MediaImage> _existingImages = [];
  List<MediaVideo> _existingVideoUrls = [];
  final imageError = ValueNotifier<String?>(null);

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

  late GooglePlace googlePlace;
  List<AutocompletePrediction> predictions = [];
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
  String? _editSubcategory;
  int? _editSubcategoryId;

  bool get bicycles =>
      widget.slug.toLowerCase().contains('bicycle') ||
      widget.slug.toLowerCase().contains('cycle') ||
      widget.tittle.toLowerCase().contains('bicycle') ||
      widget.tittle.toLowerCase().contains('cycle') ||
      (_editSubcategory?.toLowerCase().contains('bicycle') ?? false) ||
      (_editSubcategory?.toLowerCase().contains('cycle') ?? false);

  bool get isElectric {
    final slug = widget.slug.toLowerCase();
    final title = widget.tittle.toLowerCase();
    final subcategory = _editSubcategory?.toLowerCase() ?? '';
    final subId = widget.subid != 0 ? widget.subid : (_editSubcategoryId ?? widget.id);

    final fuelName = selectedfueltype?.name.toLowerCase() ?? '';
    final fuelId = selectedfueltype?.id?.toString() ?? '';

    return slug.contains('electric') ||
        title.contains('electric') ||
        subcategory.contains('electric') ||
        subId == 20 ||
        fuelName == 'electric' ||
        fuelId == '3';
  }

  // Text Controllers

  final _mobileNumberController = TextEditingController();
  final _addressController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _adtittleController = TextEditingController();
  final _otherBrandController = TextEditingController();
  final _otherModelController = TextEditingController();
  final _yearController = TextEditingController();
  final _kmcontroller = TextEditingController();
  final _enginecontroller = TextEditingController();

  final _amountController = TextEditingController();
  final List<AutocompletePrediction> _predictions = [];

  // API-based Selected Values with IDs
  States? selectedState;
  District? selectedDistrict;
  // City? selectedCity;
  Brand? selectedBrand;
  Model? selectedModel;
  NoOfOwner? selectedNoofowners;
  FuelType? selectedfueltype;
  // Error Notifiers for dropdowns
  final stateError = ValueNotifier<String?>(null);
  final districtError = ValueNotifier<String?>(null);
  // final cityError = ValueNotifier<String?>(null);

  // Error Notifiers for text fields
  AsyncValue<List<States>> statesAsync = const AsyncValue.loading();
  AsyncValue<List<District>> districtsAsync = const AsyncValue.loading();
  AsyncValue<List<City>> citiesAsync = const AsyncValue.loading();
  AsyncValue<List<Brand>> brandAsync = const AsyncValue.loading();
  AsyncValue<List<Model>> modelAsync = const AsyncValue.loading();
  AsyncValue<List<NoOfOwner>> numberofownersAsync = const AsyncValue.loading();
  AsyncValue<List<FuelType>> fueltypeAsync = const AsyncValue.loading();
  final mobileNumberError = ValueNotifier<String?>(null);
  final addressError = ValueNotifier<String?>(null);
  final descriptionError = ValueNotifier<String?>(null);
  final adtittleError = ValueNotifier<String?>(null);
  final brandError = ValueNotifier<String?>(null);
  final numberofownersError = ValueNotifier<String?>(null);
  final fuelError = ValueNotifier<String?>(null);
  final brandnameError = ValueNotifier<String?>(null);
  final modelError = ValueNotifier<String?>(null);
  final modelnameError = ValueNotifier<String?>(null);
  final yearError = ValueNotifier<String?>(null);
  final kmError = ValueNotifier<String?>(null);
  final engineError = ValueNotifier<String?>(null);

  final amountError = ValueNotifier<String?>(null);
  final FocusNode _adTitleFocusNode = FocusNode();
  final FocusNode _brandFocusNode = FocusNode();
  final FocusNode _kmFocusNode = FocusNode();
  final FocusNode _engineFocusNode = FocusNode();
  final FocusNode _amountFocusNode = FocusNode();
  final FocusNode _otherBrandFocusNode = FocusNode();
  final FocusNode _yearFocusNode = FocusNode();
  final FocusNode _modelFocusNode = FocusNode();
  final FocusNode _otherModelFocusNode = FocusNode();
  final FocusNode _mobileFocusNode = FocusNode();
  final FocusNode _addressFocusNode = FocusNode();
  final FocusNode _descriptionFocusNode = FocusNode();
  @override
  void initState() {
    super.initState();
    googlePlace = GooglePlace("AIzaSyDpAwWixX0RpZRLKOibcQmEVS65XVVM_mY");
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Only fetch and pre-fill if in edit mode
      if (widget.edit == true) {
        // ref.invalidate(elecronicsListProvider);

        ref.read(bikeEditProvider(widget.id!).future).then((result) {
          _prefillForm(result.data);
        }).catchError((e) {
          print("Error pre-filling form: $e");
          // Optionally show error to user
          Fluttertoast.showToast(msg: "Failed to load Car data");
        });
      }
    });
  }

  void _prefillForm(BikeData data) async {
    try {
      final results = await Future.wait([
        ref.read(fetchStatesProvider.future),
        ref.read(fetchDistrictProvider(data.stateId).future),
        // ref.read(fetchCityProvider(data.districtId).future),
        ref.read(fetchbikeBrandProvider.future),
        ref.read(fetchbikeModelProvider(data.brandId).future),
        ref.read(fuelTypeProvider.future),

        ref.read(noOfOwnerProvider.future),
      ]);

      final statesList = results[0] as List<States>;
      final districtList = results[1] as List<District>;
      // final cityList = results[2] as List<City>;
      final brandList = results[2] as List<Brand>;
      final modelList = results[3] as List<Model>;
      final fueltypeList = results[4] as List<FuelType>;

      final numberofownersList = results[5] as List<NoOfOwner>;
      // Add "Other" option manually if not already present
      brandList
          .removeWhere((b) => b.id == 0 || b.name.toLowerCase() == "other");
      brandList.add(Brand(id: 0, name: "Other"));

      modelList
          .removeWhere((m) => m.id == 0 || m.name.toLowerCase() == "other");
      modelList.add(Model(id: 0, name: "Other"));

      // ✅ Prefill text fields using API values (brand/model). Fallback from name or technical fields.
      final dataBrandText =
          (data.brandName?.isNotEmpty == true) ? data.brandName! : data.brand;
      final dataModelText =
          (data.modelName?.isNotEmpty == true) ? data.modelName! : data.model;

      _otherBrandController.text = dataBrandText;
      _otherModelController.text = dataModelText;

      setState(() {
        // Set async dropdowns
        statesAsync = AsyncValue.data(statesList);
        districtsAsync = AsyncValue.data(districtList);
        // citiesAsync = AsyncValue.data(cityList);
        brandAsync = AsyncValue.data(brandList);
        modelAsync = AsyncValue.data(modelList);

        // Set selected values
        selectedState =
            statesList.firstWhereOrNull((e) => e.id == data.stateId);
        selectedDistrict =
            districtList.firstWhereOrNull((e) => e.id == data.districtId);
        // selectedCity = cityList.firstWhereOrNull((e) => e.id == data.cityId);

        selectedBrand =
            brandList.firstWhereOrNull((e) => e.id == data.brandId) ??
                brandList.firstWhereOrNull(
                    (e) => e.name.toLowerCase() == dataBrandText.toLowerCase());
        if (selectedBrand == null) {
          selectedBrand =
              brandList.firstWhereOrNull((e) => e.id == 0 || e.id == 'other');
          if (selectedBrand == null && dataBrandText.isNotEmpty) {
            final customBrand = Brand(id: data.brandId, name: dataBrandText);
            brandList.insert(0, customBrand);
            selectedBrand = customBrand;
          }
        }

        selectedModel =
            modelList.firstWhereOrNull((e) => e.id == data.modelId) ??
                modelList.firstWhereOrNull(
                    (e) => e.name.toLowerCase() == dataModelText.toLowerCase());
        if (selectedModel == null) {
          selectedModel =
              modelList.firstWhereOrNull((e) => e.id == 0 || e.id == 'other');
          if (selectedModel == null && dataModelText.isNotEmpty) {
            final customModel = Model(id: data.modelId, name: dataModelText);
            modelList.insert(0, customModel);
            selectedModel = customModel;
          }
        }
        selectedfueltype =
            fueltypeList.firstWhereOrNull((e) => e.id == data.fuelTypeId);

        selectedNoofowners = numberofownersList
            .firstWhereOrNull((e) => e.id == data.numberOfOwnerId);
        // Fill text fields
        _adtittleController.text = data.title;
        _enginecontroller.text = data.engineCc;
        _kmcontroller.text = data.kilometers?.toString() ?? '';
        _mobileNumberController.text = data.mobileNumber?.toString() ?? '';
        _addressController.text = data.address ?? '';
        _descriptionController.text = data.description;
        _amountController.text = data.price?.toString() ?? '';

        _yearController.text = data.year?.toString() ?? '';
        _otherBrandController.text = data.brandName ?? '';
        _otherModelController.text = data.modelName ?? '';

        _existingImages = data.images;
        _existingVideoUrls = data.videos;
        _lat = data.latitude;
        _lng = data.longitude;
        _editSubcategory = data.subcategory;
        _editSubcategoryId = data.subcategoryId;
      });
    } catch (e) {
      print('❌ Error loading dropdown data: $e');
      Fluttertoast.showToast(msg: "Failed to load dropdown data");
    }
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
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: const Color(0xFFF1F5F9)),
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
              Icons.two_wheeler_rounded,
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
                  "Enter bike details to publish your listing",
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
    final rawBrandAsync = ref.watch(fetchbikeBrandProvider);
    final fueltypeAsync = ref.watch(fuelTypeProvider);
    final numberofownersAsync = ref.watch(noOfOwnerProvider);

    // Auto-select electric fuel type for electric bikes if not already selected
    if (isElectric && selectedfueltype == null) {
      fueltypeAsync.whenData((fuels) {
        final electric = fuels.firstWhereOrNull(
          (f) => f.name.toLowerCase() == 'electric' || f.id == 3,
        );
        if (electric != null && selectedfueltype == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && selectedfueltype == null) {
              setState(() {
                selectedfueltype = electric;
                fuelError.value = null;
              });
            }
          });
        }
      });
    }

    final brandAsync = rawBrandAsync.whenData((list) {
      final items = List<Brand>.from(list);
      if (!items.any((b) =>
          b.id == 0 ||
          b.id == 'other' ||
          b.name.trim().toLowerCase() == 'other')) {
        items.add(Brand(id: 0, name: 'Other'));
      }
      return items;
    });

    final bool isBrandOther = selectedBrand?.id == 0 ||
        selectedBrand?.id == 'other' ||
        selectedBrand?.name.trim().toLowerCase() == 'other';

    final rawModelAsync = selectedBrand != null && !isBrandOther
        ? ref.watch(fetchbikeModelProvider(selectedBrand!.id))
        : const AsyncValue<List<Model>>.data([]);

    final modelAsync = rawModelAsync.whenData((list) {
      final items = List<Model>.from(list);
      if (!items.any((m) =>
          m.id == 0 ||
          m.id == 'other' ||
          m.name.trim().toLowerCase() == 'other')) {
        items.add(Model(id: 0, name: 'Other'));
      }
      return items;
    });

    final bool isModelOther = isBrandOther ||
        selectedModel?.id == 0 ||
        selectedModel?.id == 'other' ||
        selectedModel?.name.trim().toLowerCase() == 'other';

    final profileAsync = ref.watch(profileProvider);
    // Watch districts based on selected state
    final districtsAsync = selectedState != null
        ? ref.watch(fetchDistrictProvider(selectedState!.id))
        : const AsyncValue<List<District>>.data([]);

    // final citiesAsync = selectedDistrict != null
    //     ? ref.watch(fetchCityProvider(selectedDistrict!.id))
    //     : const AsyncValue<List<City>>.data([]);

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

                  _buildTextFormField(
                    label: 'Ad Title',
                    hint: 'Enter Ad Title',
                    keyboardType: TextInputType.name,
                    controller: _adtittleController,
                    errorNotifier: adtittleError,
                    focusNode: _adTitleFocusNode,
                  ),
                  SizedBox(height: 23.h),

                  _buildApiDropdown<Brand>(
                    label: "Brand",
                    selectedValue: selectedBrand,
                    asyncValue: brandAsync,
                    hint: "Select Brand",
                    displayText: (brand) => brand.name,
                    getId: (brand) => brand.id,
                    onChanged: (brand) {
                      setState(() {
                        selectedBrand = brand;
                        selectedModel = null;
                      });
                      brandError.value = null;
                      brandnameError.value = null;
                      modelError.value = null;
                      modelnameError.value = null;
                    },
                    errorNotifier: brandError,
                  ),

                  if (isBrandOther) ...[
                    SizedBox(height: 23.h),
                    _buildTextFormField(
                      label: 'Brand Name',
                      hint: 'Enter Brand Name',
                      controller: _otherBrandController,
                      onChanged: (val) {
                        if (val.trim().isNotEmpty) brandnameError.value = null;
                      },
                      errorNotifier: brandnameError,
                      focusNode: _otherBrandFocusNode,
                    ),
                  ],

                  if (!isBrandOther) ...[
                    SizedBox(height: 23.h),
                    _buildApiDropdown<Model>(
                      label: "Model",
                      selectedValue: selectedModel,
                      asyncValue: modelAsync,
                      hint: "Select Model",
                      displayText: (model) => model.name,
                      getId: (model) => model.id,
                      onChanged: (model) {
                        setState(() {
                          selectedModel = model;
                        });
                        modelError.value = null;
                        modelnameError.value = null;
                      },
                      errorNotifier: modelError,
                    ),
                  ],

                  if (isModelOther) ...[
                    SizedBox(height: 23.h),
                    _buildTextFormField(
                      label: 'Model Name',
                      hint: 'Enter Model Name',
                      controller: _otherModelController,
                      onChanged: (val) {
                        if (val.trim().isNotEmpty) modelnameError.value = null;
                      },
                      errorNotifier: modelnameError,
                      focusNode: _otherModelFocusNode,
                    ),
                  ],

                  SizedBox(height: 23.h),

                  _buildTextFormField(
                    label: 'Year',
                    hint: 'Enter Year',
                    keyboardType: TextInputType.number,
                    controller: _yearController,
                    errorNotifier: yearError,
                    focusNode: _yearFocusNode,
                  ),
                  SizedBox(height: 23.h),

                  if (!bicycles) ...[
                    _buildTextFormField(
                      label: 'Kilometers',
                      hint: 'Enter Kilometers',
                      keyboardType: TextInputType.number,
                      controller: _kmcontroller,
                      errorNotifier: kmError,
                      focusNode: _kmFocusNode,
                    ),
                    SizedBox(height: 23.h),
                  ],

                  if (!bicycles) ...[
                    _buildTextFormField(
                      label: isElectric ? 'Battery Capacity (kWh)' : 'Engine CC',
                      hint: isElectric
                          ? 'Enter battery capacity (e.g., 2.5)'
                          : 'Enter Engine CC',
                      keyboardType: isElectric
                          ? const TextInputType.numberWithOptions(decimal: true)
                          : TextInputType.name,
                      controller: _enginecontroller,
                      errorNotifier: engineError,
                      focusNode: _engineFocusNode,
                    ),
                    if (isElectric)
                      Padding(
                        padding: EdgeInsets.only(top: 4.h, left: 4.w),
                        child: Text(
                          "Enter numbers only in kWh (e.g., 2.5, 3.2). Do not type kWh.",
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                    SizedBox(height: 23.h),
                  ],

                  _buildTextFormField(
                    label: 'Mobile Number',
                    hint: 'Enter mobile number',
                    keyboardType: TextInputType.phone,
                    controller: _mobileNumberController,
                    errorNotifier: mobileNumberError,
                    focusNode: _mobileFocusNode,
                  ),
                  SizedBox(height: 23.h),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTextFormField(
                        label: 'Address',
                        hint: 'Search address',
                        controller: _addressController,
                        errorNotifier: addressError,
                        focusNode: _addressFocusNode,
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

                  _buildApiDropdown<States>(
                    label: "State",
                    selectedValue: selectedState,
                    asyncValue: statesAsync,
                    hint: "Select State",
                    displayText: (state) => state.name,
                    getId: (state) => state.id,
                    onChanged: (state) {
                      setState(() {
                        selectedState = state;
                        selectedDistrict = null;
                      });
                      stateError.value = null;
                      districtError.value = null;
                    },
                    errorNotifier: stateError,
                  ),
                  SizedBox(height: 23.h),

                  _buildApiDropdown<District>(
                    label: "District",
                    selectedValue: selectedDistrict,
                    asyncValue: districtsAsync,
                    hint: selectedState == null
                        ? "Select State first"
                        : "Select District",
                    displayText: (district) => district.name,
                    getId: (district) => district.id,
                    onChanged: selectedState == null
                        ? null
                        : (district) {
                            setState(() {
                              selectedDistrict = district;
                            });
                            districtError.value = null;
                          },
                    errorNotifier: districtError,
                  ),
                  SizedBox(height: 23.h),

                  if (!bicycles) ...[
                    if (isElectric)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Fuel",
                            style: FontFamilies.poppinsSemiBold.copyWith(
                              fontSize: 17.sp,
                              height: 1.0,
                              letterSpacing: -0.42,
                              color: Colors.black,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 10.h),
                          Container(
                            height: 52.14,
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF2F2F2),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFD9D9D9),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.electric_bolt,
                                  color: Colors.grey.shade600,
                                  size: 20.sp,
                                ),
                                SizedBox(width: 10.w),
                                Expanded(
                                  child: Text(
                                    selectedfueltype?.name ?? "Electric",
                                    style: FontFamilies.poppinsMedium.copyWith(
                                      fontSize: 15.sp,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.lock_outline_rounded,
                                  color: Colors.grey.shade400,
                                  size: 18.sp,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 23.h),
                        ],
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildApiDropdown<FuelType>(
                            label: "Fuel",
                            selectedValue: selectedfueltype,
                            asyncValue: fueltypeAsync,
                            hint: "Select Fuel",
                            displayText: (fuel) => fuel.name,
                            getId: (fuel) => fuel.id,
                            onChanged: (fuel) {
                              setState(() {
                                selectedfueltype = fuel;
                                fuelError.value = null;
                              });
                            },
                            errorNotifier: fuelError,
                          ),
                          SizedBox(height: 23.h),
                        ],
                      ),
                  ],

                  if (!bicycles) ...[
                    _buildApiDropdown<NoOfOwner>(
                      label: "Owners",
                      selectedValue: selectedNoofowners,
                      asyncValue: numberofownersAsync,
                      hint: "Select Number Of Owners",
                      displayText: (owner) => owner.name,
                      getId: (owner) => owner.id,
                      onChanged: (owner) {
                        setState(() {
                          selectedNoofowners = owner;
                          numberofownersError.value = null;
                        });
                      },
                      errorNotifier: numberofownersError,
                    ),
                    SizedBox(height: 23.h),
                  ],

                  _buildTextFormField(
                    label: 'Description',
                    hint: 'Enter description',
                    controller: _descriptionController,
                    keyboardType: TextInputType.multiline,
                    isMultiline: true,
                    errorNotifier: descriptionError,
                    focusNode: _descriptionFocusNode,
                  ),
                  SizedBox(height: 23.h),

                  _buildTextFormField(
                    label: 'Amount (₹)',
                    hint: 'Enter rent amount',
                    keyboardType: TextInputType.number,
                    controller: _amountController,
                    errorNotifier: amountError,
                    focusNode: _amountFocusNode,
                  ),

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

                  SizedBox(height: 20.h),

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
                      SizedBox(height: 8.h),
                      _buildUploadVideo(), // Your video picker function
                      const VideoCompressionProgressBar(),
                      if (_videos.isNotEmpty ||
                          _existingVideoUrls.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 100,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount:
                                _existingVideoUrls.length + _videos.length,
                            itemBuilder: (context, index) {
                              if (index < _existingVideoUrls.length) {
                                final video = _existingVideoUrls[index];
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
                                              _existingVideoUrls
                                                  .removeAt(index);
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
                                final fileIndex =
                                    index - _existingVideoUrls.length;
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
                  SizedBox(height: 20.h),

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
                  width:
                      double.infinity, // Fixed width changed to double.infinity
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

  @override
  void dispose() {
    // Dispose all text controllers

    _mobileNumberController.dispose();
    _addressController.dispose();
    _descriptionController.dispose();
    _otherBrandController.dispose();
    _otherModelController.dispose();
    _yearController.dispose();

    _amountController.dispose();
    // Dispose error notifiers for dropdowns
    stateError.dispose();
    districtError.dispose();
    // cityError.dispose();
    brandError.dispose();
    modelError.dispose();

    adtittleError.dispose();
    mobileNumberError.dispose();
    addressError.dispose();
    descriptionError.dispose();
    amountError.dispose();
    _adTitleFocusNode.dispose();
    _otherBrandFocusNode.dispose();
    _yearFocusNode.dispose();
    _kmFocusNode.dispose();
    _engineFocusNode.dispose();
    _mobileFocusNode.dispose();
    _addressFocusNode.dispose();
    _otherModelFocusNode.dispose();
    _descriptionFocusNode.dispose();
    _amountFocusNode.dispose();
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

    // Reset all error notifiers
    adtittleError.value = null;
    brandError.value = null;
    brandnameError.value = null;
    modelError.value = null;
    modelnameError.value = null;
    yearError.value = null;
    kmError.value = null;
    engineError.value = null;
    mobileNumberError.value = null;
    addressError.value = null;
    stateError.value = null;
    districtError.value = null;
    fuelError.value = null;
    numberofownersError.value = null;
    descriptionError.value = null;
    amountError.value = null;

    // 1. Ad Title
    if (_adtittleController.text.trim().isEmpty) {
      adtittleError.value = "Ad title is required";
      firstErrorFocusNode ??= _adTitleFocusNode;
      isValid = false;
    }

    // 2. Brand
    final bool isBrandOther = selectedBrand?.id == 0 ||
        selectedBrand?.id == 'other' ||
        selectedBrand?.name.trim().toLowerCase() == 'other';

    if (selectedBrand == null) {
      brandError.value = "Brand is required";
      firstErrorFocusNode ??= _brandFocusNode;
      isValid = false;
    } else if (isBrandOther) {
      if (_otherBrandController.text.trim().isEmpty) {
        brandnameError.value = "Brand name is required";
        firstErrorFocusNode ??= _otherBrandFocusNode;
        isValid = false;
      }
    }

    // 3. Model
    final bool isModelOther = isBrandOther ||
        selectedModel?.id == 0 ||
        selectedModel?.id == 'other' ||
        selectedModel?.name.trim().toLowerCase() == 'other';

    if (!isBrandOther && selectedModel == null) {
      modelError.value = "Model is required";
      firstErrorFocusNode ??= _modelFocusNode;
      isValid = false;
    } else if (isModelOther) {
      if (_otherModelController.text.trim().isEmpty) {
        modelnameError.value = "Model name is required";
        firstErrorFocusNode ??= _otherModelFocusNode;
        isValid = false;
      }
    }

    // 4. Year (if not bicycle)

    if (_yearController.text.trim().isEmpty) {
      yearError.value = "Year is required";
      firstErrorFocusNode ??= _yearFocusNode;
      isValid = false;
    } else if (!RegExp(r'^\d{4}$').hasMatch(_yearController.text.trim())) {
      yearError.value = "Year must be 4 digits";
      firstErrorFocusNode ??= _yearFocusNode;
      isValid = false;
    }

    // 5. KM (if not bicycle)
    if (!bicycles && _kmcontroller.text.trim().isEmpty) {
      kmError.value = "Kilometer is required";
      firstErrorFocusNode ??= _kmFocusNode;
      isValid = false;
    }

    // 6. Engine CC / Battery Capacity (if not bicycle)
    if (!bicycles && _enginecontroller.text.trim().isEmpty) {
      engineError.value =
          isElectric ? "Battery capacity is required" : "Engine CC is required";
      firstErrorFocusNode ??= _engineFocusNode;
      isValid = false;
    }

    // 7. Mobile Number
    if (_mobileNumberController.text.trim().isEmpty) {
      mobileNumberError.value = "Mobile number is required";
      firstErrorFocusNode ??= _mobileFocusNode;
      isValid = false;
    } else if (_mobileNumberController.text.trim().length != 10) {
      mobileNumberError.value = "Mobile number must be 10 digits";
      firstErrorFocusNode ??= _mobileFocusNode;
      isValid = false;
    }

    // 8. Address
    if (_addressController.text.trim().isEmpty) {
      addressError.value = "Address is required";
      firstErrorFocusNode ??= _addressFocusNode;
      isValid = false;
    }

    // 9. State
    if (selectedState == null) {
      stateError.value = "State is required";
      isValid = false;
    }

    // 10. District
    if (selectedDistrict == null) {
      districtError.value = "District is required";
      isValid = false;
    }

    // 11. Fuel (if not bicycle and not electric)
    if (!bicycles && !isElectric && selectedfueltype == null) {
      fuelError.value = "Fuel is required";
      isValid = false;
    }

    // 12. Number of Owners (if not bicycle)
    if (!bicycles && selectedNoofowners == null) {
      numberofownersError.value = "Number of owners is required";
      isValid = false;
    }

    // 13. Description
    if (_descriptionController.text.trim().isEmpty) {
      descriptionError.value = "Description is required";
      firstErrorFocusNode ??= _descriptionFocusNode;
      isValid = false;
    }

    // 14. Amount
    if (_amountController.text.trim().isEmpty) {
      amountError.value = "Amount is required";
      firstErrorFocusNode ??= _amountFocusNode;
      isValid = false;
    }

    // 15. Images
    final totalImages = _images.length + _existingImages.length;
    if (totalImages < 3) {
      imageError.value = "Please upload at least 3 images";
      isValid = false;
    } else {
      imageError.value = null;
    }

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
          itemName: _adtittleController.text,
          onOk: () {
            ref.invalidate(bikeListProvider);
            ref.invalidate(enquiryListUserbikeProvider);
            ref.invalidate(enquiryListvendorbikeProvider);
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

      // ❌ OTHER ERROR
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
    final bool isBrandOther = selectedBrand?.id == 0 ||
        selectedBrand?.id == 'other' ||
        selectedBrand?.name.trim().toLowerCase() == 'other';
    final bool isModelOther = isBrandOther ||
        selectedModel?.id == 0 ||
        selectedModel?.id == 'other' ||
        selectedModel?.name.trim().toLowerCase() == 'other';

    Map<String, dynamic> formData = {
      // Basic Information
      'title': _adtittleController.text.trim(),
      'mobile_number': _mobileNumberController.text.trim(),
      'address': _addressController.text.trim(),
      'description': _descriptionController.text.trim(),
      'price': _amountController.text.trim(),
      'status': 'available',
      'action_id': 1,
      'url_id': widget.id,
      'brand_id': isBrandOther ? 'other' : selectedBrand?.id,
      'model_id': isModelOther ? 'other' : selectedModel?.id,
      'number_of_owner_id': bicycles ? null : selectedNoofowners?.id,
      // Location (API-based IDs)
      'state_id': selectedState?.id,
      'district_id': selectedDistrict?.id,
      'year': _yearController.text.trim(),
      'latitude': _lat,
      'longitude': _lng,
    };
    if (!bicycles) {
      String engineVal = _enginecontroller.text.trim();
      if (isElectric && engineVal.isNotEmpty) {
        final cleaned = engineVal.replaceAll(RegExp(r'(kwh|kw|v|cc|kmh)', caseSensitive: false), '').trim();
        if (cleaned.isNotEmpty) {
          engineVal = cleaned;
        }
      }
      final resolvedFuelTypeId = isElectric
          ? (selectedfueltype?.id ?? 3)
          : selectedfueltype?.id;
      formData.addAll({
        'kilometers': _kmcontroller.text.trim(),
        'engine_cc': engineVal,
        'fuel_type_id': resolvedFuelTypeId,
      });
    }
    if (isBrandOther && _otherBrandController.text.trim().isNotEmpty) {
      formData['brand_name'] = _otherBrandController.text.trim();
    }
    if (isModelOther && _otherModelController.text.trim().isNotEmpty) {
      formData['model_name'] = _otherModelController.text.trim();
    }
    // Plot related fields - Hidden for sale house & apartment, rent house & apartment, shops and offices

    // Additional metadata
    formData.addAll({'subcategory_id': widget.id, 'form_type': 'bike'});

    return formData;
  }

  void clear() {
    setState(() {
      // Clear controllers

      _mobileNumberController.clear();
      _addressController.clear();
      _descriptionController.clear();
      _otherBrandController.clear();
      _otherModelController.clear();
      _yearController.clear();
      _kmcontroller.clear();
      _enginecontroller.clear();

      // Clear dropdown values
      selectedState = null;
      selectedDistrict = null;
      // selectedCity = null;
      selectedBrand = null;
      selectedModel = null;

      _images.clear();
      _videos.clear();
      _lat = null;
      _lng = null;
      adtittleError.value = null;
      mobileNumberError.value = null;
      addressError.value = null;
      descriptionError.value = null;

      stateError.value = null;
      districtError.value = null;
      // cityError.value = null;
    });
  }

  void _validateAndSubmit1() async {
    if (_isLoading) return;
    bool isValid = true;
    FocusNode? firstErrorFocusNode;

    // Reset all error notifiers
    adtittleError.value = null;
    brandError.value = null;
    brandnameError.value = null;
    modelError.value = null;
    modelnameError.value = null;
    yearError.value = null;
    kmError.value = null;
    engineError.value = null;
    mobileNumberError.value = null;
    addressError.value = null;
    stateError.value = null;
    districtError.value = null;
    fuelError.value = null;
    numberofownersError.value = null;
    descriptionError.value = null;
    amountError.value = null;

    // 1. Ad Title
    if (_adtittleController.text.trim().isEmpty) {
      adtittleError.value = "Ad title is required";
      firstErrorFocusNode ??= _adTitleFocusNode;
      isValid = false;
    }

    // 2. Brand
    final bool isBrandOther = selectedBrand?.id == 0 ||
        selectedBrand?.id == 'other' ||
        selectedBrand?.name.trim().toLowerCase() == 'other';

    if (selectedBrand == null) {
      brandError.value = "Brand is required";
      firstErrorFocusNode ??= _brandFocusNode;
      isValid = false;
    } else if (isBrandOther) {
      if (_otherBrandController.text.trim().isEmpty) {
        brandnameError.value = "Brand name is required";
        firstErrorFocusNode ??= _otherBrandFocusNode;
        isValid = false;
      }
    }

    // 3. Model
    final bool isModelOther = isBrandOther ||
        selectedModel?.id == 0 ||
        selectedModel?.id == 'other' ||
        selectedModel?.name.trim().toLowerCase() == 'other';

    if (!isBrandOther && selectedModel == null) {
      modelError.value = "Model is required";
      firstErrorFocusNode ??= _modelFocusNode;
      isValid = false;
    } else if (isModelOther) {
      if (_otherModelController.text.trim().isEmpty) {
        modelnameError.value = "Model name is required";
        firstErrorFocusNode ??= _otherModelFocusNode;
        isValid = false;
      }
    }

    // 4. Year (if not bicycle)

    if (_yearController.text.trim().isEmpty) {
      yearError.value = "Year is required";
      firstErrorFocusNode ??= _yearFocusNode;
      isValid = false;
    } else if (!RegExp(r'^\d{4}$').hasMatch(_yearController.text.trim())) {
      yearError.value = "Year must be 4 digits";
      firstErrorFocusNode ??= _yearFocusNode;
      isValid = false;
    }

    // 5. KM (if not bicycle)
    if (!bicycles && _kmcontroller.text.trim().isEmpty) {
      kmError.value = "Kilometer is required";
      firstErrorFocusNode ??= _kmFocusNode;
      isValid = false;
    }

    // 6. Engine CC / Battery Capacity (if not bicycle)
    if (!bicycles && _enginecontroller.text.trim().isEmpty) {
      engineError.value =
          isElectric ? "Battery capacity is required" : "Engine CC is required";
      firstErrorFocusNode ??= _engineFocusNode;
      isValid = false;
    }

    // 7. Mobile Number
    if (_mobileNumberController.text.trim().isEmpty) {
      mobileNumberError.value = "Mobile number is required";
      firstErrorFocusNode ??= _mobileFocusNode;
      isValid = false;
    } else if (_mobileNumberController.text.trim().length != 10) {
      mobileNumberError.value = "Mobile number must be 10 digits";
      firstErrorFocusNode ??= _mobileFocusNode;
      isValid = false;
    }

    // 8. Address
    if (_addressController.text.trim().isEmpty) {
      addressError.value = "Address is required";
      firstErrorFocusNode ??= _addressFocusNode;
      isValid = false;
    }

    // 9. State
    if (selectedState == null) {
      stateError.value = "State is required";
      isValid = false;
    }

    // 10. District
    if (selectedDistrict == null) {
      districtError.value = "District is required";
      isValid = false;
    }

    // 11. Fuel (if not bicycle and not electric)
    if (!bicycles && !isElectric && selectedfueltype == null) {
      fuelError.value = "Fuel is required";
      isValid = false;
    }

    // 12. Number of Owners (if not bicycle)
    if (!bicycles && selectedNoofowners == null) {
      numberofownersError.value = "Number of owners is required";
      isValid = false;
    }

    // 13. Description
    if (_descriptionController.text.trim().isEmpty) {
      descriptionError.value = "Description is required";
      firstErrorFocusNode ??= _descriptionFocusNode;
      isValid = false;
    }

    // 14. Amount
    if (_amountController.text.trim().isEmpty) {
      amountError.value = "Amount is required";
      firstErrorFocusNode ??= _amountFocusNode;
      isValid = false;
    }

    // 15. Images
    final totalImages = _images.length + _existingImages.length;
    if (totalImages < 3) {
      imageError.value = "Please upload at least 3 images";
      isValid = false;
    } else {
      imageError.value = null;
    }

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
          itemName: _adtittleController.text,
          isUpdate: true,
          onOk: () {
            ref.invalidate(bikeListProvider);
            ref.invalidate(bikeEditProvider(widget.id));
            ref.invalidate(enquiryListUserbikeProvider);
            ref.invalidate(enquiryListvendorbikeProvider);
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

      // ❌ OTHER ERROR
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
    // Combine deleted image and video IDs
    final combinedMediaIds = [..._deletedImageIds, ..._deletedvideoIds];

    final bool isBrandOther = selectedBrand?.id == 0 ||
        selectedBrand?.id == 'other' ||
        selectedBrand?.name.trim().toLowerCase() == 'other';
    final bool isModelOther = isBrandOther ||
        selectedModel?.id == 0 ||
        selectedModel?.id == 'other' ||
        selectedModel?.name.trim().toLowerCase() == 'other';

    Map<String, dynamic> formData = {
      'title': _adtittleController.text.trim(),
      'mobile_number': _mobileNumberController.text.trim(),
      'address': _addressController.text.trim(),
      'description': _descriptionController.text.trim(),
      'price': _amountController.text.trim(),
      'status': 'available',
      'action_id': 1,
      'url_id': widget.id,
      'number_of_owner_id': bicycles ? null : selectedNoofowners?.id,

      // Handle brand
      'brand_id': isBrandOther ? 'other' : selectedBrand?.id,

      // Handle model
      'model_id': isModelOther ? 'other' : selectedModel?.id,

      // ✅ Combined image + video deletions
      'media_to_delete': combinedMediaIds.join(','),
      'year': _yearController.text.trim(),
      // Location (API-based IDs)
      'state_id': selectedState?.id,
      'district_id': selectedDistrict?.id,
      'latitude': _lat,
      'longitude': _lng,
    };
    if (!bicycles) {
      String engineVal = _enginecontroller.text.trim();
      if (isElectric && engineVal.isNotEmpty) {
        final cleaned = engineVal.replaceAll(RegExp(r'(kwh|kw|v|cc|kmh)', caseSensitive: false), '').trim();
        if (cleaned.isNotEmpty) {
          engineVal = cleaned;
        }
      }
      final resolvedFuelTypeId = isElectric
          ? (selectedfueltype?.id ?? 3)
          : selectedfueltype?.id;
      formData.addAll({
        'kilometers': _kmcontroller.text.trim(),
        'engine_cc': engineVal,
        'fuel_type_id': resolvedFuelTypeId,
      });
    }
    // If brand or model is "Other", include name
    if (isBrandOther && _otherBrandController.text.trim().isNotEmpty) {
      formData['brand_name'] = _otherBrandController.text.trim();
    }
    if (isModelOther && _otherModelController.text.trim().isNotEmpty) {
      formData['model_name'] = _otherModelController.text.trim();
    }

    // Extra metadata
    formData.addAll({
      'action_id': widget.id,
      'subcategory_id': widget.subid,
      'form_type': 'bike',
    });

    return formData;
  }
}
