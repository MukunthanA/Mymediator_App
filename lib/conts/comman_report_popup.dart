import 'package:flutter/material.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/comman_sucess_fail_popup.dart';
import 'package:mymediator/providers/api_Repository.dart';

class CommonReportPopup extends StatefulWidget {
  final String title;
  final String? hint;
  final String reportableType;
  final int reportableId;
  final void Function(String description)? onSubmit;
  final VoidCallback? onCancel;

  const CommonReportPopup({
    super.key,
    this.title = 'Report',
    this.hint,
    required this.reportableType,
    required this.reportableId,
    this.onSubmit,
    this.onCancel,
  });

  /// Show the popup as a bottom sheet or dialog
  static Future<void> show(
    BuildContext context, {
    String title = 'Report',
    String? hint,
    required String reportableType,
    required int reportableId,
    void Function(String description)? onSubmit,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => CommonReportPopup(
        title: title,
        hint: hint,
        reportableType: reportableType,
        reportableId: reportableId,
        onSubmit: onSubmit,
      ),
    );
  }

  @override
  State<CommonReportPopup> createState() => _CommonReportPopupState();
}

class _CommonReportPopupState extends State<CommonReportPopup> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      await ApiRepository().reportAd(
        reportableType: widget.reportableType,
        reportableId: widget.reportableId,
        reason: 'Inappropriate content',
        description: _descriptionController.text.trim(),
      );

      widget.onSubmit?.call(_descriptionController.text.trim());

      if (mounted) {
        setState(() => _isSubmitting = false);
        Navigator.of(context).pop();
        showCommonPopup(
          context: context,
          type: PopupType.success,
          title: 'Success',
          message: 'Report submitted successfully',
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        showCommonPopup(
          context: context,
          type: PopupType.failure,
          title: 'Error',
          message: e.toString(),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Header ──────────────────────────────────────────────────
              Row(
                children: [
                  const Icon(Icons.flag_outlined, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    widget.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, size: 20),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // ── Description field ────────────────────────────────────────
              TextFormField(
                controller: _descriptionController,
                maxLines: 5,
                maxLength: 500,
                textInputAction: TextInputAction.newline,
                decoration: InputDecoration(
                  hintText: widget.hint ?? 'Describe the issue...',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a description.';
                  }
                  if (value.trim().length < 10) {
                    return 'Description must be at least 10 characters.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // ── Submit button ────────────────────────────────────────────
              FilledButton(
                onPressed: _isSubmitting ? null : _handleSubmit,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Submit Report'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}