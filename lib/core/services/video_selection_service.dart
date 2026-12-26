import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:qased/core/services/app_logger.dart';
import 'package:qased/core/services/media_limits.dart';

enum VideoSource {
  gallery,
  camera,
}

class VideoSelectionResult {
  final File videoFile;
  final String fileName;
  final int fileSizeBytes;
  final Duration duration;

  VideoSelectionResult({
    required this.videoFile,
    required this.fileName,
    required this.fileSizeBytes,
    required this.duration,
  });

  String get fileSizeInMB => (fileSizeBytes / (1024 * 1024)).toStringAsFixed(2);
  String get durationFormatted => _formatDuration(duration);

  static String _formatDuration(Duration d) {
    final minutes = d.inMinutes;
    final seconds = d.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}

class VideoSelectionService {
  static final VideoSelectionService _instance = VideoSelectionService._internal();

  factory VideoSelectionService() {
    return _instance;
  }

  VideoSelectionService._internal();

  final ImagePicker _imagePicker = ImagePicker();

  static const int maxVideoDurationSeconds = MediaLimits.videoMaxSeconds;
  /// mp4/mov فقط: avi/mkv لا تفكّكها مشغّلات الهواتف باعتمادية.
  static const List<String> allowedVideoFormats = MediaLimits.videoFormats;

  Future<VideoSelectionResult?> selectVideo({
    VideoSource source = VideoSource.gallery,
    bool limitDuration = true,
    int maxDurationSeconds = maxVideoDurationSeconds,
  }) async {
    try {
      final XFile? videoFile = await _imagePicker.pickVideo(
        source: source == VideoSource.gallery ? ImageSource.gallery : ImageSource.camera,
      );

      if (videoFile == null) {
        AppLogger.info('❌ No video selected');
        return null;
      }

      final file = File(videoFile.path);
      final fileSizeBytes = await file.length();

      Duration videoDuration = const Duration();
      if (limitDuration) {
        videoDuration = await _getVideoDuration(file);
        
        if (videoDuration.inSeconds > maxDurationSeconds) {
          final maxMinutes = (maxDurationSeconds / 60).toStringAsFixed(0);
          AppLogger.info('❌ Video duration exceeds limit: ${videoDuration.inSeconds}s > ${maxDurationSeconds}s');
          throw Exception('مدة الفيديو تتجاوز الحد الأقصى ($maxMinutes دقائق)');
        }
      }

      final result = VideoSelectionResult(
        videoFile: file,
        fileName: videoFile.name,
        fileSizeBytes: fileSizeBytes,
        duration: videoDuration,
      );

      AppLogger.info('✅ Video selected: ${result.fileName} (${result.fileSizeInMB} MB, ${result.durationFormatted})');
      return result;
    } catch (e) {
      AppLogger.info('❌ Error selecting video: $e');
      rethrow;
    }
  }

  Future<Duration> _getVideoDuration(File videoFile) async {
    try {
      final controller = VideoPlayerController.file(videoFile);
      await controller.initialize();
      final duration = controller.value.duration;
      await controller.dispose();
      return duration;
    } catch (e) {
      AppLogger.info('⚠️ Could not determine video duration: $e');
      return const Duration();
    }
  }

  Future<VideoSelectionResult?> selectVideoFromGallery({
    int maxDurationSeconds = maxVideoDurationSeconds,
  }) async {
    return selectVideo(
      source: VideoSource.gallery,
      maxDurationSeconds: maxDurationSeconds,
    );
  }

  Future<VideoSelectionResult?> selectVideoFromCamera({
    int maxDurationSeconds = maxVideoDurationSeconds,
  }) async {
    return selectVideo(
      source: VideoSource.camera,
      maxDurationSeconds: maxDurationSeconds,
    );
  }

  Map<String, dynamic> validateVideo(
    File videoFile, {
    int maxDurationSeconds = maxVideoDurationSeconds,
    int maxSizeBytes = MediaLimits.videoMaxBytes,
  }) {
    try {
      final fileName = videoFile.path.split('/').last;
      final extension = fileName.split('.').last.toLowerCase();
      final fileSizeBytes = videoFile.lengthSync();

      final errors = <String>[];

      if (!allowedVideoFormats.contains(extension)) {
        errors.add('صيغة الفيديو غير مدعومة');
        errors.add('الصيغ المدعومة: ${allowedVideoFormats.join(', ')}');
      }

      if (fileSizeBytes > maxSizeBytes) {
        final maxSizeMB = (maxSizeBytes / (1024 * 1024)).toStringAsFixed(0);
        errors.add('حجم الفيديو يتجاوز الحد الأقصى ($maxSizeMB MB)');
      }

      if (fileSizeBytes < 1024 * 100) {
        errors.add('حجم الفيديو صغير جداً (أقل من 100 KB)');
      }

      if (errors.isEmpty) {
        AppLogger.info('✅ Video validation passed: Format OK ($extension), Size: ${(fileSizeBytes / (1024 * 1024)).toStringAsFixed(2)} MB');
      }

      return {
        'isValid': errors.isEmpty,
        'errors': errors,
        'extension': extension,
        'fileSize': fileSizeBytes,
      };
    } catch (e) {
      AppLogger.info('❌ Video validation error: $e');
      return {
        'isValid': false,
        'errors': ['خطأ في التحقق من الفيديو: $e'],
      };
    }
  }

  String getVideoSizeString(int bytes) {
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }

  bool validateFileSize(int bytes, int maxSizeBytes) {
    return bytes <= maxSizeBytes;
  }
}
