import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

import '../../core/media/media_dimensions.dart';
import '../../core/services/app_logger.dart';
import '../../core/services/logger_service.dart';
import '../../core/services/media_storage_service.dart';
import '../../core/services/video_compression_service.dart';
import '../../core/services/video_thumbnail_service.dart';
import '../../core/theme/app_semantic_colors.dart';
import 'cover_crop_screen.dart';

/// نتيجة المحرر بعد الاعتماد: الملف الجاهز (مضغوط/مقصوص أو الأصلي)
/// وملخص القرارات — يُمرَّر إلى شاشة النشر.
class VideoEditResult {
  /// الملف المعتمد للنشر (المخرج بعد القص/الضغط أو الأصل عند التراجع).
  final File workingFile;

  /// مسار غلاف دائم (إن اختاره المستخدم/أُنشئ تلقائيًا) — وإلا null
  /// فتُولَّد مصغرة من الجزء المرئي عند النشر.
  final String? coverPath;

  final CompressionQuality quality;
  final int? trimStartMs;
  final int? trimDurationMs;
  final bool wasCompressed;
  final bool trimmed;

  /// أبعاد الملف المصدر كما قرأها النظام (تُخزَّن للتغذية لتفادي قفزات
  /// التخطيط قبل التهيئة) — اختيارية؛ null تعني «غير معروف».
  final int? width;
  final int? height;

  /// النسبة الفعالة بعد مراعاة الاتجاه (90/270 يقلب الأبعاد).
  final double? aspectRatio;

  /// المدة بالميلي ثانية والحجم بالبايت (من نفس قراءة المعلومات).
  final int? durationMs;
  final int? fileSizeBytes;

  const VideoEditResult({
    required this.workingFile,
    required this.coverPath,
    required this.quality,
    required this.trimStartMs,
    required this.trimDurationMs,
    required this.wasCompressed,
    required this.trimmed,
    this.width,
    this.height,
    this.aspectRatio,
    this.durationMs,
    this.fileSizeBytes,
  });
}

/// شاشة تجهيز الفيديو قبل النشر:
/// معاينة حقيقية (play/volume/replay) + معلومات الملف الفعلية (المدة/
/// الأبعاد/الحجم) + قص بداية/نهاية مع معاينة الجزء + اختيار الجودة
/// (مرتفعة/متوازنة/اقتصادية دون رفع دقة) + غلاف من إطارات مستخرجة
/// أو صورة مخصصة + استعادة الأصلية + تقدّر الحجم المتوقع.
///
/// لا حدود اعتباطية هنا — الحدود المرجعية في MediaLimits (النظام) ويراعي
/// الناتجُ الشبكةَ عبر مستويات الجودة لا عبر قصّ قسري.
class VideoPrePublishScreen extends StatefulWidget {
  /// نسخة دائمة من الفيديو المختار (لا مسار منتقي مؤقت).
  final File videoFile;
  const VideoPrePublishScreen({super.key, required this.videoFile});

  @override
  State<VideoPrePublishScreen> createState() => _VideoPrePublishScreenState();
}

class _VideoPrePublishScreenState extends State<VideoPrePublishScreen> {
  final VideoCompressionService _compression = VideoCompressionService();
  final LoggerService _logger = LoggerService();

  VideoPlayerController? _controller;
  bool _initialized = false;
  /// خطأ تهيئة المعاينة (ملف تالف/غير مدعوم/تعذر القراءة) — تُعرض
  /// رسالة واضحة مع «إعادة المحاولة» بدل سبينر لا نهائي.
  String? _initError;
  double _volume = 1.0;
  double _savedVolume = 1.0;

  VideoMediaInfo? _info;
  bool _infoLoading = true;

  // القص (بالميلي ثانية) — كامل المدة افتراضيًا (بلا قص)
  double _trimStart = 0;
  double _trimEnd = 0;
  double _fullDuration = 0;

  // الغلاف: إطارات مستخرجة (مُتحقق منها إحصائيًا) + صورة مخصصة
  final List<VideoFrameCandidate> _frameCandidates = [];
  int? _selectedFrameIndex;
  String? _customCoverPath;
  bool _loadingFrames = false;
  bool _cancelFrameLoad = false;

  CompressionQuality _quality = CompressionQuality.medium;

