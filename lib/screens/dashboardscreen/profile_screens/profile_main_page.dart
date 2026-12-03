import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_place/google_place.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/app_assets.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/comman_headers.dart';
import 'package:mymediator/conts/comman_location.dart';
import 'package:mymediator/conts/fonts_family.dart';
import 'package:mymediator/providers/api_controller.dart';
import 'package:mymediator/providers/api_conts.dart';
import 'package:mymediator/providers/api_Repository.dart';
import 'dart:convert';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:mymediator/models/profile_get_model.dart';
import 'package:mymediator/conts/comman_sucess_fail_popup.dart';
import 'package:mymediator/conts/location_controller.dart';
import 'package:mymediator/widgets/fast_cached_image.dart';

class ProfileMainPage extends ConsumerStatefulWidget {
  const ProfileMainPage({super.key});

  @override
  ConsumerState<ProfileMainPage> createState() => _ProfileMainPageState();
}

class _ProfileMainPageState extends ConsumerState<ProfileMainPage> {
  int selectedIndex = -1;
  File? _pickedImage;
  final _addressController = TextEditingController();
  final addressError = ValueNotifier<String?>(null);
  final List<AutocompletePrediction> _predictions = [];
  late GooglePlace googlePlace;

  // ✅ Each entry now has "isIcon". When true, "icon" holds an IconData
  // (rendered with Icon()) instead of an asset path (rendered with Image.asset()).
  List<Map<String, dynamic>> buttons = [
    {"title": "My details", "icon": AppAssets.profiledetails, "isIcon": false},
    {"title": "My Chats", "icon": Icons.chat_bubble_outline, "isIcon": true},
    {"title": "Enquiry list", "icon": AppAssets.profilenquriylist, "isIcon": false},
    {
      "title": "Subscription History",
      "icon": AppAssets.profilesubcripitionhistory,
      "isIcon": false
    },
    {"title": "My Ads details", "icon": AppAssets.profilepopertyddetails, "isIcon": false},
    {"title": "Change Password", "icon": AppAssets.chnagepassword, "isIcon": false},
    {"title": "Notification", "icon": AppAssets.profilenotification, "isIcon": false},
    {
      "title": "Terms and Conditions",
      "icon": AppAssets.profiltermsandcondition,
      "isIcon": false
    },
    {
      "title": "User guide",
      "icon": Icons.menu_book_outlined, // ✅ built-in icon, no image asset needed
      "isIcon": true
    },
    {"title": "Privacy policy", "icon": AppAssets.profilepolicy, "isIcon": false},
    {"title": "Delete Account", "icon": AppAssets.profiledelete, "isIcon": false},
    {"title": "Log out", "icon": AppAssets.profilelogout, "isIcon": false},
  ];

  @override
  void initState() {
    super.initState();
    googlePlace = GooglePlace("AIzaSyDpAwWixX0RpZRLKOibcQmEVS65XVVM_mY");
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: profileAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(child: Text("Error: $err")),
          data: (profile) => SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Clean Profile Header (replacing CommonHeader with greeting & location)
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          final modalRoute = ModalRoute.of(context);
                          final bool canSafelyPop = modalRoute != null &&
                              !modalRoute.isFirst &&
                              Navigator.of(context).canPop() &&
                              Get.previousRoute.isNotEmpty &&
                              Get.previousRoute != RouterConts.flashScreen &&
                              Get.previousRoute != RouterConts.loginScreen &&
                              Get.previousRoute != RouterConts.profilemainpage;

                          if (canSafelyPop) {
                            Get.back();
                          } else {
                            Get.offAllNamed(RouterConts.dashboard);
                          }
                        },
                        child: Container(
                          padding: EdgeInsets.all(8.r),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10.r),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 16,
                            color: Color(0xFF02487C),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          "My Profile",
                          style: TextStyle(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF0F172A),
                            letterSpacing: -0.4,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () =>
                            Get.toNamed(RouterConts.profilenotification),
                        child: Container(
                          padding: EdgeInsets.all(8.r),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.notifications_none_rounded,
                            size: 20,
                            color: Color(0xFF02487C),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Hero Profile Card
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: _buildHeroProfileCard(profile),
                ),

