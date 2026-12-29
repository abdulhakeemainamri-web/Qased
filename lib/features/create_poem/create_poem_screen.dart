import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_semantic_colors.dart';
import '../../core/data/di/service_locator.dart';
import '../../core/data/datasources/local/drafts_local_data_source.dart';
import '../../core/services/media_limits.dart';
import '../../core/services/media_storage_service.dart';
import '../../core/services/storage_upload_service.dart';
import '../../core/services/video_selection_service.dart';
import '../../core/services/audio_recording_service.dart';
import '../../core/services/video_compression_service.dart';
import '../../core/services/image_thumbnail_service.dart';
import '../../core/models/poem_model.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/widgets/theme_extensions.dart';
import '../../core/widgets/offline_indicator.dart';
import '../../core/services/logger_service.dart';
import 'widgets/video_source_dialog.dart';
import 'video_pre_publish_screen.dart';
import '../../core/widgets/post_media_gallery.dart';
import '../../core/widgets/video_player_widget.dart';
import '../../core/widgets/audio_player_widget.dart';
import '../../core/widgets/user_avatar.dart';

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

  late AudioRecordingService _audioRecordingService;
  late VideoSelectionService _videoSelectionService;
  late VideoCompressionService _videoCompressionService;
  final LoggerService _logger = LoggerService();

  File? _compressedVideoFile;
  /// غلاف مختار في المحرر (إطار/صورة مخصصة) — يُرفع مع النشر
  String? _videoCoverPath;

  /// أبعاد/نسبة فيديو المحرر (من VideoEditResult) — تُكتب مرة عند النشر
  /// في جدول poem_media_meta؛ لا تُسلسل.
  int? _videoWidth;
  int? _videoHeight;
  double? _videoAspectRatio;
  int? _videoDurationMs;
  int? _videoFileSizeBytes;

  /// صور منتقاة محلياً (تُرفع عند النشر بترتيب الاختيار)
  final List<File> _imageFiles = [];

  /// تقدّم النشر الحقيقي ومرحلته (لحوار النشر)
  final ValueNotifier<String> _publishStage =
      ValueNotifier<String>('جاري نشر قصيدتك…');
  final ValueNotifier<double> _publishProgress = ValueNotifier<double>(0);
  CancelToken? _publishCancelToken;

  static const String _draftId = 'create_poem_draft';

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
    WidgetsBinding.instance.addPostFrameCallback((_) => _restoreDraft());
    _audioRecordingService = AudioRecordingService();
    // بلوغ 30 دقيقة ⇒ إيقاف تلقائي + حفظ + إشعار بدل تسجيل لا نهائي صامت
    _audioRecordingService.onAutoStopped = (recording) {
      if (!mounted) return;
      setState(() {
        _recordedAudio = recording;
        hasRecordedAudio = true;
        hasAudio = true;
        isRecording = false;
        _uploadedAudioUrl = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'بلغتَ الحد الأقصى للتسجيل (30 دقيقة) — أُوقف التسجيل وحُفظ تلقائيًا'),
        ),
      );
    };
    _videoSelectionService = VideoSelectionService();
    _videoCompressionService = VideoCompressionService();
  }

  @override
  void dispose() {
    _publishStage.dispose();
    _publishProgress.dispose();
    _titleController.dispose();
    _contentController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  /// نسخة دائمة من ملف قبل تسجيل رفع مؤجل — مسار المنتقي قد يُمسح
  /// من الكاش قبل الإقلاع التالي فتفشل كل إعادات المحاولة بصمت.
  Future<File> _durableCopy(File file, String poemId, String kind) async {
    try {
      return await MediaStorageService.instance
          .importFile(file, kind: kind, poemId: poemId);
    } catch (e) {
      _logger.info('⚠️ durable copy failed ($kind): $e — using original path');
      return file;
    }
  }

  /// صورة مصغرة دائمة للفيديو (نفس الملف المحلي بعد نسخة durable) —
  /// يُرجع المسار أو null عند الفشل دون مقاطعة النشر.
  Future<String?> _prepareVideoThumbnail(String videoPath, String poemId,
      {String? preferred}) async {
    try {
      // غلاف مختار في المحرر — أولوية على التوليد التلقائي
      if (preferred != null && preferred.isNotEmpty) {
        final src = File(preferred);
        if (await src.exists()) {
          final ext = MediaLimits.extensionOf(preferred);
          final durable = await MediaStorageService.instance.importFile(
            src,
            kind: 'thumbnail',
            poemId: poemId,
            fileName: '${poemId}_cover.${ext.isEmpty ? 'jpg' : ext}',
          );
          return durable.path;
        }
      }
      final thumb =
          await _videoCompressionService.generateThumbnail(File(videoPath));
      if (thumb == null) return null;
      // تقليص الإطار المولّد تلقائيًا (قد يكون بدقة الفيديو الكاملة)
      // قبل الحفظ الدائم والرفع — وفرة حجم وذاكرة بلا فقد جودة ظاهر.
      final downscaled = await ImageThumbnailService.instance
          .downscaleToMaxEdgeDurable(thumb, maxEdge: 720, quality: 82, poemId: poemId);
      if (downscaled != null) return downscaled.path;
      final durable = await MediaStorageService.instance
          .importFile(thumb, kind: 'thumbnail', poemId: poemId);
      return durable.path;
    } catch (_) {
      return null;
    }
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

  // ── الصور ──────────────────────────────────────────────────────────

  Future<void> _pickImages() async {
    final remaining = MediaLimits.imageMaxCount - _imageFiles.length;
    if (remaining <= 0) {
      _showErrorDialog(
          'الحد الأقصى ${MediaLimits.imageMaxCount} صور للمنشور الواحد');
      return;
    }
    try {
      final picked = await ImagePicker().pickMultiImage(
        maxWidth: 2048,
        imageQuality: 82,
        limit: remaining,
      );
      for (final xFile in picked) {
        final file = File(xFile.path);
        final validation = await MediaLimits.validateImage(file);
        if (!validation.isValid) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(validation.errors.join('\n'))),
            );
          }
          continue;
        }
        // نسخة دائمة فوراً: مسار المنتقي المؤقت قد يُمسح بإغلاق التطبيق
        // قبل الرفع — المسودة والرفع المؤجل يستخدمان الدائم فقط.
        final durable = await MediaStorageService.instance
            .importFile(file, kind: 'image');
        if (mounted) setState(() => _imageFiles.add(durable));
      }
    } catch (e) {
      _logger.error('❌ Error picking images', e);
      if (mounted) _showErrorDialog('خطأ في اختيار الصور: $e');
    }
  }

  void _removeImageAt(int index) {
    setState(() => _imageFiles.removeAt(index));
  }

  void _moveImage(int index, int delta) {
    final target = index + delta;
    if (target < 0 || target >= _imageFiles.length) return;
    setState(() {
      final file = _imageFiles.removeAt(index);
      _imageFiles.insert(target, file);
    });
  }

  // ── المسودة ─────────────────────────────────────────────────────────

  Future<DraftModel?> _currentDraft() async {
    try {
      final drafts =
          await ServiceLocator.instance.miscRepository.watchDrafts().first;
      for (final d in drafts) {
        if (d.id == _draftId) return d;
      }
    } catch (_) {}
    return null;
  }

  Future<void> _saveDraft() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) {
      _showErrorDialog('يجب تسجيل الدخول أولاً لحفظ المسودة');
      return;
    }
    try {
      final existing = await _currentDraft();
      final now = DateTime.now();
      final draft = DraftModel(
        id: _draftId,
        userId: user.id,
        title: _titleController.text.trim(),
        content: _contentController.text.trim(),
        poemType: selectedType,
        mediaPath: jsonEncode({
          'v': 1,
          'video': _selectedVideoFile?.path,
          'audio': _recordedAudio?.filePath,
          'images': _imageFiles.map((f) => f.path).toList(),
          'tags': _tagsController.text,
        }),
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
      );
      await ServiceLocator.instance.miscRepository.saveDraft(draft);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حفظ المسودة على جهازك')),
        );
      }
    } catch (e) {
      if (mounted) _showErrorDialog('فشل حفظ المسودة: $e');
    }
  }

  Future<void> _restoreDraft() async {
    final draft = await _currentDraft();
    if (draft == null || !mounted) return;
    if (_titleController.text.isNotEmpty ||
        _contentController.text.isNotEmpty) {
      return;
    }

    String? videoPath;
    String? audioPath;
    var imagePaths = <String>[];
    try {
      final decoded = jsonDecode(draft.mediaPath ?? '');
      if (decoded is Map<String, dynamic>) {
        videoPath = decoded['video'] as String?;
        audioPath = decoded['audio'] as String?;
        final imgs = decoded['images'];
        if (imgs is List) {
          imagePaths = imgs.whereType<String>().toList();
        }
        final tags = decoded['tags'] as String?;
        if (tags != null && tags.isNotEmpty) {
          _tagsController.text = tags;
        }
      } else if (draft.mediaPath != null) {
        // توافق: مسار نصي قديم = ملف وسائط وحيد
        videoPath = draft.mediaPath;
      }
    } catch (_) {
      videoPath = draft.mediaPath;
    }

    _titleController.text = draft.title;
    _contentController.text = draft.content;
    if (poemTypes.contains(draft.poemType)) {
      selectedType = draft.poemType;
    }

    var restoredAnyMedia = false;
    if (videoPath != null && await File(videoPath).exists()) {
      _selectedVideoFile = File(videoPath);
      hasVideo = true;
      restoredAnyMedia = true;
    }
    if (audioPath != null && await File(audioPath).exists()) {
      _recordedAudio = AudioRecording(
        id: 'restored_audio',
        filePath: audioPath,
        duration: Duration.zero,
        createdAt: DateTime.now(),
        fileName: audioPath.split('/').last,
      );
      hasRecordedAudio = true;
      hasAudio = true;
      restoredAnyMedia = true;
    }
    for (final path in imagePaths) {
      if (await File(path).exists()) {
        _imageFiles.add(File(path));
        restoredAnyMedia = true;
      }
    }

    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(restoredAnyMedia
            ? 'تمت استعادة مسودتك مع وسائطها'
            : 'تمت استعادة مسودة سابقة'),
        action: SnackBarAction(
          label: 'مسح المسودة',
          onPressed: () async {
            await ServiceLocator.instance.miscRepository
                .deleteDraft(_draftId);
            if (!mounted) return;
            setState(() {
              _titleController.clear();
              _contentController.clear();
              _tagsController.clear();
              _selectedVideoFile = null;
              _compressedVideoFile = null;
              _videoCoverPath = null;
              _videoWidth = null;
              _videoHeight = null;
              _videoAspectRatio = null;
              _videoDurationMs = null;
              _videoFileSizeBytes = null;
              hasVideo = false;
              _recordedAudio = null;
              hasRecordedAudio = false;
              hasAudio = false;
              _imageFiles.clear();
            });
          },
        ),
      ),
    );
  }

  // ── معاينة ──────────────────────────────────────────────────────────

  /// تحليل مرفقات المعاينة مسبقًا — يمنع ظهور منشور محطّم (ملف محذوف
  /// من القرص بعد اختياره) ويعطي للمستخدم سببًا واضحًا بدل شاشة فارغة.
  List<String> _existingImagePaths() {
    final paths = <String>[];
    for (final f in _imageFiles) {
      try {
        if (f.existsSync()) paths.add(f.path);
      } catch (_) {}
    }
    return paths;
  }

  int? _safeFileSize(File f) {
    try {
      return f.lengthSync();
    } catch (_) {
      return null;
    }
  }

  String _formatDurationMs(int ms) {
    if (ms <= 0) return '';
    final total = ms ~/ 1000;
    final h = total ~/ 3600;
    final m = (total % 3600) ~/ 60;
    final s = total % 60;
    final ss = s.toString().padLeft(2, '0');
    if (h > 0) return '$h:${m.toString().padLeft(2, '0')}:$ss';
    return '$m:$ss';
  }

  /// معاينة حقيقية في ورقة سفلية شبه كاملة: المنشور كما سيظهر فعلًا في
  /// الخلاصة — نفس المكوّنات (معرض الصور التكيفي، مشغّل الفيديو الحقيقي
  /// بنسبته الحقيقية وغلافه، مشغّل التسجيل الصوتي) مع زر «نشر» مرتبط
  /// بالحفظ الفعلي، وتحذير الحقول الناقصة قبل أي إرسال.
  void _showPreview() {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    final tags = _tagsController.text
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();
    final existingImages = _existingImagePaths();
    final missingImages = _imageFiles.length - existingImages.length;
    final missingRequired = <String>[
      if (title.isEmpty) 'العنوان',
      if (content.isEmpty) 'نص القصيدة',
    ];
    final videoFileMissing = hasVideo &&
        (_selectedVideoFile == null || !_selectedVideoFile!.existsSync());

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final semantic = ctx.semanticColors;
        final theme = Theme.of(ctx);
        final user = context.read<AuthProvider>().currentUser;
        final authorName = (user?.name ?? '').trim().isEmpty
            ? 'أنت'
            : user!.name.trim();
        final avatarUrl = user?.getValidAvatarUrl();
        final videoFile = _selectedVideoFile;
        final videoSize =
            videoFile != null ? _safeFileSize(videoFile) : null;
        final videoDuration = _formatDurationMs(_videoDurationMs ?? 0);

        Widget metaChip(IconData icon, String label) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: semantic.inputFill,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 13, color: semantic.iconSecondary),
                  const SizedBox(width: 4),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      color: semantic.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );

        return FractionallySizedBox(
          heightFactor: 0.93,
          child: Container(
            decoration: BoxDecoration(
              color: semantic.scaffoldBackground,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              children: [
                // المقبض + العنوان
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Column(
                    children: [
                      Container(
                        width: 44,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: semantic.borderSubtle,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      Row(
                        children: [
                          Icon(Icons.auto_awesome_motion_rounded,
                              size: 20, color: semantic.brandText),
                          const SizedBox(width: 8),
                          Text(
                            'معاينة المنشور',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontFamily: 'Cairo',
                              fontWeight: FontWeight.w800,
                              color: semantic.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'كما ستظهر في الخلاصة',
                            style: TextStyle(
                              fontSize: 11,
                              color: semantic.textTertiary,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            tooltip: 'إغلاق',
                            onPressed: () => Navigator.pop(ctx),
                            icon: Icon(Icons.close_rounded,
                                color: semantic.iconSecondary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: semantic.borderSubtle),
                // تحذير الحقول الناقصة / الملفات المفقودة — قبل أي نشر
                if (missingRequired.isNotEmpty || videoFileMissing ||
                    missingImages > 0)
                  Container(
                    width: double.infinity,
                    color: semantic.warningContainer,
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.warning_amber_rounded,
                            size: 19, color: semantic.onWarningContainer),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            [
                              if (missingRequired.isNotEmpty)
                                'أكمل قبل النشر: ${missingRequired.join('، ')}.',
                              if (videoFileMissing)
                                'ملف الفيديو المختار لم يعد موجودًا — أعد اختياره.',
                              if (missingImages > 0)
                                'تعذرت قراءة $missingImages صورة (محذوفة من الجهاز؟) — أعد إرفاقها.',
                            ].join('\n'),
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.6,
                              fontWeight: FontWeight.w600,
                              color: semantic.onWarningContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                // المنشور كما سيظهر فعلًا
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: semantic.cardSurface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: semantic.borderSubtle),
                        boxShadow: [context.cardShadow],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // رأس الكاتب — كما في بطاقة الخلاصة
                          Row(
                            children: [
                              UserAvatar(
                                radius: 22,
                                imageRef: avatarUrl,
                                name: authorName,
                                userId: user?.id,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      authorName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: semantic.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'الآن • $selectedType',
                                      maxLines: 1,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: semantic.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          // العنوان
                          if (title.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Text(
                              title,
                              style: TextStyle(
                                fontFamily: 'Amiri',
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                height: 1.6,
                                color: semantic.brandText,
                              ),
                            ),
                          ],
                          // النص
                          const SizedBox(height: 8),
                          Text(
                            content.isEmpty ? '(نص القصيدة فارغ)' : content,
                            style: TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: 16.5,
                              height: 2.0,
                              color: content.isEmpty
                                  ? semantic.textTertiary
                                  : semantic.textPrimary,
                              fontStyle: content.isEmpty
                                  ? FontStyle.italic
                                  : FontStyle.normal,
                            ),
                          ),
                          // الصور — نفس مكوّن الخلاصة بنسبه الحقيقية
                          if (existingImages.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            PostMediaGallery(images: existingImages),
                          ],
                          // الفيديو — مشغّل حقيقي بالنسبة الحقيقية والغلاف
                          if (hasVideo && !videoFileMissing &&
                              videoFile != null) ...[
                            const SizedBox(height: 12),
                            VideoPlayerWidget(
                              videoUrl: videoFile.path,
                              videoThumbnail: _videoCoverPath,
                              aspectRatio: _videoAspectRatio,
                              maxHeight: 400,
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                if (videoDuration.isNotEmpty)
                                  metaChip(Icons.schedule_rounded,
                                      'المدة $videoDuration'),
                                if (videoSize != null) ...[
                                  const SizedBox(width: 8),
                                  metaChip(Icons.sd_storage_rounded,
                                      _formatVideoSize(videoSize)),
                                ],
                                const SizedBox(width: 8),
                                metaChip(Icons.compress_rounded,
                                    'مُقصوص/مُحسّن للنشر'),
                              ],
                            ),
                          ] else if (videoFileMissing) ...[
                            const SizedBox(height: 12),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: semantic.inputFill,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                    color: semantic.borderSubtle),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.videocam_off_rounded,
                                      color: semantic.iconSecondary),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'لا يمكن تشغيل المعاينة — ملف الفيديو غير موجود.',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: semantic.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          // الصوت — مشغّل التسجيل الفعلي
                          if (_recordedAudio != null) ...[
                            const SizedBox(height: 12),
                            AudioPlayerWidget(
                              audioUrl: _recordedAudio!.filePath,
                              title: 'تسجيلك الصوتي',
                            ),
                          ],
                          // الوسوم — كما ستظهر في الخلاصة
                          if (tags.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: tags
                                  .map((tag) => Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: semantic.inputFill,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          '#$tag',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            color: semantic.brandText,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ))
                                  .toList(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                // شريط الإجراءات — تعديل أو نشر (النشر يمر بقاعدة النشر نفسها)
                Divider(height: 1, color: semantic.borderSubtle),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.pop(ctx),
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            label: const Text('متابعة التعديل'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(50),
                              foregroundColor: semantic.brandText,
                              side: BorderSide(color: semantic.brandText),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: FilledButton.icon(
                            onPressed: missingRequired.isNotEmpty ||
                                    videoFileMissing
                                ? null
                                : () {
                                    Navigator.pop(ctx);
                                    _publishPoem();
                                  },
                            icon: const Icon(Icons.publish_rounded,
                                size: 18),
                            label: const Text('نشر المنشور'),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(50),
                              backgroundColor: semantic.brandText,
                              foregroundColor: semantic.brandOnGradient,
                              disabledBackgroundColor:
                                  semantic.inputFill,
                              disabledForegroundColor:
                                  semantic.textTertiary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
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
            ),
          );
        }
        return;
      }

      // نسخة دائمة قبل المحرر — مسار الكاميرا/المعرض المؤقت لا يُعتمد.
      final durable = await MediaStorageService.instance.importFile(
        result.videoFile,
        kind: 'video',
      );
      if (!mounted) return;
      final edit = await Navigator.of(context).push<VideoEditResult>(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => VideoPrePublishScreen(videoFile: durable),
        ),
      );
      if (edit == null || !mounted) return; // ألغى المحرر — لا شيء يُختار
      await _applyVideoEditResult(edit);
    } catch (e) {
      _logger.error('❌ Error picking video', e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في اختيار الفيديو: $e'),
          ),
        );
      }
    }
  }

  Future<void> _pickVideo() async {
    _showVideoSourceDialog();
  }

  /// تطبيق نتيجة محرر ما قبل النشر: الملف المعتمد (مضغوط/مقصوص أو
  /// الأصلي) يُنسخ دائمًا قبل الرفع، ويُستلم الغلاف المختار إن وجد.
  Future<void> _applyVideoEditResult(VideoEditResult edit) async {
    final working = edit.workingFile;
    final durable = working.path.contains('qased_media')
        ? working
        : await MediaStorageService.instance
            .importFile(working, kind: 'video');
    if (!mounted) return;
    setState(() {
      _selectedVideoFile = durable;
      // المخرج معتمد ومضغوط/مقصوص — تخطي خطوة ضغط لاحقة
      _compressedVideoFile = durable;
      _videoCoverPath = edit.coverPath;
      _videoWidth = edit.width;
      _videoHeight = edit.height;
      _videoAspectRatio = edit.aspectRatio;
      // بعد القص: مدة المقطع المحفوظ هي الأدق في poem_media_meta
      _videoDurationMs = edit.trimDurationMs ?? edit.durationMs;
      _videoFileSizeBytes = edit.fileSizeBytes;
      hasVideo = true;
      _uploadedVideoUrl = null;
      _videoUploadProgress = 0.0;
    });
    // تنظيف كاش الحزمة (مخرجات الضغط الوسيطة + إطارات المعاينة) بعد
    // الاستعادة الدائمة — لا يُمس مجلد qased_media ولا ملفات المستخدم.
    try {
      await _videoCompressionService.deleteAllCache();
    } catch (_) {}
    final sizeMb = (await durable.length() / (1024 * 1024)).toStringAsFixed(1);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          edit.trimmed
              ? '✅ تم تجهيز الفيديو (قص + جودة ${_qualityLabel(edit.quality)}) — $sizeMb MB'
              : '✅ تم تجهيز الفيديو (جودة ${_qualityLabel(edit.quality)}) — $sizeMb MB',
        ),
      ),
    );
  }

  String _qualityLabel(CompressionQuality q) => switch (q) {
        CompressionQuality.high => 'عالية',
        CompressionQuality.medium => 'متوازنة',
        CompressionQuality.low => 'اقتصادية',
      };

  void _publishPoem() async {
    // منع النشر المكرر حتى لو اسُتدعي برمجياً (الزر معطّل أصلاً أثناءه)
    if (_isPublishing) return;

    if (_titleController.text.trim().isEmpty ||
        _contentController.text.trim().isEmpty) {
      _showErrorDialog('الرجاء إدخال عنوان القصيدة والمحتوى');
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final user = authProvider.currentUser;
    if (user == null) {
      _showErrorDialog('يجب تسجيل الدخول أولاً');
      return;
    }

    setState(() => _isPublishing = true);
    _showPublishingDialog();

    final poemId = const Uuid().v4();
    final cancelToken = CancelToken();
    _publishCancelToken = cancelToken;
    final locator = ServiceLocator.instance;
    final storage = StorageUploadService();

    void stage(String text, double value) {
      _publishStage.value = text;
      _publishProgress.value = value.clamp(0.0, 1.0);
    }

    final failures = <String>[];
    final imageUrls = <String>[];
    final uploadedImageIndexes = <int>{};
    String? videoUrl;
    String? audioUrl;
    String? videoThumbUrl;

    try {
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

      // 1) حفظ محلي فوري (Local-First): القصيدة موجودة على الجهاز قبل
      //    أي رفع — فلا ملفات سحابية يتيمة إن فشل الحفظ لاحقاً، وإغلاق
      //    التطبيق أثناء الرفع لا يفقد المنشور.
      stage('حفظ القصيدة على جهازك…', 0.02);
      final basePoem = PoemModel(
        id: poemId,
        poetId: user.id,
        poetName: user.name,
        poetImage: user.avatar,
        title: _titleController.text.trim(),
        content: _contentController.text.trim(),
        poemType: poemType,
        tags: tags.isEmpty ? [selectedType] : tags,
        createdAt: DateTime.now(),
        likesCount: 0,
        commentsCount: 0,
        sharesCount: 0,
        viewsCount: 0,
        audioUrl: null,
        videoUrl: null,
        images: const [],
      );
      await locator.poemsRepository.createPoem(basePoem);

      // 2) الصور — رفع مباشر بتقدم حقيقي؛ الفشل يُرحَّل لمدير الرفع
      for (var i = 0; i < _imageFiles.length; i++) {
        if (cancelToken.isCancelled) {
          throw const StorageUploadCancelledException();
        }
        final file = _imageFiles[i];
        stage('رفع الصور (${i + 1}/${_imageFiles.length})…',
            0.05 + 0.5 * (i / _imageFiles.length));
        // نسخة دائمة أولًا — مسار المنتقي المؤقت قد يُمسح قبل/أثناء
        // الرفع؛ وحفظ المنشور بلا وسائط مفقودة يبدأ من ملف موجود فعلًا.
        final durableImg = await _durableCopy(file, poemId, 'image');
        if (!await durableImg.exists()) {
          failures.add('صورة');
          continue;
        }
        try {
          final url = await storage.upload(
            file: durableImg,
            folder: 'media/image/$poemId',
            stableName:
                '${poemId}_img${i}_${durableImg.path.split('/').last}',
            cancelToken: cancelToken,
            onProgress: (p) => stage(
                'رفع الصور (${i + 1}/${_imageFiles.length})…',
                0.05 + 0.5 * ((i + p) / _imageFiles.length)),
          );
          imageUrls.add(url);
          uploadedImageIndexes.add(i);
          await locator.mediaUploadManager.recordUploaded(
            poemId: poemId,
            mediaType: 'image',
            localPath: durableImg.path,
            remoteUrl: url,
            fileSize: await durableImg.length(),
          );
        } on StorageUploadCancelledException {
          rethrow;
        } catch (e) {
          failures.add('صورة');
          await locator.mediaUploadManager.enqueue(
            poemId: poemId,
            localPath: durableImg.path,
            mediaType: 'image',
            fileSize: await durableImg.length(),
          );
        }
      }

      // 3) الفيديو (المضغوط إن وُجد) + صورة مصغرة بأفضل جهد
      if (hasVideo && _selectedVideoFile != null) {
        if (cancelToken.isCancelled) {
          throw const StorageUploadCancelledException();
        }
        // مخرج الضغط في كاش الحزمة قد يُمسح — نسخة دائمة قبل الرفع/الإدراج.
        final file = await MediaStorageService.instance.importFile(
          _compressedVideoFile ?? _selectedVideoFile!,
          kind: 'video',
          poemId: poemId,
        );
        // أبعاد/نسبة الفيديو للتغذية — كتابة محلية idempotent؛ الفشل
        // لا يؤثر على الرفع ولا على النشر. ننتظرها فعليًا (قصيرة) كيلا
        // تُبنى حمولة المزامنة قبل توفر الأبعاد في poem_media_meta.
        try {
          await locator.poemsRepository.attachVideoMediaMeta(
            poemId: poemId,
            width: _videoWidth,
            height: _videoHeight,
            aspectRatio: _videoAspectRatio,
            durationMs: _videoDurationMs,
            fileSizeBytes: _videoFileSizeBytes,
          );
        } catch (_) {}
        stage('رفع الفيديو…', 0.58);
        try {
          final ext = MediaLimits.extensionOf(file.path);
          videoUrl = await storage.upload(
            file: file,
            folder: 'videos/$poemId',
            stableName: '${poemId}_video.${ext.isEmpty ? 'mp4' : ext}',
            cancelToken: cancelToken,
            onProgress: (p) => stage('رفع الفيديو…', 0.58 + 0.3 * p),
          );
          await locator.mediaUploadManager.recordUploaded(
            poemId: poemId,
            mediaType: 'video',
            localPath: file.path,
            remoteUrl: videoUrl,
            thumbnailPath: _videoCoverPath,
            fileSize: await file.length(),
          );
          String? durableThumbPath;
          try {
            durableThumbPath = await _prepareVideoThumbnail(file.path, poemId, preferred: _videoCoverPath);
            if (durableThumbPath != null && !cancelToken.isCancelled) {
              final thumbUrl = await storage.upload(
                file: File(durableThumbPath),
                folder: 'media/thumbnail/$poemId',
                // اسم فريد زمنيًا — وإلا يثبت URL فيبقى الغلاف القديم مخزنًا في كاش الشبكة
                stableName: '${poemId}_thumb_${DateTime.now().millisecondsSinceEpoch}.jpg',
                cancelToken: cancelToken,
              );
              videoThumbUrl = thumbUrl;
              // تسجيل الغلاف المرفوع — يستبدل أي غلاف سابق لنفس القصيدة
              // محليًا (صفوف + ملفات) وتبقى الاستمرارية صحيحة بلا مراجع
              // قديمة اختلطت بالفيديو الجديد.
              await locator.mediaUploadManager.recordUploaded(
                poemId: poemId,
                mediaType: 'thumbnail',
                localPath: durableThumbPath,
                remoteUrl: thumbUrl,
                fileSize: await File(durableThumbPath).length(),
              );
            }
          } catch (e) {
            // لا صمت: الغلاف يُسجَّل بانتظار الرفع حتى يلحق الفيديو
            // المرفوع — وإلا بقي الفيديو بلا غلاف سحابي بعد الاستبدال.
            _logger.info('⚠️ Cover upload failed ($e) — queued for retry');
            failures.add('الغلاف');
            try {
              // إن وُجد الغلاف الدائم الذي فشل رفعه: أعِد استخدامه؛
              // وإلا ولّد غلافًا من الفيديو نفسه.
              var coverToQueue = durableThumbPath;
              if (coverToQueue == null ||
                  !await File(coverToQueue).exists()) {
                coverToQueue = await _prepareVideoThumbnail(
                    file.path, poemId,
                    preferred: _videoCoverPath);
              }
              if (coverToQueue != null && await File(coverToQueue).exists()) {
                await locator.mediaUploadManager.enqueue(
                  poemId: poemId,
                  localPath: coverToQueue,
                  mediaType: 'thumbnail',
                );
              }
            } catch (queueError) {
              _logger.info('⚠️ Cover queue failed: $queueError');
            }
          }
        } on StorageUploadCancelledException {
          rethrow;
        } catch (e) {
          failures.add('الفيديو');
          final thumbPath = await _prepareVideoThumbnail(file.path, poemId, preferred: _videoCoverPath);
          await locator.mediaUploadManager.enqueue(
            poemId: poemId,
            localPath: file.path,
            mediaType: 'video',
            fileSize: await file.length(),
            thumbnailPath: thumbPath,
          );
        }
      }

      // 4) الصوت
      if (hasAudio && _recordedAudio != null) {
        if (cancelToken.isCancelled) {
          throw const StorageUploadCancelledException();
        }
        final file = await MediaStorageService.instance.importFile(
          File(_recordedAudio!.filePath),
          kind: 'audio',
          poemId: poemId,
        );
        stage('رفع التسجيل الصوتي…', 0.9);
        try {
          final ext = MediaLimits.extensionOf(file.path);
          audioUrl = await storage.upload(
            file: file,
            folder: 'audios/$poemId',
            stableName: '${poemId}_audio.${ext.isEmpty ? 'm4a' : ext}',
            cancelToken: cancelToken,
            onProgress: (p) =>
                stage('رفع التسجيل الصوتي…', 0.9 + 0.08 * p),
          );
          await locator.mediaUploadManager.recordUploaded(
            poemId: poemId,
            mediaType: 'audio',
            localPath: file.path,
            remoteUrl: audioUrl,
            fileSize: await file.length(),
          );
        } on StorageUploadCancelledException {
          rethrow;
        } catch (e) {
          failures.add('التسجيل الصوتي');
          await locator.mediaUploadManager.enqueue(
            poemId: poemId,
            localPath: file.path,
            mediaType: 'audio',
          );
        }
      }

      // 5) ربط الروابط المرفوعة بالقصيدة المحفوظة (تحديث مزامنة لاحق)
      stage('إنهاء…', 0.99);
      if (imageUrls.isNotEmpty || videoUrl != null || audioUrl != null) {
        await locator.poemsRepository.updatePoem(
          basePoem.copyWith(
            images: imageUrls,
            videoUrl: videoUrl,
            audioUrl: audioUrl,
            videoThumbnail: videoThumbUrl,
            videoAspectRatio: _videoAspectRatio,
            videoWidth: _videoWidth,
            videoHeight: _videoHeight,
            videoDurationMs: _videoDurationMs,
          ),
        );
      }

      try {
        await locator.miscRepository.deleteDraft(_draftId);
      } catch (_) {}

      if (mounted) {
        Navigator.pop(context);
        setState(() => _isPublishing = false);
        if (failures.isNotEmpty) {
          _showErrorDialog(
              'نُشرت القصيدة، وستُرفع (${failures.join('، ')}) تلقائياً عند توفر الاتصال');
        } else {
          _showSuccessDialog();
          Future.delayed(const Duration(seconds: 3), () {
            if (mounted) Navigator.pop(context);
          });
        }
      }
    } on StorageUploadCancelledException {
      // إلغاء المستخدم: القصيدة محفوظة محلياً أصلاً؛ جدولة ما لم يُرفع
      try {
        for (var i = 0; i < _imageFiles.length; i++) {
          if (!uploadedImageIndexes.contains(i)) {
            final durable = await _durableCopy(_imageFiles[i], poemId, 'image');
            await locator.mediaUploadManager.enqueue(
              poemId: poemId,
              localPath: durable.path,
              mediaType: 'image',
              fileSize: await durable.length(),
            );
          }
        }
        if (hasVideo && _selectedVideoFile != null && videoUrl == null) {
          final file = _compressedVideoFile ?? _selectedVideoFile!;
          final thumbPath = await _prepareVideoThumbnail(file.path, poemId, preferred: _videoCoverPath);
          await locator.mediaUploadManager.enqueue(
            poemId: poemId,
            localPath: file.path,
            mediaType: 'video',
            fileSize: await file.length(),
            thumbnailPath: thumbPath,
          );
        }
        if (hasAudio && _recordedAudio != null && audioUrl == null) {
          await locator.mediaUploadManager.enqueue(
            poemId: poemId,
            localPath: _recordedAudio!.filePath,
            mediaType: 'audio',
          );
        }
      } catch (_) {}
      if (mounted) {
        Navigator.pop(context);
        setState(() => _isPublishing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'أُلغي الرفع — قصيدتك محفوظة على جهازك وستُزامن وسائطها لاحقاً'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        setState(() => _isPublishing = false);
        _showErrorDialog('فشل نشر القصيدة: $e');
      }
      _logger.error('❌ Error publishing poem', e);
    } finally {
      _publishCancelToken = null;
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
    _publishStage.value = 'جاري نشر قصيدتك…';
    _publishProgress.value = 0;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ValueListenableBuilder<double>(
                valueListenable: _publishProgress,
                builder: (context, progress, _) {
                  return SizedBox(
                    width: 72,
                    height: 72,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: progress > 0 ? progress : null,
                          strokeWidth: 4,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            context.brandTextColor,
                          ),
                        ),
                        Text(
                          '${(progress * 100).toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: context.brandTextColor,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              ValueListenableBuilder<String>(
                valueListenable: _publishStage,
                builder: (context, stage, _) => Text(
                  stage,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: context.primaryText,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: () => _publishCancelToken?.cancel('user_cancel'),
                icon: const Icon(Icons.cancel_outlined),
                label: const Text('إلغاء الرفع'),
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
                  gradient: context.brandGradient,
                ),
                child: Icon(
                  Icons.check_rounded,
                  color: context.brandOnGradientColor,
                  size: 40,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                '✅ تم نشر القصيدة بنجاح!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: context.successColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Builder(
                builder: (ctx) => Text(
                  'يمكنك متابعتها الآن من الرئيسية',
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
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            // AppBar مع تدرج ذهبي
            SliverAppBar(
              expandedHeight: 120,
              pinned: true,
              backgroundColor: context.brandTextColor,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: context.brandGradient,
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
                            color: context.brandOnGradientColor.withValues(alpha: 0.9),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'نشر قصيدة جديدة',
                            style: TextStyle(
                              color: context.brandOnGradientColor,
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
                          color: context.cardSurfaceColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: context.borderStrongColor.withValues(alpha: 0.55)),
                          boxShadow: [context.cardShadow],
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectedType,
                            isExpanded: true,
                            icon: Icon(Icons.arrow_drop_down,
                                color: context.brandTextColor),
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
                          color: context.cardSurfaceColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: hasAudio
                                ? Theme.of(context).colorScheme.tertiary
                                : context.borderStrongColor.withValues(alpha: 0.55),
                            width: 2,
                          ),
                          boxShadow: [context.cardShadow],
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
                                        ? Theme.of(context).colorScheme.tertiary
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
                                    color: Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                        color: Theme.of(context).colorScheme.tertiary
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
                                                ? context.successColor
                                                : Theme.of(context).colorScheme.tertiary,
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
                                                        ? context.successColor
                                                        : Theme.of(context).colorScheme.tertiary,
                                                  ),
                                                ),
                                                Text(
                                                  _recordedAudio!.readableSize,
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: Theme.of(context).colorScheme.tertiary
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
                                                backgroundColor: Theme.of(context).colorScheme.tertiary
                                                    .withValues(alpha: 0.2),
                                                valueColor:
                                                    AlwaysStoppedAnimation<Color>(
                                                        Theme.of(context).colorScheme.tertiary),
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
                                                  color: context.successColor,
                                                  size: 16),
                                              const SizedBox(width: 8),
                                              Text(
                                                'تم رفع الملف الصوتي بنجاح',
                                                style: TextStyle(
                                                    fontSize: 12,
                                                    color: context.successColor),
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
                                            ? Theme.of(context).colorScheme.errorContainer
                                            : Theme.of(context).colorScheme.tertiaryContainer,
                                        foregroundColor: isRecording
                                            ? Theme.of(context).colorScheme.onErrorContainer
                                            : Theme.of(context).colorScheme.onTertiaryContainer,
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

                    // إضافة صور
                    FadeInUp(
                      delay: const Duration(milliseconds: 925),
                      child: Container(
                        decoration: BoxDecoration(
                          color: context.cardSurfaceColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _imageFiles.isNotEmpty
                                ? context.brandTextColor
                                : context.borderStrongColor
                                    .withValues(alpha: 0.55),
                            width: 2,
                          ),
                          boxShadow: [context.cardShadow],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.image_outlined,
                                    color: _imageFiles.isNotEmpty
                                        ? context.brandTextColor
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
                                          'إضافة صور (اختياري)',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: context.primaryText,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'حتى ${MediaLimits.imageMaxCount} صور — تُعرض بترتيب اختيارها',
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
                              if (_imageFiles.isNotEmpty) ...[
                                const SizedBox(height: 16),
                                GridView.builder(
                                  shrinkWrap: true,
                                  physics:
                                      const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 3,
                                    crossAxisSpacing: 8,
                                    mainAxisSpacing: 8,
                                  ),
                                  itemCount: _imageFiles.length,
                                  itemBuilder: (context, index) {
                                    return Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          child: Image.file(
                                            _imageFiles[index],
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                        PositionedDirectional(
                                          top: 2,
                                          end: 2,
                                          child: IconButton(
                                            iconSize: 18,
                                            padding: EdgeInsets.zero,
                                            constraints:
                                                const BoxConstraints.tightFor(
                                                    width: 28, height: 28),
                                            style: IconButton.styleFrom(
                                              backgroundColor: context
                                                  .semanticColors.mediaScrim
                                                  .withValues(alpha: 0.6),
                                              foregroundColor: context
                                                  .mediaForegroundColor,
                                            ),
                                            icon: const Icon(Icons.close),
                                            tooltip: 'إزالة',
                                            onPressed: () =>
                                                _removeImageAt(index),
                                          ),
                                        ),
                                        PositionedDirectional(
                                          bottom: 0,
                                          start: 0,
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              IconButton(
                                                iconSize: 16,
                                                padding: EdgeInsets.zero,
                                                constraints:
                                                    const BoxConstraints
                                                            .tightFor(
                                                        width: 26,
                                                        height: 26),
                                                style: IconButton.styleFrom(
                                                  backgroundColor: context
                                                      .semanticColors
                                                      .mediaScrim
                                                      .withValues(alpha: 0.6),
                                                  foregroundColor: context
                                                      .mediaForegroundColor,
                                                ),
                                                icon: const Icon(
                                                    Icons.arrow_forward),
                                                tooltip: 'تقديم',
                                                onPressed: index == 0
                                                    ? null
                                                    : () =>
                                                        _moveImage(index, -1),
                                              ),
                                              IconButton(
                                                iconSize: 16,
                                                padding: EdgeInsets.zero,
                                                constraints:
                                                    const BoxConstraints
                                                            .tightFor(
                                                        width: 26,
                                                        height: 26),
                                                style: IconButton.styleFrom(
                                                  backgroundColor: context
                                                      .semanticColors
                                                      .mediaScrim
                                                      .withValues(alpha: 0.6),
                                                  foregroundColor: context
                                                      .mediaForegroundColor,
                                                ),
                                                icon: const Icon(
                                                    Icons.arrow_back),
                                                tooltip: 'تأخير',
                                                onPressed: index ==
                                                        _imageFiles.length - 1
                                                    ? null
                                                    : () =>
                                                        _moveImage(index, 1),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ],
                              const SizedBox(height: 10),
                              OutlinedButton.icon(
                                onPressed: _isPublishing ? null : _pickImages,
                                icon: const Icon(
                                    Icons.add_photo_alternate_outlined),
                                label: Text(
                                    'اختيار صور (${_imageFiles.length}/${MediaLimits.imageMaxCount})'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // إضافة فيديو
                    FadeInUp(
                      delay: const Duration(milliseconds: 950),
                      child: Container(
                        decoration: BoxDecoration(
                          color: context.cardSurfaceColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: hasVideo
                                ? context.infoColor
                                : context.borderStrongColor.withValues(alpha: 0.55),
                            width: 2,
                          ),
                          boxShadow: [context.cardShadow],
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
                                        ? context.infoColor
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
                                    color: context.infoColor.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                        color:
                                            context.infoColor.withValues(alpha: 0.3)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          if (_videoCoverPath != null)
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              child: Image.file(
                                                File(_videoCoverPath!),
                                                width: 44,
                                                height: 58,
                                                fit: BoxFit.cover,
                                                // ملف الغلاف قد يُمسح — أيقونة بدل كسر
                                                errorBuilder: (_, __, ___) =>
                                                    const Icon(
                                                  Icons.video_file,
                                                  size: 20,
                                                ),
                                              ),
                                            )
                                          else
                                            Icon(
                                              _uploadedVideoUrl != null
                                                  ? Icons.check_circle
                                                  : Icons.video_file,
                                              color: _uploadedVideoUrl != null
                                                  ? context.successColor
                                                  : context.infoColor,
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
                                                        ? context.successColor
                                                        : context.infoColor,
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
                                                          color: context.infoColor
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
                                                  _compressedVideoFile = null;
                                                  _videoCoverPath = null;
                                                  _videoWidth = null;
                                                  _videoHeight = null;
                                                  _videoAspectRatio = null;
                                                  _videoDurationMs = null;
                                                  _videoFileSizeBytes = null;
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
                                                backgroundColor: context.infoColor
                                                    .withValues(alpha: 0.2),
                                                valueColor:
                                                    AlwaysStoppedAnimation<Color>(
                                                        context.infoColor),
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
                                                  color: context.successColor,
                                                  size: 16),
                                              const SizedBox(width: 8),
                                              Text(
                                                'تم رفع الفيديو بنجاح',
                                                style: TextStyle(
                                                    fontSize: 12,
                                                    color: context.successColor),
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
                                        backgroundColor: context.infoContainerColor,
                                        foregroundColor: context.onInfoContainerColor,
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
                            disabledBackgroundColor: context.semanticColors.surfaceSubtle,
                          ),
                          child: Ink(
                            decoration: BoxDecoration(
                              gradient:
                                  _isPublishing ? null : context.brandGradient,
                              color:
                                  _isPublishing ? context.semanticColors.surfaceSubtle : null,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [context.subtleShadow],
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
                                              context.brandTextColor,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          'جاري النشر...',
                                          style: TextStyle(
                                            color: context.secondaryText,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    )
                                  : Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.publish,
                                          color: context.brandOnGradientColor,
                                          size: 24,
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          'نشر القصيدة',
                                          style: TextStyle(
                                            color: context.brandOnGradientColor,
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

                    const SizedBox(height: 12),

                    // حفظ مسودة / معاينة
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _isPublishing ? null : _saveDraft,
                            icon: const Icon(Icons.save_outlined),
                            label: const Text('حفظ مسودة'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _isPublishing ? null : _showPreview,
                            icon: const Icon(Icons.preview_outlined),
                            label: const Text('معاينة'),
                          ),
                        ),
                      ],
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
    final semantic = context.semanticColors;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: context.brandGradient,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: semantic.brandOnGradient, size: 20),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: semantic.textPrimary,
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
    final semantic = context.semanticColors;
    final scheme = Theme.of(context).colorScheme;
    final textColor =
        fontFamily == 'Amiri' ? semantic.poetryText : semantic.textPrimary;

    return Container(
      decoration: BoxDecoration(
        color: semantic.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: semantic.borderSubtle),
        boxShadow: [context.subtleShadow],
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: TextStyle(
          fontSize: 16,
          height: 1.8,
          fontFamily: fontFamily,
          color: textColor,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            color: semantic.textHint,
            fontSize: 16,
          ),
          filled: true,
          fillColor: semantic.inputFill,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide:
                BorderSide(color: semantic.borderStrong.withValues(alpha: 0.55)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide:
                BorderSide(color: semantic.borderStrong.withValues(alpha: 0.55)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: scheme.primary, width: 2),
          ),
          contentPadding: const EdgeInsets.all(16),
        ),
      ),
    );
  }
}
