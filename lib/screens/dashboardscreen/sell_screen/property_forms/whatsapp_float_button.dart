import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mymediator/conts/facebook_analytics_service.dart';

class WhatsAppFloatButton extends StatefulWidget {
  final String phoneNumber; // format: 91XXXXXXXXXX (no + , no spaces)
  final String message;

  const WhatsAppFloatButton({
    super.key,
    this.phoneNumber = "919488283532",
    this.message = "Hi, I need some help regarding MyMediator app.",
  });

  @override
  State<WhatsAppFloatButton> createState() => _WhatsAppFloatButtonState();
}

class _WhatsAppFloatButtonState extends State<WhatsAppFloatButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _scaleAnim = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openWhatsApp() async {
    // Meta / Facebook App Event: Contact
    FacebookAnalyticsService.logContact(method: 'WhatsApp');

    final encodedMsg = Uri.encodeComponent(widget.message);
    final Uri whatsappUri =
        Uri.parse("https://wa.me/${widget.phoneNumber}?text=$encodedMsg");

    if (await canLaunchUrl(whatsappUri)) {
      await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
    } else {
      // fallback - app scheme
      final Uri fallback = Uri.parse(
          "whatsapp://send?phone=${widget.phoneNumber}&text=$encodedMsg");
      if (await canLaunchUrl(fallback)) {
        await launchUrl(fallback);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnim.value,
          child: child,
        );
      },
      child: GestureDetector(
        onTap: _openWhatsApp,
        child: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: const Color(0xff25D366),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: const Center(
            child: FaIcon(
              FontAwesomeIcons.whatsapp,
              color: Colors.white,
              size: 30,
            ),
          ),
        ),
      ),
    );
  }
}