                SizedBox(height: 16.h),

                // Quick Shortcuts Row (My Ads, Chats, Enquiries)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: _buildQuickShortcuts(),
                ),

                // Section 1: Account & Activity
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: _buildSectionHeader("Account & Activity"),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: _buildSectionCard(
                    children: [
                      _buildMenuItem(
                        icon: Icons.person_outline_rounded,
                        iconColor: const Color(0xFF02487C),
                        iconBgColor: const Color(0xFFEFF6FF),
                        title: "My details",
                        subtitle: "Name, email, phone & address",
                        onTap: () => Get.toNamed(RouterConts.profilemydetails),
                      ),
                      _buildMenuItem(
                        icon: Icons.campaign_outlined,
                        iconColor: const Color(0xFF0D9488),
                        iconBgColor: const Color(0xFFCCFBF1),
                        title: "My Ads details",
                        subtitle: "View and manage your active listings",
                        onTap: () =>
                            Get.toNamed(RouterConts.profilepropertydetails),
                      ),
                      _buildMenuItem(
                        icon: Icons.chat_bubble_outline_rounded,
                        iconColor: const Color(0xFF6366F1),
                        iconBgColor: const Color(0xFFEEF2FF),
                        title: "My Chats",
                        subtitle: "Conversations with buyers & sellers",
                        onTap: () => Get.toNamed(RouterConts.chatInbox),
                      ),
                      _buildMenuItem(
                        icon: Icons.mail_outline_rounded,
                        iconColor: const Color(0xFFEA580C),
                        iconBgColor: const Color(0xFFFFEDD5),
                        title: "Enquiry list",
                        subtitle: "Property & item enquiries received",
                        onTap: () =>
                            Get.toNamed(RouterConts.profileenquirylist),
                      ),
                      _buildMenuItem(
                        icon: Icons.card_membership_rounded,
                        iconColor: const Color(0xFF8B5CF6),
                        iconBgColor: const Color(0xFFF3E8FF),
                        title: "Subscription History",
                        subtitle: "Purchased plans, validity & invoices",
                        showDivider: false,
                        onTap: () =>
                            Get.toNamed(RouterConts.profilesubcription),
                      ),
                    ],
                  ),
                ),

                // Section 2: Preferences & Security
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: _buildSectionHeader("Preferences & Security"),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: _buildSectionCard(
                    children: [
                      _buildMenuItem(
                        icon: Icons.notifications_none_rounded,
                        iconColor: const Color(0xFFD97706),
                        iconBgColor: const Color(0xFFFEF3C7),
                        title: "Notifications",
                        subtitle: "Alerts, updates & activity alerts",
                        onTap: () =>
                            Get.toNamed(RouterConts.profilenotification),
                      ),
                      _buildMenuItem(
                        icon: Icons.lock_outline_rounded,
                        iconColor: const Color(0xFF059669),
                        iconBgColor: const Color(0xFFD1FAE5),
                        title: "Change Password",
                        subtitle: "Update account security password",
                        showDivider: false,
                        onTap: () =>
                            Get.toNamed(RouterConts.profilechangepassword),
                      ),
                    ],
                  ),
                ),

                // Section 3: Help & Legal
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: _buildSectionHeader("Help & Legal"),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: _buildSectionCard(
                    children: [
                      _buildMenuItem(
                        icon: Icons.menu_book_outlined,
                        iconColor: const Color(0xFF0284C7),
                        iconBgColor: const Color(0xFFE0F2FE),
                        title: "User guide",
                        subtitle: "Learn how to use MyMediator app",
                        onTap: () => Get.toNamed(RouterConts.userguide),
                      ),
                      _buildMenuItem(
                        icon: Icons.shield_outlined,
                        iconColor: const Color(0xFF16A34A),
                        iconBgColor: const Color(0xFFDCFCE7),
                        title: "Privacy policy",
                        subtitle: "Read how we protect your data",
                        onTap: () =>
                            Get.toNamed(RouterConts.profilePrivacypolicy),
                      ),
                      _buildMenuItem(
                        icon: Icons.description_outlined,
                        iconColor: const Color(0xFF475569),
                        iconBgColor: const Color(0xFFF1F5F9),
                        title: "Terms and Conditions",
                        subtitle: "Service terms and usage rules",
                        showDivider: false,
                        onTap: () => Get.toNamed(RouterConts.profileterms),
                      ),
                    ],
                  ),
                ),

                // Section 4: Account Actions
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: _buildSectionHeader("Account"),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: _buildSectionCard(
                    children: [
                      _buildMenuItem(
                        icon: Icons.logout_rounded,
                        iconColor: const Color(0xFFDC2626),
                        iconBgColor: const Color(0xFFFEE2E2),
                        title: "Log out",
                        subtitle: "Sign out of this device",
                        isDestructive: false,
                        onTap: () => _showConfirmationSheet(
                          title: "Log Out",
                          message: "Are you sure you want to log out?",
                          icon: Icons.logout_rounded,
                          iconColor: const Color(0xFFE11D48),
                          iconBgColor: const Color(0xFFFFE4E6),
                          onConfirm: _handleLogout,
                        ),
                      ),
                      _buildMenuItem(
                        icon: Icons.delete_forever_outlined,
                        iconColor: const Color(0xFFDC2626),
                        iconBgColor: const Color(0xFFFEE2E2),
                        title: "Delete Account",
                        subtitle: "Permanently delete account and data",
                        showDivider: false,
                        isDestructive: true,
                        onTap: () => _showDeleteAccountSheet(profile),
                      ),
                    ],
                  ),
                ),

                // Bottom spacer so nothing is covered by the bottom bar
                SizedBox(height: 120.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.only(left: 4.w, bottom: 8.h, top: 18.h),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 11.5.sp,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
          color: const Color(0xFF64748B),
        ),
      ),
    );
  }

  Widget _buildSectionCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildHeroProfileCard(dynamic profile) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top accent gradient bar
          Container(
            height: 6.h,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF02487C), Color(0xFF0284C7)],
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16.r),
            child: Row(
              children: [
                // Avatar with camera badge
                Stack(
                  children: [
                    Container(
                      padding: EdgeInsets.all(3.r),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF02487C).withOpacity(0.2),
                          width: 2,
                        ),
                      ),
                      child: ClipOval(
                        child: _pickedImage != null
                            ? Image.file(_pickedImage!,
                                width: 70.r, height: 70.r, fit: BoxFit.cover)
                            : (profile.imageUrl != null &&
                                    profile.imageUrl.trim().isNotEmpty
                                ? FastCachedImage(
                                    imageUrl: profile.imageUrl.trim(),
                                    width: 70.r,
                                    height: 70.r,
                                    fit: BoxFit.cover,
                                    placeholder:
                                        _buildDefaultProfileAvatar(70.r),
                                    errorWidget:
                                        _buildDefaultProfileAvatar(70.r),
                                  )
                                : _buildDefaultProfileAvatar(70.r)),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          padding: EdgeInsets.all(6.r),
                          decoration: BoxDecoration(
                            color: const Color(0xFF02487C),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.camera_alt_rounded,
                            size: 13.r,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(width: 14.w),

                // Name & Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              profile.name != null && profile.name.isNotEmpty
                                  ? profile.name
                                  : "Guest User",
                              style: FontFamilies.poppinsBold.copyWith(
                                fontSize: 16.5.sp,
                                color: const Color(0xFF0F172A),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 7.w, vertical: 3.h),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(12.r),
                              border:
                                  Border.all(color: const Color(0xFFBFDBFE)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.verified,
                                    size: 12.r, color: const Color(0xFF02487C)),
                                SizedBox(width: 3.w),
                                Text(
                                  "Verified",
                                  style: TextStyle(
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF02487C),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 3.h),
                      if (profile.mobileNumber != null &&
                          profile.mobileNumber.isNotEmpty)
                        Row(
                          children: [
                            Icon(Icons.phone_iphone_rounded,
                                size: 13.r, color: const Color(0xFF64748B)),
                            SizedBox(width: 4.w),
                            Text(
                              profile.mobileNumber,
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: const Color(0xFF64748B),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      if (profile.email != null &&
                          profile.email.isNotEmpty) ...[
                        SizedBox(height: 2.h),
                        Row(
                          children: [
                            Icon(Icons.mail_outline_rounded,
                                size: 13.r, color: const Color(0xFF64748B)),
                            SizedBox(width: 4.w),
                            Expanded(
                              child: Text(
                                profile.email,
                                style: TextStyle(
                                  fontSize: 11.5.sp,
                                  color: const Color(0xFF64748B),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Bottom action button: "Edit Profile Info"
          Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
            ),
            child: InkWell(
              onTap: () => Get.toNamed(RouterConts.profilemydetails),
              borderRadius:
                  BorderRadius.vertical(bottom: Radius.circular(16.r)),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.edit_outlined,
                        size: 14.r, color: const Color(0xFF02487C)),
                    SizedBox(width: 6.w),
                    Text(
                      "Edit Profile Info",
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF02487C),
                      ),
                    ),
                    const Spacer(),
                    Icon(Icons.chevron_right_rounded,
                        size: 18.r, color: const Color(0xFF02487C)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickShortcuts() {
    return Row(
      children: [
        Expanded(
          child: _buildShortcutTile(
            title: "My Ads",
            subtitle: "Manage listings",
            icon: Icons.campaign_rounded,
            color: const Color(0xFF02487C),
            bgColor: const Color(0xFFEFF6FF),
            onTap: () => Get.toNamed(RouterConts.profilepropertydetails),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: _buildShortcutTile(
            title: "My Chats",
            subtitle: "Buyer messages",
            icon: Icons.chat_bubble_rounded,
            color: const Color(0xFF0D9488),
            bgColor: const Color(0xFFCCFBF1),
            onTap: () => Get.toNamed(RouterConts.chatInbox),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: _buildShortcutTile(
            title: "Enquiries",
            subtitle: "Lead updates",
            icon: Icons.format_list_bulleted_rounded,
            color: const Color(0xFFD97706),
            bgColor: const Color(0xFFFEF3C7),
            onTap: () => Get.toNamed(RouterConts.profileenquirylist),
          ),
        ),
      ],
    );
  }

  Widget _buildShortcutTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 10.w),
          child: Column(
            children: [
              Container(
                width: 38.r,
                height: 38.r,
                decoration: BoxDecoration(
                  color: bgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 18.r),
              ),
              SizedBox(height: 8.h),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 2.h),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 9.5.sp,
                  color: const Color(0xFF94A3B8),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    bool showDivider = true,
    bool isDestructive = false,
  }) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(showDivider ? 0 : 14.r),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            child: Row(
              children: [
                Container(
                  width: 38.r,
                  height: 38.r,
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Icon(icon, size: 20.r, color: iconColor),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w600,
                          color: isDestructive
                              ? const Color(0xFFDC2626)
                              : const Color(0xFF0F172A),
                        ),
                      ),
                      if (subtitle != null && subtitle.isNotEmpty) ...[
                        SizedBox(height: 2.h),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: const Color(0xFF94A3B8),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20.r,
                  color: isDestructive
                      ? const Color(0xFFFCA5A5)
                      : const Color(0xFFCBD5E1),
                ),
              ],
            ),
          ),
        ),
        if (showDivider)
          const Divider(
            height: 1,
            thickness: 1,
            indent: 64,
            endIndent: 14,
            color: Color(0xFFF1F5F9),
          ),
      ],
    );
  }

  Widget _buildDefaultProfileAvatar(double size) {
    return Container(
      width: size,
      height: size,
      color: const Color(0xFFEFF6FF),
      child: Center(
        child: Icon(
          Icons.person,
          size: size * 0.55,
          color: const Color(0xFF02487C),
        ),
      ),
    );
  }

  Future<void> _pickImage() async {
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
                      "Upload Profile Photo",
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
                                  _pickedImage = File(photo.path);
                                });
                                await _uploadImage(_pickedImage!);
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
                              final XFile? selectedImage = await picker.pickImage(
                                source: ImageSource.gallery,
                                imageQuality: 85,
                              );
                              if (selectedImage != null) {
                                setState(() {
                                  _pickedImage = File(selectedImage.path);
                                });
                                await _uploadImage(_pickedImage!);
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
      print('Error picking image: $e');
    }
  }

  Future<void> _uploadImage(File image) async {
    final storage = FlutterSecureStorage();
    final token = await storage.read(key: 'auth_token');
    if (token == null) {
      showCommonPopup(
        context: context,
        type: PopupType.failure,
        message: "Token not found. Please login again.",
      );
      return;
    }

    final uri = Uri.parse(ConstsApi.proifleupload);
    var request = http.MultipartRequest('POST', uri);
    request.files.add(await http.MultipartFile.fromPath('image', image.path));
    request.headers['Authorization'] = 'Bearer $token';
    request.headers['Accept'] = 'application/json';

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      showCommonPopup(
        context: context,
        type: PopupType.success,
        message: "Profile image updated successfully.",
      );
      ref.invalidate(profileProvider);
    } else {
      showCommonPopup(
        context: context,
        type: PopupType.failure,
        message: "Failed to upload image: $responseBody",
      );
    }
  }

  Future<void> _handleLogout() async {
    try {
      await ApiRepository().logoutUser(ConstsApi.logout);
    } catch (e) {
      debugPrint("Logout notice: $e");
    } finally {
      // Clear in-memory cached user profile & session data
      invalidateUserSessionProviders(ref);
      if (Get.isRegistered<LocationController>()) {
        await Get.find<LocationController>().clearLocationOnLogout();
      }

      Get.offAllNamed(RouterConts.loginScreen);

      Fluttertoast.showToast(
        msg: "Logged out successfully.",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: const Color(0xFF1E293B),
        textColor: Colors.white,
      );
    }
  }

  Future<void> _showDeleteAccountSheet(ProfileGetModel profile) async {
    _showConfirmationSheet(
      title: "Delete Account",
      message:
          "Are you sure you want to delete your account? This action cannot be undone.",
      icon: Icons.delete_forever_rounded,
      confirmColor: const Color(0xFFDC2626),
      iconColor: const Color(0xFFDC2626),
      iconBgColor: const Color(0xFFFEE2E2),
      onConfirm: () => _executeDeleteAccount(profile: profile),
    );
  }

  Future<void> _executeDeleteAccount({
    required ProfileGetModel profile,
    String reason = "I no longer need this account",
  }) async {
    final storage = const FlutterSecureStorage();
    final token = await storage.read(key: 'auth_token');

    // 1. Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(
        canPop: false,
        child: Center(
          child: Card(
            elevation: 4,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Color(0xFFDC2626)),
                  SizedBox(height: 16),
                  Text(
                    "Deleting account...",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    try {
      final headers = {
        'Accept': 'application/json',
        if (token != null && token.isNotEmpty)
          'Authorization': 'Bearer $token',
      };

      debugPrint("📡 Initiating account deletion via DELETE: ${ConstsApi.delete}");

      // Exactly matches the website code: await api.delete("/deleteacount")
      final response = await http.delete(
        Uri.parse(ConstsApi.delete),
        headers: headers,
      ).timeout(const Duration(seconds: 15));

      debugPrint("📡 Delete account response status: ${response.statusCode}, body: ${response.body}");

      // If status is 200, 201, 204, or 401/404 (already deleted / token expired)
      final bool isSuccess = response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.statusCode == 204 ||
          response.statusCode == 401 ||
          response.statusCode == 404;

      if (isSuccess) {
        // Close loading dialog
        if (mounted && Navigator.of(context, rootNavigator: true).canPop()) {
          Navigator.of(context, rootNavigator: true).pop();
        }

        // 1. Wipe local authentication storage completely
        try {
          await storage.deleteAll();
          debugPrint("✅ Secure storage wiped successfully on account deletion");
        } catch (e) {
          debugPrint("Error wiping storage: $e");
        }

        // 2. Unregister FCM token & logout from backend
        try {
          await ApiRepository().logoutUser(ConstsApi.logout);
        } catch (_) {}

        // 3. Clear Riverpod state & location
        invalidateUserSessionProviders(ref);
        if (Get.isRegistered<LocationController>()) {
          await Get.find<LocationController>().clearLocationOnLogout();
        }

        // 4. Redirect to login screen
        Get.offAllNamed(RouterConts.loginScreen);

        Fluttertoast.showToast(
          msg: "Account deleted successfully",
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: const Color(0xFF1E293B),
          textColor: Colors.white,
        );
      } else {
        // Failed on backend
        if (mounted && Navigator.of(context, rootNavigator: true).canPop()) {
          Navigator.of(context, rootNavigator: true).pop();
        }

        String errorMsg = "Failed to delete account. Please try again.";
        try {
          final decoded = jsonDecode(response.body);
          if (decoded is Map<String, dynamic>) {
            errorMsg = decoded['message'] ?? decoded['error'] ?? errorMsg;
          }
        } catch (_) {}

        Fluttertoast.showToast(
          msg: errorMsg,
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: const Color(0xFFDC2626),
          textColor: Colors.white,
        );
      }
    } catch (e) {
      debugPrint("❌ Delete account error: $e");
      if (mounted && Navigator.of(context, rootNavigator: true).canPop()) {
        Navigator.of(context, rootNavigator: true).pop();
      }

      Fluttertoast.showToast(
        msg: "Failed to connect to server. Please try again.",
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: const Color(0xFFDC2626),
        textColor: Colors.white,
      );
    }
  }

  Future<void> _showConfirmationSheet({
    required String title,
    required String message,
    required VoidCallback onConfirm,
    Color? confirmColor,
    String confirmText = "Yes",
    String cancelText = "No",
    IconData? icon,
    Color? iconColor,
    Color? iconBgColor,
  }) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          ),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Drag handle
                  Center(
                    child: Container(
                      width: 40.w,
                      height: 4.h,
                      margin: EdgeInsets.only(bottom: 16.h),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                  ),
                  if (icon != null) ...[
                    Container(
                      width: 52.r,
                      height: 52.r,
                      decoration: BoxDecoration(
                        color: iconBgColor ??
                            (confirmColor ?? AppColors.primary)
                                .withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        size: 26.r,
                        color: iconColor ??
                            confirmColor ??
                            AppColors.primary,
                      ),
                    ),
                    SizedBox(height: 12.h),
                  ],
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: FontFamilies.poppinsExtraBold.copyWith(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: FontFamilies.poppinsMedium.copyWith(
                      fontSize: 13.5.sp,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                  SizedBox(height: 22.h),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF1F5F9),
                            foregroundColor: const Color(0xFF334155),
                            elevation: 0,
                            padding: EdgeInsets.symmetric(vertical: 13.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                              side: const BorderSide(color: Color(0xFFCBD5E1)),
                            ),
                          ),
                          child: Text(
                            cancelText,
                            style: FontFamilies.poppinsSemiBold.copyWith(
                              fontSize: 15.sp,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            onConfirm();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: confirmColor ?? AppColors.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: EdgeInsets.symmetric(vertical: 13.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          child: Text(
                            confirmText,
                            style: FontFamilies.poppinsBold.copyWith(
                              fontSize: 15.sp,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}