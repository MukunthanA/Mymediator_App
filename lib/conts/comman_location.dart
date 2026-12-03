import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_place/google_place.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/places_service.dart';
import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/comman_sucess_fail_popup.dart';
import 'package:mymediator/conts/location_controller.dart';


void showLocationPopup({
  required BuildContext context,
  required GooglePlace googlePlace,
  required TextEditingController addressController,
  required ValueNotifier<String?> addressError,
  required List<AutocompletePrediction> predictions,
  required Function(List<AutocompletePrediction>) updatePredictions,
}) {
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'location_popup',
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 450),
    pageBuilder: (_, __, ___) => const SizedBox.shrink(),
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutBack);
      return ScaleTransition(
        scale: Tween<double>(begin: 0.85, end: 1.0).animate(curved),
        child: FadeTransition(
          opacity: animation,
          child: _LocationPopupContent(
            googlePlace: googlePlace,
            addressController: addressController,
            addressError: addressError,
            predictions: predictions,
            updatePredictions: updatePredictions,
          ),
        ),
      );
    },
  );
}

class _LocationPopupContent extends StatefulWidget {
  final GooglePlace googlePlace;
  final TextEditingController addressController;
  final ValueNotifier<String?> addressError;
  final List<AutocompletePrediction> predictions;
  final Function(List<AutocompletePrediction>) updatePredictions;

  const _LocationPopupContent({
    required this.googlePlace,
    required this.addressController,
    required this.addressError,
    required this.predictions,
    required this.updatePredictions,
  });

  @override
  State<_LocationPopupContent> createState() => _LocationPopupContentState();
}