  // المعالجة
  bool _isProcessing = false;
  double _progress = 0;
  bool _cancelRequested = false;

  @override
  void initState() {
    super.initState();
    _initPlayer();
    _loadInfo();
  }

  Future<void> _initPlayer() async {
    // تحرير أي مشغّل سابق قبل (إعادة)المحاولة — لا وحدتان حيتان.
    final previous = _controller;
    if (previous != null) {
      previous.removeListener(_trimPreviewListener);
      try {
        await previous.dispose();
      } catch (_) {}
    }
    final controller = VideoPlayerController.file(widget.videoFile);
    controller.addListener(_trimPreviewListener);
    setState(() {
      _controller = controller;
      _initialized = false;
      _initError = null;
    });
    try {
      await controller.initialize();
      if (!mounted) return;
      await controller.setLooping(true);
      setState(() {
        _initialized = true;
        _initError = null;
      });
    } catch (e) {
      AppLogger.info('Video preview init error: $e');
      if (!mounted) return;
      setState(() => _initError =
          'تعذر تشغيل معاينة الفيديو — قد يكون الملف تالفًا أو غير مدعوم');
    }
  }

  Future<void> _loadInfo() async {
    final info = await _compression.getMediaInfo(widget.videoFile);
    if (!mounted) return;
    final duration = (info?.durationMs ?? 0).toDouble();
    setState(() {
      _info = info;
      _infoLoading = false;
      _fullDuration = duration > 0 ? duration : 0;
      _trimStart = 0;
      _trimEnd = _fullDuration;
    });
    if (_fullDuration > 0) {
      _extractFrames();
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_trimPreviewListener);
    _controller?.dispose();
    super.dispose();
  }

  /// إيقاف المعاينة عند نهاية الجزء المقصوص أثناء تشغيله.
  void _trimPreviewListener() {
    final c = _controller;
    if (c == null || !_initialized) return;
    final endMs = _trimEnd.round();
    if (endMs > 0 &&
        c.value.position.inMilliseconds >= endMs &&
        c.value.isPlaying) {
      c.pause();
    }
  }

