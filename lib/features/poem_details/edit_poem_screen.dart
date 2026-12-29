import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import 'package:qased/core/data/di/service_locator.dart';
import 'package:qased/core/models/poem_model.dart';
import 'package:qased/core/providers/auth_provider.dart';
import 'package:qased/core/services/app_logger.dart';
import 'package:qased/core/services/audio_recording_service.dart';
import 'package:qased/core/services/media_limits.dart';
import 'package:qased/core/services/media_storage_service.dart';
import 'package:qased/core/services/video_compression_service.dart';
import 'package:qased/core/services/storage_upload_service.dart';
import 'package:qased/core/services/video_selection_service.dart';
import '../create_poem/video_pre_publish_screen.dart';
import 'package:qased/core/theme/app_semantic_colors.dart';

/// تعديل قصيدة قائمة (نص + وسائط).
///
/// ضوابط الحفظ (بالترتيب المقصود):
/// 1) رفع الوسائط الجديدة أولاً إلى مسارات ثابتة خاصة بهذه القصيدة.
/// 2) تحديث صف القصيدة بالروابط الجديدة كاملة (فشل الرفع لوسيطٍ ما
///    يُرحَّل لمدير الرفع المؤجل ولا يُسقط بقية التعديل).
/// 3) حذف كائنات الوسائط المستبدَلة/المزالة من التخزين **بعد** نجاح
///    الخطوة 2 فقط — لا حذف قبلي أبداً، وبلا لمس ملفات قصائد أخرى.
class EditPoemScreen extends StatefulWidget {
  final PoemModel poem;

  const EditPoemScreen({super.key, required this.poem});

  @override
  State<EditPoemScreen> createState() => _EditPoemScreenState();
}

