import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_place/google_place.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/comman_headers.dart';
import 'package:mymediator/conts/comman_location.dart';
import 'package:mymediator/conts/fonts_family.dart';
import 'package:mymediator/conts/shimmer.dart';
import 'package:mymediator/providers/api_controller.dart';
import 'package:mymediator/providers/api_conts.dart';
import 'package:flutter_html/flutter_html.dart';

class PrivacyPolicyPage extends ConsumerStatefulWidget {
  const PrivacyPolicyPage({super.key});

  @override
  ConsumerState<PrivacyPolicyPage> createState() => _PrivacyPolicyPageState();
}

class _PrivacyPolicyPageState extends ConsumerState<PrivacyPolicyPage> {
  final _addressController = TextEditingController();
  final addressError = ValueNotifier<String?>(null);
  final List<AutocompletePrediction> _predictions = [];
  late GooglePlace googlePlace;

  @override
  void initState() {
    super.initState();
    googlePlace = GooglePlace("AIzaSyDpAwWixX0RpZRLKOibcQmEVS65XVVM_mY");
  }

  String _cleanHtml(String html) {
    return html
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), ' ')
        .replaceAll(
            RegExp(r'<p[^>]*>\s*(&nbsp;|\s)*\s*</p>', caseSensitive: false), '')
        .replaceAll(
            RegExp(r'<p[^>]*>(\s|&nbsp;)+</p>', caseSensitive: false), '')
        .replaceAll(RegExp(r'(\s*<p[^>]*>\s*</p>\s*)+'), '')
        .replaceAll(RegExp(r'<h4[^>]*>', caseSensitive: false), '<h4>')
        .replaceAll('&nbsp;', ' ')
        .replaceAll(RegExp(r'\n{2,}'), '\n')
        .replaceAll(RegExp(r' {2,}'), ' ');
  }

  Widget _buildBanner() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF0F9FF), Color(0xFFF8FAFC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: const Color(0xFFDBEAFE)),
            ),
            child: const Icon(
              Icons.privacy_tip_rounded,
              color: Color(0xFF02487C),
              size: 24,
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Privacy Policy",
                  style: FontFamilies.poppinsBold.copyWith(
                    fontSize: 16.sp,
                    color: const Color(0xFF0F172A),
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  "How we protect and handle your personal information",
                  style: FontFamilies.poppinsRegular.copyWith(
                    fontSize: 12.sp,
                    color: const Color(0xFF64748B),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerContainer(
            width: 180.w,
            height: 20.h,
            borderRadius: BorderRadius.circular(6.r),
          ),
          SizedBox(height: 16.h),
          ShimmerContainer(
            width: double.infinity,
            height: 13.h,
            borderRadius: BorderRadius.circular(4.r),
          ),
          SizedBox(height: 8.h),
          ShimmerContainer(
            width: double.infinity,
            height: 13.h,
            borderRadius: BorderRadius.circular(4.r),
          ),
          SizedBox(height: 8.h),
          ShimmerContainer(
            width: 240.w,
            height: 13.h,
            borderRadius: BorderRadius.circular(4.r),
          ),
          SizedBox(height: 24.h),
          ShimmerContainer(
            width: 140.w,
            height: 18.h,
            borderRadius: BorderRadius.circular(6.r),
          ),
          SizedBox(height: 14.h),
          ShimmerContainer(
            width: double.infinity,
            height: 13.h,
            borderRadius: BorderRadius.circular(4.r),
          ),
          SizedBox(height: 8.h),
          ShimmerContainer(
            width: double.infinity,
            height: 13.h,
            borderRadius: BorderRadius.circular(4.r),
          ),
          SizedBox(height: 8.h),
          ShimmerContainer(
            width: 190.w,
            height: 13.h,
            borderRadius: BorderRadius.circular(4.r),
          ),
          SizedBox(height: 24.h),
          ShimmerContainer(
            width: 160.w,
            height: 18.h,
            borderRadius: BorderRadius.circular(6.r),
          ),
          SizedBox(height: 14.h),
          ShimmerContainer(
            width: double.infinity,
            height: 13.h,
            borderRadius: BorderRadius.circular(4.r),
          ),
          SizedBox(height: 8.h),
          ShimmerContainer(
            width: 220.w,
            height: 13.h,
            borderRadius: BorderRadius.circular(4.r),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Container(
        margin: EdgeInsets.all(20.w),
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 28.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 56.r,
              height: 56.r,
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFFEE2E2)),
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                color: Color(0xFFDC2626),
                size: 28,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              'Failed to load privacy policy',
              textAlign: TextAlign.center,
              style: FontFamilies.poppinsSemiBold.copyWith(
                fontSize: 15.sp,
                color: const Color(0xFF0F172A),
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              'Please check your internet connection and try again.',
              textAlign: TextAlign.center,
              style: FontFamilies.poppinsRegular.copyWith(
                fontSize: 12.sp,
                color: const Color(0xFF64748B),
              ),
            ),
            SizedBox(height: 18.h),
            ElevatedButton.icon(
              onPressed: () {
                ref.refresh(legalContentProvider(ConstsApi.privacy));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF02487C),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 10.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(
                'Retry',
                style: FontFamilies.poppinsMedium.copyWith(
                  fontSize: 13.sp,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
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

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);
    final privacyAsync = ref.watch(legalContentProvider(ConstsApi.privacy));

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Full-width edge-to-edge CommonHeader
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

            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 10.h),
              child: _buildBanner(),
            ),

            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
                child: privacyAsync.when(
                  loading: () => _buildShimmerLoading(),
                  error: (err, stack) => _buildErrorState(),
                  data: (legalContent) {
                    final cleanedContent = _cleanHtml(legalContent.content);
                    return Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16.r),
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.symmetric(
                            horizontal: 18.w,
                            vertical: 18.h,
                          ),
                          child: Html(
                            data: cleanedContent,
                            style: {
                              "body": Style(
                                margin: Margins.zero,
                                padding: HtmlPaddings.zero,
                                fontSize: FontSize(14.sp),
                                fontWeight: FontWeight.w400,
                                lineHeight: const LineHeight(1.55),
                                color: const Color(0xFF334155),
                              ),
                              "h1": Style(
                                fontSize: FontSize(17.sp),
                                fontWeight: FontWeight.w700,
                                lineHeight: const LineHeight(1.35),
                                color: const Color(0xFF0F172A),
                                margin: Margins.only(top: 14, bottom: 6),
                              ),
                              "h2": Style(
                                fontSize: FontSize(16.sp),
                                fontWeight: FontWeight.w700,
                                lineHeight: const LineHeight(1.35),
                                color: const Color(0xFF0F172A),
                                margin: Margins.only(top: 12, bottom: 6),
                              ),
                              "h3": Style(
                                fontSize: FontSize(15.sp),
                                fontWeight: FontWeight.w600,
                                lineHeight: const LineHeight(1.35),
                                color: const Color(0xFF0F172A),
                                margin: Margins.only(top: 10, bottom: 4),
                              ),
                              "h4": Style(
                                fontSize: FontSize(14.sp),
                                fontWeight: FontWeight.w600,
                                lineHeight: const LineHeight(1.4),
                                color: const Color(0xFF0F172A),
                                margin: Margins.only(top: 8, bottom: 4),
                              ),
                              "p": Style(
                                fontSize: FontSize(14.sp),
                                fontWeight: FontWeight.w400,
                                lineHeight: const LineHeight(1.55),
                                color: const Color(0xFF334155),
                                margin: Margins.only(bottom: 10, top: 0),
                              ),
                              "strong": Style(
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF0F172A),
                              ),
                              "b": Style(
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF0F172A),
                              ),
                              "ul": Style(
                                margin: Margins.only(bottom: 10, top: 2),
                                padding: HtmlPaddings.only(left: 18),
                              ),
                              "ol": Style(
                                margin: Margins.only(bottom: 10, top: 2),
                                padding: HtmlPaddings.only(left: 18),
                              ),
                              "li": Style(
                                fontSize: FontSize(14.sp),
                                lineHeight: const LineHeight(1.5),
                                color: const Color(0xFF334155),
                                margin: Margins.only(bottom: 4),
                              ),
                              "hr": Style(
                                margin: Margins.symmetric(vertical: 12),
                                border: const Border(
                                  bottom: BorderSide(
                                    color: Color(0xFFE2E8F0),
                                    width: 1,
                                  ),
                                ),
                              ),
                              "a": Style(
                                color: const Color(0xFF02487C),
                                textDecoration: TextDecoration.underline,
                              ),
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
