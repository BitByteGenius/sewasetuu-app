import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:sewasetu/app/theme/app_colors.dart';
import '../controllers/location_slot_controller.dart';
import '../models/location_search_suggestion.dart';
import '../models/saved_address_model.dart';
import '../models/serviceability_result_model.dart';
import '../widgets/service_map_view.dart';

/// Flow B: Production-grade Add / Edit Address Screen (`/address/add`).
///
/// Layout:
/// - Top ~46%: Real interactive CartoDB Voyager map (`ServiceMapView`) with
///   floating rounded-white Back button + autocomplete Search bar, center
///   animated pin marker with `"Move map to adjust"` tooltip, and sleek
///   white `"Locate Me"` pill.
/// - Bottom ~54%: Seamless white docked sheet (`borderRadius: 24dp` top)
///   overlapping the map bottom cleanly with zero floating gap, containing:
///   resolved area header + inline serviceability pill (`✓ Serviceable` /
///   `Coming Soon` + `"Notify Me"`), compact M3 form fields, theme-tinted
///   M3 Switch, `Save As` tag chips, and sticky `"Save & Use Address"` CTA.
class AddEditAddressScreen extends StatefulWidget {
  final SavedAddressModel? initialAddress;

  const AddEditAddressScreen({
    super.key,
    this.initialAddress,
  });

  @override
  State<AddEditAddressScreen> createState() => _AddEditAddressScreenState();
}

class _AddEditAddressScreenState extends State<AddEditAddressScreen> {
  final _formKey = GlobalKey<FormState>();
  final _mapController = MapController();

  late final LocationSlotController _controller;
  SavedAddressModel? _editingAddress;

  final _searchCtrl = TextEditingController();
  final _houseCtrl = TextEditingController();
  final _streetCtrl = TextEditingController();
  final _landmarkCtrl = TextEditingController();
  final _customLabelCtrl = TextEditingController();
  final _receiverNameCtrl = TextEditingController();
  final _receiverPhoneCtrl = TextEditingController();

  double _pinLat = 25.6127;
  double _pinLng = 85.1186;
  String _areaTitle = 'Boring Road';
  String _city = 'Patna';
  String _state = 'Bihar';
  String _pincode = '800001';

  bool _isDraggingMap = false;
  bool _isCheckingPin = false;
  bool _isSaving = false;

  String _selectedLabel = 'Home';
  bool _bookingForSomeoneElse = false;
  bool _showSuggestions = false;
  List<LocationSearchSuggestion> _suggestions = [];
  ServiceabilityResultModel? _pinServiceability;

  Timer? _searchDebounce;
  Timer? _mapMoveDebounce;

