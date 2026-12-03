import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mymediator/screens/dashboardscreen/Enqurie_form/comman_popup.dart';
import 'package:video_compress/video_compress.dart';

class VideoCompressionState {
  final bool isCompressing;
  final double progress;

  const VideoCompressionState({
    this.isCompressing = false,
    this.progress = 0,
  });
}

class VideoCompressorHelper {
  static const int maxDirectBytes = 20 * 1024 * 1024; // 20MB
  static const int maxCompressibleBytes = 50 * 1024 * 1024; // 50MB
  static const String oversizedErrorMessage =
      "Please upload a video below 20MB, or upload below 50MB and we will compress it to 20MB.";

  static const String compressionFailedErrorMessage =
      "Video compression failed. Please try with other video or please upload a video below 20MB.";

  static final ValueNotifier<VideoCompressionState> stateNotifier =
      ValueNotifier(const VideoCompressionState());

  /// Validates and auto-compresses a picked video:
  /// - <= 20MB: returns as-is
  /// - 20MB < size <= 50MB: compresses to <= 20MB while updating inline progress
  /// - > 50MB: shows error popup and returns null
  static Future<XFile?> processPickedVideo(
    BuildContext context,
    XFile pickedFile,
  ) async {
    if (stateNotifier.value.isCompressing || VideoCompress.isCompressing) {
      return null;
    }

    final sizeInBytes = await pickedFile.length();

    if (sizeInBytes <= maxDirectBytes) {
      return pickedFile;
    }

    if (sizeInBytes > maxCompressibleBytes) {
      if (context.mounted) {
        CommonPopup.show(
          context,
          title: "Video Too Large",
          message: oversizedErrorMessage,
        );
      }
      return null;
    }

    stateNotifier.value = const VideoCompressionState(isCompressing: true, progress: 0);
    final subscription = VideoCompress.compressProgress$.subscribe((progress) {
      stateNotifier.value = VideoCompressionState(
        isCompressing: true,
        progress: progress.clamp(0, 100).toDouble(),
      );
    });

    try {
      debugPrint('VideoCompressorHelper: original size = ${(sizeInBytes / (1024 * 1024)).toStringAsFixed(2)} MB');
      const int thirtyMbBytes = 30 * 1024 * 1024;
      final VideoQuality initialQuality = sizeInBytes > thirtyMbBytes
          ? VideoQuality.LowQuality
          : VideoQuality.MediumQuality;

      MediaInfo? info = await VideoCompress.compressVideo(
        pickedFile.path,
        quality: initialQuality,
        deleteOrigin: false,
        includeAudio: true,
      );

      var compressedFile = info?.file;
      var compressedExists =
          compressedFile != null && await compressedFile.exists();

      if (initialQuality != VideoQuality.LowQuality &&
          (!compressedExists || await compressedFile!.length() > maxDirectBytes)) {
        info = await VideoCompress.compressVideo(
          pickedFile.path,
          quality: VideoQuality.LowQuality,
          deleteOrigin: false,
          includeAudio: true,
        );
        compressedFile = info?.file;
        compressedExists =
            compressedFile != null && await compressedFile.exists();
      }

      if (!compressedExists) {
        if (context.mounted) {
          CommonPopup.show(
            context,
            title: "Compression Failed",
            message: compressionFailedErrorMessage,
          );
        }
        return null;
      }

      if (await compressedFile!.length() <= maxDirectBytes) {
        return XFile(compressedFile.path);
      }

      if (context.mounted) {
        CommonPopup.show(
          context,
          title: "Video Too Large",
          message: oversizedErrorMessage,
        );
      }
      return null;
    } catch (e) {
      debugPrint('VideoCompressorHelper: compression error = $e');
      if (context.mounted) {
        CommonPopup.show(
          context,
          title: "Compression Failed",
          message: compressionFailedErrorMessage,
        );
      }
      return null;
    } finally {
      subscription.unsubscribe();
      stateNotifier.value = const VideoCompressionState(isCompressing: false, progress: 0);
    }
  }
}

class VideoCompressionProgressBar extends StatelessWidget {
  const VideoCompressionProgressBar({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<VideoCompressionState>(
      valueListenable: VideoCompressorHelper.stateNotifier,
      builder: (context, state, _) {
        if (!state.isCompressing) return const SizedBox.shrink();
        final pct = state.progress.round().clamp(0, 100);
        return Container(
          margin: const EdgeInsets.only(top: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFBFDBFE)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      "Compressing video, please wait...",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1E3A8A),
                      ),
                    ),
                  ),
                  Text(
                    "$pct%",
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A8A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: pct / 100.0,
                  minHeight: 7,
                  backgroundColor: const Color(0xFFDBEAFE),
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF2563EB)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
