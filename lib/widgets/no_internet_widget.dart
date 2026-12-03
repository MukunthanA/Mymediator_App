import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mymediator/conts/app_assets.dart';
import 'package:mymediator/conts/fonts_family.dart';

/// Reusable network connectivity check using standard dart:io.
Future<bool> checkInternetConnection({
  Duration timeout = const Duration(seconds: 4),
}) async {
  try {
    final result = await InternetAddress.lookup('google.com')
        .timeout(timeout);
    return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
  } on SocketException catch (_) {
    return false;
  } catch (_) {
    return false;
  }
}

/// An embeddable "No Internet Connection" widget matching the design.
class NoInternetWidget extends StatefulWidget {
  final Future<void> Function()? onRetryAsync;
  final VoidCallback? onRetry;
  final String title;
  final String message;
  final String buttonText;

  const NoInternetWidget({
    super.key,
    this.onRetry,
    this.onRetryAsync,
    this.title = 'Ooops!',
    this.message = 'Slow or no internet connection.\nCheck your internet settings.',
    this.buttonText = 'TRY AGAIN',
  });

  @override
  State<NoInternetWidget> createState() => _NoInternetWidgetState();
}

class _NoInternetWidgetState extends State<NoInternetWidget> {
  bool _isRetrying = false;

  Future<void> _handleRetry() async {
    if (_isRetrying) return;

    if (widget.onRetryAsync != null) {
      setState(() => _isRetrying = true);
      try {
        await widget.onRetryAsync!();
      } finally {
        if (mounted) setState(() => _isRetrying = false);
      }
    } else if (widget.onRetry != null) {
      widget.onRetry!();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top Illustration
            Image.asset(
              AppAssets.noInternetIllustration,
              width: 220.w,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Icon(
                Icons.wifi_off_rounded,
                size: 90.r,
                color: const Color(0xFF432475),
              ),
            ),
            SizedBox(height: 18.h),

            // Headline: "Ooops!"
            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: FontFamilies.poppinsBold.copyWith(
                fontSize: 28.sp,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF2E1065),
                letterSpacing: -0.5,
              ),
            ),
            SizedBox(height: 10.h),

            // Subtitle
            Text(
              widget.message,
              textAlign: TextAlign.center,
              style: FontFamilies.poppinsRegular.copyWith(
                fontSize: 13.5.sp,
                color: const Color(0xFF64748B),
                height: 1.45,
                fontWeight: FontWeight.w400,
              ),
            ),
            SizedBox(height: 26.h),

            // "TRY AGAIN" Stadium Button
            ElevatedButton(
              onPressed: _isRetrying ? null : _handleRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF432475),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFF432475).withOpacity(0.7),
                elevation: 3,
                shadowColor: const Color(0xFF432475).withOpacity(0.35),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30.r),
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: 38.w,
                  vertical: 12.h,
                ),
              ),
              child: _isRetrying
                  ? SizedBox(
                      width: 18.r,
                      height: 18.r,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2.2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      widget.buttonText,
                      style: FontFamilies.poppinsBold.copyWith(
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 1.1,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full-screen version of the No Internet view
class NoInternetScreen extends StatelessWidget {
  final Future<void> Function()? onRetryAsync;
  final VoidCallback? onRetry;
  final bool showAppBar;
  final String title;
  final String message;
  final String buttonText;

  const NoInternetScreen({
    super.key,
    this.onRetry,
    this.onRetryAsync,
    this.showAppBar = false,
    this.title = 'Ooops!',
    this.message = 'Slow or no internet connection.\nCheck your internet settings.',
    this.buttonText = 'TRY AGAIN',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: showAppBar
          ? AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
            )
          : null,
      body: SafeArea(
        child: NoInternetWidget(
          onRetry: onRetry,
          onRetryAsync: onRetryAsync,
          title: title,
          message: message,
          buttonText: buttonText,
        ),
      ),
    );
  }
}