  @override
  void initState() {
    super.initState();
    _controller = LocationSlotController.instance;
    final routeArg = Get.arguments is SavedAddressModel
        ? Get.arguments as SavedAddressModel
        : null;
    _editingAddress = widget.initialAddress ?? routeArg;

    if (_editingAddress != null) {
      final addr = _editingAddress!;
      _houseCtrl.text = addr.houseFlatFloor;
      _streetCtrl.text = addr.streetColony;
      _landmarkCtrl.text = addr.landmark ?? '';
      _customLabelCtrl.text = addr.customLabel ?? '';
      _receiverNameCtrl.text = addr.receiverName ?? '';
      _receiverPhoneCtrl.text = addr.receiverPhone ?? '';
      _selectedLabel = addr.label;
      _bookingForSomeoneElse = addr.isForSomeoneElse;
      _pinLat = addr.latitude;
      _pinLng = addr.longitude;
      _city = addr.city;
      _state = addr.state;
      _pincode = addr.pincode;
      _areaTitle = addr.streetColony.split(',').first.trim().isNotEmpty
          ? addr.streetColony.split(',').first.trim()
          : addr.city;
    } else {
      final current = _controller.selectedAddress.value;
      if (current != null) {
        _pinLat = current.latitude;
        _pinLng = current.longitude;
        _city = current.city;
        _state = current.state;
        _pincode = current.pincode;
        _streetCtrl.text = current.streetColony;
        _areaTitle = current.streetColony.split(',').first.trim().isNotEmpty
            ? current.streetColony.split(',').first.trim()
            : current.city;
      }
    }

    _runPinServiceabilityCheck();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _mapMoveDebounce?.cancel();
    _mapController.dispose();
    _searchCtrl.dispose();
    _houseCtrl.dispose();
    _streetCtrl.dispose();
    _landmarkCtrl.dispose();
    _customLabelCtrl.dispose();
    _receiverNameCtrl.dispose();
    _receiverPhoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _runPinServiceabilityCheck() async {
    if (!mounted) return;
    setState(() => _isCheckingPin = true);
    final res = await _controller.checkPinServiceability(
      latitude: _pinLat,
      longitude: _pinLng,
      pincode: _pincode,
      areaHint: '${_streetCtrl.text} $_city',
    );
    if (!mounted) return;
    setState(() {
      _pinServiceability = res;
      _isCheckingPin = false;
    });
  }

  void _onSearchChanged(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 220), () async {
      final results = await _controller.searchAddressSuggestions(query);
      if (!mounted) return;
      setState(() {
        _suggestions = results;
        _showSuggestions = query.trim().isNotEmpty && results.isNotEmpty;
      });
    });
  }

  Future<void> _applySuggestion(LocationSearchSuggestion place) async {
    HapticFeedback.selectionClick();
    FocusScope.of(context).unfocus();
    setState(() {
      _searchCtrl.text = place.title;
      _areaTitle = place.title;
      _streetCtrl.text = place.streetColony;
      if (place.landmark != null && _landmarkCtrl.text.trim().isEmpty) {
        _landmarkCtrl.text = place.landmark!;
      }
      _city = place.city;
      _state = place.state;
      _pincode = place.pincode;
      _pinLat = place.latitude;
      _pinLng = place.longitude;
      _showSuggestions = false;
    });
    _safeMoveMap(place.latitude, place.longitude, zoom: 15.8);
    await _runPinServiceabilityCheck();
  }

  void _safeMoveMap(double lat, double lng, {double zoom = 15.5}) {
    try {
      _mapController.move(LatLng(lat, lng), zoom);
    } catch (_) {
      // MapController may not be attached in early frame lifecycle.
    }
  }

  void _onMapDragStart() {
    if (!_isDraggingMap || _showSuggestions) {
      setState(() {
        _isDraggingMap = true;
        _showSuggestions = false;
      });
    }
  }

  void _onMapCenterSettled(double lat, double lng) {
    if (_isDraggingMap && mounted) {
      setState(() => _isDraggingMap = false);
    }
    _pinLat = lat;
    _pinLng = lng;

    // Debounce reverse-geocode + serviceability check so panning stays 60/120fps.
    _mapMoveDebounce?.cancel();
    _mapMoveDebounce = Timer(const Duration(milliseconds: 380), () async {
      final place = await _controller.reverseGeocodePin(
        latitude: lat,
        longitude: lng,
      );
      if (!mounted) return;
      setState(() {
        _areaTitle = place.title;
        _streetCtrl.text = place.streetColony;
        _city = place.city;
        _state = place.state;
        _pincode = place.pincode;
      });
      await _runPinServiceabilityCheck();
    });
  }

  Future<void> _locateMe() async {
    HapticFeedback.lightImpact();
    const targetLat = 25.6127;
    const targetLng = 85.1186;
    _pinLat = targetLat;
    _pinLng = targetLng;
    _safeMoveMap(targetLat, targetLng, zoom: 15.8);

    final place = await _controller.reverseGeocodePin(
      latitude: targetLat,
      longitude: targetLng,
    );
    if (!mounted) return;
    setState(() {
      _areaTitle = place.title;
      _streetCtrl.text = place.streetColony;
      _city = place.city;
      _state = place.state;
      _pincode = place.pincode;
    });
    await _runPinServiceabilityCheck();
  }

  Future<void> _saveAddress() async {
    if (!_formKey.currentState!.validate()) return;
    HapticFeedback.mediumImpact();
    setState(() => _isSaving = true);

    try {
      final draft = SavedAddressModel(
        id: _editingAddress?.id ?? '',
        label: _selectedLabel,
        customLabel: _selectedLabel == 'Other' &&
                _customLabelCtrl.text.trim().isNotEmpty
            ? _customLabelCtrl.text.trim()
            : null,
        houseFlatFloor: _houseCtrl.text.trim(),
        streetColony: _streetCtrl.text.trim(),
        landmark: _landmarkCtrl.text.trim().isNotEmpty
            ? _landmarkCtrl.text.trim()
            : null,
        city: _city.trim().isNotEmpty ? _city.trim() : 'Patna',
        state: _state.trim().isNotEmpty ? _state.trim() : 'Bihar',
        pincode: _pincode.trim().isNotEmpty ? _pincode.trim() : '800001',
        latitude: _pinLat,
        longitude: _pinLng,
        receiverName: _bookingForSomeoneElse &&
                _receiverNameCtrl.text.trim().isNotEmpty
            ? _receiverNameCtrl.text.trim()
            : null,
        receiverPhone: _bookingForSomeoneElse &&
                _receiverPhoneCtrl.text.trim().isNotEmpty
            ? _receiverPhoneCtrl.text.trim()
            : null,
        isDefault: _editingAddress?.isDefault ?? false,
      );

      final SavedAddressModel saved;
      if (_editingAddress != null) {
        saved = await _controller.updateAddress(draft);
      } else {
        saved = await _controller.addAddress(draft);
      }

      if (mounted) {
        Navigator.of(context).pop(saved);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final media = MediaQuery.of(context);
    final screenHeight = media.size.height;
    final keyboardVisible = media.viewInsets.bottom > 0;
    const sheetOverlap = 22.0;

    // Top ~46% map, bottom ~54% seamless anchored sheet
    final mapSectionHeight = keyboardVisible
        ? (screenHeight * 0.24).clamp(160.0, 220.0)
        : (screenHeight * 0.46).clamp(270.0, 420.0);

    final surfaceColor = isDark ? AppColors.surfaceDark : Colors.white;
    final borderColor =
        isDark ? AppColors.borderDark : const Color(0xFFE2E8F0);
    final titleColor =
        isDark ? AppColors.textPrimaryDark : const Color(0xFF0F172A);
    final mutedColor =
        isDark ? AppColors.textMutedDark : const Color(0xFF64748B);
    final accentColor = isDark ? AppColors.primaryLight : AppColors.primary;

    final overlayStyle = (isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark)
        .copyWith(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: surfaceColor,
      systemNavigationBarIconBrightness:
          isDark ? Brightness.light : Brightness.dark,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        backgroundColor: surfaceColor,
        body: Column(
          children: [
            // 1. Top ~46% Interactive Map Preview (extends cleanly behind bottom sheet corners)
            SizedBox(
              height: mapSectionHeight,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ServiceMapView(
                      mapController: _mapController,
                      initialLatitude: _pinLat,
                      initialLongitude: _pinLng,
                      isDark: isDark,
                      onDragStart: _onMapDragStart,
                      onCenterSettled: _onMapCenterSettled,
                    ),
                  ),

                  // Center stationary pin with animated lift & subtle shadow
                  Center(
                    child: IgnorePointer(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: sheetOverlap),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedSlide(
                              offset: _isDraggingMap
                                  ? const Offset(0, -0.26)
                                  : Offset.zero,
                              duration: const Duration(milliseconds: 160),
                              curve: Curves.easeOutCubic,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF0F172A),
                                      borderRadius: BorderRadius.circular(999),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Colors.black26,
                                          blurRadius: 8,
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Text(
                                      _isDraggingMap
                                          ? 'Release to pin location'
                                          : 'Move map to adjust',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Icon(
                                    Icons.location_on_rounded,
                                    size: 42,
                                    color: accentColor,
                                    shadows: const [
                                      Shadow(
                                        color: Colors.black26,
                                        blurRadius: 8,
                                        offset: Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              width: _isDraggingMap ? 10 : 16,
                              height: _isDraggingMap ? 4 : 5,
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(
                                  alpha: _isDraggingMap ? 0.14 : 0.28,
                                ),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Floating rounded-white Back button + Search bar
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Material(
                                color: surfaceColor,
                                shape: const CircleBorder(),
                                elevation: 3,
                                shadowColor: Colors.black26,
                                child: SizedBox(
                                  width: 42,
                                  height: 42,
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    onPressed: () => Navigator.of(context).pop(),
                                    icon: Icon(
                                      Icons.arrow_back_rounded,
                                      color: titleColor,
                                      size: 20,
                                    ),
                                    tooltip: 'Back',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Container(
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: surfaceColor,
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: borderColor.withValues(alpha: 0.7),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.09),
                                        blurRadius: 12,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: TextField(
                                    controller: _searchCtrl,
                                    onChanged: _onSearchChanged,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: titleColor,
                                    ),
                                    decoration: InputDecoration(
                                      hintText:
                                          'Search area, colony, or landmark...',
                                      hintStyle: GoogleFonts.plusJakartaSans(
                                        fontSize: 12.5,
                                        color: mutedColor,
                                      ),
                                      prefixIcon: Icon(
                                        Icons.search_rounded,
                                        color: accentColor,
                                        size: 19,
                                      ),
                                      suffixIcon: _searchCtrl.text.isNotEmpty
                                          ? IconButton(
                                              icon: const Icon(
                                                Icons.clear_rounded,
                                                size: 17,
                                              ),
                                              onPressed: () {
                                                _searchCtrl.clear();
                                                setState(() {
                                                  _showSuggestions = false;
                                                  _suggestions = [];
                                                });
                                              },
                                            )
                                          : null,
                                      border: InputBorder.none,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        vertical: 11,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          // Autocomplete dropdown
                          if (_showSuggestions)
                            Container(
                              margin: const EdgeInsets.only(top: 6, left: 52),
                              constraints:
                                  const BoxConstraints(maxHeight: 175),
                              decoration: BoxDecoration(
                                color: surfaceColor,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: borderColor),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.12),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: ListView.separated(
                                shrinkWrap: true,
                                padding: EdgeInsets.zero,
                                itemCount: _suggestions.length,
                                separatorBuilder: (_, __) =>
                                    Divider(height: 1, color: borderColor),
                                itemBuilder: (context, index) {
                                  final item = _suggestions[index];
                                  return ListTile(
                                    dense: true,
                                    leading: Icon(
                                      Icons.location_on_outlined,
                                      color: accentColor,
                                      size: 18,
                                    ),
                                    title: Text(
                                      item.title,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12.8,
                                        fontWeight: FontWeight.w700,
                                        color: titleColor,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    subtitle: Text(
                                      item.subtitle,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        color: mutedColor,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    onTap: () => _applySuggestion(item),
                                  );
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  // Sleek white "Locate Me" pill at bottom-right (above sheet overlap)
                  Positioned(
                    right: 14,
                    bottom: sheetOverlap + 12,
                    child: Material(
                      color: surfaceColor,
                      borderRadius: BorderRadius.circular(999),
                      elevation: 3,
                      shadowColor: Colors.black26,
                      child: InkWell(
                        onTap: _locateMe,
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: accentColor.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.my_location_rounded,
                                size: 15,
                                color: accentColor,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Locate Me',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: accentColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Seamless white rounded-top lip anchored directly to bottom sheet
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      height: sheetOverlap,
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black
                                .withValues(alpha: isDark ? 0.32 : 0.08),
                            blurRadius: 16,
                            offset: const Offset(0, -4),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Seamless Docked Bottom Form Sheet (~54%, zero floating gap)
            Expanded(
              child: Container(
                color: surfaceColor,
                child: Column(
                  children: [
                    // Area header row + inline serviceability pill
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                      child: _ResolvedAreaHeader(
                        areaTitle: _areaTitle,
                        cityLine: _city.isNotEmpty
                            ? '$_city${_state.isNotEmpty ? ', $_state' : ''}'
                            : 'Select location on map',
                        pincode: _pincode,
                        isChecking: _isCheckingPin,
                        result: _pinServiceability,
                        isDark: isDark,
                        titleColor: titleColor,
                        mutedColor: mutedColor,
                        controller: _controller,
                        latitude: _pinLat,
                        longitude: _pinLng,
                      ),
                    ),
                    Divider(height: 1, color: borderColor),

                    // Scrollable compact M3 Form
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _M3Field(
                                controller: _houseCtrl,
                                label: 'House / Flat / Floor No. *',
                                hint: 'e.g., Flat 302, 3rd Floor',
                                isDark: isDark,
                                validator: (val) =>
                                    (val == null || val.trim().isEmpty)
                                        ? 'Please enter House / Flat / Floor No.'
                                        : null,
                              ),
                              const SizedBox(height: 12),
                              _M3Field(
                                controller: _streetCtrl,
                                label: 'Apartment / Building / Colony *',
                                hint: 'Auto-filled from map pin',
                                isDark: isDark,
                                validator: (val) =>
                                    (val == null || val.trim().isEmpty)
                                        ? 'Please enter Apartment / Colony'
                                        : null,
                              ),
                              const SizedBox(height: 12),
                              _M3Field(
                                controller: _landmarkCtrl,
                                label: 'Nearby Landmark (Optional)',
                                hint: 'e.g., Boring Road Crossing',
                                isDark: isDark,
                              ),
                              const SizedBox(height: 14),

                              // Sleek Material 3 theme-tinted Switch
                              Container(
                                padding: const EdgeInsets.fromLTRB(
                                  12,
                                  6,
                                  8,
                                  6,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0xFF0F172A)
                                      : const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: borderColor),
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.person_outline_rounded,
                                          size: 18,
                                          color: accentColor,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'Booking for someone else?',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: titleColor,
                                            ),
                                          ),
                                        ),
                                        Switch(
                                          value: _bookingForSomeoneElse,
                                          onChanged: (val) {
                                            HapticFeedback.selectionClick();
                                            setState(() {
                                              _bookingForSomeoneElse = val;
                                            });
                                          },
                                          activeThumbColor: Colors.white,
                                          activeTrackColor: accentColor,
                                          inactiveThumbColor: Colors.white,
                                          inactiveTrackColor: isDark
                                              ? const Color(0xFF334155)
                                              : const Color(0xFFCBD5E1),
                                          trackOutlineColor:
                                              WidgetStateProperty.all(
                                            Colors.transparent,
                                          ),
                                          materialTapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ),
                                      ],
                                    ),
                                    AnimatedCrossFade(
                                      duration:
                                          const Duration(milliseconds: 220),
                                      crossFadeState: _bookingForSomeoneElse
                                          ? CrossFadeState.showSecond
                                          : CrossFadeState.showFirst,
                                      firstChild: const SizedBox.shrink(),
                                      secondChild: Padding(
                                        padding: const EdgeInsets.only(
                                          top: 10,
                                          bottom: 6,
                                          right: 4,
                                        ),
                                        child: Column(
                                          children: [
                                            _M3Field(
                                              controller: _receiverNameCtrl,
                                              label: 'Receiver Name',
                                              hint: 'Enter full name',
                                              isDark: isDark,
                                            ),
                                            const SizedBox(height: 10),
                                            _M3Field(
                                              controller: _receiverPhoneCtrl,
                                              label: 'Phone Number',
                                              hint: '10-digit mobile number',
                                              keyboardType: TextInputType.phone,
                                              isDark: isDark,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 14),

                              // Save As Tag Chips: Home, Work, Other
                              Text(
                                'Save As',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: mutedColor,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: ['Home', 'Work', 'Other'].map((tag) {
                                  final isPicked = _selectedLabel == tag;
                                  final icon = switch (tag) {
                                    'Home' => Icons.home_rounded,
                                    'Work' => Icons.work_rounded,
                                    _ => Icons.location_on_rounded,
                                  };
                                  return ChoiceChip(
                                    selected: isPicked,
                                    label: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          icon,
                                          size: 15,
                                          color: isPicked
                                              ? Colors.white
                                              : mutedColor,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(tag),
                                      ],
                                    ),
                                    labelStyle: GoogleFonts.plusJakartaSans(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color:
                                          isPicked ? Colors.white : titleColor,
                                    ),
                                    selectedColor: accentColor,
                                    backgroundColor: isDark
                                        ? const Color(0xFF0F172A)
                                        : const Color(0xFFF1F5F9),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      side: BorderSide(
                                        color: isPicked
                                            ? accentColor
                                            : borderColor,
                                      ),
                                    ),
                                    showCheckmark: false,
                                    onSelected: (_) {
                                      setState(() => _selectedLabel = tag);
                                    },
                                  );
                                }).toList(),
                              ),

                              if (_selectedLabel == 'Other') ...[
                                const SizedBox(height: 12),
                                _M3Field(
                                  controller: _customLabelCtrl,
                                  label: 'Custom Label',
                                  hint: "e.g., Parents' House, Studio",
                                  isDark: isDark,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Sticky bottom CTA with proper SafeArea bottom padding
                    Container(
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        border: Border(top: BorderSide(color: borderColor)),
                      ),
                      child: SafeArea(
                        top: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                          child: SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: accentColor,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: _isSaving ? null : _saveAddress,
                              child: _isSaving
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      'Save & Use Address',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResolvedAreaHeader extends StatelessWidget {
  final String areaTitle;
  final String cityLine;
  final String pincode;
  final bool isChecking;
  final ServiceabilityResultModel? result;
  final bool isDark;
  final Color titleColor;
  final Color mutedColor;
  final LocationSlotController controller;
  final double latitude;
  final double longitude;

  const _ResolvedAreaHeader({
    required this.areaTitle,
    required this.cityLine,
    required this.pincode,
    required this.isChecking,
    required this.result,
    required this.isDark,
    required this.titleColor,
    required this.mutedColor,
    required this.controller,
    required this.latitude,
    required this.longitude,
  });

  @override
  Widget build(BuildContext context) {
    final isServiceable = result?.isServiceable ?? false;
    final cityLabel =
        cityLine.split(',').first.trim().isNotEmpty
            ? cityLine.split(',').first.trim()
            : areaTitle;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      areaTitle,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: titleColor,
                        letterSpacing: -0.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (isChecking)
                    const SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(strokeWidth: 1.8),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: isServiceable
                            ? (isDark
                                ? const Color(0xFF064E3B)
                                : const Color(0xFFDCFCE7))
                            : (isDark
                                ? const Color(0xFF78350F)
                                : const Color(0xFFFEF3C7)),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        isServiceable ? '✓ Serviceable' : 'Coming Soon',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10.2,
                          fontWeight: FontWeight.w800,
                          color: isServiceable
                              ? (isDark
                                  ? const Color(0xFF4ADE80)
                                  : const Color(0xFF15803D))
                              : (isDark
                                  ? const Color(0xFFFCD34D)
                                  : const Color(0xFFB45309)),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                cityLine,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: mutedColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        if (!isChecking && !isServiceable) ...[
          const SizedBox(width: 8),
          Obx(() {
            final notified = controller.isAreaNotified(pincode, cityLabel);
            final submitting = controller.isSubmittingWaitlist.value;
            return TextButton(
              onPressed: (notified || submitting)
                  ? null
                  : () {
                      HapticFeedback.lightImpact();
                      controller.notifyMeWhenLive(
                        latitude: latitude,
                        longitude: longitude,
                        pincode: pincode,
                        areaLabel: cityLabel,
                      );
                    },
              style: TextButton.styleFrom(
                backgroundColor: notified
                    ? (isDark
                        ? const Color(0xFF064E3B)
                        : const Color(0xFFDCFCE7))
                    : const Color(0xFFD97706),
                foregroundColor: notified
                    ? (isDark
                        ? const Color(0xFF4ADE80)
                        : const Color(0xFF15803D))
                    : Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                minimumSize: const Size(0, 32),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                notified ? 'Notified ✓' : 'Notify Me',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            );
          }),
        ],
      ],
    );
  }
}

class _M3Field extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final bool isDark;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const _M3Field({
    required this.controller,
    required this.label,
    required this.hint,
    required this.isDark,
    this.keyboardType,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final fillColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final borderColor =
        isDark ? AppColors.borderDark : const Color(0xFFE2E8F0);
    final textColor =
        isDark ? AppColors.textPrimaryDark : const Color(0xFF0F172A);
    final mutedColor =
        isDark ? AppColors.textMutedDark : const Color(0xFF94A3B8);

    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: mutedColor,
        ),
        hintText: hint,
        hintStyle: GoogleFonts.plusJakartaSans(
          fontSize: 12.5,
          color: mutedColor,
        ),
        filled: true,
        fillColor: fillColor,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: isDark ? AppColors.primaryLight : AppColors.primary,
            width: 1.4,
          ),
        ),
      ),
    );
  }
}
