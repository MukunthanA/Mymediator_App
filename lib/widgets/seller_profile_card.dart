import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mymediator/conts/fonts_family.dart';

class SellerProfileCard extends StatelessWidget {
  final String name;
  final String? profileImage;
  final VoidCallback onCallTap;

  const SellerProfileCard({
    super.key,
    required this.name,
    this.profileImage,
    required this.onCallTap,
  });

  @override
  Widget build(BuildContext context) {
    final avatarSize = 76.r;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: const Color(0xFFE8F0FE), width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18.r),
        child: Stack(
          children: [
            // Soft curved blue decorative arcs on the right
            Positioned(
              right: -38.w,
              top: -30.h,
              bottom: -30.h,
              child: Container(
                width: 140.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF3B82F6).withOpacity(0.07),
                ),
              ),
            ),
            Positioned(
              right: -70.w,
              top: -20.h,
              bottom: -20.h,
              child: Container(
                width: 140.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF2563EB).withOpacity(0.11),
                ),
              ),
            ),

            // Main content row
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Avatar with blue ring and green online dot
                      Container(
                        padding: EdgeInsets.all(2.5.r),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [Color(0xFF1D4ED8), Color(0xFF3B82F6)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Container(
                          padding: EdgeInsets.all(2.r),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                          child: ClipOval(
                            child: (profileImage != null &&
                                    profileImage!.trim().isNotEmpty)
                                ? Image.network(
                                    profileImage!,
                                    width: avatarSize,
                                    height: avatarSize,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        _defaultAvatar(avatarSize),
                                  )
                                : _defaultAvatar(avatarSize),
                          ),
                        ),
                      ),
                  SizedBox(width: 16.w),

                  // Name and Call pill button
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          name.trim().isNotEmpty ? name : 'Seller',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: FontFamilies.poppinsBold.copyWith(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        SizedBox(height: 10.h),
                        GestureDetector(
                          onTap: onCallTap,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 18.w,
                              vertical: 9.h,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF0266E8), Color(0xFF0143B8)],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                              borderRadius: BorderRadius.circular(30.r),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF0266E8)
                                      .withOpacity(0.30),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.call_rounded,
                                  size: 17.sp,
                                  color: Colors.white,
                                ),
                                SizedBox(width: 8.w),
                                Text(
                                  'Call',
                                  style: FontFamilies.poppinsSemiBold.copyWith(
                                    fontSize: 14.sp,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _defaultAvatar(double size) {
    return Container(
      width: size,
      height: size,
      color: const Color(0xFFF1F5F9),
      child: Icon(
        Icons.person_rounded,
        size: size * 0.48,
        color: const Color(0xFF94A3B8),
      ),
    );
  }
}
