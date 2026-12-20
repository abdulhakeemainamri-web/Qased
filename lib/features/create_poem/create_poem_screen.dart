import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'dart:io';
import '../../core/theme/app_colors.dart';
import '../../core/data/di/service_locator.dart';
import '../../core/services/video_service.dart';
import '../../core/services/video_selection_service.dart';
import '../../core/services/audio_upload_service.dart';
import '../../core/services/audio_recording_service.dart';
import '../../core/services/video_compression_service.dart';
import '../../core/models/poem_model.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/widgets/theme_extensions.dart';
import '../../core/widgets/offline_indicator.dart';
import '../../core/services/logger_service.dart';
import '../home/widgets/video_preview_dialog.dart';
import 'widgets/video_source_dialog.dart';
import 'widgets/video_compression_dialog.dart';

class CreatePoemScreen extends StatefulWidget {
  const CreatePoemScreen({super.key});

  @override
  State<CreatePoemScreen> createState() => _CreatePoemScreenState();
}

class _CreatePoemScreenState extends State<CreatePoemScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _tagsController = TextEditingController();

  String selectedType = 'شعر عمودي';
  bool hasAudio = false;
  bool hasMusic = false;
  bool isRecording = false;
  bool hasRecordedAudio = false;
  bool _isPublishing = false;
  bool hasVideo = false;
  File? _selectedVideoFile;
  double _videoUploadProgress = 0.0;
  String? _uploadedVideoUrl;

  AudioRecording? _recordedAudio;
  double _audioUploadProgress = 0.0;
  String? _uploadedAudioUrl;

  late VideoService _videoService;
  late AudioUploadService _audioUploadService;
  late AudioRecordingService _audioRecordingService;
  late VideoSelectionService _videoSelectionService;
  late VideoCompressionService _videoCompressionService;
  final LoggerService _logger = LoggerService();

  File? _compressedVideoFile;

  final List<String> poemTypes = [
    'شعر عمودي',
    'شعر حر',
    'شعر نثري',
    'قصيدة غزل',
    'قصيدة رثاء',
    'قصيدة مدح',
    'قصيدة هجاء',
    'قصيدة وطنية',
  ];

  @override
  void initState() {
    super.initState();
    _videoService = VideoService();
    _audioUploadService = AudioUploadService();
    _audioRecordingService = AudioRecordingService();
    _videoSelectionService = VideoSelectionService();
    _videoCompressionService = VideoCompressionService();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  String _formatVideoSize(int bytes) {
    if (bytes < 1024 * 1024) {
      return '${(bytes / (1024)).toStringAsFixed(2)} KB';
    } else {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    }
  }

  Future<void> _toggleRecording() async {
    try {
      if (isRecording) {
        final recording = await _audioRecordingService.stopRecording();
        if (recording != null) {
          setState(() {
            _recordedAudio = recording;
            hasRecordedAudio = true;
            hasAudio = true;
            isRecording = false;
            _uploadedAudioUrl = null;
          });

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '✅ تم التسجيل بنجاح (${recording.readableSize})',
                ),
                backgroundColor: Colors.green,
              ),
            );
          }
        }
      } else {
        final success = await _audioRecordingService.startRecording();
        if (success) {
          setState(() {
            isRecording = true;
          });
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('❌ فشل في بدء التسجيل'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      }
    } catch (e) {
      _logger.error('❌ Error toggling recording', e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    }
  }

  Future<void> _uploadAudio(String poemId) async {
    if (_recordedAudio == null) return;

    try {
      final audioFile = File(_recordedAudio!.filePath);
      if (!await audioFile.exists()) {
        throw Exception('ملف الصوت غير موجود');
      }

      final audioUrl = await _audioUploadService.uploadAudio(
        audioFile,
        poemId,
        onProgress: (progress) {
          if (mounted) {
            setState(() {
              _audioUploadProgress = progress;
            });
          }
        },
      );

      if (mounted) {
        setState(() {
          _uploadedAudioUrl = audioUrl;
        });
      }

      _logger.info('✅ Audio uploaded: $audioUrl');
    } catch (e) {
      _logger.error('❌ Error uploading audio', e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('فشل رفع الملف الصوتي: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showVideoSourceDialog() {
    showDialog(
      context: context,
      builder: (context) => VideoSourceDialog(
        onGallerySelected: _pickVideoFromGallery,
        onCameraSelected: _pickVideoFromCamera,
      ),
    );
  }

  Future<void> _pickVideoFromGallery() async {
    await _pickVideoInternal(VideoSource.gallery);
  }

  Future<void> _pickVideoFromCamera() async {
    await _pickVideoInternal(VideoSource.camera);
  }

  Future<void> _pickVideoInternal(VideoSource source) async {
    try {
      final result = await _videoSelectionService.selectVideo(
        source: source,
        limitDuration: true,
      );

      if (result == null) {
        return;
      }

      final validation = _videoSelectionService.validateVideo(result.videoFile);

      if (!validation['isValid']) {
        final errors = (validation['errors'] as List<String>).join('\n');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ خطأ: $errors'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => VideoPreviewDialog(
            videoFile: result.videoFile,
            videoName: result.fileName,
            videoSizeBytes: result.fileSizeBytes,
            onConfirm: () {
              Navigator.pop(context);
              _confirmVideoSelection(result.videoFile, result.fileSizeInMB);
            },
            onCancel: () {
              Navigator.pop(context);
            },
          ),
        );
      }
    } catch (e) {
      _logger.error('❌ Error picking video', e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في اختيار الفيديو: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _pickVideo() async {
    _showVideoSourceDialog();
  }

  void _confirmVideoSelection(File videoFile, String sizeInMB) {
    setState(() {
      _selectedVideoFile = videoFile;
      hasVideo = true;
      _uploadedVideoUrl = null;
      _videoUploadProgress = 0.0;
      _compressedVideoFile = null;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ تم اختيار الفيديو ($sizeInMB MB)'),
          backgroundColor: Colors.green,
        ),
      );
    }

    _compressVideo();
  }

  Future<void> _compressVideo() async {
    if (_selectedVideoFile == null) return;

    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return VideoCompressionDialog(
            originalSize: _formatVideoSize(_selectedVideoFile!.lengthSync()),
            onCancel: () {
              _videoCompressionService.cancelCompression();
              if (mounted) {
                setState(() {
                  _selectedVideoFile = null;
                  hasVideo = false;
                  _compressedVideoFile = null;
                });
              }
            },
          );
        },
      );
    }

    try {
      final result = await _videoCompressionService.compressVideo(
        _selectedVideoFile!,
        quality: CompressionQuality.medium,
        onProgress: (progress) {
          if (mounted) {
            setState(() {});
          }
        },
      );

      if (result != null && mounted) {
        setState(() {
          _compressedVideoFile = result.compressedFile;
        });

        Navigator.pop(context);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '✅ تم ضغط الفيديو بنجاح\n'
              'من ${result.originalSizeString} إلى ${result.compressedSizeString}\n'
              'تقليل ${result.compressionRatio.toStringAsFixed(1)}%',
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );

        _logger.info(
          '✅ Video compressed: ${result.originalSizeString} → ${result.compressedSizeString}',
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('⚠️ فشل ضغط الفيديو، سيتم استخدام الملف الأصلي'),
            backgroundColor: Colors.orange,
          ),
        );

        _logger.warning('⚠️ Video compression failed: $e, using original file');
      }
    }
  }

  Future<void> _uploadVideo(String poemId) async {
    if (_selectedVideoFile == null) return;

    try {
      final videoFileToUpload = _compressedVideoFile ?? _selectedVideoFile;
      final isCompressed = _compressedVideoFile != null;

      _logger.info(
        '📹 Starting video upload (${isCompressed ? 'compressed' : 'original'})',
      );

      final videoUrl = await _videoService.uploadVideo(
        videoFileToUpload!,
        poemId,
        onProgress: (progress) {
          if (mounted) {
            setState(() {
              _videoUploadProgress = progress;
            });
          }
        },
      );

      if (mounted) {
        setState(() {
          _uploadedVideoUrl = videoUrl;
        });
      }

      _logger.info('✅ Video uploaded: $videoUrl');
    } catch (e) {
      _logger.error('❌ Error uploading video', e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('فشل رفع الفيديو: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _publishPoem() async {
    if (_titleController.text.trim().isEmpty ||
        _contentController.text.trim().isEmpty) {
      _showErrorDialog('الرجاء إدخال عنوان القصيدة والمحتوى');
      return;
    }

    final authProvider = context.read<AuthProvider>();
    if (authProvider.currentUser == null) {
      _showErrorDialog('يجب تسجيل الدخول أولاً');
      return;
    }

    setState(() => _isPublishing = true);

    _showPublishingDialog();

    try {
      final poemId = const Uuid().v4();

      PoemType poemType = PoemType.classical;
      if (selectedType.contains('حر')) {
        poemType = PoemType.free;
      } else if (selectedType.contains('نثري')) {
        poemType = PoemType.prose;
      }

      final tags = _tagsController.text
          .split(',')
          .map((tag) => tag.trim())
          .where((tag) => tag.isNotEmpty)
          .toList();

      String? videoUrl;
      if (hasVideo && _selectedVideoFile != null) {
        await _uploadVideo(poemId);
        videoUrl = _uploadedVideoUrl;
      }

      String? audioUrl;
      if (hasAudio && _recordedAudio != null) {
        await _uploadAudio(poemId);
        audioUrl = _uploadedAudioUrl;
      }

      final poem = PoemModel(
        id: poemId,
        poetId: authProvider.currentUser!.id,
        poetName: authProvider.currentUser!.name,
        poetImage: authProvider.currentUser!.avatar,
        title: _titleController.text.trim(),
        content: _contentController.text.trim(),
        poemType: poemType,
        tags: tags.isEmpty ? [selectedType] : tags,
        createdAt: DateTime.now(),
        likesCount: 0,
        commentsCount: 0,
        sharesCount: 0,
        viewsCount: 0,
        audioUrl: audioUrl,
        backgroundMusic: hasMusic ? 'music_placeholder_url' : null,
        videoUrl: videoUrl,
      );

      // Local-First: صف فوري في SQLite + طابور رفع تلقائي
      await ServiceLocator.instance.poemsRepository.createPoem(poem);

      // وسائط لم تُرفع (أوفلاين أو فشل مؤقت) → رفع مؤجل تلقائي:
      // المسار يُحفظ في SQLite (poem_media) ويرفع عند عودة الاتصال،
      // ثم يُحدَّث صف القصيدة ويُرفع تحديثه عبر طابور المزامنة.
      if (hasVideo &&
          _selectedVideoFile != null &&
          (videoUrl == null || videoUrl.isEmpty)) {
        await ServiceLocator.instance.mediaUploadManager.enqueue(
          poemId: poemId,
          localPath: _selectedVideoFile!.path,
          mediaType: 'video',
          fileSize: _selectedVideoFile!.lengthSync(),
        );
      }
      if (hasAudio &&
          _recordedAudio != null &&
          (audioUrl == null || audioUrl.isEmpty)) {
        await ServiceLocator.instance.mediaUploadManager.enqueue(
          poemId: poemId,
          localPath: _recordedAudio!.filePath,
          mediaType: 'audio',
        );
      }

      if (mounted) {
        Navigator.pop(context);
        setState(() => _isPublishing = false);

        _showSuccessDialog();

        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) Navigator.pop(context);
        });
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        setState(() => _isPublishing = false);
        _showErrorDialog('فشل نشر القصيدة: $e');
      }
      _logger.error('❌ Error publishing poem', e);
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('خطأ'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }

  void _showPublishingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 60,
                height: 60,
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.primaryGold,
                  ),
                  strokeWidth: 4,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'جاري نشر قصيدتك...',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Builder(
                builder: (ctx) => Text(
                  'يرجى الانتظار',
                  style: TextStyle(
                    fontSize: 14,
                    color: ctx.secondaryText,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.goldGradient,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 40,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                '✅ تم نشر القصيدة بنجاح!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Builder(
                builder: (ctx) => Text(
                  'قصيدتك متاحة الآن للجميع',
                  style: TextStyle(
                    fontSize: 14,
                    color: ctx.secondaryText,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                '🎉',
                style: TextStyle(fontSize: 32),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: CustomScrollView(
          slivers: [
            // AppBar مع تدرج ذهبي
            SliverAppBar(
              expandedHeight: 120,
              pinned: true,
              backgroundColor: AppColors.primary,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: AppColors.goldGradient,
                  ),
                  child: Center(
                    child: FadeInDown(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 40),
                          Icon(
                            Icons.edit_note_rounded,
                            size: 48,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'نشر قصيدة جديدة',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // OfflineIndicator
            SliverToBoxAdapter(
              child: OfflineIndicator(
                padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
              ),
            ),

            // محتوى النموذج
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // عنوان القصيدة
                    FadeInUp(
                      delay: const Duration(milliseconds: 100),
                      child: _buildSectionTitle('عنوان القصيدة', Icons.title),
                    ),
                    const SizedBox(height: 12),
                    FadeInUp(
                      delay: const Duration(milliseconds: 200),
                      child: _buildTextField(
                        controller: _titleController,
                        hint: 'أدخل عنواناً مميزاً لقصيدتك...',
                        maxLines: 1,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // نوع القصيدة
                    FadeInUp(
                      delay: const Duration(milliseconds: 300),
                      child: _buildSectionTitle(
                          'نوع القصيدة', Icons.category_outlined),
                    ),
                    const SizedBox(height: 12),
                    FadeInUp(
                      delay: const Duration(milliseconds: 400),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: AppColors.primary
                                  .withValues(alpha: isDark ? 0.2 : 0.3)),
                          boxShadow: [AppColors.cardShadow],
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectedType,
                            isExpanded: true,
                            icon: Icon(Icons.arrow_drop_down,
                                color: AppColors.primary),
                            style: TextStyle(
                              fontSize: 16,
                              color: context.primaryText,
                              fontWeight: FontWeight.w500,
                            ),
                            items: poemTypes.map((String type) {
                              return DropdownMenuItem<String>(
                                value: type,
                                child: Text(type),
                              );
                            }).toList(),
                            onChanged: (String? newValue) {
                              if (newValue != null) {
                                setState(() {
                                  selectedType = newValue;
                                });
                              }
                            },
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // محتوى القصيدة
                    FadeInUp(
                      delay: const Duration(milliseconds: 500),
                      child: _buildSectionTitle(
                          'نص القصيدة', Icons.article_outlined),
                    ),
                    const SizedBox(height: 12),
                    FadeInUp(
                      delay: const Duration(milliseconds: 600),
                      child: _buildTextField(
                        controller: _contentController,
                        hint:
                            'اكتب قصيدتك هنا...\n\nيمكنك استخدام الأسطر المتعددة',
                        maxLines: 15,
                        fontFamily: 'Amiri',
                      ),
                    ),

                    const SizedBox(height: 24),

                    // التسجيل الصوتي
                    FadeInUp(
                      delay: const Duration(milliseconds: 700),
                      child: _buildSectionTitle(
                          'التسجيل الصوتي (اختياري)', Icons.mic),
                    ),
                    const SizedBox(height: 12),
                    FadeInUp(
                      delay: const Duration(milliseconds: 800),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: hasAudio
                                ? Colors.purple
                                : AppColors.primary
                                    .withValues(alpha: isDark ? 0.2 : 0.3),
                            width: 2,
                          ),
                          boxShadow: [AppColors.cardShadow],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.mic,
                                    color: hasAudio
                                        ? Colors.purple
                                        : context.secondaryText,
                                    size: 24,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'التسجيل الصوتي',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: context.primaryText,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'سجل نفسك وأنت تتلو القصيدة',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: context.secondaryText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              if (hasRecordedAudio &&
                                  _recordedAudio != null) ...[
                                const SizedBox(height: 16),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.purple.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                        color: Colors.purple
                                            .withValues(alpha: 0.3)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            _uploadedAudioUrl != null
                                                ? Icons.check_circle
                                                : Icons.mic_none,
                                            color: _uploadedAudioUrl != null
                                                ? Colors.green
                                                : Colors.purple,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  _uploadedAudioUrl != null
                                                      ? 'تم رفع الملف الصوتي'
                                                      : 'تم التسجيل بنجاح',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                    color: _uploadedAudioUrl !=
                                                            null
                                                        ? Colors.green
                                                        : Colors.purple,
                                                  ),
                                                ),
                                                Text(
                                                  _recordedAudio!.readableSize,
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.purple
                                                        .withValues(alpha: 0.7),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          if (_uploadedAudioUrl == null)
                                            IconButton(
                                              onPressed: () {
                                                setState(() {
                                                  _recordedAudio = null;
                                                  hasRecordedAudio = false;
                                                  hasAudio = false;
                                                  _audioUploadProgress = 0.0;
                                                });
                                              },
                                              icon: const Icon(Icons.close,
                                                  size: 20),
                                              constraints:
                                                  const BoxConstraints(),
                                              padding: EdgeInsets.zero,
                                            ),
                                        ],
                                      ),
                                      if (_audioUploadProgress > 0 &&
                                          _audioUploadProgress < 1)
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(top: 8),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              LinearProgressIndicator(
                                                value: _audioUploadProgress,
                                                backgroundColor: Colors.purple
                                                    .withValues(alpha: 0.2),
                                                valueColor:
                                                    const AlwaysStoppedAnimation<
                                                        Color>(Colors.purple),
                                              ),
                                              const SizedBox(height: 4),
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    'جاري الرفع...',
                                                    style: const TextStyle(
                                                        fontSize: 12),
                                                  ),
                                                  Text(
                                                    '${(_audioUploadProgress * 100).toStringAsFixed(0)}%',
                                                    style: const TextStyle(
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      if (_audioUploadProgress == 1.0)
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(top: 8),
                                          child: Row(
                                            children: [
                                              Icon(Icons.check_circle,
                                                  color: Colors.green,
                                                  size: 16),
                                              const SizedBox(width: 8),
                                              Text(
                                                'تم رفع الملف الصوتي بنجاح',
                                                style: const TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.green),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ] else
                                Padding(
                                  padding: const EdgeInsets.only(top: 16),
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
                                      onPressed: isRecording
                                          ? _toggleRecording
                                          : _toggleRecording,
                                      icon: Icon(isRecording
                                          ? Icons.stop_circle
                                          : Icons.mic),
                                      label: Text(
                                        isRecording
                                            ? 'إيقاف التسجيل'
                                            : 'ابدأ التسجيل',
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: isRecording
                                            ? Colors.red
                                            : Colors.purple,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 12),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // إضافة موسيقى خلفية
                    FadeInUp(
                      delay: const Duration(milliseconds: 900),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: hasMusic
                                ? Colors.purple
                                : AppColors.primary
                                    .withValues(alpha: isDark ? 0.2 : 0.3),
                            width: 2,
                          ),
                          boxShadow: [AppColors.cardShadow],
                        ),
                        child: CheckboxListTile(
                          value: hasMusic,
                          onChanged: (value) {
                            setState(() {
                              hasMusic = value ?? false;
                            });
                          },
                          title: Text(
                            'إضافة موسيقى خلفية',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: context.primaryText,
                            ),
                          ),
                          subtitle: Text(
                            'اختر موسيقى مناسبة لقصيدتك',
                            style: TextStyle(
                              color: context.secondaryText,
                            ),
                          ),
                          secondary: Icon(
                            Icons.music_note,
                            color: hasMusic
                                ? Colors.purple
                                : context.secondaryText,
                          ),
                          activeColor: Colors.purple,
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // إضافة فيديو
                    FadeInUp(
                      delay: const Duration(milliseconds: 950),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: hasVideo
                                ? Colors.cyan
                                : AppColors.primary
                                    .withValues(alpha: isDark ? 0.2 : 0.3),
                            width: 2,
                          ),
                          boxShadow: [AppColors.cardShadow],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.videocam,
                                    color: hasVideo
                                        ? Colors.cyan
                                        : context.secondaryText,
                                    size: 24,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'إضافة فيديو (اختياري)',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: context.primaryText,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'أضف فيديو يعرض أداؤك للقصيدة',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: context.secondaryText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              if (hasVideo && _selectedVideoFile != null) ...[
                                const SizedBox(height: 16),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.cyan.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                        color:
                                            Colors.cyan.withValues(alpha: 0.3)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            _uploadedVideoUrl != null
                                                ? Icons.check_circle
                                                : Icons.video_file,
                                            color: _uploadedVideoUrl != null
                                                ? Colors.green
                                                : Colors.cyan,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  _uploadedVideoUrl != null
                                                      ? 'تم رفع الفيديو'
                                                      : 'تم اختيار الفيديو',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                    color: _uploadedVideoUrl !=
                                                            null
                                                        ? Colors.green
                                                        : Colors.cyan,
                                                  ),
                                                ),
                                                FutureBuilder<int>(
                                                  future: Future.value(
                                                      _selectedVideoFile
                                                              ?.lengthSync() ??
                                                          0),
                                                  builder: (context, snapshot) {
                                                    if (snapshot.hasData &&
                                                        snapshot.data != null) {
                                                      return Text(
                                                        _formatVideoSize(
                                                            snapshot.data!),
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          color: Colors.cyan
                                                              .withValues(
                                                                  alpha: 0.7),
                                                        ),
                                                      );
                                                    }
                                                    return const SizedBox
                                                        .shrink();
                                                  },
                                                ),
                                              ],
                                            ),
                                          ),
                                          if (_uploadedVideoUrl == null)
                                            IconButton(
                                              onPressed: () {
                                                setState(() {
                                                  _selectedVideoFile = null;
                                                  hasVideo = false;
                                                  _uploadedVideoUrl = null;
                                                  _videoUploadProgress = 0.0;
                                                });
                                              },
                                              icon: const Icon(Icons.close,
                                                  size: 20),
                                              constraints:
                                                  const BoxConstraints(),
                                              padding: EdgeInsets.zero,
                                            ),
                                        ],
                                      ),
                                      if (_videoUploadProgress > 0 &&
                                          _videoUploadProgress < 1)
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(top: 8),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              LinearProgressIndicator(
                                                value: _videoUploadProgress,
                                                backgroundColor: Colors.cyan
                                                    .withValues(alpha: 0.2),
                                                valueColor:
                                                    const AlwaysStoppedAnimation<
                                                        Color>(Colors.cyan),
                                              ),
                                              const SizedBox(height: 4),
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    'جاري الرفع...',
                                                    style: const TextStyle(
                                                        fontSize: 12),
                                                  ),
                                                  Text(
                                                    '${(_videoUploadProgress * 100).toStringAsFixed(0)}%',
                                                    style: const TextStyle(
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      if (_videoUploadProgress == 1.0)
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(top: 8),
                                          child: Row(
                                            children: [
                                              Icon(Icons.check_circle,
                                                  color: Colors.green,
                                                  size: 16),
                                              const SizedBox(width: 8),
                                              Text(
                                                'تم رفع الفيديو بنجاح',
                                                style: const TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.green),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ] else
                                Padding(
                                  padding: const EdgeInsets.only(top: 16),
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
                                      onPressed: _pickVideo,
                                      icon: const Icon(Icons.video_library),
                                      label: const Text('اختر فيديو'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.cyan,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 12),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // الوسوم
                    FadeInUp(
                      delay: const Duration(milliseconds: 1000),
                      child: _buildSectionTitle('الوسوم (اختياري)', Icons.tag),
                    ),
                    const SizedBox(height: 12),
                    FadeInUp(
                      delay: const Duration(milliseconds: 1100),
                      child: _buildTextField(
                        controller: _tagsController,
                        hint: 'مثال: حب، غزل، رومانسية (افصل بفاصلة)',
                        maxLines: 2,
                      ),
                    ),

                    const SizedBox(height: 32),

                    // زر النشر
                    FadeInUp(
                      delay: const Duration(milliseconds: 1200),
                      child: SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _isPublishing ? null : _publishPoem,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            disabledBackgroundColor: Colors.grey.shade300,
                          ),
                          child: Ink(
                            decoration: BoxDecoration(
                              gradient:
                                  _isPublishing ? null : AppColors.goldGradient,
                              color:
                                  _isPublishing ? Colors.grey.shade300 : null,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [AppColors.goldShadow],
                            ),
                            child: Container(
                              alignment: Alignment.center,
                              child: _isPublishing
                                  ? Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                              AppColors.primaryGold,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 12),
                                        Text(
                                          'جاري النشر...',
                                          style: TextStyle(
                                            color: Colors.grey.shade700,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    )
                                  : const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.publish,
                                            color: Colors.white, size: 24),
                                        SizedBox(width: 12),
                                        Text(
                                          'نشر القصيدة',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: AppColors.goldGradient,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.95)
                        : AppColors.textDark,
                  ) ??
              TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark
                    ? Colors.white.withValues(alpha: 0.95)
                    : AppColors.textDark,
              ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required int maxLines,
    String? fontFamily,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [AppColors.cardShadow],
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: TextStyle(
          fontSize: 16,
          height: 1.8,
          fontFamily: fontFamily,
          color: isDark
              ? Colors.white.withValues(alpha: 0.95)
              : AppColors.textDark,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            color: isDark ? Colors.grey[400] : Colors.grey[500],
            fontSize: 16,
          ),
          filled: true,
          fillColor:
              isDark ? Colors.black.withValues(alpha: 0.1) : Colors.transparent,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
                color: AppColors.primary.withValues(alpha: isDark ? 0.2 : 0.3)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
                color: AppColors.primary.withValues(alpha: isDark ? 0.2 : 0.3)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppColors.primary, width: 2),
          ),
          contentPadding: const EdgeInsets.all(16),
        ),
      ),
    );
  }
}