class _EditPoemScreenState extends State<EditPoemScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  late final TextEditingController _tagsController;
  late PoemType _type;

  /// صور حالية (روابط) بترتيب العرض + ملفات جديدة منتقاة.
  late List<String> _imageUrls;
  final List<File> _newImageFiles = [];

  File? _newVideoFile;

  /// الملف الجاهز للرفع (مخرج المحرر — مضغوط/مقصوص أو الأصلي) —
  /// يُلغى الضغط مرة أخرى عند الحفظ لأنه اكتمل في المحرر بالفعل.
  File? _compressedVideoFile;
  bool _videoRemoved = false;

  /// غلاف مختار في المحرر (إطار/صورة) — يُرفع مع حفظ الفيديو الجديد
  String? _videoCoverPath;

  /// أبعاد/نسبة فيديو المحرر — تُكتب في poem_media_meta عند الحفظ.
  int? _videoWidth;
  int? _videoHeight;
  double? _videoAspectRatio;
  int? _videoDurationMs;
  int? _videoFileSizeBytes;

  File? _newAudioFile;
  bool _audioRemoved = false;
  bool _isRecording = false;

  bool _isSaving = false;

  final _videoSelection = VideoSelectionService();
  final _recording = AudioRecordingService();

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.poem.title);
    _contentController = TextEditingController(text: widget.poem.content);
    _tagsController =
        TextEditingController(text: widget.poem.tags.join(', '));
    _type = widget.poem.poemType;
    _imageUrls = List.of(widget.poem.images);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontFamily: 'Cairo')),
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  int get _totalImages => _imageUrls.length + _newImageFiles.length;

  // ── الصور ──────────────────────────────────────────────────────────

  Future<void> _pickImages() async {
    final remaining = MediaLimits.imageMaxCount - _totalImages;
    if (remaining <= 0) {
      _snack('الحد الأقصى ${MediaLimits.imageMaxCount} صور للمنشور');
      return;
    }
    final picked = await ImagePicker().pickMultiImage(
      maxWidth: 2048,
      limit: remaining,
    );
    for (final xFile in picked) {
      final file = File(xFile.path);
      final validation = await MediaLimits.validateImage(file);
      if (!validation.isValid) {
        _snack(validation.errors.join('\n'));
        continue;
      }
      // نسخة دائمة: الرفع المؤجل عند الفشل يحتاج مساراً ينجو من إغلاق التطبيق.
      final durable = await MediaStorageService.instance.importFile(
        file,
        kind: 'image',
        poemId: widget.poem.id,
      );
      if (mounted) setState(() => _newImageFiles.add(durable));
    }
  }

  void _moveImage(int index, int delta) {
    final all = [..._imageUrls, ..._newImageFiles];
    final target = index + delta;
    if (target < 0 || target >= all.length) return;
    setState(() {
      final item = all.removeAt(index);
      all.insert(target, item);
      _imageUrls = all.whereType<String>().toList();
      _newImageFiles
        ..clear()
        ..addAll(all.whereType<File>());
    });
  }

  void _removeImageAt(int index) {
    setState(() {
      if (index < _imageUrls.length) {
        _imageUrls.removeAt(index);
      } else {
        _newImageFiles.removeAt(index - _imageUrls.length);
      }
    });
  }

  // ── الفيديو ─────────────────────────────────────────────────────────

  Future<void> _pickVideo() async {
    try {
      final result =
          await _videoSelection.selectVideo(source: VideoSource.gallery);
      if (result == null || !mounted) return;
      final validation = await MediaLimits.validateVideo(
        result.videoFile,
        duration: result.duration,
      );
      if (!validation.isValid) {
        _snack(validation.errors.join('\n'));
        return;
      }
      final durableVideo = await MediaStorageService.instance.importFile(
        result.videoFile,
        kind: 'video',
        poemId: widget.poem.id,
      );
      if (!mounted) return;
      final edit = await Navigator.of(context).push<VideoEditResult>(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => VideoPrePublishScreen(videoFile: durableVideo),
        ),
      );
      if (edit == null || !mounted) return; // ألغى المحرر
      // تنظيف كاش الحزمة (إطارات المعاينة/مخرجات وسيطة) بعد النسخ الدائم —
      // لا يُمس مجلد qased_media ولا ملفات المستخدم.
      try {
        await VideoCompressionService().deleteAllCache();
      } catch (_) {}
      final working = edit.workingFile;
      final durableOut = working.path.contains('qased_media')
          ? working
          : await MediaStorageService.instance.importFile(
              working,
              kind: 'video',
              poemId: widget.poem.id,
            );
      if (!mounted) return;
      setState(() {
        _newVideoFile = durableOut;
        _compressedVideoFile = durableOut;
        _videoCoverPath = edit.coverPath;
        _videoWidth = edit.width;
        _videoHeight = edit.height;
        _videoAspectRatio = edit.aspectRatio;
        // بعد القص: مدة المقطع المحفوظ هي الأدق في poem_media_meta
      _videoDurationMs = edit.trimDurationMs ?? edit.durationMs;
        _videoFileSizeBytes = edit.fileSizeBytes;
        _videoRemoved = false;
      });
    } catch (e) {
      _snack('خطأ في اختيار الفيديو: $e');
    }
  }

  // ── الصوت ──────────────────────────────────────────────────────────

  Future<void> _toggleRecording() async {
    try {
      if (_isRecording) {
        final recording = await _recording.stopRecording();
        if (!mounted) return;
        setState(() => _isRecording = false);
        if (recording != null) {
          setState(() {
            _newAudioFile = File(recording.filePath);
            _audioRemoved = false;
          });
        }
      } else {
        final started = await _recording.startRecording();
        if (started && mounted) setState(() => _isRecording = true);
      }
    } catch (e) {
      _snack('خطأ في التسجيل: $e');
    }
  }

  // ── الحفظ ──────────────────────────────────────────────────────────

  Future<void> _save() async {
    if (_isSaving) return;
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    if (title.isEmpty || content.isEmpty) {
      _snack('العنوان والمحتوى مطلوبان');
      return;
    }
    final uid = context.read<AuthProvider>().currentUser?.id;
    if (uid == null || uid != widget.poem.poetId) {
      _snack('لا يمكنك تعديل قصيدة لشاعر آخر');
      return;
    }

    setState(() => _isSaving = true);
    final failures = <String>[];
    try {
      final poemId = widget.poem.id;
      final storage = StorageUploadService();
      final manager = ServiceLocator.instance.mediaUploadManager;

      // 1) الصور الجديدة — الملفات دائمة أصلاً (importFile عند الانتقاء)؛
      //    عند النجاح نسجل الصف فتعمل الاستمرارية المحلية والحذف النظيف.
      final finalImages = List<String>.of(_imageUrls);
      for (var i = 0; i < _newImageFiles.length; i++) {
        final file = _newImageFiles[i];
        try {
          final url = await storage.upload(
            file: file,
            folder: 'media/image/$poemId',
            stableName:
                '${poemId}_img${finalImages.length}_${file.path.split('/').last}',
          );
          finalImages.add(url);
          await manager.recordUploaded(
            poemId: poemId,
            mediaType: 'image',
            localPath: file.path,
            remoteUrl: url,
            fileSize: await file.length(),
          );
        } catch (e) {
          failures.add('صورة');
          await manager.enqueue(
            poemId: poemId,
            localPath: file.path,
            mediaType: 'image',
            fileSize: await file.length(),
          );
        }
      }

      // 2) الفيديو الجديد
      String? finalVideo =
          _videoRemoved ? null : widget.poem.videoUrl;
      String? newVideoThumbUrl;
      if (_newVideoFile != null && !_videoRemoved) {
        final file = await MediaStorageService.instance.importFile(
          _compressedVideoFile ?? _newVideoFile!,
          kind: 'video',
          poemId: poemId,
        );
        final ext = MediaLimits.extensionOf(file.path);
        // أبعاد/نسبة الفيديو للتغذية — كتابة محلية idempotent؛ لا تمنع الحفظ.
        try {
          await ServiceLocator.instance.poemsRepository.attachVideoMediaMeta(
            poemId: poemId,
            width: _videoWidth,
            height: _videoHeight,
            aspectRatio: _videoAspectRatio,
            durationMs: _videoDurationMs,
            fileSizeBytes: _videoFileSizeBytes,
          );
        } catch (_) {}
        try {
          finalVideo = await storage.upload(
            file: file,
            folder: 'videos/$poemId',
            stableName: '${poemId}_video.${ext.isEmpty ? 'mp4' : ext}',
          );
          await manager.recordUploaded(
            poemId: poemId,
            mediaType: 'video',
            localPath: file.path,
            remoteUrl: finalVideo,
            thumbnailPath: _videoCoverPath,
            fileSize: await file.length(),
          );
          final coverPath = _videoCoverPath;
          if (coverPath != null) {
            try {
              final coverExt = MediaLimits.extensionOf(coverPath);
              final thumbUrl = await storage.upload(
                file: File(coverPath),
                folder: 'media/thumbnail/$poemId',
                stableName:
                    '${poemId}_cover_${DateTime.now().millisecondsSinceEpoch}.${coverExt.isEmpty ? 'jpg' : coverExt}',
              );
              newVideoThumbUrl = thumbUrl;
              await manager.recordUploaded(
                poemId: poemId,
                mediaType: 'thumbnail',
                localPath: coverPath,
                remoteUrl: thumbUrl,
                fileSize: await File(coverPath).length(),
              );
            } catch (e) {
              AppLogger.info('Video cover upload failed: $e — queued for retry');
              failures.add('الغلاف');
              if (await File(coverPath).exists()) {
                await manager.enqueue(
                  poemId: poemId,
                  localPath: coverPath,
                  mediaType: 'thumbnail',
                );
              }
            }
          } else {
            // لا غلاف مختار لفيديو مستبدل — ولّد مصغرة من الفيديو الجديد
            // وإلا ستبقى المصغرة القديمة مع فيديو جديد (خطأ ظاهر).
            try {
              final generated = await VideoCompressionService()
                  .generateThumbnail(file);
              // نسخة دائمة أولًا — مخرج المولد في كاش الحزمة وقد يُمسح
              final auto = generated == null
                  ? null
                  : await MediaStorageService.instance.importFile(
                      generated,
                      kind: 'thumbnail',
                      poemId: poemId,
                    );
              if (auto == null) {
                AppLogger.info('⚠️ Auto thumbnail generation failed');
                failures.add('الغلاف');
              } else {
                try {
                  final thumbUrl = await storage.upload(
                    file: auto,
                    folder: 'media/thumbnail/$poemId',
                    stableName:
                        '${poemId}_thumb_${DateTime.now().millisecondsSinceEpoch}.jpg',
                  );
                  newVideoThumbUrl = thumbUrl;
                  await manager.recordUploaded(
                    poemId: poemId,
                    mediaType: 'thumbnail',
                    localPath: auto.path,
                    remoteUrl: thumbUrl,
                    fileSize: await auto.length(),
                  );
                } catch (e) {
                  AppLogger.info(
                      'Video thumbnail upload failed: $e — queued for retry');
                  failures.add('الغلاف');
                  await manager.enqueue(
                    poemId: poemId,
                    localPath: auto.path,
                    mediaType: 'thumbnail',
                  );
                }
              }
            } catch (e) {
              AppLogger.info('Video thumbnail auto-generate failed: $e');
              failures.add('الغلاف');
            }
          }
        } catch (e) {
          failures.add('الفيديو');
          await manager.enqueue(
            poemId: poemId,
            localPath: file.path,
            mediaType: 'video',
            fileSize: await file.length(),
            thumbnailPath: _videoCoverPath,
          );
        }
      }

      // 3) الصوت الجديد
      String? finalAudio =
          _audioRemoved ? null : widget.poem.audioUrl;
      if (_newAudioFile != null && !_audioRemoved) {
        final file = await MediaStorageService.instance.importFile(
          _newAudioFile!,
          kind: 'audio',
          poemId: poemId,
        );
        final ext = MediaLimits.extensionOf(file.path);
        try {
          finalAudio = await storage.upload(
            file: file,
            folder: 'audios/$poemId',
            stableName: '${poemId}_audio.${ext.isEmpty ? 'm4a' : ext}',
          );
          await manager.recordUploaded(
            poemId: poemId,
            mediaType: 'audio',
            localPath: file.path,
            remoteUrl: finalAudio,
            fileSize: await file.length(),
          );
        } catch (e) {
          failures.add('التسجيل الصوتي');
          await manager.enqueue(
            poemId: poemId,
            localPath: file.path,
            mediaType: 'audio',
            fileSize: await file.length(),
          );
        }
      }

      // 4) تحديث البيانات (بناء كامل — لا copyWith لأن إفراغ الحقول
      //    (null) مستحيل بها، وإزالة الرابط الوهمي القديم تطلب null)
      final updated = PoemModel(
        id: poemId,
        poetId: widget.poem.poetId,
        poetName: widget.poem.poetName,
        poetImage: widget.poem.poetImage,
        title: title,
        content: content,
        poemType: _type,
        audioUrl: finalAudio,
        videoUrl: finalVideo,
        // وسائط الفيديو لا تُمسح بإعادة البناء: الجديد يفوز، وإلا القديم
        videoThumbnail: _videoRemoved
            ? null
            : (_newVideoFile != null
                ? newVideoThumbUrl
                : widget.poem.videoThumbnail),
        // فيديو جديد + فشل غلافه ⇒ امسح غلاف الفيديو المستبدَل على
        // الخادم صراحةً (لا غلاف قديم مع فيديو جديد) — الغلاف الجديد
        // يلحق لاحقًا عبر طابور الاستكمال.
        videoThumbnailCleared:
            !_videoRemoved && _newVideoFile != null && newVideoThumbUrl == null,
        videoAspectRatio: (_newVideoFile != null || _videoRemoved)
            ? _videoAspectRatio
            : (widget.poem.videoAspectRatio),
        videoWidth: _videoWidth,
        videoHeight: _videoHeight,
        videoDurationMs: _videoDurationMs,
        images: finalImages,
        tags: _tagsController.text
            .split(',')
            .map((t) => t.trim())
            .where((t) => t.isNotEmpty)
            .toList(),
        createdAt: widget.poem.createdAt,
        updatedAt: DateTime.now(),
        likesCount: widget.poem.likesCount,
        commentsCount: widget.poem.commentsCount,
        sharesCount: widget.poem.sharesCount,
        viewsCount: widget.poem.viewsCount,
        isLiked: widget.poem.isLiked,
        isSaved: widget.poem.isSaved,
      );
      await ServiceLocator.instance.poemsRepository.updatePoem(updated);

      // 5) تنظيف الوسائط المُزالة صراحةً — صفوف + ملفات qased_media
      //    (بعد نجاح التحديث فقط — لا حذف قبل استقرار الحالة الجديدة)
      if (_videoRemoved) {
        await ServiceLocator.instance.poemsRepository
            .clearUploadedMedia(poemId, types: ['video', 'thumbnail']);
      }
      if (_audioRemoved) {
        await ServiceLocator.instance.poemsRepository
            .clearUploadedMedia(poemId, types: ['audio', 'music']);
      }

      // 6) حذف كائنات مستبدَلة/مزالة — بعد نجاح التحديث فقط
      final finalUrls = <String>{
        if (finalVideo != null) finalVideo,
        if (finalAudio != null) finalAudio,
        ...finalImages,
        if (newVideoThumbUrl != null) newVideoThumbUrl,
      };
      final oldUrls = <String>[
        if (widget.poem.videoUrl != null) widget.poem.videoUrl!,
        if (widget.poem.audioUrl != null) widget.poem.audioUrl!,
        if (widget.poem.videoThumbnail != null) widget.poem.videoThumbnail!,
        ...widget.poem.images,
      ].where((u) => u.startsWith('http') && !finalUrls.contains(u)).toList();
      // قارن بمسار الكائن لا بالرابط الكامل: رابطا فيديو/صوت لنفس
      // المنشور يشتركان في المسار نفسه (اسم ثابت `{poemId}_video.mp4`)،
      // ويختلفان فقط بتوقيع صالحية الرابط — حذف «القديم» كان سيمسح
      // الكائن **الحالي** الذي أعيد رفعه للتو.
      final finalPaths = finalUrls
          .map(StorageUploadService.objectPathFromSignedUrl)
          .whereType<String>()
          .toSet();
      final removedPaths = oldUrls
          .map(StorageUploadService.objectPathFromSignedUrl)
          .whereType<String>()
          .toSet()
          .where((p) => !finalPaths.contains(p))
          .toList();
      if (removedPaths.isNotEmpty) {
        await storage.deleteObjects(removedPaths);
      }

      if (!mounted) return;
      if (failures.isNotEmpty) {
        _snack(
            'حُفظ التعديل، وستُرفع (${failures.join('، ')}) تلقائياً عند توفر الاتصال');
      }
      Navigator.pop(context, updated);
    } catch (e) {
      AppLogger.info('Edit poem save failed: $e');
      if (mounted) {
        setState(() => _isSaving = false);
        _snack('فشل حفظ التعديلات — حاول مجدداً');
      }
    }
  }

  // ── البناء ─────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    return Scaffold(
      appBar: AppBar(
        title: const Text('تعديل القصيدة'),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _save,
            child: _isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('حفظ'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'العنوان'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<PoemType>(
            value: _type,
            decoration: const InputDecoration(labelText: 'نوع القصيدة'),
            items: PoemType.values
                .map((t) => DropdownMenuItem(
                      value: t,
                      child: Text(t.arabicName),
                    ))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _type = v);
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _contentController,
            minLines: 6,
            maxLines: null,
            decoration: const InputDecoration(
              labelText: 'المحتوى',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _tagsController,
            decoration: const InputDecoration(
              labelText: 'الوسوم (مفصولة بفاصلة)',
            ),
          ),
          const SizedBox(height: 24),
          _sectionTitle(context, 'الصور', Icons.image_outlined),
          _buildImagesSection(context),
          const SizedBox(height: 24),
          _sectionTitle(context, 'الفيديو', Icons.videocam_outlined),
          _buildVideoSection(context),
          const SizedBox(height: 24),
          _sectionTitle(context, 'التسجيل الصوتي', Icons.mic_outlined),
          _buildAudioSection(context),
          const SizedBox(height: 16),
          Text(
            'تُرفع الوسائط الجديدة عند الحفظ قبل تحديث البيانات، ولا تُحذف '
            'الوسائط القديمة إلا بعد نجاح الحفظ.',
            style: TextStyle(
              fontSize: 12,
              color: semantic.textSecondary,
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title, IconData icon) {
    final semantic = context.semanticColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 20, color: semantic.brandText),
          const SizedBox(width: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: semantic.textPrimary,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagesSection(BuildContext context) {
    final semantic = context.semanticColors;
    final all = <Object>[..._imageUrls, ..._newImageFiles];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (all.isEmpty)
          Text(
            'لا صور في هذه القصيدة بعد.',
            style: TextStyle(color: semantic.textSecondary, fontSize: 13),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: all.length,
            itemBuilder: (context, index) {
              final item = all[index];
              return Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: item is String
                        ? (MediaStorageService.isRemoteRef(item)
                            ? CachedNetworkImage(
                                imageUrl: item,
                                fit: BoxFit.cover,
                                errorWidget: (c, u, e) => Container(
                                  color: semantic.surfaceSubtle,
                                  child:
                                      const Icon(Icons.broken_image_outlined),
                                ),
                              )
                            : Image.file(
                                File(MediaStorageService.stripFileScheme(item)),
                                fit: BoxFit.cover,
                                errorBuilder: (c, e, s) => Container(
                                  color: semantic.surfaceSubtle,
                                  child:
                                      const Icon(Icons.broken_image_outlined),
                                ),
                              ))
                        : Image.file(item as File, fit: BoxFit.cover),
                  ),
                  PositionedDirectional(
                    top: 2,
                    end: 2,
                    child: IconButton(
                      iconSize: 18,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints.tightFor(
                          width: 28, height: 28),
                      style: IconButton.styleFrom(
                        backgroundColor:
                            semantic.mediaScrim.withValues(alpha: 0.6),
                        foregroundColor: semantic.mediaForeground,
                      ),
                      icon: const Icon(Icons.close),
                      tooltip: 'إزالة',
                      onPressed: () => _removeImageAt(index),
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
                          constraints: const BoxConstraints.tightFor(
                              width: 26, height: 26),
                          style: IconButton.styleFrom(
                            backgroundColor:
                                semantic.mediaScrim.withValues(alpha: 0.6),
                            foregroundColor: semantic.mediaForeground,
                          ),
                          icon: const Icon(Icons.arrow_forward),
                          tooltip: 'تقديم',
                          onPressed: index == 0
                              ? null
                              : () => _moveImage(index, -1),
                        ),
                        IconButton(
                          iconSize: 16,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints.tightFor(
                              width: 26, height: 26),
                          style: IconButton.styleFrom(
                            backgroundColor:
                                semantic.mediaScrim.withValues(alpha: 0.6),
                            foregroundColor: semantic.mediaForeground,
                          ),
                          icon: const Icon(Icons.arrow_back),
                          tooltip: 'تأخير',
                          onPressed: index == all.length - 1
                              ? null
                              : () => _moveImage(index, 1),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _isSaving ? null : _pickImages,
          icon: const Icon(Icons.add_photo_alternate_outlined),
          label: Text(
              'إضافة صور ($_totalImages/${MediaLimits.imageMaxCount})'),
        ),
      ],
    );
  }

  Widget _buildVideoSection(BuildContext context) {
    final semantic = context.semanticColors;
    final hasCurrent = widget.poem.hasVideo && !_videoRemoved;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.videocam,
                size: 18,
                color: hasCurrent || _newVideoFile != null
                    ? semantic.info
                    : semantic.textSecondary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _newVideoFile != null
                    ? 'فيديو جديد منتقى (${_newVideoFile!.path.split('/').last})'
                    : hasCurrent
                        ? 'يوجد فيديو حالي في القصيدة'
                        : 'لا يوجد فيديو',
                style: TextStyle(fontSize: 13, color: semantic.textSecondary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: _isSaving ? null : _pickVideo,
              icon: const Icon(Icons.upload_file),
              label: Text(hasCurrent || _newVideoFile != null
                  ? 'استبدال الفيديو'
                  : 'اختيار فيديو'),
            ),
            if (_newVideoFile != null)
              TextButton.icon(
                onPressed: _isSaving
                    ? null
                    : () async {
                        if (!mounted) return;
                        setState(() {
                          _newVideoFile = null;
                          _compressedVideoFile = null;
                          _videoCoverPath = null;
                          _videoWidth = null;
                          _videoHeight = null;
                          _videoAspectRatio = null;
                          _videoDurationMs = null;
                          _videoFileSizeBytes = null;
                        });
                      },
                icon: const Icon(Icons.cancel_outlined),
                label: const Text('إلغاء الجديد'),
              ),
            if ((hasCurrent || _newVideoFile != null) && !_videoRemoved)
              TextButton.icon(
                onPressed: _isSaving
                    ? null
                    : () => setState(() {
                          _videoRemoved = true;
                          _newVideoFile = null;
                          _compressedVideoFile = null;
                          _videoCoverPath = null;
                          _videoWidth = null;
                          _videoHeight = null;
                          _videoAspectRatio = null;
                          _videoDurationMs = null;
                          _videoFileSizeBytes = null;
                          _videoWidth = null;
                          _videoHeight = null;
                          _videoAspectRatio = null;
                          _videoDurationMs = null;
                          _videoFileSizeBytes = null;
                        }),
                icon: const Icon(Icons.delete_outline),
                label: const Text('إزالة الفيديو'),
              ),
            if (_videoRemoved)
              TextButton.icon(
                onPressed: _isSaving
                    ? null
                    : () => setState(() => _videoRemoved = false),
                icon: const Icon(Icons.undo),
                label: const Text('التراجع عن الإزالة'),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildAudioSection(BuildContext context) {
    final semantic = context.semanticColors;
    final hasCurrent = widget.poem.hasAudio && !_audioRemoved;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.mic,
                size: 18,
                color: hasCurrent || _newAudioFile != null
                    ? semantic.brandText
                    : semantic.textSecondary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _newAudioFile != null
                    ? 'تسجيل جديد جاهز للرفع'
                    : hasCurrent
                        ? 'يوجد تسجيل صوتي حالي'
                        : 'لا يوجد تسجيل صوتي',
                style: TextStyle(fontSize: 13, color: semantic.textSecondary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: _isSaving ? null : _toggleRecording,
              icon: Icon(_isRecording ? Icons.stop : Icons.mic),
              label: Text(_isRecording ? 'إيقاف التسجيل' : 'تسجيل جديد'),
            ),
            if ((hasCurrent || _newAudioFile != null) && !_audioRemoved)
              TextButton.icon(
                onPressed: _isSaving
                    ? null
                    : () => setState(() {
                          _audioRemoved = true;
                          _newAudioFile = null;
                        }),
                icon: const Icon(Icons.delete_outline),
                label: const Text('إزالة الصوت'),
              ),
            if (_audioRemoved)
              TextButton.icon(
                onPressed: _isSaving
                    ? null
                    : () => setState(() => _audioRemoved = false),
                icon: const Icon(Icons.undo),
                label: const Text('التراجع عن الإزالة'),
              ),
          ],
        ),
      ],
    );
  }
}
