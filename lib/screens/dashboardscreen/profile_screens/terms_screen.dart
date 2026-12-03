import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_place/google_place.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/comman_headers.dart';
import 'package:mymediator/conts/comman_location.dart';
import 'package:mymediator/conts/fonts_family.dart';
import 'package:mymediator/providers/api_controller.dart';
import 'package:mymediator/providers/api_conts.dart';
import 'package:flutter_html/flutter_html.dart';

class TermsScreen extends ConsumerStatefulWidget {
  const TermsScreen({super.key});

  @override
  ConsumerState<TermsScreen> createState() => _TermsScreenState();
}

class _TermsScreenState extends ConsumerState<TermsScreen> {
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
              Icons.gavel_rounded,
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
                  "Terms of Service",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  "Rules, policies, and guidelines for using MyMediator",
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
    final termsAsync = ref.watch(legalContentProvider(ConstsApi.terms));

    return Scaffold(
      backgroundColor: Colors.white,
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
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: _buildBanner(),
            ),

            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: termsAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  error: (err, stack) => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 48,
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          'Failed to load terms',
                          style: FontFamilies.poppinsMedium.copyWith(
                            fontSize: 16.sp,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        TextButton(
                          onPressed: () {
                            ref.refresh(legalContentProvider(ConstsApi.terms));
                          },
                          child: Text(
                            'Retry',
                            style: FontFamilies.poppinsMedium.copyWith(
                              fontSize: 14.sp,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  data: (legalContent) {
                    final cleanedContent = _cleanHtml(legalContent.content);
                    return SingleChildScrollView(
                      child: Html(
                        data: cleanedContent,
                        style: {
                          "body": Style(
                            margin: Margins.zero,
                            padding: HtmlPaddings.zero,
                            fontSize: FontSize(14.sp),
                            fontWeight: FontWeight.w400,
                            lineHeight: LineHeight(1.5),
                            color: Colors.black,
                          ),
                          "h1": Style(
                            fontSize: FontSize(17.sp),
                            fontWeight: FontWeight.w700,
                            lineHeight: LineHeight(1.4),
                            color: Colors.black,
                            margin: Margins.only(bottom: 6, top: 8),
                          ),
                          "h2": Style(
                            fontSize: FontSize(17.sp),
                            fontWeight: FontWeight.w700,
                            lineHeight: LineHeight(1.4),
                            color: Colors.black,
                            margin: Margins.only(bottom: 6, top: 8),
                          ),
                          "h3": Style(
                            fontSize: FontSize(15.sp),
                            fontWeight: FontWeight.w600,
                            lineHeight: LineHeight(1.4),
                            color: Colors.black,
                            margin: Margins.only(bottom: 6, top: 6),
                          ),
                          "h4": Style(
                            fontSize: FontSize(14.sp),
                            fontWeight: FontWeight.w400,
                            lineHeight: LineHeight(1.5),
                            color: Colors.black,
                            margin: Margins.zero,
                            padding: HtmlPaddings.zero,
                            display: Display.block,
                          ),
                          "p": Style(
                            fontSize: FontSize(14.sp),
                            fontWeight: FontWeight.w400,
                            lineHeight: LineHeight(1.5),
                            color: Colors.black,
                            margin: Margins.only(bottom: 8, top: 0),
                          ),
                          "hr": Style(
                            margin: Margins.only(top: 8, bottom: 8),
                            padding: HtmlPaddings.zero,
                          ),
                          "br": Style(
                            margin: Margins.zero,
                            padding: HtmlPaddings.zero,
                            lineHeight: LineHeight(0.5),
                          ),
                          "ul": Style(
                            margin: Margins.only(bottom: 8, top: 0),
                            padding: HtmlPaddings.only(left: 16),
                          ),
                          "ol": Style(
                            margin: Margins.only(bottom: 8, top: 0),
                            padding: HtmlPaddings.only(left: 16),
                          ),
                          "li": Style(
                            fontSize: FontSize(14.sp),
                            lineHeight: LineHeight(1.5),
                            margin: Margins.only(bottom: 4),
                          ),
                        },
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
