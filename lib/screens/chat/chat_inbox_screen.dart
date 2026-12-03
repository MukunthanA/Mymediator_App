import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/fonts_family.dart';
import 'package:mymediator/models/chat_model.dart';
import 'package:mymediator/providers/api_Repository.dart';
import 'package:mymediator/providers/api_controller.dart';
import 'package:mymediator/utils/chat_product_card.dart';

class ChatInboxScreen extends ConsumerStatefulWidget {
  const ChatInboxScreen({super.key});

  @override
  ConsumerState<ChatInboxScreen> createState() => _ChatInboxScreenState();
}

class _ChatInboxScreenState extends ConsumerState<ChatInboxScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<ChatConversation> _conversations = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadConversations();
  }

  Future<void> _loadConversations() async {
    try {
      final profile = await ref.read(profileProvider.future);
      final userId = profile.id;

      final result = await ApiRepository().fetchChatConversations(userId);
      if (mounted) {
        setState(() {
          _conversations = result;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _conversations.where((c) {
      if (_searchQuery.isEmpty) return true;
      final query = _searchQuery.toLowerCase();
      return c.partner.name.toLowerCase().contains(query) ||
          c.lastMessage.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "My Chats",
          style: FontFamilies.poppinsBold.copyWith(
            fontSize: 18.sp,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              setState(() {
                _isLoading = true;
              });
              _loadConversations();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Bar
            Padding(
              padding: EdgeInsets.all(12.w),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(24.r),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) {
                    setState(() {
                      _searchQuery = val;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: "Search conversations...",
                    hintStyle: FontFamilies.poppinsRegular.copyWith(
                      fontSize: 13.sp,
                      color: Colors.grey.shade500,
                    ),
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                  ),
                ),
              ),
            ),

            // Content List
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: _loadConversations,
                      child: filtered.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.forum_outlined,
                                    size: 64.sp,
                                    color: Colors.grey.shade300,
                                  ),
                                  SizedBox(height: 12.h),
                                  Text(
                                    _searchQuery.isNotEmpty
                                        ? "No conversations found"
                                        : "No chats yet",
                                    style: FontFamilies.poppinsBold.copyWith(
                                      fontSize: 16.sp,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                  SizedBox(height: 6.h),
                                  Text(
                                    _searchQuery.isNotEmpty
                                        ? "Try searching with another name."
                                        : "Start a conversation from any listing.",
                                    style: FontFamilies.poppinsRegular.copyWith(
                                      fontSize: 13.sp,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.separated(
                              itemCount: filtered.length,
                              separatorBuilder: (_, __) => Divider(
                                height: 1,
                                color: Colors.grey.shade200,
                              ),
                              itemBuilder: (context, index) {
                                final chat = filtered[index];
                                return ListTile(
                                  onTap: () {
                                    Get.toNamed(
                                      RouterConts.chatDetail,
                                      arguments: {
                                        'partnerId': chat.partner.id,
                                        'partnerName': chat.partner.name,
                                      },
                                    )?.then((_) => _loadConversations());
                                  },
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 16.w,
                                    vertical: 6.h,
                                  ),
                                  leading: CircleAvatar(
                                    radius: 24.r,
                                    backgroundColor: AppColors.primary,
                                    child: Text(
                                      chat.partner.name.isNotEmpty
                                          ? chat.partner.name[0].toUpperCase()
                                          : 'U',
                                      style: FontFamilies.poppinsBold.copyWith(
                                        fontSize: 18.sp,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    chat.partner.name,
                                    style: FontFamilies.poppinsBold.copyWith(
                                      fontSize: 15.sp,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  subtitle: Text(
                                    getPlainMessagePreview(chat.lastMessage).isNotEmpty
                                        ? getPlainMessagePreview(chat.lastMessage)
                                        : 'No messages yet',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: FontFamilies.poppinsRegular.copyWith(
                                      fontSize: 13.sp,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  trailing: chat.unreadCount > 0
                                      ? Container(
                                          padding: EdgeInsets.all(6.w),
                                          decoration: const BoxDecoration(
                                            color: Colors.red,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Text(
                                            chat.unreadCount.toString(),
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 11.sp,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        )
                                      : null,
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