class _LocationPopupContentState extends State<_LocationPopupContent>
    with TickerProviderStateMixin {
  late AnimationController _iconBounceController;
  late AnimationController _currentLocController;
  late Animation<double> _iconBounce;
  late Animation<Offset> _currentLocSlide;

  // Store selected coordinates locally until "Confirm" is clicked
  double? _selectedLat;
  double? _selectedLng;
  Timer? _debounceTimer;
  List<AutocompletePrediction> _predictions = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _predictions = List.from(widget.predictions);

    // Pre-fill the search bar with the currently stored location
    if (Get.isRegistered<LocationController>()) {
      final locationController = Get.find<LocationController>();
      final storedAddress = locationController.formattedAddress;
      if (storedAddress.isNotEmpty &&
          storedAddress != "Location access denied" &&
          storedAddress != "Failed to get location" &&
          storedAddress != "Getting your location..." &&
          storedAddress != "Location services disabled" &&
          storedAddress != "Select location manually") {
        widget.addressController.text = storedAddress;
        widget.addressController.selection = TextSelection.fromPosition(
          TextPosition(offset: storedAddress.length),
        );
        _selectedLat = locationController.latitude.value;
        _selectedLng = locationController.longitude.value;
      }
    }

    _iconBounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _currentLocController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _iconBounce = CurvedAnimation(
      parent: _iconBounceController,
      curve: Curves.elasticOut,
    );
    _currentLocSlide = Tween<Offset>(
      begin: const Offset(0, 0.4),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _currentLocController,
      curve: Curves.easeOutBack,
    ));

    // Stagger animations
    Future.delayed(const Duration(milliseconds: 100), () => _iconBounceController.forward());
    Future.delayed(const Duration(milliseconds: 300), () => _currentLocController.forward());
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _iconBounceController.dispose();
    _currentLocController.dispose();
    super.dispose();
  }

  void _autoCompleteSearch(String value) async {
    final query = value.trim();
    if (query.isNotEmpty) {
      if (mounted) setState(() => _isSearching = true);
      try {
        final predictions = await PlacesService.getAutocompletePredictions(
          query,
          apiKey: widget.googlePlace.apiKEY,
        );
        if (mounted) {
          setState(() {
            _predictions = predictions;
            widget.updatePredictions(predictions);
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _predictions = [];
            widget.updatePredictions([]);
          });
          showCommonPopup(
            context: context,
            type: PopupType.failure,
            message: 'Failed to search addresses. Please try again.',
          );
        }
      } finally {
        if (mounted) setState(() => _isSearching = false);
      }
    } else {
      if (mounted) {
        setState(() {
          _predictions = [];
          widget.updatePredictions([]);
          _isSearching = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: isKeyboardOpen ? 12 : 36,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 40,
              spreadRadius: 0,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Colorful Header Banner ─────────────────────────────
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  vertical: isKeyboardOpen ? 12 : 22,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary,
                      AppColors.primary.withOpacity(0.75),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: isKeyboardOpen
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(
                            Icons.my_location_rounded,
                            size: 20,
                            color: Colors.white,
                          ),
                          SizedBox(width: 8),
                          Text(
                            "Use Your Location",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          ScaleTransition(
                            scale: _iconBounce,
                            child: Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.my_location_rounded,
                                size: 28,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            "Use Your Location",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Search or use your current location",
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
              ),

              // ── Scrollable Content ─────────────────────────────────
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(16, isKeyboardOpen ? 12 : 20, 16, 0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // ── Search Field ─────────────────────────────
                      ValueListenableBuilder<String?>(
                        valueListenable: widget.addressError,
                        builder: (context, error, _) {
                          return _AnimatedTextField(
                            controller: widget.addressController,
                            errorText: error,
                            isLoading: _isSearching,
                            onClear: () {
                              widget.addressController.clear();
                              setState(() {
                                _predictions = [];
                                widget.updatePredictions([]);
                                _isSearching = false;
                              });
                            },
                            onChanged: (value) {
                              if (widget.addressError.value != null) {
                                widget.addressError.value = null;
                              }
                              _debounceTimer?.cancel();
                              if (value.trim().isEmpty) {
                                setState(() {
                                  _predictions = [];
                                  widget.updatePredictions([]);
                                  _isSearching = false;
                                });
                              } else {
                                setState(() => _isSearching = true);
                                _debounceTimer = Timer(
                                  const Duration(milliseconds: 250),
                                  () => _autoCompleteSearch(value),
                                );
                              }
                            },
                          );
                        },
                      ),

                      const SizedBox(height: 8),

                      // ── Predictions List ─────────────────────────
                      if (_predictions.isNotEmpty)
                        Container(
                          constraints: BoxConstraints(
                            maxHeight: isKeyboardOpen ? 185 : 210,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.grey.shade200,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: ListView.separated(
                              shrinkWrap: true,
                              padding: EdgeInsets.zero,
                              physics: const ClampingScrollPhysics(),
                              itemCount: _predictions.length,
                              separatorBuilder: (_, __) => Divider(
                                height: 1,
                                color: Colors.grey.shade200,
                              ),
                              itemBuilder: (context, index) {
                                final prediction = _predictions[index];
                                return _PredictionTile(
                                  prediction: prediction,
                                  index: index,
                                  onTap: () => _onPredictionTap(
                                    prediction.placeId,
                                    prediction.description,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),

                      if (!isKeyboardOpen || _predictions.isEmpty) ...[
                        const SizedBox(height: 14),

                        // ── Divider OR ───────────────────────────────
                        Row(
                          children: [
                            Expanded(child: Divider(color: Colors.grey.shade300)),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                "OR",
                                style: TextStyle(
                                  color: Colors.grey.shade400,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ),
                            Expanded(child: Divider(color: Colors.grey.shade300)),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // ── Pin on Map Button ──────────────────────
                        _CurrentLocationButton(
                          isLoading: false,
                          icon: Icons.map_outlined,
                          label: "Pin on Map",
                          color: AppColors.primary,
                          onTap: () async {
                            final result = await Get.toNamed(
                              RouterConts.mappicker,
                              arguments: {
                                'address': widget.addressController.text,
                                'lat': _selectedLat,
                                'lng': _selectedLng,
                              },
                            );
                            if (result != null && result is Map<String, dynamic>) {
                              widget.addressController.text = result['address'];
                              setState(() {
                                _selectedLat = result['lat'];
                                _selectedLng = result['lng'];
                                _predictions = [];
                                widget.updatePredictions([]);
                              });
                            }
                          },
                        ),

                        const SizedBox(height: 12),

                        // ── Current Location Button ──────────────────
                        SlideTransition(
                          position: _currentLocSlide,
                          child: FadeTransition(
                            opacity: _currentLocController,
                            child: Obx(() {
                              final locationController =
                                  Get.find<LocationController>();
                              final isLoading =
                                  locationController.isLoadingLocation.value;

                              return _CurrentLocationButton(
                                isLoading: isLoading,
                                onTap: isLoading
                                    ? null
                                    : () async {
                                        if (!locationController
                                            .isPermissionGranted.value) {
                                          await locationController
                                              .openPermissionSettings();
                                          return;
                                        }
                                        Navigator.pop(context);
                                        await locationController
                                            .fetchCurrentLocation(isUserAction: true);
                                      },
                              );
                            }),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // ── Status Warnings ──────────────────────────
                        Obx(() {
                          final locationController =
                              Get.find<LocationController>();
                          if (!locationController.isLocationEnabled.value) {
                            return _StatusBanner(
                              icon: Icons.location_off_outlined,
                              message: "Location services are disabled",
                              color: Colors.orange,
                              onTap: () async {
                                await locationController.openLocationSettings();
                              },
                            );
                          } else if (!locationController
                              .isPermissionGranted.value) {
                            return _StatusBanner(
                              icon: Icons.block_rounded,
                              message: "Location permission required",
                              color: Colors.red,
                              onTap: () async {
                                await locationController
                                    .openPermissionSettings();
                              },
                            );
                          }
                          return const SizedBox.shrink();
                        }),
                      ],

                      const SizedBox(height: 14),
                    ],
                  ),
                ),
              ),

              // ── Bottom Action Buttons ──────────────────────────────
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: isKeyboardOpen ? 10 : 16,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _ActionButton(
                        label: "Cancel",
                        onPressed: () => Navigator.pop(context),
                        isOutline: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ActionButton(
                        label: "Confirm",
                        onPressed: () async {
                          if (widget.addressController.text.trim().isEmpty) {
                            widget.addressError.value =
                                "Please enter or select a location";
                          } else {
                            await Get.find<LocationController>().updateLocationManually(
                              address: widget.addressController.text.trim(),
                              lat: _selectedLat ?? 0.0,
                              lng: _selectedLng ?? 0.0,
                            );

                            if (mounted) {
                              showCommonPopup(
                                context: context,
                                type: PopupType.success,
                                message: 'Address set successfully',
                              );
                              Navigator.pop(context);
                            }
                          }
                        },
                        isOutline: false,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onPredictionTap(String? placeId, String? description) async {
    if (placeId == null || description == null) return;
    try {
      FocusScope.of(context).unfocus();
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      final details = await PlacesService.getPlaceDetails(
        placeId,
        apiKey: widget.googlePlace.apiKEY,
      );

      final lat = (details?['lat'] as double?) ?? 0.0;
      final lng = (details?['lng'] as double?) ?? 0.0;

      if (Get.isDialogOpen == true) Get.back();

      if (lat != 0.0 && lng != 0.0) {
        setState(() {
          widget.addressController.text = description;
          _selectedLat = lat;
          _selectedLng = lng;
          _predictions = [];
          widget.updatePredictions([]);
        });
      } else {
        if (mounted) {
          showCommonPopup(
            context: context,
            type: PopupType.failure,
            message: 'Unable to get coordinates for this location.',
          );
        }
      }
    } catch (e) {
      if (Get.isDialogOpen == true) Get.back();
      if (mounted) {
        showCommonPopup(
          context: context,
          type: PopupType.failure,
          message: 'Failed to get location details.',
        );
      }
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Animated Text Field
// ─────────────────────────────────────────────────────────────────────────────
class _AnimatedTextField extends StatefulWidget {
  final TextEditingController controller;
  final String? errorText;
  final ValueChanged<String> onChanged;
  final bool isLoading;
  final VoidCallback? onClear;

  const _AnimatedTextField({
    required this.controller,
    required this.onChanged,
    this.errorText,
    this.isLoading = false,
    this.onClear,
  });

  @override
  State<_AnimatedTextField> createState() => _AnimatedTextFieldState();
}

class _AnimatedTextFieldState extends State<_AnimatedTextField>
    with SingleTickerProviderStateMixin {
  late AnimationController _focusAnim;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    widget.controller.addListener(_handleTextChange);
  }

  void _handleTextChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleTextChange);
    _focusAnim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: _isFocused
            ? [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.25),
                  blurRadius: 12,
                  spreadRadius: 0,
                  offset: const Offset(0, 4),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Focus(
        onFocusChange: (focused) => setState(() => _isFocused = focused),
        child: TextFormField(
          controller: widget.controller,
          onChanged: widget.onChanged,
          decoration: InputDecoration(
            hintText: "Search for a location...",
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
            errorText: widget.errorText,
            prefixIcon: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                Icons.search_rounded,
                color: _isFocused ? AppColors.primary : Colors.grey.shade400,
                size: 20,
              ),
            ),
            suffixIcon: widget.isLoading
                ? Padding(
                    padding: const EdgeInsets.all(12),
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(AppColors.primary),
                      ),
                    ),
                  )
                : (widget.controller.text.isNotEmpty && widget.onClear != null
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded,
                            size: 18, color: Colors.grey),
                        onPressed: widget.onClear,
                      )
                    : null),
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: AppColors.primary, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.red, width: 1.5),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Prediction Tile with staggered fade-in
// ─────────────────────────────────────────────────────────────────────────────
class _PredictionTile extends StatefulWidget {
  final AutocompletePrediction prediction;
  final int index;
  final VoidCallback onTap;

  const _PredictionTile({
    required this.prediction,
    required this.index,
    required this.onTap,
  });

  @override
  State<_PredictionTile> createState() => _PredictionTileState();
}

class _PredictionTileState extends State<_PredictionTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    Future.delayed(Duration(milliseconds: widget.index * 60), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.1, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut)),
        child: GestureDetector(
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) {
            setState(() => _isPressed = false);
            widget.onTap();
          },
          onTapCancel: () => setState(() => _isPressed = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            color:
                _isPressed ? AppColors.primary.withOpacity(0.08) : Colors.transparent,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.location_on_rounded,
                    color: AppColors.primary,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.prediction.structuredFormatting?.mainText ??
                            widget.prediction.description ??
                            '',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (widget.prediction.structuredFormatting?.secondaryText != null)
                        Text(
                          widget.prediction.structuredFormatting!.secondaryText!,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                Icon(Icons.north_west_rounded,
                    size: 14, color: Colors.grey.shade400),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Current Location Button with pulse loader
// ─────────────────────────────────────────────────────────────────────────────
class _CurrentLocationButton extends StatefulWidget {
  final bool isLoading;
  final VoidCallback? onTap;
  final IconData? icon;
  final String? label;
  final Color? color;

  const _CurrentLocationButton({
    required this.isLoading,
    this.onTap,
    this.icon,
    this.label,
    this.color,
  });

  @override
  State<_CurrentLocationButton> createState() =>
      _CurrentLocationButtonState();
}

class _CurrentLocationButtonState extends State<_CurrentLocationButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: widget.isLoading
              ? Colors.grey.shade100
              : Colors.red.shade50,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: widget.isLoading
                ? Colors.grey.shade200
                : Colors.red.shade200,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            widget.isLoading
                ? ScaleTransition(
                    scale: _pulse,
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  )
                : Icon(widget.icon ?? Icons.near_me_rounded,
                    color: widget.color ?? Colors.red, size: 18),
            const SizedBox(width: 8),
            Text(
              widget.isLoading
                  ? "Getting Location..."
                  : (widget.label ?? "Use current location"),
              style: TextStyle(
                color: widget.isLoading
                    ? Colors.grey.shade400
                    : (widget.color ?? Colors.red),
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Status Banner (warning/error)
// ─────────────────────────────────────────────────────────────────────────────
class _StatusBanner extends StatelessWidget {
  final IconData icon;
  final String message;
  final Color color;
  final VoidCallback? onTap;

  const _StatusBanner({
    required this.icon,
    required this.message,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 300),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 8),
            child: child,
          ),
        );
      },
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(icon, color: color, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    message,
                    style: TextStyle(
                      color: color.withOpacity(0.9),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "Open Settings",
                          style: TextStyle(
                            color: color,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 3),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: color,
                          size: 10,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Action Button (Cancel / Confirm)
// ─────────────────────────────────────────────────────────────────────────────
class _ActionButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isOutline;

  const _ActionButton({
    required this.label,
    required this.onPressed,
    required this.isOutline,
  });

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressController;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      lowerBound: 0.93,
      upperBound: 1.0,
      value: 1.0,
    );
    _scale = _pressController;
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _pressController.reverse(),
      onTapUp: (_) {
        _pressController.forward();
        widget.onPressed();
      },
      onTapCancel: () => _pressController.forward(),
      child: ScaleTransition(
        scale: _scale,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: widget.isOutline ? Colors.grey.shade100 : AppColors.primary,
            borderRadius: BorderRadius.circular(14),
            boxShadow: widget.isOutline
                ? []
                : [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
          ),
          child: Center(
            child: Text(
              widget.label,
              style: TextStyle(
                color: widget.isOutline ? Colors.black87 : Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 14,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}