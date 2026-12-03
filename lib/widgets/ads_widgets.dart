import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'fast_cached_image.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import '../providers/api_conts.dart';

class AdItem {
  final int id;
  final String title;
  final String type;
  final String? link;
  final int? categoryId;
  final bool isActive;
  final bool isHighlighted;
  final String imageUrl;

  AdItem({
    required this.id,
    required this.title,
    required this.type,
    this.link,
    this.categoryId,
    required this.isActive,
    required this.isHighlighted,
    required this.imageUrl,
  });

  factory AdItem.fromJson(Map<String, dynamic> json) {
    return AdItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] ?? '').toString(),
      type: (json['type'] ?? 'ad').toString(),
      link: json['link']?.toString(),
      categoryId: (json['category_id'] as num?)?.toInt(),
      isActive: json['is_active'] == true || json['is_active'] == 1,
      isHighlighted: json['is_highlighted'] == true || json['is_highlighted'] == 1,
      imageUrl: (json['image_url'] ?? '').toString(),
    );
  }
}

class AdService {
  static Future<List<AdItem>> fetchAds({
    String? category,
    bool highlightedOnly = false,
  }) async {
    try {
      final queryParams = <String, String>{'type': 'ad'};
      if (category != null && category.isNotEmpty) {
        queryParams['category'] = category;
      }
      if (highlightedOnly) {
        queryParams['highlighted'] = '1';
      }

      final uri = Uri.parse(ConstsApi.advertisements).replace(queryParameters: queryParams);
      final response = await http.get(uri).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final list = (body['data'] as List?) ?? [];
        final ads = list
            .map((e) => AdItem.fromJson(Map<String, dynamic>.from(e)))
            .where((ad) => ad.imageUrl.isNotEmpty)
            .toList();

        ads.sort((a, b) => (b.isHighlighted ? 1 : 0).compareTo(a.isHighlighted ? 1 : 0));
        return ads;
      }
    } catch (e) {
      debugPrint('AdService.fetchAds error: $e');
    }
    return [];
  }

  static Future<AdItem?> fetchTopPopupAd() async {
    try {
      final uri = Uri.parse(ConstsApi.popupAd);
      final response = await http.get(uri).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final top = body['top'];
        if (top is Map<String, dynamic>) {
          final ad = AdItem.fromJson(top);
          if (ad.imageUrl.isNotEmpty) return ad;
        }
        final list = body['data'];
        if (list is List && list.isNotEmpty) {
          final ad = AdItem.fromJson(Map<String, dynamic>.from(list.first));
          if (ad.imageUrl.isNotEmpty) return ad;
        }
      }
    } catch (e) {
      debugPrint('AdService.fetchTopPopupAd error: $e');
    }
    return null;
  }

  static Future<void> openAdLink(String? rawLink) async {
    if (rawLink == null) return;
    var trimmed = rawLink.trim();
    if (trimmed.isEmpty) return;

    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      trimmed = 'https://$trimmed';
    }

    final uri = Uri.tryParse(trimmed);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

class PopupAdScheduler {
  static bool _scheduled = false;
  static Timer? _timer;

  static void schedulePopupAd() {
    if (_scheduled) return;
    _scheduled = true;

    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 20), () async {
      final ad = await AdService.fetchTopPopupAd();
      debugPrint('PopupAdScheduler fetched ad: ${ad?.id} (${ad?.imageUrl})');
      if (ad == null) return;
      if (Get.isDialogOpen == true) return;

      final dialogContext = Get.overlayContext ?? Get.context;
      if (dialogContext == null) {
        debugPrint('PopupAdScheduler: no context available for dialog');
        return;
      }

      showDialog(
        context: dialogContext,
        barrierDismissible: true,
        builder: (ctx) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14.r),
                child: Material(
                  color: Colors.white,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.of(ctx).pop();
                      AdService.openAdLink(ad.link);
                    },
                    child: SizedBox(
                      width: 0.85.sw,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: 0.72.sh,
                          minHeight: 180.h,
                        ),
                        child: FastCachedImage(
                          imageUrl: ad.imageUrl,
                          width: 0.85.sw,
                          fit: BoxFit.contain,
                          placeholder: SizedBox(
                            height: 220.h,
                            child: const Center(child: CircularProgressIndicator()),
                          ),
                          errorWidget: const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 8.h,
                right: 8.w,
                child: GestureDetector(
                  onTap: () => Navigator.of(ctx).pop(),
                  child: Container(
                    width: 30.w,
                    height: 30.w,
                    decoration: const BoxDecoration(
                      color: Colors.black87,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 18.sp,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class AdCardTile extends StatelessWidget {
  final AdItem ad;

  const AdCardTile({super.key, required this.ad});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => AdService.openAdLink(ad.link),
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 6.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: AspectRatio(
          aspectRatio: 3 / 2,
          child: FastCachedImage(
            imageUrl: ad.imageUrl,
            fit: BoxFit.cover,
            placeholder: Container(color: Colors.grey.shade200),
            errorWidget: const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}

class InFeedAdsSection extends StatefulWidget {
  final String? category;
  final bool highlightedOnly;
  final EdgeInsetsGeometry? padding;
  final int offset;
  final int? limit;

  const InFeedAdsSection({
    super.key,
    this.category,
    this.highlightedOnly = false,
    this.padding,
    this.offset = 0,
    this.limit,
  });

  @override
  State<InFeedAdsSection> createState() => _InFeedAdsSectionState();
}

class _InFeedAdsSectionState extends State<InFeedAdsSection> {
  List<AdItem> _ads = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final result = await AdService.fetchAds(
      category: widget.category,
      highlightedOnly: widget.highlightedOnly,
    );
    if (mounted) {
      setState(() => _ads = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_ads.isEmpty || widget.offset >= _ads.length) {
      return const SizedBox.shrink();
    }

    Iterable<AdItem> slice = _ads.skip(widget.offset);
    if (widget.limit != null) {
      slice = slice.take(widget.limit!);
    }
    final visibleAds = slice.toList();
    if (visibleAds.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: widget.padding ?? EdgeInsets.symmetric(vertical: 8.h),
      child: Column(
        children: visibleAds.map((ad) => AdCardTile(ad: ad)).toList(),
      ),
    );
  }
}

class AdsBannerList extends StatelessWidget {
  final List<AdItem> ads;

  const AdsBannerList({super.key, required this.ads});

  @override
  Widget build(BuildContext context) {
    if (ads.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Column(
        children: ads.map((ad) => AdCardTile(ad: ad)).toList(),
      ),
    );
  }
}

List<AdItem> adsForProductIndex(List<AdItem> ads, int index, int totalItems) {
  if (ads.isEmpty || totalItems <= 0) return const [];
  final result = <AdItem>[];
  final isTenBoundary = (index + 1) % 10 == 0;
  final isLastItem = index == totalItems - 1;

  if (isTenBoundary) {
    final batchIdx = ((index + 1) ~/ 10) - 1;
    final start = batchIdx * 2;
    if (start < ads.length) {
      result.addAll(ads.skip(start).take(2));
    }
  }

  if (isLastItem) {
    final fullBatches = totalItems ~/ 10;
    final remainingStart = fullBatches * 2;
    if (remainingStart < ads.length) {
      result.addAll(ads.skip(remainingStart));
    }
  }

  return result;
}
