import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum PopupType { success, failure }

void showCommonPopup({
  required BuildContext context,
  required PopupType type,
  required String message,
  String? title,
  Duration duration = const Duration(seconds: 3),
}) {
  final isSuccess = type == PopupType.success;

  ScaffoldMessenger.of(context).clearSnackBars();
  Get.closeAllSnackbars();

  Get.showSnackbar(
    GetSnackBar(
      duration: duration,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.transparent,
      padding: EdgeInsets.zero,
      margin: const EdgeInsets.only(top: 10),
      messageText: _CommonSnackBarContent(
        isSuccess: isSuccess,
        message: message,
        title: title,
      ),
    ),
  );
}

class _CommonSnackBarContent extends StatelessWidget {
  final bool isSuccess;
  final String message;
  final String? title;

  const _CommonSnackBarContent({
    required this.isSuccess,
    required this.message,
    this.title,
  });

  @override
  Widget build(BuildContext context) {
    final Color barColor =
        isSuccess ? const Color(0xFF2E7D32) : const Color(0xFFC62828);
    final Color bgColor =
        isSuccess ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE);
    final Color textColor =
        isSuccess ? const Color(0xFF1B5E20) : const Color(0xFFB71C1C);
    final IconData icon =
        isSuccess ? Icons.check_circle_rounded : Icons.cancel_rounded;
    final String defaultTitle = isSuccess ? 'Success' : 'Failed';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: barColor.withOpacity(0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ✅ Top colored bar
          Container(
            height: 5,
            color: barColor,
          ),

          // Content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: barColor, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title ?? defaultTitle,
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        message,
                        style: TextStyle(
                          color: textColor.withOpacity(0.85),
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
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
    );
  }
}
