import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/fonts_family.dart';
import 'package:mymediator/models/chat_model.dart';
import 'package:mymediator/providers/api_Repository.dart';
import 'package:mymediator/providers/api_controller.dart';
import 'package:mymediator/utils/chat_product_card.dart';
import 'package:url_launcher/url_launcher.dart';

class ChatDetailScreen extends ConsumerStatefulWidget {
  final int partnerId;
  final String partnerName;
  final String? propertyId;
  final String? propertyTitle;
  final String? propertyImage;
  final String? propertyPrice;
  final String? propertyUrl;
  final String? initialMessage;

  const ChatDetailScreen({
    super.key,
    required this.partnerId,
    required this.partnerName,
    this.propertyId,
    this.propertyTitle,
    this.propertyImage,
    this.propertyPrice,
    this.propertyUrl,
    this.initialMessage,
  });

  @override
  ConsumerState<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends ConsumerState<ChatDetailScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _messageFocusNode = FocusNode();

  List<ChatMessage> _messages = [];
  bool _isLoading = true;
  bool _isSending = false;
  bool _sentCardInSession = false;
  int _currentUserId = 0;
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    if (widget.initialMessage != null &&
        widget.initialMessage!.trim().isNotEmpty) {
      _messageController.text = widget.initialMessage!;
      _messageController.selection = TextSelection.fromPosition(
        TextPosition(offset: _messageController.text.length),
      );
    }
    _loadMessages();
    // Poll for new messages every 4 seconds
    _pollingTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      _loadMessages(isSilent: true);
    });
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    _messageFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadMessages({bool isSilent = false}) async {
    try {
      final profile = await ref.read(profileProvider.future);
      _currentUserId = profile.id;

      final res = await ApiRepository().fetchChatMessages(_currentUserId, widget.partnerId);
      final List<ChatMessage> fetched = res['messages'] ?? [];

      if (mounted) {
        setState(() {
          _messages = fetched;
          if (!isSilent) _isLoading = false;
        });

        if (!isSilent || _scrollController.hasClients) {
          _scrollToBottom();
        }
      }
    } catch (e) {
      if (mounted && !isSilent) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isSending) return;

    if (_currentUserId == widget.partnerId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You cannot send messages to yourself.")),
      );
      return;
    }

    setState(() {
      _isSending = true;
    });

    _messageController.clear();

    final hasProductContext =
        (widget.propertyTitle != null && widget.propertyTitle!.trim().isNotEmpty) ||
        (widget.propertyImage != null && widget.propertyImage!.trim().isNotEmpty);

    final shouldAttachCard = hasProductContext && !_sentCardInSession;
    final outgoingMessage = shouldAttachCard
        ? encodeProductCardMessage(
            id: widget.propertyId ?? '',
            name: widget.propertyTitle ?? 'Listing',
            price: widget.propertyPrice ?? '',
            image: widget.propertyImage ?? '',
            url: widget.propertyUrl ?? '',
            messageText: text,
          )
        : text;

    if (shouldAttachCard) {
      _sentCardInSession = true;
    }

    final success = await ApiRepository().sendChatMessage(
      inUserId: _currentUserId,
      outUserId: widget.partnerId,
      message: outgoingMessage,
    );

    if (mounted) {
      setState(() {
        _isSending = false;
      });

      if (success) {
        _loadMessages(isSilent: true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to send message. Please try again.")),
        );
      }
    }
  }

  Future<void> _openProductFromCard(ChatProductCardData card) async {
    // 1. Try routing directly from card.url (e.g. https://www.mymediator.in/{formtype}/{actionslug})
    final rawUrl = card.url.trim();
    if (rawUrl.isNotEmpty) {
      final uri = Uri.tryParse(rawUrl);
      if (uri != null) {
        final segments =
            uri.pathSegments.where((s) => s.trim().isNotEmpty).toList();
        if (segments.length >= 2) {
          final typeSeg = segments[segments.length - 2].toLowerCase();
          final slugSeg = segments.last;
          String? route;
          String formtype = typeSeg;

          if (typeSeg == 'properties' ||
              typeSeg == 'property' ||
              typeSeg == 'gproperty' ||
              typeSeg == 'residential' ||
              typeSeg == 'commercial' ||
              typeSeg == 'land') {
            route = RouterConts.propertydescripiton;
          } else if (typeSeg == 'gcar' || typeSeg == 'car' || typeSeg == 'cars') {
            route = RouterConts.cardestails;
            formtype = 'gcar';
          } else if (typeSeg == 'gbike' ||
              typeSeg == 'bike' ||
              typeSeg == 'bikes') {
            route = RouterConts.bikedestails;
            formtype = 'gbike';
          } else if (typeSeg == 'gelectronics' ||
              typeSeg == 'electronics' ||
              typeSeg == 'electronic') {
            route = RouterConts.electroicsdestails;
            formtype = 'gelectronics';
          }

          if (route != null && slugSeg.isNotEmpty) {
            Get.toNamed(
              route,
              arguments: {
                'actionslug': slugSeg,
                'formtype': formtype,
                'mobile': '',
              },
              preventDuplicates: false,
            );
            return;
          }
        }
      }
    }

    // 2. Fallback: match by id or name across loaded listings
    final rawId = card.id.trim().toLowerCase();
    final cardName = card.name.trim().toLowerCase();
    String? matchedRoute;
    String matchedSlug = '';
    String matchedFormType = '';
    String matchedMobile = '';

    bool matchesId(String prefix, int itemId) {
      if (rawId.isEmpty) return false;
      return rawId == itemId.toString() || rawId == '$prefix-$itemId';
    }

    final propRecent = ref.read(mostorrecentProvider).asData?.value ?? [];
    for (final p in propRecent) {
      if ((rawId.isEmpty || !rawId.contains('-')) &&
          (matchesId('property', p.id) ||
              (cardName.isNotEmpty &&
                  p.propertyName.trim().toLowerCase() == cardName))) {
        matchedRoute = RouterConts.propertydescripiton;
        matchedSlug = p.actionSlug;
        matchedFormType = 'properties';
        matchedMobile = p.mobileNumber;
        break;
      }
    }

    if (matchedRoute == null) {
      final propPopular =
          ref.read(propertyPopularProvider(0)).asData?.value?.data ?? [];
      for (final p in propPopular) {
        if ((rawId.isEmpty || !rawId.contains('-')) &&
            (matchesId('property', p.id) ||
                (cardName.isNotEmpty &&
                    (p.propertyName ?? '').trim().toLowerCase() == cardName))) {
          matchedRoute = RouterConts.propertydescripiton;
          matchedSlug = p.actionSlug ?? '';
          matchedFormType = 'properties';
          matchedMobile = p.mobileNumber ?? '';
          break;
        }
      }
    }

    if (matchedRoute == null) {
      final carRecent = ref.read(carmostorrecentProvider).asData?.value ?? [];
      for (final c in carRecent) {
        if (matchesId('car', c.id) ||
            (cardName.isNotEmpty &&
                c.title.trim().toLowerCase() == cardName)) {
          matchedRoute = RouterConts.cardestails;
          matchedSlug = c.actionSlug;
          matchedFormType = 'gcar';
          matchedMobile = c.mobileNumber;
          break;
        }
      }
    }

    if (matchedRoute == null) {
      final carFresh = ref.read(carfreshProvider(0)).asData?.value ?? [];
      for (final c in carFresh) {
        if (matchesId('car', c.id) ||
            (cardName.isNotEmpty &&
                (c.title ?? '').trim().toLowerCase() == cardName)) {
          matchedRoute = RouterConts.cardestails;
          matchedSlug = c.actionSlug ?? '';
          matchedFormType = 'gcar';
          matchedMobile = c.mobileNumber ?? '';
          break;
        }
      }
    }

    if (matchedRoute == null) {
      final bikeRecent = ref.read(bikemostorrecentProvider).asData?.value ?? [];
      for (final b in bikeRecent) {
        if (matchesId('bike', b.id) ||
            (cardName.isNotEmpty &&
                b.title.trim().toLowerCase() == cardName)) {
          matchedRoute = RouterConts.bikedestails;
          matchedSlug = b.actionSlug ?? '';
          matchedFormType = 'gbike';
          matchedMobile = b.mobileNumber ?? '';
          break;
        }
      }
    }

    if (matchedRoute == null) {
      final bikeFresh = ref.read(bikefreshProvider(0)).asData?.value ?? [];
      for (final b in bikeFresh) {
        if (matchesId('bike', b.id) ||
            (cardName.isNotEmpty &&
                (b.title ?? '').trim().toLowerCase() == cardName)) {
          matchedRoute = RouterConts.bikedestails;
          matchedSlug = b.actionSlug ?? '';
          matchedFormType = 'gbike';
          matchedMobile = b.mobileNumber ?? '';
          break;
        }
      }
    }

    if (matchedRoute == null) {
      final elecRecent =
          ref.read(electronicsMostRecentProvider).asData?.value ?? [];
      for (final e in elecRecent) {
        if (matchesId('electronics', e.id) ||
            (cardName.isNotEmpty &&
                e.title.trim().toLowerCase() == cardName)) {
          matchedRoute = RouterConts.electroicsdestails;
          matchedSlug = e.actionSlug;
          matchedFormType = 'gelectronics';
          matchedMobile = e.mobileNumber;
          break;
        }
      }
    }

    if (matchedRoute == null) {
      final elecPopular =
          ref.read(electronicsPopularProvider(0)).asData?.value?.data ?? [];
      for (final e in elecPopular) {
        if (matchesId('electronics', e.id) ||
            (cardName.isNotEmpty &&
                (e.title ?? '').trim().toLowerCase() == cardName)) {
          matchedRoute = RouterConts.electroicsdestails;
          matchedSlug = e.actionSlug ?? '';
          matchedFormType = 'gelectronics';
          matchedMobile = e.mobileNumber ?? '';
          break;
        }
      }
    }

    if (matchedRoute != null && matchedSlug.isNotEmpty) {
      Get.toNamed(
        matchedRoute,
        arguments: {
          'actionslug': matchedSlug,
          'formtype': matchedFormType,
          'mobile': matchedMobile,
        },
        preventDuplicates: false,
      );
      return;
    }

    // 3. Fallback: open web URL if it's an http/https link
    if (rawUrl.startsWith('http://') || rawUrl.startsWith('https://')) {
      final uri = Uri.tryParse(rawUrl);
      if (uri != null && await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return;
      }
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Product details not available")),
      );
    }
  }

  String _formatTime(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    try {
      final dt = DateTime.parse(dateStr);
      return DateFormat('hh:mm a').format(dt.toLocal());
    } catch (_) {
      return '';
    }
  }

  String _formatDateHeader(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    try {
      final dt = DateTime.parse(dateStr).toLocal();
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));
      final msgDate = DateTime(dt.year, dt.month, dt.day);

      if (msgDate == today) {
        return "Today";
      } else if (msgDate == yesterday) {
        return "Yesterday";
      } else if (msgDate.year == now.year) {
        return DateFormat('d MMMM').format(dt);
      } else {
        return DateFormat('d MMMM yyyy').format(dt);
      }
    } catch (_) {
      return '';
    }
  }

  bool _isDifferentDay(String? prevDateStr, String? currDateStr) {
    if (prevDateStr == null || currDateStr == null) return true;
    try {
      final prev = DateTime.parse(prevDateStr).toLocal();
      final curr = DateTime.parse(currDateStr).toLocal();
      return prev.year != curr.year ||
          prev.month != curr.month ||
          prev.day != curr.day;
    } catch (_) {
      return true;
    }
  }

  Widget _buildDateHeader(String? dateStr) {
    final label = _formatDateHeader(dateStr);
    if (label.isEmpty) return const SizedBox.shrink();

    return Center(
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 12.h),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 5.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Text(
          label,
          style: FontFamilies.poppinsSemiBold.copyWith(
            fontSize: 11.sp,
            color: const Color(0xFF64748B),
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }

  Future<void> _showCallConfirmationDialog() async {
    if (_currentUserId != 0 && _currentUserId == widget.partnerId) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.call, color: AppColors.primary, size: 20.sp),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                "Request Phone Number",
                style: FontFamilies.poppinsBold.copyWith(
                  fontSize: 15.sp,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          "Are you sure you want to request the seller's phone number?",
          style: FontFamilies.poppinsRegular.copyWith(
            fontSize: 13.sp,
            color: Colors.grey.shade700,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              "Cancel",
              style: FontFamilies.poppinsSemiBold.copyWith(
                fontSize: 13.sp,
                color: Colors.grey.shade600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            child: Text(
              "Yes, Request",
              style: FontFamilies.poppinsSemiBold.copyWith(fontSize: 13.sp),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      _messageController.text = "Hello,Can i get your number please";
      _messageController.selection = TextSelection.fromPosition(
        TextPosition(offset: _messageController.text.length),
      );
      _messageFocusNode.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        titleSpacing: 4.w,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Center(
            child: Padding(
              padding: EdgeInsets.only(right: 12.w),
              child: TextButton.icon(
                onPressed: _showCallConfirmationDialog,
                style: TextButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  shape: const StadiumBorder(),
                ),
                icon: Icon(Icons.call, size: 15.sp, color: AppColors.primary),
                label: Text(
                  "Call",
                  style: FontFamilies.poppinsSemiBold.copyWith(
                    fontSize: 12.sp,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ),
        ],
        title: Row(
          children: [
            CircleAvatar(
              radius: 18.r,
              backgroundColor: Colors.white,
              child: Text(
                widget.partnerName.isNotEmpty ? widget.partnerName[0].toUpperCase() : 'S',
                style: FontFamilies.poppinsBold.copyWith(
                  fontSize: 14.sp,
                  color: AppColors.primary,
                ),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                widget.partnerName,
                overflow: TextOverflow.ellipsis,
                style: FontFamilies.poppinsBold.copyWith(
                  fontSize: 16.sp,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Optional Property Header
            if (widget.propertyTitle != null && widget.propertyTitle!.isNotEmpty)
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  border: Border(
                    bottom: BorderSide(color: Colors.blue.shade100),
                  ),
                ),
                child: Row(
                  children: [
                    if (widget.propertyImage != null &&
                        widget.propertyImage!.trim().isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8.r),
                        child: Image.network(
                          widget.propertyImage!,
                          width: 44.w,
                          height: 44.w,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 44.w,
                            height: 44.w,
                            color: Colors.white,
                            child: Icon(Icons.image_not_supported,
                                size: 20.sp, color: Colors.grey),
                          ),
                        ),
                      )
                    else
                      Icon(Icons.forum, size: 20.sp, color: AppColors.primary),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "Chat regarding listing",
                            style: FontFamilies.poppinsRegular.copyWith(
                              fontSize: 10.sp,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          Text(
                            widget.propertyTitle!,
                            overflow: TextOverflow.ellipsis,
                            style: FontFamilies.poppinsSemiBold.copyWith(
                              fontSize: 13.sp,
                              color: AppColors.primary,
                            ),
                          ),
                          if (widget.propertyPrice != null &&
                              widget.propertyPrice!.trim().isNotEmpty)
                            Text(
                              widget.propertyPrice!,
                              style: FontFamilies.poppinsBold.copyWith(
                                fontSize: 12.sp,
                                color: Colors.black87,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            // Messages List
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _messages.isEmpty
                      ? Center(
                          child: Text(
                            "No messages yet. Send a message to start chatting!",
                            style: FontFamilies.poppinsRegular.copyWith(
                              fontSize: 13.sp,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                          itemCount: _messages.length,
                          itemBuilder: (context, index) {
                            final msg = _messages[index];
                            final parsed = parseProductCardMessage(msg.message);
                            final isMe = msg.inUserId == _currentUserId;
                            final showDateHeader = index == 0 ||
                                _isDifferentDay(
                                    _messages[index - 1].createdAt,
                                    msg.createdAt);

                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (showDateHeader)
                                  _buildDateHeader(msg.createdAt),
                                Align(
                                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                                  child: Container(
                                    margin: EdgeInsets.only(bottom: 10.h),
                                    padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                                    constraints: BoxConstraints(
                                      maxWidth: MediaQuery.of(context).size.width * 0.75,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isMe ? AppColors.primary : Colors.white,
                                      borderRadius: BorderRadius.only(
                                        topLeft: Radius.circular(14.r),
                                        topRight: Radius.circular(14.r),
                                        bottomLeft: Radius.circular(isMe ? 14.r : 2.r),
                                        bottomRight: Radius.circular(isMe ? 2.r : 14.r),
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.04),
                                          blurRadius: 4,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (parsed.productCard != null) ...[
                                            GestureDetector(
                                              onTap: () => _openProductFromCard(
                                                  parsed.productCard!),
                                              child: Container(
                                                margin:
                                                    EdgeInsets.only(bottom: 8.h),
                                                padding: EdgeInsets.all(8.w),
                                                decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  borderRadius:
                                                      BorderRadius.circular(10.r),
                                                  border: Border.all(
                                                    color: Colors.grey.shade200,
                                                  ),
                                                ),
                                                child: Row(
                                                  children: [
                                                    if (parsed.productCard!.image
                                                        .isNotEmpty)
                                                      ClipRRect(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                                6.r),
                                                        child: Image.network(
                                                          parsed.productCard!
                                                              .image,
                                                          width: 48.w,
                                                          height: 48.w,
                                                          fit: BoxFit.cover,
                                                          errorBuilder:
                                                              (_, __, ___) =>
                                                                  Container(
                                                            width: 48.w,
                                                            height: 48.w,
                                                            color: Colors
                                                                .grey.shade100,
                                                            child: Icon(
                                                              Icons
                                                                  .image_not_supported,
                                                              size: 18.sp,
                                                              color: Colors.grey,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    if (parsed.productCard!.image
                                                        .isNotEmpty)
                                                      SizedBox(width: 8.w),
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          Text(
                                                            parsed.productCard!
                                                                .name,
                                                            maxLines: 1,
                                                            overflow: TextOverflow
                                                                .ellipsis,
                                                            style: FontFamilies
                                                                .poppinsSemiBold
                                                                .copyWith(
                                                              fontSize: 12.sp,
                                                              color:
                                                                  Colors.black87,
                                                            ),
                                                          ),
                                                          if (parsed.productCard!
                                                              .price.isNotEmpty)
                                                            Text(
                                                              parsed.productCard!
                                                                  .price,
                                                              style: FontFamilies
                                                                  .poppinsBold
                                                                  .copyWith(
                                                                fontSize: 12.sp,
                                                                color: AppColors
                                                                    .primary,
                                                              ),
                                                            ),
                                                        ],
                                                      ),
                                                    ),
                                                    Icon(
                                                      Icons.chevron_right_rounded,
                                                      size: 18.sp,
                                                      color: Colors.grey.shade500,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                          if (parsed.text.isNotEmpty)
                                            Text(
                                              parsed.text,
                                              style: FontFamilies.poppinsMedium.copyWith(
                                                fontSize: 14.sp,
                                                color: isMe ? Colors.white : Colors.black87,
                                              ),
                                            ),
                                        SizedBox(height: 4.h),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          mainAxisAlignment: MainAxisAlignment.end,
                                          children: [
                                            Text(
                                              _formatTime(msg.createdAt),
                                              style: FontFamilies.poppinsRegular.copyWith(
                                                fontSize: 10.sp,
                                                color: isMe ? Colors.white70 : Colors.grey.shade500,
                                              ),
                                            ),
                                            if (isMe) ...[
                                              SizedBox(width: 4.w),
                                              Icon(
                                                Icons.done_all,
                                                size: 14.sp,
                                                color: msg.seen ? Colors.lightBlueAccent : Colors.white70,
                                              ),
                                            ],
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
            ),

            // Message Input Bar
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 6,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(24.r),
                      ),
                      child: TextField(
                        controller: _messageController,
                        focusNode: _messageFocusNode,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText: "Type a message...",
                          hintStyle: FontFamilies.poppinsRegular.copyWith(
                            fontSize: 13.sp,
                            color: Colors.grey.shade500,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  GestureDetector(
                    onTap: _sendMessage,
                    child: CircleAvatar(
                      radius: 22.r,
                      backgroundColor: AppColors.primary,
                      child: _isSending
                          ? SizedBox(
                              width: 18.w,
                              height: 18.h,
                              child: const CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.send, color: Colors.white, size: 20),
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
}