  String _fmtMs(double ms) {
    final d = Duration(milliseconds: ms.round());
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  String _fmtBytes(int bytes) {
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  double get _trimmedDurationMs => math.max(0, _trimEnd - _trimStart);

  /// حجم متوقع تقديري — يتبع الجودة المختارة ومدة الجزء المقصوص،
  /// ولا يتجاوز حجم الأصل أبدًا (لتقليل خيبة الأمل نذكره «تقديري»).
  int? get _expectedBytes {
    if (_fullDuration <= 0) return null;
    final seconds = _trimmedDurationMs / 1000.0;
    if (seconds <= 0) return null;
    // مُعدلات بت واقعيّة للتلاوة المصوّرة (لا فيديو حركة عالي):
    final mbps = switch (_quality) {
      CompressionQuality.high => 6.0,
      CompressionQuality.medium => 3.5,
      CompressionQuality.low => 1.8,
    };
    var estimate = (mbps * 1000 * 1000 / 8 * seconds).round();
    final original = widget.videoFile.lengthSync();
    if (estimate > original && !_isTrimmed) estimate = original;
    return estimate;
  }

  bool get _isTrimmed =>
      _fullDuration > 0 &&
      (_trimStart > 250 || _trimEnd < _fullDuration - 250);

  String _aspectLabel() {
    final ar = _info?.effectiveAspectRatio;
    if (ar == null) return '—';
    if ((ar - 16 / 9).abs() < 0.02) return '16:9';
    if ((ar - 9 / 16).abs() < 0.02) return '9:16';
    if ((ar - 1).abs() < 0.02) return '1:1';
    return ar.toStringAsFixed(2);
  }

  /// استخراج إطارات الغلاف عبر المرشح الإحصائي — الإطارات السوداء/
  /// المسطحة تُستبعد قبل عرضها، ولا يُعرض إطار صالح زائفًا.
  Future<void> _extractFrames() async {
    if (_loadingFrames) return;
    setState(() {
      _loadingFrames = true;
      _cancelFrameLoad = false;
      _frameCandidates.clear();
      _selectedFrameIndex = null;
    });
    final candidates = await VideoThumbnailService.instance.extractFrames(
      widget.videoFile,
      durationMs: _fullDuration.round(),
      count: 6,
    );
    if (!mounted) return;
    if (!_cancelFrameLoad) {
      setState(() => _frameCandidates.addAll(candidates));
    }
    if (mounted) setState(() => _loadingFrames = false);
  }

  /// اختيار صورة من الجهاز ثم تمريرها لمحرر القص — الناتج يُقص إلى
  /// **نسبة أبعاد الفيديو الفعالة** ويُحفظ كملف دائم. لا تُستخدم الصورة
  /// الخام أبدًا (نسبة أبعادها تختلف عن الفيديو دائمًا تقريبًا).
  Future<void> _pickCustomCover() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );
      if (picked == null || !mounted) return;
      final videoAr = _info?.effectiveAspectRatio ?? 9 / 16;
      final cropped = await Navigator.push<String>(
        context,
        MaterialPageRoute(
          builder: (_) => CoverCropScreen(
            sourceFile: File(picked.path),
            aspectRatio: videoAr,
          ),
        ),
      );
      if (cropped == null || !mounted) return;
      setState(() {
        _customCoverPath = cropped;
        _selectedFrameIndex = null;
      });
    } catch (e) {
      _logger.warning('⚠️ Cover pick failed: $e');
    }
  }

  void _resetToOriginal() {
    setState(() {
      _quality = CompressionQuality.medium;
      _trimStart = 0;
      _trimEnd = _fullDuration;
      _selectedFrameIndex = null;
      _customCoverPath = null;
      _progress = 0;
      _cancelRequested = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تمت استعادة الإعدادات الأصلية')),
    );
  }

  Future<void> _process() async {
    if (_isProcessing) return;
    final trimStart = _isTrimmed ? _trimStart.round() : null;
    final trimDuration = _isTrimmed ? _trimmedDurationMs.round() : null;

    setState(() {
      _isProcessing = true;
      _progress = 0;
      _cancelRequested = false;
    });

    CompressionResult? result;
    Object? failure;
    try {
      result = await _compression.compressVideo(
        widget.videoFile,
        quality: _quality,
        startTimeMs: trimStart,
        durationMs: trimDuration,
        onProgress: (p) {
          if (mounted && !_cancelRequested) {
            setState(() => _progress = p.clamp(0.0, 1.0));
          }
        },
      );
    } catch (e) {
      failure = e;
      _logger.warning('⚠️ Compression in editor failed: $e');
    }

    if (!mounted) return;

    if (_cancelRequested) {
      // أُلغي الضغط: لا نصر ولا نخرج — يبقى الفيديو كما هو ليقرر المستخدم.
      setState(() {
        _isProcessing = false;
        _progress = 0;
        _cancelRequested = false;
      });
      return;
    }

    // حل الغلاف إلى مسار دائم قبل الخروج (الإطارات في كاش مؤقت).
    String? coverPath;
    final selectedFrame = (_selectedFrameIndex != null &&
            _selectedFrameIndex! < _frameCandidates.length)
        ? File(_frameCandidates[_selectedFrameIndex!].path)
        : null;
    final coverSource = _customCoverPath != null
        ? File(_customCoverPath!)
        : selectedFrame;
    try {
      if (coverSource != null) {
        final durable = await MediaStorageService.instance.importFile(
          coverSource,
          kind: 'thumbnail',
          fileName:
              'cover_${DateTime.now().millisecondsSinceEpoch}.jpg',
        );
        if (await durable.exists()) coverPath = durable.path;
      }
    } catch (e) {
      _logger.warning('⚠️ Cover durable copy failed: $e');
    }

    // آخر استخدام لـ context بعد كل الـ awaits (importFile) — لا استخدام
    // للـ context عابر للـ async gap بلا حارس.
    if (!mounted) return;

    if (failure != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر الضغط — سنستخدم الملف الأصلي عند النشر'),
        ),
      );
      Navigator.pop(
        context,
        VideoEditResult(
          workingFile: widget.videoFile,
          coverPath: coverPath,
          quality: _quality,
          trimStartMs: null,
          trimDurationMs: null,
          wasCompressed: false,
          trimmed: false,
          width: _info?.width,
          height: _info?.height,
          aspectRatio: _info?.effectiveAspectRatio,
          durationMs: _info?.durationMs,
          fileSizeBytes: _info?.fileSizeBytes,
        ),
      );
      return;
    }

    final outFile = result?.compressedFile ?? widget.videoFile;
    // إعادة قراءة الأبعاد من **الملف الفعلي** المعتمد للنشر —
    // أبعاد ما قبل الضغط قد تختلف (إعادة ترميز/تدوير/قص).
    final outInfo = await _compression.getMediaInfo(outFile) ?? _info;
    if (!mounted) return;
    Navigator.pop(
      context,
      VideoEditResult(
        workingFile: outFile,
        coverPath: coverPath,
        quality: _quality,
        trimStartMs: trimStart,
        trimDurationMs: trimDuration,
        wasCompressed: result != null && outFile.path != widget.videoFile.path,
        trimmed: _isTrimmed,
        width: outInfo?.width,
        height: outInfo?.height,
        aspectRatio: outInfo?.effectiveAspectRatio,
        durationMs: outInfo?.durationMs ?? _info?.durationMs,
        fileSizeBytes: outInfo?.fileSizeBytes,
      ),
    );
  }

  Future<void> _cancelProcessing() async {
    if (!_isProcessing) return;
    setState(() => _cancelRequested = true);
    await _compression.cancelCompression();
  }

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        title: const Text('تجهيز الفيديو',
            style: TextStyle(fontWeight: FontWeight.w700)),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          tooltip: 'إلغاء',
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                _buildPreviewCard(semantic),
                const SizedBox(height: 12),
                _buildInfoCard(semantic),
                const SizedBox(height: 12),
                _buildTrimCard(semantic),
                const SizedBox(height: 12),
                _buildQualityCard(semantic),
                const SizedBox(height: 12),
                _buildCoverCard(semantic),
                const SizedBox(height: 12),
                _buildEstimateRow(semantic),
                const SizedBox(height: 84),
              ],
            ),
          ),
          if (_isProcessing) _buildProcessingOverlay(semantic),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(semantic),
    );
  }

  /// حالة الخطأ: رسالة عربية واضحة + زر إعادة المحاولة — بلا سبينر
  /// لا نهائي وبلا شاشة فارغة عند فشل تهيئة الملف.
  Widget _buildPreviewError(AppSemanticColors semantic) {
    return Container(
      color: semantic.mediaScrim,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.videocam_off_outlined,
              size: 44, color: semantic.mediaForeground.withValues(alpha: 0.6)),
          const SizedBox(height: 10),
          Text(
            _initError ?? 'تعذر تهيئة المعاينة',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: semantic.mediaForeground),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _initPlayer,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }

  // ───────────────────────── المعاينة ─────────────────────────
  Widget _buildPreviewCard(AppSemanticColors semantic) {
    final c = _controller;
    final ar = _info?.effectiveAspectRatio;
    final ratio = (ar != null && ar > 0) ? ar : 16 / 9;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: semantic.mediaScrim,
        border: Border.all(
            color: context.mediaAccentColor.withValues(alpha: 0.35)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            // أبعاد المعاينة تُحسب بدقة من النسبة الفعالة والسقف الأقصى —
            // لا قيود تفرض شكلًا على ratio ثابت، فلا يظهر تشويه.
            Builder(builder: (context) {
              final maxPreviewW =
                  MediaQuery.sizeOf(context).width - 32 - 28; // هوامش القائمة والبطاقة
              final fit = fitWithin(
                sourceAspect: ratio,
                maxWidth: maxPreviewW,
                maxHeight: 320,
              );
              return SizedBox(
                width: fit.width,
                height: fit.height,
                child: _initError != null
                    ? _buildPreviewError(semantic)
                    : _initialized && c != null
                        ? VideoPlayer(c)
                        : Center(
                            child: CircularProgressIndicator(
                              color: semantic.mediaAccent,
                              strokeWidth: 2,
                            ),
                          ),
              );
            }),
            Container(
              color: semantic.mediaScrim,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    tooltip: _playing(c) ? 'إيقاف مؤقت' : 'تشغيل',
                    icon: Icon(
                      _playing(c) ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      color: semantic.mediaForeground,
                      size: 28,
                    ),
                    onPressed: c == null || !_initialized
                        ? null
                        : () {
                            setState(() {});
                            if (c.value.isPlaying) {
                              c.pause();
                            } else {
                              c.play();
                            }
                          },
                  ),
                  IconButton(
                    tooltip: 'إعادة من البداية',
                    icon: Icon(Icons.replay_rounded,
                        color: semantic.mediaForeground, size: 24),
                    onPressed: c == null || !_initialized
                        ? null
                        : () async {
                            await c.seekTo(Duration.zero);
                            await c.play();
                            if (mounted) setState(() {});
                          },
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    _volumeMuted ? Icons.volume_off : Icons.volume_up,
                    color: semantic.mediaForeground.withValues(alpha: 0.8),
                    size: 20,
                  ),
                  Expanded(
                    child: Slider(
                      value: _volume,
                      onChanged: c == null || !_initialized
                          ? null
                          : (v) {
                              setState(() => _volume = v);
                              if (v > 0) _savedVolume = v;
                              c.setVolume(v);
                            },
                    ),
                  ),
                  IconButton(
                    tooltip: _volumeMuted ? 'إلغاء الكتم' : 'كتم',
                    icon: Icon(
                      _volumeMuted ? Icons.volume_up : Icons.volume_off_rounded,
                      color: semantic.mediaForeground,
                      size: 20,
                    ),
                    onPressed: c == null || !_initialized
                        ? null
                        : () {
                            if (_volumeMuted) {
                              setState(() => _volume = _savedVolume);
                              c.setVolume(_savedVolume);
                            } else {
                              setState(() {
                                _savedVolume = _volume == 0 ? 1 : _volume;
                                _volume = 0;
                              });
                              c.setVolume(0);
                            }
                          },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _playing(VideoPlayerController? c) =>
      _initialized && c != null && c.value.isPlaying;

  bool get _volumeMuted => _volume <= 0.001;

  // ───────────────────────── معلومات الملف ─────────────────────────
  Widget _buildInfoCard(AppSemanticColors semantic) {
    final info = _info;
    final rows = <MapEntry<String, String>>[
      MapEntry('الحجم', _fmtBytes(widget.videoFile.lengthSync())),
      MapEntry('المدة', _fullDuration > 0 ? _fmtMs(_fullDuration) : '—'),
      MapEntry(
        'الأبعاد',
        (info?.width != null && info?.height != null)
            ? '${info!.width} × ${info.height}'
            : '—',
      ),
      MapEntry('النسبة', _aspectLabel()),
      const MapEntry('معدل الإطارات', 'غير متوفرة على هذا الجهاز'),
      MapEntry(
        'الصيغة',
        widget.videoFile.path.split('.').last.toUpperCase(),
      ),
    ];
    return _card(
      semantic,
      title: 'معلومات الفيديو',
      icon: Icons.info_outline_rounded,
      child: _infoLoading
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: LinearProgressIndicator(minHeight: 2),
            )
          : Column(
              children: [
                for (final row in rows)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(row.key,
                            style: TextStyle(
                                fontSize: 12.5, color: semantic.textSecondary)),
                        Text(row.value,
                            style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: semantic.textPrimary)),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }

  // ───────────────────────── القص ─────────────────────────
  Widget _buildTrimCard(AppSemanticColors semantic) {
    final canTrim = _fullDuration > 1000 && !_infoLoading;
    return _card(
      semantic,
      title: 'قص الفيديو (اختياري)',
      icon: Icons.content_cut_rounded,
      trailing: _isTrimmed
          ? TextButton(
              onPressed: () => setState(() {
                _trimStart = 0;
                _trimEnd = _fullDuration;
              }),
              child: const Text('مسح القص'),
            )
          : null,
      child: !canTrim
          ? Text(
              _infoLoading ? 'جاري قراءة المدة…' : 'تعذر تحديد مدة الفيديو للقص',
              style: TextStyle(fontSize: 12.5, color: semantic.textTertiary),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RangeSlider(
                  min: 0,
                  max: _fullDuration,
                  values: RangeValues(_trimStart, _trimEnd),
                  labels: RangeLabels(_fmtMs(_trimStart), _fmtMs(_trimEnd)),
                  onChanged: (v) {
                    // حد أدنى ثانية واحدة للجزء المقصوص
                    var start = v.start;
                    var end = v.end;
                    if (end - start < 1000) {
                      if (start != _trimStart) {
                        start = end - 1000;
                      } else {
                        end = start + 1000;
                      }
                    }
                    setState(() {
                      _trimStart = start.clamp(0, _fullDuration);
                      _trimEnd = end.clamp(0, _fullDuration);
                    });
                  },
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _timeChip(semantic, 'من ${_fmtMs(_trimStart)}'),
                    _timeChip(
                        semantic, 'الجزء ${_fmtMs(_trimmedDurationMs)}'),
                    _timeChip(semantic, 'إلى ${_fmtMs(_trimEnd)}'),
                  ],
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: OutlinedButton.icon(
                    onPressed: _controller == null || !_initialized
                        ? null
                        : () async {
                            await _controller!
                                .seekTo(Duration(milliseconds: _trimStart.round()));
                            await _controller!.play();
                          },
                    icon: const Icon(Icons.play_circle_outline_rounded,
                        size: 18),
                    label: const Text('معاينة الجزء المحدد'),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _timeChip(AppSemanticColors semantic, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: semantic.surfaceSubtle,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: semantic.borderSubtle),
      ),
      child: Text(text,
          style: TextStyle(fontSize: 11.5, color: semantic.textSecondary)),
    );
  }

  // ───────────────────────── الجودة ─────────────────────────
  Widget _buildQualityCard(AppSemanticColors semantic) {
    final options = <(CompressionQuality, String, String)>[
      (CompressionQuality.high, 'جودة عالية', 'حتى 1080p — أقل ضغطًا'),
      (CompressionQuality.medium, 'متوازنة (موصى بها)', 'حتى 720p — حجم/جودة متوازنة'),
      (CompressionQuality.low, 'اقتصادية', 'حتى 480p — أصغر حجم لشبكات بطيئة'),
    ];
    return _card(
      semantic,
      title: 'مستوى الجودة',
      icon: Icons.hd_rounded,
      child: Column(
        children: [
          for (final (q, title, subtitle) in options)
            InkWell(
              onTap: () => setState(() => _quality = q),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: _quality == q
                      ? semantic.brandContainer.withValues(alpha: 0.35)
                      : semantic.surfaceSubtle,
                  border: Border.all(
                    color: _quality == q
                        ? context.mediaAccentColor.withValues(alpha: 0.6)
                        : semantic.borderSubtle,
                    width: _quality == q ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _quality == q
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      size: 20,
                      color: _quality == q
                          ? context.mediaAccentColor
                          : semantic.iconSecondary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title,
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: semantic.textPrimary)),
                          Text(subtitle,
                              style: TextStyle(
                                  fontSize: 11, color: semantic.textTertiary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              'لا يُرفع أي فيديو لدقة أعلى من مصدره — يُحفظ اتجاه الفيديو ونسبة العرض تلقائيًا.',
              style: TextStyle(fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────── الغلاف ─────────────────────────
  Widget _buildCoverCard(AppSemanticColors semantic) {
    return _card(
      semantic,
      title: 'غلاف الفيديو',
      icon: Icons.image_rounded,
      trailing: IconButton(
        tooltip: 'إعادة استخراج الإطارات',
        onPressed: _loadingFrames ? null : _extractFrames,
        icon: Icon(Icons.refresh_rounded,
            size: 20, color: semantic.iconSecondary),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_loadingFrames) ...[
            const LinearProgressIndicator(minHeight: 2),
            const SizedBox(height: 10),
          ],
          SizedBox(
            height: 104,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (var i = 0; i < _frameCandidates.length; i++)
                  _frameTile(semantic, i),
                _customCoverTile(semantic),
              ],
            ),
          ),
          if (!_loadingFrames && _frameCandidates.isEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'تعذر استخراج إطارات صالحة من هذا الفيديو — استخدم صورة مخصصة من جهازك',
              style: TextStyle(fontSize: 11, color: semantic.warning),
            ),
          ],
          const SizedBox(height: 6),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              _customCoverPath != null
                  ? 'الغلاف: صورة مخصصة (مقصوصة بنسبة الفيديو)'
                  : _selectedFrameIndex != null
                      ? 'الغلاف: الإطار ${_selectedFrameIndex! + 1} من الفيديو'
                      : 'اختر إطارًا أو صورة مخصصة — وإلا تُولَّد مصغرة من الفيديو',
              style: TextStyle(fontSize: 11, color: semantic.textTertiary),
            ),
          ),
        ],
      ),
    );
  }

  /// عرض بلاطة الإطار بنسبة الفيديو الفعالة — الإطار والفيديو دائمًا
  /// بالنسبة نفسها (extractFrame تفكّ الإطار بأبعاد الفيديو نفسه).
  double get _coverTileWidth {
    final ar = _info?.effectiveAspectRatio ?? (9 / 16);
    return (104 * ar).clamp(66.0, 150.0);
  }

  Widget _frameTile(AppSemanticColors semantic, int index) {
    final selected =
        _selectedFrameIndex == index && _customCoverPath == null;
    final tileWidth = _coverTileWidth;
    return GestureDetector(
      onTap: () => setState(() {
        _selectedFrameIndex = index;
        _customCoverPath = null;
      }),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? context.mediaAccentColor : semantic.borderSubtle,
            width: selected ? 2.5 : 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(9),
          child: Image.file(
            File(_frameCandidates[index].path),
            width: tileWidth,
            height: 104,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              width: tileWidth,
              height: 104,
              color: semantic.surfaceSubtle,
              alignment: Alignment.center,
              child: Icon(Icons.broken_image_outlined,
                  size: 22, color: semantic.iconSecondary),
            ),
          ),
        ),
      ),
    );
  }

  Widget _customCoverTile(AppSemanticColors semantic) {
    final selected = _customCoverPath != null;
    final tileWidth = _coverTileWidth;
    return GestureDetector(
      onTap: _pickCustomCover,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: semantic.surfaceSubtle,
          border: Border.all(
            color: selected ? context.mediaAccentColor : semantic.borderSubtle,
            width: selected ? 2.5 : 1,
          ),
        ),
        child: selected
            ? ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: Image.file(
                  File(_customCoverPath!),
                  width: tileWidth,
                  height: 104,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(Icons.broken_image),
                ),
              )
            : SizedBox(
                width: tileWidth,
                height: 104,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_photo_alternate_outlined,
                        size: 26, color: semantic.iconSecondary),
                    const SizedBox(height: 4),
                    Text('صورة\nمن جهازي',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 10, color: semantic.textTertiary)),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildEstimateRow(AppSemanticColors semantic) {
    final expected = _expectedBytes;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: semantic.infoContainer.withValues(alpha: 0.35),
        border: Border.all(color: semantic.infoContainer),
      ),
      child: Row(
        children: [
          Icon(Icons.data_usage_rounded,
              size: 20, color: semantic.onInfoContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              expected != null
                  ? 'الحجم المتوقع بعد الضغط: ≈ ${_fmtBytes(expected)} (تقديري ويختلف حسب المحتوى)'
                  : 'الحجم المتوقع: غير متاح قبل قراءة المدة',
              style: TextStyle(fontSize: 12, color: semantic.onInfoContainer),
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────── الأدوات ─────────────────────────
  Widget _card(
    AppSemanticColors semantic, {
    required String title,
    required IconData icon,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: semantic.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: semantic.borderSubtle),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: context.brandTextColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(title,
                    style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: semantic.textPrimary)),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _buildBottomBar(AppSemanticColors semantic) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(top: BorderSide(color: semantic.borderSubtle)),
      ),
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            TextButton.icon(
              onPressed: _isProcessing ? null : _resetToOriginal,
              icon: const Icon(Icons.restore_rounded, size: 18),
              label: const Text('استعادة الأصلية'),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: semantic.brandGradient,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: semantic.brand.withValues(alpha: 0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: semantic.brandOnGradient,
                    shadowColor: Colors.transparent,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _isProcessing ? null : _process,
                  child: const Text('اعتماد وتجهيز الفيديو',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProcessingOverlay(AppSemanticColors semantic) {
    return Material(
      color: Colors.black54,
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(32),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: semantic.cardSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: semantic.borderSubtle),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(strokeWidth: 3),
              const SizedBox(height: 14),
              Text(
                _cancelRequested ? 'جاري إيقاف الضغط…' : 'جاري تجهيز الفيديو…',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: _progress > 0 ? _progress : null,
                  minHeight: 8,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${(_progress * 100).toStringAsFixed(0)}%',
                style: TextStyle(fontSize: 12, color: semantic.textSecondary),
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: _cancelRequested ? null : _cancelProcessing,
                icon: const Icon(Icons.cancel_outlined, size: 18),
                label: const Text('إلغاء'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
