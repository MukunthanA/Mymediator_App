import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_place/google_place.dart';
import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/comman_headers.dart';
import 'package:mymediator/conts/fonts_family.dart';
import 'package:mymediator/models/notification_model.dart';
import 'package:mymediator/providers/api_controller.dart';

class NotificationPage extends ConsumerStatefulWidget {
  const NotificationPage({super.key});

  @override
  ConsumerState<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends ConsumerState<NotificationPage> {
  final _addressController = TextEditingController();
  final addressError = ValueNotifier<String?>(null);
  final List<AutocompletePrediction> _predictions = [];
  late GooglePlace googlePlace;

  @override
  void initState() {
    super.initState();
    googlePlace = GooglePlace("AIzaSyDpAwWixX0RpZRLKOibcQmEVS65XVVM_mY");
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
              Icons.notifications_active_rounded,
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
                  "Notifications",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  "Stay updated with inquiries, leads, and alerts",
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

  String _cleanTitle(String title) {
    final cleaned = title.replaceFirst(RegExp(r'^[^\w\s]+'), '').trim();
    return cleaned.isNotEmpty ? cleaned : title;
  }

  String _formatDateTime(DateTime dt) {
    try {
      final local = dt.toLocal();
      final now = DateTime.now();

      final months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec'
      ];

      final month = months[local.month - 1];
      final hour = local.hour == 0
          ? 12
          : (local.hour > 12 ? local.hour - 12 : local.hour);
      final minute = local.minute.toString().padLeft(2, '0');
      final period = local.hour >= 12 ? 'PM' : 'AM';

      final isToday = now.year == local.year &&
          now.month == local.month &&
          now.day == local.day;

      final yesterday = now.subtract(const Duration(days: 1));
      final isYesterday = yesterday.year == local.year &&
          yesterday.month == local.month &&
          yesterday.day == local.day;

      if (isToday) {
        return "Today, $hour:$minute $period";
      } else if (isYesterday) {
        return "Yesterday, $hour:$minute $period";
      } else {
        return "${local.day} $month ${local.year}, $hour:$minute $period";
      }
    } catch (_) {
      return "${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}";
    }
  }

  Future<void> _navigateToEnquiry(NotificationItem item) async {
    final bool isUnread =
        item.status.toLowerCase() == 'new' || item.isRead == 0;
    if (isUnread) {
      ref.read(readNotificationProvider(item.id).future).then((result) {
        if (result && mounted) {
          ref.invalidate(notificationProvider);
        }
      }).catchError((e) {
        debugPrint("Error marking notification as read: $e");
      });
    }

    final categoryStr = (item.category ?? '').toLowerCase();
    final typeStr = (item.type ?? '').toLowerCase();
    final text = "${item.title} ${item.message} $categoryStr $typeStr".toLowerCase();

    int initialTab = 0; // 0: Property, 1: Electronics, 2: Car, 3: Bike
    if (text.contains('car')) {
      initialTab = 2;
    } else if (text.contains('bike')) {
      initialTab = 3;
    } else if (text.contains('elect') || text.contains('appliance')) {
      initialTab = 1;
    } else {
      initialTab = 0;
    }

    // Refresh the enquiry providers so the new enquiry shows up immediately
    if (initialTab == 0) {
      ref.invalidate(enquiryListvendorPropertyProvider('property'));
      ref.invalidate(enquiryListUserPropertyProvider('property'));
    } else if (initialTab == 1) {
      ref.invalidate(enquiryListvendorelectronicProvider('electronics'));
      ref.invalidate(enquiryListUserelectronicProvider('electronics'));
    } else if (initialTab == 2) {
      ref.invalidate(enquiryListvendorcarProvider('car'));
      ref.invalidate(enquiryListUsercarProvider('car'));
    } else if (initialTab == 3) {
      ref.invalidate(enquiryListvendorbikeProvider('bike'));
      ref.invalidate(enquiryListUserbikeProvider('bike'));
    }

    await Get.toNamed(
      RouterConts.profileenquirylist,
      arguments: {
        'initialTab': initialTab,
        'initialCategory': 0, // Post enquiry (received enquiry)
        'autoExpandFirst': true,
        'enquiryId': item.enquiryId,
      },
    );

    if (mounted) {
      ref.refresh(notificationProvider);
    }
  }

  Widget _buildNotificationCard(NotificationItem item) {
    final bool isUnread =
        item.status.toLowerCase() == 'new' || item.isRead == 0;
    final displayTitle = _cleanTitle(item.title);
    final text = "${item.title} ${item.message}".toLowerCase();
    final bool isEnquiry = text.contains("enquir");

    return Container(
      margin: EdgeInsets.symmetric(vertical: 7.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: isUnread
              ? const Color(0xFF93C5FD)
              : const Color(0xFFE2E8F0),
          width: isUnread ? 1.2 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            spreadRadius: 1,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14.r),
          onTap: () => _navigateToEnquiry(item),
          child: Padding(
            padding: EdgeInsets.all(14.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Icon + Title + Status Badge
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 38.r,
                      height: 38.r,
                      decoration: BoxDecoration(
                        color: isUnread
                            ? const Color(0xFFEFF6FF)
                            : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(
                          color: isUnread
                              ? const Color(0xFFDBEAFE)
                              : const Color(0xFFE2E8F0),
                          width: 0.8,
                        ),
                      ),
                      child: Icon(
                        isEnquiry
                            ? Icons.mark_email_unread_rounded
                            : Icons.notifications_active_rounded,
                        color: isUnread
                            ? const Color(0xFF02487C)
                            : const Color(0xFF64748B),
                        size: 20.r,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              displayTitle,
                              style: FontFamilies.poppinsBold.copyWith(
                                fontSize: 15.sp,
                                color: const Color(0xFF0F172A),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isUnread) ...[
                            SizedBox(width: 6.w),
                            Container(
                              width: 8.r,
                              height: 8.r,
                              decoration: const BoxDecoration(
                                color: Color(0xFF02487C),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: isUnread
                            ? const Color(0xFFDCFCE7)
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Text(
                        isUnread ? "New" : "Read",
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          color: isUnread
                              ? const Color(0xFF166534)
                              : const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 8.h),

                // Message Text
                Padding(
                  padding: EdgeInsets.only(left: 48.w),
                  child: Text(
                    item.message,
                    style: FontFamilies.poppinsMedium.copyWith(
                      fontSize: 13.5.sp,
                      color: const Color(0xFF334155),
                      height: 1.35,
                    ),
                  ),
                ),

                SizedBox(height: 10.h),

                // Divider
                Padding(
                  padding: EdgeInsets.only(left: 48.w),
                  child: const Divider(
                    height: 1,
                    thickness: 0.8,
                    color: Color(0xFFF1F5F9),
                  ),
                ),

                SizedBox(height: 8.h),

                // Bottom Row: Date & Time + "View Detail" Button
                Padding(
                  padding: EdgeInsets.only(left: 48.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 13.sp,
                            color: const Color(0xFF94A3B8),
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            _formatDateTime(item.createdAt),
                            style: TextStyle(
                              fontSize: 11.5.sp,
                              color: const Color(0xFF64748B),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _navigateToEnquiry(item),
                          borderRadius: BorderRadius.circular(6.r),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 5.h,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(6.r),
                              border: Border.all(
                                color: const Color(0xFFBFDBFE),
                                width: 0.8,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  "View Detail",
                                  style: TextStyle(
                                    fontSize: 11.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF02487C),
                                  ),
                                ),
                                SizedBox(width: 4.w),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 13.sp,
                                  color: const Color(0xFF02487C),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);
    final notificationAsync = ref.watch(notificationProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: RefreshIndicator(
          color: const Color(0xFF02487C),
          onRefresh: () async {
            ref.refresh(notificationProvider);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Full-width edge-to-edge CommonHeader
                profileAsync.when(
                  loading: () => const CommonHeader(),
                  error: (err, _) => const CommonHeader(),
                  data: (profile) => CommonHeader(
                    userName: profile.name,
                    profileImage:
                        profile.imageUrl.isEmpty ? null : profile.imageUrl,
                  ),
                ),

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 14.h),
                      _buildBanner(),
                      SizedBox(height: 18.h),

                      notificationAsync.when(
                        loading: () => const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 40.0),
                            child: CircularProgressIndicator(
                              color: Color(0xFF02487C),
                            ),
                          ),
                        ),
                        error: (err, _) => Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 40.0),
                            child: Text(
                              "Error: $err",
                              style: TextStyle(
                                color: Colors.red[700],
                                fontSize: 14.sp,
                              ),
                            ),
                          ),
                        ),
                        data: (notificationData) {
                          final items = notificationData.data;

                          // Empty State
                          if (items.isEmpty) {
                            return Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 80.h),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.notifications_off_outlined,
                                      size: 72.sp,
                                      color: Colors.grey[300],
                                    ),
                                    SizedBox(height: 16.h),
                                    Text(
                                      "No Notifications Yet",
                                      style: FontFamilies.poppinsBold.copyWith(
                                        fontSize: 18.sp,
                                        color: Colors.grey[700],
                                      ),
                                    ),
                                    SizedBox(height: 8.h),
                                    Text(
                                      "You're all caught up! We'll notify you\nwhen something new arrives.",
                                      textAlign: TextAlign.center,
                                      style:
                                          FontFamilies.poppinsMedium.copyWith(
                                        fontSize: 13.sp,
                                        color: Colors.grey[400],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }

                          return Column(
                            children: items.map((item) {
                              return _buildNotificationCard(item);
                            }).toList(),
                          );
                        },
                      ),
                      SizedBox(height: 50.h),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}