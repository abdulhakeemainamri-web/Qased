import 'dart:io';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qased/core/media/media_dimensions.dart';
import 'package:qased/core/services/app_logger.dart';
import 'package:qased/core/services/media_storage_service.dart';
import 'package:qased/core/theme/app_semantic_colors.dart';
import 'package:video_player/video_player.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:qased/core/services/media_playback_manager.dart';
import 'package:qased/core/services/video_autoplay_service.dart';
import 'package:qased/core/services/video_download_service.dart';

/// مشغّل فيديو مدمج لبطاقات المنشورات وصفحة التفاصيل.
///
/// إصلاحات v3 (عرض الفيديو في التغذية):
/// - النسبة الحقيقية للفيديو بعد التهيئة (لا قسر 16:9 ولا clamp يشوّه)،
///   مع سقف ارتفاع عبر [maxHeight] يحافظ على النسبة (يضيق العرض عند السقف).
/// - المصغرة الحقيقية (`videoThumbnail`: محلية أو سحابية) تُعرض قبل بدء
///   التشغيل وأثناء التحميل بدل أيقونة عامة — «المصغر المفقود» انتهى.
/// - مرجع محلي غير موجود يُظهر رسالة عربية واضحة مع إعادة المحاولة.
/// - وضع `lazy` حقيقي: في المغذية لا يُنشأ المتحكم ولا يُحمَّل الفيديو
///   إلا عند نقر زر التشغيل (أداء التمرير + بيانات)، بينما صفحة التفاصيل
///   تمرّر `lazy: false` فيبدأ فوراً كما كان.
/// - شارة مدة أثناء الإيقاف المؤقت، وحالات تحميل/خطأ بنفس أبعاد المشغّل.
class VideoPlayerWidget extends StatefulWidget {
  final String videoUrl;
  final bool lazy;

  /// مصغرة الفيديو (محلية أو سحابية) — تُعرض قبل بدء التشغيل بدل أيقونة
  /// عامة؛ تأتي من `PoemModel.videoThumbnail` بعد دمج poem_media.
  final String? videoThumbnail;

  /// سقف ارتفاع المشغّل داخل القائمة/البطاقة (يحافظ على النسبة دون تمديد)؛
  /// null يعني بلا سقف (نادر — للملء الثابت).
  final double? maxHeight;

  /// طلب تشغيل تلقائي — يُحترم فقط إذا سمحت سياسة الوسائط المحلية
  /// (إعداد «التشغيل التلقائي» في الوسائط)؛ وإلا يتحول لسلوك lazy.
  final bool autoplay;

  /// معرّف القصيدة — مع رابط بعيد يفعّل زر «تنزيل» حقيقي عبر مدير التنزيل.
  final String? downloadPoemId;

  /// اسم مقروء للتنزيل يظهر في شاشة «التنزيلات».
  final String? downloadLabel;

  /// نسبة أبعاد الفيديو المخزنة من نشره (عرض/ارتفاع بعد الاتجاه) —
  /// تثبّت مساحة الحاوية قبل التهيئة فلا تقفز البطاقة بعد أول إطار.
  final double? aspectRatio;

  const VideoPlayerWidget({
    super.key,
    required this.videoUrl,
    this.lazy = true,
    this.videoThumbnail,
    this.maxHeight = 480,
    this.autoplay = false,
    this.downloadPoemId,
    this.downloadLabel,
    this.aspectRatio,
  });

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget>
    with WidgetsBindingObserver {
  final String _playerId = MediaPlaybackManager.instance.newPlayerId();
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _isPlaying = false;
  bool _isError = false;
  bool _isStarting = false;
  bool _showControls = true;
  String? _errorMessage;

  /// نسبة أبعاد الملصق (المصغرة) — احتياطي قياسي يمنع 16:9 الوهمي قبل
  /// التهيئة عند غياب الأبعاد المخزنة (بيانات قديمة)؛ المصغر إطار من
  /// نفس الفيديو ⇒ نفس النسبة.
  double? _posterRatio;
  ImageStream? _posterStream;
  ImageStreamListener? _posterListener;

  /// مفتاح الحاوية لقياس نسبة ظهورها داخل نافذة العرض — أساس «تشغيل
  /// تلقائي ذكي» في التغذية: يبدأ عند ظهور ≥60% ويتوقف عند <35% أو تغطية
  /// صفحة أخرى (تفاصيل فوقنا) — فقط ما بدأناه تلقائيًا.
  final GlobalKey _viewportKey = GlobalKey(debugLabel: 'video-viewport');
  ScrollPosition? _scrollPosition;
  bool _geometryScheduled = false;
  bool _autoplayRequested = false;
  bool _autoplayOwned = false;

  /// مؤقت إخفاء التحكمات أثناء التشغيل (3.5 ثوانٍ من آخر تفاعل)
  Timer? _hideTimer;

  /// سحب المؤشر: تثبيت القيمة أثناء السحب ولا نطلب seek إلا عند الإفلات
  /// (منع عاصفة طلبات Seek + القفزات أثناء التمرير الأفقي).
  bool _seekDragging = false;
  double _seekDragMs = 0;
  bool _wasPlaying = false;
  bool _volumeMuted = false;
  double _resumeVolume = 1.0;

  static const double _radius = 14;
  static const double _placeholderRatio = 16 / 9;

  @override
  void initState() {
    super.initState();
    // ربط مع المدير: مشغّل آخر يُشغَّل ⇒ يُطلب إيقاف هذا المشغّل
    MediaPlaybackManager.instance.register(_playerId, _pauseIfActive);
    WidgetsBinding.instance.addObserver(this);
    if (widget.downloadPoemId != null) {
      VideoDownloadService.instance.load().then((_) {
        if (mounted) setState(() {});
      });
    }
    _resolvePosterRatio();
    if (widget.autoplay) {
      // التبريد التلقائي يبدأ فقط بعد تأكيد نسبة الظهور من أول إطار
      // (didChangeDependencies ← _updateViewportState) — سياسة الوسائط
      // تفحص أولًا داخل _maybeAutoplay.
    } else if (!widget.lazy) {
      _createAndInitialize();
    }
  }

  /// يقيس أبعاد المصغرة مرة واحدة — إن غابت الأبعاد المخزنة تُشتق منها
  /// النسبة الحقيقية للإطار (المصغر إطار من نفس الفيديو). لا يفعل شيئًا
  /// إن كانت النسبة مخزنة (الأفضل دائمًا) أو لا مصغرة.
  void _resolvePosterRatio() {
    if (widget.aspectRatio != null) return;
    final ref = widget.videoThumbnail?.trim();
    if (ref == null || ref.isEmpty) return;
    late final ImageProvider provider;
    if (MediaStorageService.classifyRef(ref) == MediaRefKind.localFile) {
      provider = FileImage(File(MediaStorageService.stripFileScheme(ref)));
    } else {
      // CachedNetworkImageProvider — القياس يمر من نفس كاش العرض،
      // فلا تنزيل مزدوج ولا صورتان مخزنتان لنفس البوستر.
      provider = CachedNetworkImageProvider(ref);
    }
    final stream = provider.resolve(const ImageConfiguration());
    _posterListener = ImageStreamListener(
      (info, _) {
        final w = info.image.width;
        final h = info.image.height;
        if (w > 0 && h > 0 && mounted) {
          setState(() => _posterRatio = (w / h).clamp(0.2, 5.0));
        }
      },
      onError: (_, __) {},
    );
    _posterStream = stream;
    stream.addListener(_posterListener!);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // اشتراك مرة واحدة مع موضع التمرير المحيط (إن وُجد) — لا يعمل
    // خارج قائمة قابلة للتمرير (تفاصيل/معاينة) ويبقى الفحص الأولي يعمل.
    if (_scrollPosition == null) {
      final scrollable = Scrollable.maybeOf(context);
      _scrollPosition = scrollable?.position;
      _scrollPosition?.addListener(_onScroll);
    }
    _scheduleGeometryCheck();
  }

  void _onScroll() => _scheduleGeometryCheck();

  /// فحص هندسي في الإطار التالي فقط — يمنع إغراق build بالقياسات
  /// ويمنع الحلقات (لا setState إلا عند تغيّر القرار).
  void _scheduleGeometryCheck() {
    if (_geometryScheduled || !mounted) return;
    _geometryScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _geometryScheduled = false;
      if (!mounted) return;
      _updateViewportState();
    });
  }

  double _visibleFraction() {
    final ctx = _viewportKey.currentContext;
    if (ctx == null) return 0;
    final box = ctx.findRenderObject();
    if (box is! RenderBox || !box.attached || box.size.height <= 0) return 0;
    final top = box.localToGlobal(Offset.zero).dy;
    final height = box.size.height;
    final vh = MediaQuery.sizeOf(context).height;
    final topC = top.clamp(0.0, vh);
    final bottomC = (top + height).clamp(0.0, vh);
    return ((bottomC - topC) / height).clamp(0.0, 1.0);
  }

  /// منطق «تشغيل تلقائي ذكي»:
  /// - يبدأ فقط عند ظهور ≥60% من مساحة المشغّل (وغير مغطّى بصفحة أخرى).
  /// - يتوقف عندما يصبح <35% أو عند فتح صفحة فوقنا — فقط ما بدأناه نحن
  ///   تلقائيًا؛ ما بدأه المستخدم يدويًا لا نتدخل فيه.
  /// - طلب واحد فقط لكل دورة حياة المشغّل (لا إعادة عند كل سطر scroll).
  void _updateViewportState() {
    final fraction = _visibleFraction();
    final route = ModalRoute.of(context);
    final covered = route != null && !route.isCurrent;

    if (widget.autoplay &&
        !covered &&
        _controller == null &&
        !_autoplayRequested &&
        fraction >= 0.6) {
      _autoplayRequested = true;
      _maybeAutoplay();
      return;
    }

    final c = _controller;
    if (c != null &&
        _isInitialized &&
        _autoplayOwned &&
        (covered || fraction < 0.35) &&
        c.value.isPlaying) {
      c.pause();
      MediaPlaybackManager.instance.deactivate(_playerId);
    }
  }

  /// التشغيل التلقائي: لا يُنفَّذ إلا بإذن صريح من إعداد المستخدم
  /// (الوسائط ← التشغيل التلقائي) — وإلا يبقى السلوك lazy.
  Future<void> _maybeAutoplay() async {
    final allowed = await VideoAutoplayService.instance.shouldAutoplay();
    if (!allowed || !mounted) return;
    await _createAndInitialize(autoplay: true);
    if (mounted && _controller != null) _autoplayOwned = true;
  }

  /// إيقاف من قِبل المدير (دون setState — المستمع يحدث الحالة)
  void _pauseIfActive() {
    final controller = _controller;
    if (controller == null) return;
    if (_isInitialized && controller.value.isPlaying) {
      controller.pause();
    }
  }

  Future<void> _createAndInitialize({bool autoplay = false}) async {
    // مرجع محلي غير موجود (منتقي مؤقت انتهى/مسحه النظام) — فشل فوري
    // برسالة عربية واضحة بدل مشغّل يعلق أو شاشة سوداء.
    if (MediaStorageService.classifyRef(widget.videoUrl) ==
        MediaRefKind.localFile) {
      final exists = await MediaStorageService.localRefExists(widget.videoUrl);
      if (!exists) {
        if (mounted) {
          setState(() {
            _isError = true;
            _isStarting = false;
            _errorMessage = 'الملف المحلي للفيديو لم يعد موجودًا على الجهاز';
          });
        }
        return;
      }
    }
    // اختيار المصدر حسب حالة الملف: رابط سحابي عند توفره، وإلا الملف
    // المحلي الدائم (يعمل دون اتصال) — لا اعتماد على الشبكة وحدهما.
    final controller = MediaStorageService.isRemoteRef(widget.videoUrl)
        ? VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl))
        : VideoPlayerController.file(
            File(MediaStorageService.stripFileScheme(widget.videoUrl)),
          );
    controller.addListener(_onVideoStateChanged);
    setState(() {
      _controller = controller;
      _isStarting = true;
      _isError = false;
    });
    try {
      await controller.initialize();
      if (!mounted) return;
      setState(() {
        _isInitialized = true;
        _isStarting = false;
      });
      if (autoplay) {
        MediaPlaybackManager.instance.activate(_playerId);
        await controller.play();
      }
    } catch (e) {
      AppLogger.info('Video initialization error: $e');
      if (mounted) {
        setState(() {
          _isError = true;
          _isStarting = false;
          _errorMessage = 'تعذر تشغيل الفيديو — تحقق من وجود الملف والاتصال';
        });
      }
    }
  }

  @override
  void didUpdateWidget(VideoPlayerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoUrl != widget.videoUrl) {
      _controller?.removeListener(_onVideoStateChanged);
      _controller?.dispose();
      setState(() {
        _controller = null;
        _isInitialized = false;
        _isPlaying = false;
        _isError = false;
        _isStarting = false;
        _errorMessage = null;
      });
      if (!widget.lazy) _createAndInitialize();
    }
  }

  void _onVideoStateChanged() {
    if (!mounted) return;
    final controller = _controller;
    if (controller == null) return;
    final playing = controller.value.isPlaying;
    final startedPlaying = playing && !_wasPlaying;
    _wasPlaying = playing;
    setState(() {
      _isPlaying = playing;
      // نهاية الفيديو: أظهر الزر الرئيسي (replay) دائمًا
      if (!playing) {
        _showControls = true;
        _hideTimer?.cancel();
      }
    });
    // إخفاء تلقائي يُجدول مرة واحدة عند بدء التشغيل لا في كل tick
    if (startedPlaying) _restartHideTimer();
  }

  void _restartHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(milliseconds: 3500), () {
      if (!mounted) return;
      final c = _controller;
      if (c != null && c.value.isPlaying) {
        setState(() => _showControls = false);
      }
    });
  }

  void _pokeControls() {
    setState(() => _showControls = true);
    _restartHideTimer();
  }

  /// سياسة الخلفية: عند انتقال التطبيق للوضع الخامل/الخلفي نوقف
  /// التشغيل (لا نستهلك بيانات ولا نشوشًا صوتيًا في الخلفية).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null) return;
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      if (_isInitialized && controller.value.isPlaying) {
        MediaPlaybackManager.instance.deactivate(_playerId);
        controller.pause();
      }
      _hideTimer?.cancel();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _hideTimer?.cancel();
    _scrollPosition?.removeListener(_onScroll);
    final stream = _posterStream;
    final listener = _posterListener;
    if (stream != null && listener != null) {
      stream.removeListener(listener);
    }
    MediaPlaybackManager.instance.unregister(_playerId);
    _controller?.removeListener(_onVideoStateChanged);
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _togglePlayPause() async {
    final controller = _controller;
    if (controller == null || !_isInitialized) {
      if (!_isStarting) await _createAndInitialize(autoplay: true);
      return;
    }
    try {
      HapticFeedback.mediumImpact();
      if (_isPlaying) {
        MediaPlaybackManager.instance.deactivate(_playerId);
        await controller.pause();
      } else {
        MediaPlaybackManager.instance.activate(_playerId);
        await controller.play();
      }
    } catch (e) {
      AppLogger.info('Play/Pause error: $e');
    }
    // تفاعل يدوي — أيًا كانت الوجهة؛ يمنع إعادة التبريد التلقائي
    // من بسط نفسه على قرار المستخدم (هو من يضغط، لا الخوارزمية).
    _autoplayOwned = false;
    _autoplayRequested = true;
  }

  /// هل انتهى الفيديو (الموضع بلغ النهاية مع توقف)؟
  bool get _isAtEnd {
    final c = _controller;
    if (c == null || !_isInitialized) return false;
    final d = c.value.duration;
    if (d <= Duration.zero) return false;
    return !_isPlaying &&
        c.value.position >= d - const Duration(milliseconds: 250);
  }

  Future<void> _seekRelative(Duration delta) async {
    final c = _controller;
    if (c == null || !_isInitialized) return;
    final target = c.value.position + delta;
    final duration = c.value.duration;
    final clamped = target < Duration.zero
        ? Duration.zero
        : (duration > Duration.zero && target > duration ? duration : target);
    try {
      await c.seekTo(clamped);
      _pokeControls();
    } catch (e) {
      AppLogger.info('Seek error: $e');
    }
  }

  Future<void> _replay() async {
    final c = _controller;
    if (c == null || !_isInitialized) return;
    try {
      MediaPlaybackManager.instance.activate(_playerId);
      await c.seekTo(Duration.zero);
      await c.play();
    } catch (e) {
      AppLogger.info('Replay error: $e');
    }
  }

  Future<void> _toggleMute() async {
    final c = _controller;
    if (c == null || !_isInitialized) return;
    if (_volumeMuted) {
      await c.setVolume(_resumeVolume);
      if (mounted) setState(() => _volumeMuted = false);
    } else {
      _resumeVolume = 1.0;
      await c.setVolume(0);
      if (mounted) setState(() => _volumeMuted = true);
    }
  }

  Future<void> _setSpeed(double speed) async {
    final c = _controller;
    if (c == null || !_isInitialized) return;
    try {
      await c.setPlaybackSpeed(speed);
      if (mounted) setState(() {});
    } catch (e) {
      AppLogger.info('Speed error: $e');
    }
  }

  /// زر تنزيل حقيقي — يظهر فقط مع معرّف قصيدة ورابط بعيد.
  Widget _downloadButton(BuildContext context, Color fg) {
    final poemId = widget.downloadPoemId;
    if (poemId == null || poemId.isEmpty) return const SizedBox.shrink();
    final url = widget.videoUrl;
    if (!MediaStorageService.isRemoteRef(url)) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: VideoDownloadService.instance,
      builder: (context, _) {
        final service = VideoDownloadService.instance;
        final completed = service.completedForPoem(poemId);
        final active = service.activeForPoem(poemId);
        if (completed != null) {
          return IconButton(
            tooltip: 'موجود في التنزيلات',
            icon: Icon(Icons.download_done_rounded,
                color: context.semanticColors.mediaAccent, size: 20),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            onPressed: () => _downloadSnack('الفيديو موجود في التنزيلات — يمكن تشغيله دون إنترنت'),
          );
        }
        if (active != null) {
          return IconButton(
            tooltip: 'إلغاء التنزيل',
            icon: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                value: active.progress > 0 ? active.progress : null,
                color: context.semanticColors.mediaAccent,
              ),
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            onPressed: () {
              service.cancel(active.id);
              _downloadSnack('أُلغي التنزيل');
            },
          );
        }
        return IconButton(
          tooltip: 'تنزيل الفيديو',
          icon: Icon(Icons.download_rounded, color: fg, size: 20),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          onPressed: () async {
            final item = await service.startDownload(
              poemId: poemId,
              url: url,
              label: widget.downloadLabel ?? 'فيديو',
            );
            _downloadSnack(
              item?.state == VideoDownloadState.completed
                  ? 'الفيديو موجود في التنزيلات'
                  : 'بدأ تنزيل الفيديو — تابعه من الإعدادات ← التنزيلات',
            );
            if (mounted) setState(() {});
          },
        );
      },
    );
  }

  void _downloadSnack(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.showSnackBar(SnackBar(content: Text(message)));
  }

  String _speedLabel(double speed) {
    final raw = speed.toString().replaceFirst(RegExp(r'\.0+$'), '');
    return raw.contains('.')
        ? raw.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '')
        : raw;
  }

  Widget _speedButton(BuildContext context, Color fg) {
    final c = _controller;
    final speed = c?.value.playbackSpeed ?? 1.0;
    final label = _speedLabel(speed);
    return PopupMenuButton<double>(
      tooltip: 'سرعة التشغيل',
      onSelected: _setSpeed,
      itemBuilder: (context) => [
        for (final v in const [0.5, 1.0, 1.25, 1.5, 2.0])
          PopupMenuItem(
            value: v,
            child: Row(
              children: [
                if ((v - speed).abs() < 0.01)
                  Icon(Icons.check_rounded,
                      size: 16,
                      color: context.semanticColors.mediaAccent)
                else
                  const SizedBox(width: 16),
                const SizedBox(width: 8),
                Text(v == 1.0 ? 'عادية (1x)' : '${v}x'),
              ],
            ),
          ),
      ],
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Text(
          '${label}x',
          style: TextStyle(
            color: fg,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final h = duration.inHours;
    final m = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  /// مصدر النسبة — بالأولوية: المخزّنة (فعالة بعد الضغط/الاتجاه) ← قياس
  /// البوستر (بكسلات الغلاف المقصوص بنسبة الفيديو) ← نسبة المشغّل (قد
  /// تكون أبعادًا خامًا غير مصححة بالدوران على بعض المنصات) ← 16/9.
  /// الاعتماد على المشغّل أولًا كان يقلب الحاوية عند بدء التشغيل
  /// ويشوّه الفيديوهات المسجلة بدوران (كل منشور جديد يملك النسبة
  /// المخزنة — فلا يحدث قلب أصلًا).
  /// حارس منطق صحي: أي نسبة خارج [0.25، 4.5] تعتبر معطوبة (بيانات/قياس
  /// فاسد) — نسقط إلى المصدر التالي بدل قشرة سخيفة.
  bool _saneRatio(double? r) =>
      r != null && r.isFinite && r >= 0.25 && r <= 4.5;

  double get _displayRatio {
    // 1) المخزّنة (فعالة بعد الضغط/الاتجاه): تُعتمد دائمًا — المنشورات
    //    الجديدة تملكها، فتكون الحاوية مستقرة تمامًا قبل التهيئة وبعدها.
    if (_saneRatio(widget.aspectRatio)) return widget.aspectRatio!;
    // 2) بعد التهيئة: فيديو المشغّل هو المحتوى المعروض فعلًا على الشاشة —
    //    حاويته يجب أن تطابقه (غلاف قديم مغاير النسبة لا يُثبت القشرة).
    final controller = _controller;
    if (controller != null && _isInitialized) {
      final ratio = controller.value.aspectRatio;
      if (_saneRatio(ratio)) return ratio;
    }
    // 3) قبل التهيئة فقط: قياس البوستر تقدير أفضل من 16/9 الافتراضي —
    //    يُستبدل فور التهيئة بالمصدر 2 أعلاه (قفزة وحيدة قصوى للأغلفة
    //    القديمة المخالفة للنسبة).
    if (_saneRatio(_posterRatio)) return _posterRatio!;
    return _placeholderRatio;
  }

  Widget _playButton(BuildContext context, {double size = 64}) {
    final semantic = context.semanticColors;
    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: _isStarting ? null : _togglePlayPause,
        customBorder: const CircleBorder(),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: semantic.brandGradient,
            boxShadow: [
              BoxShadow(
                color: semantic.mediaAccent.withValues(alpha: 0.45),
                blurRadius: 20,
                spreadRadius: 4,
              ),
            ],
          ),
          child: _isStarting
              ? SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: semantic.brandOnGradient,
                  ),
                )
              : Icon(
                  Icons.play_arrow_rounded,
                  color: semantic.brandOnGradient,
                  size: size * 0.55,
                ),
        ),
      ),
    );
  }

  /// حاوية تحافظ على نسبة الفيديو دائمًا مع سقف ارتفاع اختيار [maxHeight]:
  /// لا BoxFit قسري ولا قصّ — عند تجاوز السقف يضيق العرض بنسبة ثابتة.
  Widget _shell({required Widget child, double ratio = _placeholderRatio}) {
    final semanticRatio = _saneRatio(ratio) ? ratio : _placeholderRatio;
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final cap = widget.maxHeight;
        final fit = fitWithin(
          sourceAspect: semanticRatio,
          maxWidth: maxWidth,
          maxHeight: cap == null ? double.infinity : cap.toDouble(),
        );
        final height = fit.height;
        final width = fit.width;
        return Center(
          child: Container(
            key: _viewportKey,
            width: width,
            height: height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(_radius),
              color: context.semanticColors.mediaScrim,
              border: Border.all(
                color: context.mediaAccentColor.withValues(alpha: 0.35),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(_radius),
              child: child,
            ),
          ),
        );
      },
    );
  }

  /// صورة المصغرة الحقيقية للفيديو حسب طبيعة المرجع (شبكة/ملف محلي).
  /// الفشل يُظهر أيقونة الفيديو نفسها — لا كسر ولا صمت.
  Widget _poster(BuildContext context, {required Widget fallback}) {
    final ref = widget.videoThumbnail?.trim();
    if (ref == null || ref.isEmpty) return fallback;
    if (MediaStorageService.classifyRef(ref) == MediaRefKind.localFile) {
      return Image.file(
        File(MediaStorageService.stripFileScheme(ref)),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => fallback,
      );
    }
    return CachedNetworkImage(
      imageUrl: ref,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      placeholder: (context, url) => Container(color: context.semanticColors.mediaScrim),
      errorWidget: (context, url, err) => fallback,
    );
  }

  Widget _buildPlaceholder() {
    final semantic = context.semanticColors;
    final fallbackIcon = Icon(
      Icons.videocam_outlined,
      size: 72,
      color: semantic.mediaForeground.withValues(alpha: 0.25),
    );
    final hasPoster = widget.videoThumbnail?.trim().isNotEmpty ?? false;
    return _shell(
      ratio: _displayRatio,
      child: GestureDetector(
        // نقرة على أي جزء من البطاقة تبدأ التشغيل — وليست تنقلًا للتفاصيل؛
        // ويُمتص النقر هنا فلا تتسرب لبطاقة المنشور (AppCard.onTap).
        behavior: HitTestBehavior.opaque,
        onTap: _togglePlayPause,
        child: Stack(
        alignment: Alignment.center,
        fit: StackFit.expand,
        children: [
          if (hasPoster)
            _poster(context, fallback: Center(child: fallbackIcon))
          else
            Center(child: fallbackIcon),
          if (hasPoster)
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black54],
                ),
              ),
            ),
          Center(child: _playButton(context, size: 68)),
          Positioned.directional(
            textDirection: Directionality.of(context),
            bottom: 10,
            start: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: semantic.mediaScrim.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'فيديو',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: semantic.mediaForeground,
                ),
              ),
            ),
          ),
        ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    final semantic = context.semanticColors;
    final fallbackIcon = Icon(
      Icons.videocam_outlined,
      size: 48,
      color: semantic.mediaForeground.withValues(alpha: 0.25),
    );
    final hasPoster = widget.videoThumbnail?.trim().isNotEmpty ?? false;
    return _shell(
      ratio: _displayRatio,
      child: GestureDetector(
        // أثناء التهيئة: نمتص النقر (لا تنقل إلى التفاصيل ولا إعادة إنشاء)
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        child: Stack(
        alignment: Alignment.center,
        fit: StackFit.expand,
        children: [
          if (hasPoster)
            _poster(context, fallback: Center(child: fallbackIcon))
          else
            Container(color: semantic.mediaScrim),
          if (hasPoster) const ColoredBox(color: Colors.black38),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    color: semantic.mediaAccent,
                    strokeWidth: 2,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'جاري تحميل الفيديو',
                  style: TextStyle(
                    fontSize: 12,
                    color: semantic.mediaForeground.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    final semantic = context.semanticColors;
    return _shell(
      ratio: _displayRatio,
      child: GestureDetector(
        // نقر على الخلفية لا يتنقل للتفاصيل — زر إعادة المحاولة يعمل كما هو
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 40, color: context.errorColor),
            const SizedBox(height: 10),
            Text(
              _errorMessage ?? 'خطأ في تحميل الفيديو',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: context.errorColor),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _isError = false;
                  _errorMessage = null;
                });
                _createAndInitialize();
              },
              icon: Icon(Icons.refresh, size: 16, color: semantic.mediaAccent),
              label: Text('إعادة المحاولة',
                  style: TextStyle(color: semantic.mediaAccent)),
            ),
          ],
        ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _scheduleGeometryCheck();
    final controller = _controller;

    if (_isError) return _buildErrorState();

    // لم يُنشأ المتحكم بعد (وضع كسول) — غلاف تشغيل بلا أي تحميل.
    if (controller == null) return _buildPlaceholder();

    if (!_isInitialized) return _buildLoadingState();

    final semantic = context.semanticColors;
    final duration = controller.value.duration;
    final position = controller.value.position;

    return _shell(
      ratio: _displayRatio,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (_showControls) {
            setState(() => _showControls = false);
            _hideTimer?.cancel();
          } else {
            _pokeControls();
          }
        },
        child: Stack(
          alignment: Alignment.center,
          children: [
            VideoPlayer(controller),
            if (!_isPlaying && _showControls)
              _isAtEnd
                  ? Material(
                      color: Colors.transparent,
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: _replay,
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 76,
                          height: 76,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color:
                                semantic.mediaScrim.withValues(alpha: 0.72),
                            border: Border.all(
                                color: semantic.mediaAccent, width: 1.5),
                          ),
                          child: Icon(Icons.replay_rounded,
                              color: semantic.mediaForeground, size: 36),
                        ),
                      ),
                    )
                  : _playButton(context, size: 68),
            // شارة المدة أثناء الإيقاف (التحكمات تُظهر الأزمنة أصلاً عند التشغيل)
            if (!_isPlaying &&
                _showControls == false &&
                duration > Duration.zero)
              Positioned.directional(
                textDirection: Directionality.of(context),
                bottom: 10,
                end: 10,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: semantic.mediaScrim.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _formatDuration(duration),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: semantic.mediaForeground,
                    ),
                  ),
                ),
              ),
            if (_showControls)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        semantic.mediaScrim.withValues(alpha: 0.78),
                      ],
                    ),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  // صفّان مستقلان بصريًا: (١) شريط التقدم بوقتَي البداية
                  // والنهاية على طرفيه، (٢) أزرار التحكم موزعة بالتساوي —
                  // لا أحد يزاحم الآخر حتى على أضيق بطاقة (~260px).
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          SizedBox(
                            width: 36,
                            child: Text(
                              _formatDuration(_seekDragging
                                  ? Duration(milliseconds: _seekDragMs.toInt())
                                  : position),
                              textAlign: TextAlign.start,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontFeatures: const [FontFeature.tabularFigures()],
                                color: semantic.mediaForeground
                                    .withValues(alpha: 0.9),
                              ),
                            ),
                          ),
                          Expanded(
                            child: SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                trackHeight: 3,
                                thumbShape: const RoundSliderThumbShape(
                                    enabledThumbRadius: 6, elevation: 0),
                                overlayShape: const RoundSliderOverlayShape(
                                    overlayRadius: 12),
                              ),
                              child: Slider(
                                value: _seekDragging
                                    ? _seekDragMs.clamp(
                                        0, duration.inMilliseconds.toDouble())
                                    : position.inMilliseconds
                                        .clamp(0, duration.inMilliseconds)
                                        .toDouble(),
                                max: duration.inMilliseconds > 0
                                    ? duration.inMilliseconds.toDouble()
                                    : 1,
                                onChangeStart: (_) {
                                  setState(() => _seekDragging = true);
                                  _pokeControls();
                                },
                                onChanged: (value) {
                                  // تحديث الواجهة فقط أثناء السحب — لا seek لكل بكسل
                                  setState(() => _seekDragMs = value);
                                  _pokeControls();
                                },
                                onChangeEnd: (value) {
                                  final target = Duration(milliseconds: value.toInt());
                                  controller.seekTo(target).then((_) {
                                    if (mounted) {
                                      setState(() => _seekDragging = false);
                                    }
                                  }).catchError((e) {
                                    AppLogger.info('Seek error: $e');
                                    if (mounted) {
                                      setState(() => _seekDragging = false);
                                    }
                                  });
                                  _pokeControls();
                                },
                                activeColor: semantic.mediaAccent,
                                inactiveColor: semantic.mediaForeground
                                    .withValues(alpha: 0.25),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 36,
                            child: Text(
                              _formatDuration(duration),
                              textAlign: TextAlign.end,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontFeatures: const [FontFeature.tabularFigures()],
                                color: semantic.mediaForeground
                                    .withValues(alpha: 0.9),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          IconButton(
                            onPressed: _enterFullScreen,
                            icon: Icon(
                              Icons.fullscreen,
                              color: semantic.mediaForeground,
                              size: 21,
                            ),
                            tooltip: 'ملء الشاشة',
                            padding: EdgeInsets.zero,
                            constraints:
                                const BoxConstraints(minWidth: 38, minHeight: 38),
                          ),
                          IconButton(
                            onPressed: _toggleMute,
                            icon: Icon(
                              _volumeMuted
                                  ? Icons.volume_off_rounded
                                  : Icons.volume_up_rounded,
                              color: semantic.mediaForeground,
                              size: 19,
                            ),
                            tooltip: _volumeMuted ? 'إلغاء الكتم' : 'كتم',
                            padding: EdgeInsets.zero,
                            constraints:
                                const BoxConstraints(minWidth: 38, minHeight: 38),
                          ),
                          _speedButton(context, semantic.mediaForeground),
                          _downloadButton(context, semantic.mediaForeground),
                          IconButton(
                            onPressed: () =>
                                _seekRelative(-const Duration(seconds: 10)),
                            icon: Icon(Icons.replay_10_rounded,
                                color: semantic.mediaForeground, size: 22),
                            tooltip: 'إرجاع 10 ثوانٍ',
                            padding: EdgeInsets.zero,
                            constraints:
                                const BoxConstraints(minWidth: 38, minHeight: 38),
                          ),
                          IconButton(
                            onPressed: () =>
                                _seekRelative(const Duration(seconds: 10)),
                            icon: Icon(Icons.forward_10_rounded,
                                color: semantic.mediaForeground, size: 22),
                            tooltip: 'تقديم 10 ثوانٍ',
                            padding: EdgeInsets.zero,
                            constraints:
                                const BoxConstraints(minWidth: 38, minHeight: 38),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _enterFullScreen() {
    final controller = _controller;
    if (controller == null || !_isInitialized) return;
    HapticFeedback.lightImpact();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => FullScreenVideoPlayer(
          controller: controller,
          playerId: _playerId,
          preferredAspectRatio: _displayRatio,
          onExit: () => Navigator.pop(context),
        ),
        fullscreenDialog: true,
      ),
    );
  }
}

class FullScreenVideoPlayer extends StatefulWidget {
  final VideoPlayerController controller;
  final VoidCallback onExit;
  final String? playerId;

  /// النسبة المحسومة من المشغّل المصدر (مخزنة/مقيسة) — لا نعيد اشتقاقها
  /// هنا من controller (قد تكون خامًا غير مصححة بالدوران).
  final double preferredAspectRatio;

  const FullScreenVideoPlayer({
    super.key,
    required this.controller,
    required this.preferredAspectRatio,
    required this.onExit,
    this.playerId,
  });

  @override
  State<FullScreenVideoPlayer> createState() => _FullScreenVideoPlayerState();
}

class _FullScreenVideoPlayerState extends State<FullScreenVideoPlayer>
    with WidgetsBindingObserver {
  bool _showControls = true;
  late Future<void> _initializeFuture;
  Timer? _hideTimer;
  bool _volumeMuted = false;
  double _resumeVolume = 1.0;
  bool _wasPlaying = false;
  bool _seekDragging = false;
  double _seekDragMs = 0;

  @override
  void initState() {
    super.initState();
    // المتحكم مُهيّأ مسبقًا من المشغّل المضمّن — initialize مرة ثانية
    // رخيصة ولا تتأثر (video_player يعيد نفس الـ future).
    _initializeFuture = widget.controller.initialize();
    widget.controller.addListener(_onTick);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    WidgetsBinding.instance.addObserver(this);
    _restartHideTimer();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _hideTimer?.cancel();
    widget.controller.removeListener(_onTick);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _onTick() {
    if (!mounted) return;
    final c = widget.controller;
    final playing = c.value.isPlaying;
    final startedPlaying = playing && !_wasPlaying;
    _wasPlaying = playing;
    // عند التوقف/النهاية تُعرض التحكمات دائمًا
    if (!playing && !_showControls) {
      setState(() => _showControls = true);
      _hideTimer?.cancel();
      return;
    }
    if (startedPlaying) _restartHideTimer();
    setState(() {});
  }

  /// سياسة الخلفية: إيقاف عند انتقال التطبيق للخلفية.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      final c = widget.controller;
      if (c.value.isPlaying) {
        final id = widget.playerId;
        if (id != null) MediaPlaybackManager.instance.deactivate(id);
        c.pause();
      }
      _hideTimer?.cancel();
    }
  }

  void _restartHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(milliseconds: 3500), () {
      if (!mounted) return;
      if (widget.controller.value.isPlaying) {
        setState(() => _showControls = false);
      }
    });
  }

  void _toggleControls() {
    if (_showControls) {
      setState(() => _showControls = false);
      _hideTimer?.cancel();
    } else {
      setState(() => _showControls = true);
      _restartHideTimer();
    }
  }

  bool get _isAtEnd {
    final c = widget.controller;
    if (!c.value.isInitialized) return false;
    final d = c.value.duration;
    if (d <= Duration.zero) return false;
    return !c.value.isPlaying &&
        c.value.position >= d - const Duration(milliseconds: 250);
  }

  Future<void> _seekRelative(Duration delta) async {
    final c = widget.controller;
    final target = c.value.position + delta;
    final duration = c.value.duration;
    final clamped = target < Duration.zero
        ? Duration.zero
        : (duration > Duration.zero && target > duration ? duration : target);
    await c.seekTo(clamped);
    setState(() => _showControls = true);
    _restartHideTimer();
  }

  Future<void> _replay() async {
    final c = widget.controller;
    final id = widget.playerId;
    if (id != null) MediaPlaybackManager.instance.activate(id);
    await c.seekTo(Duration.zero);
    await c.play();
  }

  Future<void> _togglePlayPause() async {
    final c = widget.controller;
    HapticFeedback.mediumImpact();
    if (c.value.isPlaying) {
      final id = widget.playerId;
      if (id != null) MediaPlaybackManager.instance.deactivate(id);
      await c.pause();
    } else {
      final id = widget.playerId;
      if (id != null) MediaPlaybackManager.instance.activate(id);
      await c.play();
    }
    setState(() => _showControls = true);
    _restartHideTimer();
  }

  Future<void> _toggleMute() async {
    final c = widget.controller;
    if (_volumeMuted) {
      await c.setVolume(_resumeVolume);
      if (mounted) setState(() => _volumeMuted = false);
    } else {
      _resumeVolume = 1.0;
      await c.setVolume(0);
      if (mounted) setState(() => _volumeMuted = true);
    }
  }

  Future<void> _setSpeed(double speed) async {
    try {
      await widget.controller.setPlaybackSpeed(speed);
      if (mounted) setState(() {});
    } catch (e) {
      AppLogger.info('Fullscreen speed error: $e');
    }
  }

  String _formatDuration(Duration duration) {
    final h = duration.inHours;
    final m =
        duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s =
        duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    return Scaffold(
      backgroundColor: semantic.mediaScrim,
      body: GestureDetector(
        onTap: _toggleControls,
        child: FutureBuilder<void>(
          future: _initializeFuture,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.error_outline,
                        size: 44, color: semantic.mediaForeground),
                    const SizedBox(height: 10),
                    Text('تعذر تشغيل الفيديو',
                        style: TextStyle(
                            color: semantic.mediaForeground, fontSize: 14)),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: widget.onExit,
                      icon: const Icon(Icons.arrow_back_rounded),
                      label: const Text('عودة'),
                    ),
                  ],
                ),
              );
            }
            if (snapshot.connectionState != ConnectionState.done) {
              return Center(
                child: CircularProgressIndicator(color: semantic.mediaAccent),
              );
            }
            final controller = widget.controller;
            final duration = controller.value.duration;
            final position = controller.value.position;
            final playing = controller.value.isPlaying;
            return Stack(
              alignment: Alignment.center,
              children: [
                // النسبة الحقيقية دائمًا — بلا AspectRatio غير مقيد:
                // فيديو عمودي كان سينفجر ارتفاعه خارج الشاشة (overflow
                // أو تمدد)؛ المقاسات تُشتق من الشاشة بعكس احترافي.
                Builder(builder: (context) {
                  final size = MediaQuery.sizeOf(context);
                  final ratio = (widget.preferredAspectRatio.isFinite &&
                          widget.preferredAspectRatio > 0)
                      ? widget.preferredAspectRatio
                      : 16 / 9;
                  final fit = fitWithin(
                    sourceAspect: ratio,
                    maxWidth: size.width,
                    maxHeight: size.height,
                  );
                  return SizedBox(
                    width: fit.width,
                    height: fit.height,
                    child: VideoPlayer(controller),
                  );
                }),
                // مناطق نقر مزدوج: يمين للتقديم ويسار للإرجاع (RTL-agnostic)
                Positioned.fill(
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.translucent,
                          onDoubleTap: () =>
                              _seekRelative(-const Duration(seconds: 10)),
                          child: const SizedBox.expand(),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.translucent,
                          onDoubleTap: () =>
                              _seekRelative(const Duration(seconds: 10)),
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_showControls) ...[
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          semantic.mediaScrim.withValues(alpha: 0.75),
                          Colors.transparent,
                          semantic.mediaScrim.withValues(alpha: 0.75),
                        ],
                      ),
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                onPressed: widget.onExit,
                                icon: Icon(
                                  Icons.arrow_back_rounded,
                                  color: semantic.mediaForeground,
                                  size: 26,
                                ),
                              ),
                              Text(
                                'الفيديو كامل الشاشة',
                                style: TextStyle(
                                  color: semantic.mediaForeground,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 48),
                            ],
                          ),
                        ),
                        const Spacer(),
                        if (!playing)
                          Material(
                            color: Colors.transparent,
                            shape: const CircleBorder(),
                            child: InkWell(
                              onTap: _isAtEnd ? _replay : _togglePlayPause,
                              customBorder: const CircleBorder(),
                              child: Container(
                                width: 84,
                                height: 84,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: semantic.brandGradient,
                                  boxShadow: [
                                    BoxShadow(
                                      color: semantic.mediaAccent
                                          .withValues(alpha: 0.45),
                                      blurRadius: 24,
                                      spreadRadius: 6,
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  _isAtEnd
                                      ? Icons.replay_rounded
                                      : Icons.play_arrow_rounded,
                                  color: semantic.brandOnGradient,
                                  size: _isAtEnd ? 40 : 44,
                                ),
                              ),
                            ),
                          ),
                        const Spacer(),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                semantic.mediaScrim.withValues(alpha: 0.85),
                              ],
                            ),
                          ),
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  IconButton(
                                    onPressed: () => _seekRelative(
                                        -const Duration(seconds: 10)),
                                    icon: Icon(Icons.replay_10_rounded,
                                        color: semantic.mediaForeground,
                                        size: 26),
                                    tooltip: 'إرجاع 10 ثوانٍ',
                                  ),
                                  Expanded(
                                    child: SliderTheme(
                                      data: SliderTheme.of(context).copyWith(
                                        trackHeight: 4,
                                        thumbShape:
                                            const RoundSliderThumbShape(
                                                enabledThumbRadius: 8,
                                                elevation: 0),
                                      ),
                                      child: Slider(
                                        value: _seekDragging
                                            ? _seekDragMs.clamp(
                                                0,
                                                duration.inMilliseconds.toDouble())
                                            : position.inMilliseconds
                                                .clamp(0,
                                                    duration.inMilliseconds)
                                                .toDouble(),
                                        max: duration.inMilliseconds > 0
                                            ? duration.inMilliseconds
                                                .toDouble()
                                            : 1,
                                        onChangeStart: (_) {
                                          setState(() => _seekDragging = true);
                                        },
                                        onChanged: (value) {
                                          // واجهة فقط أثناء السحب — seek عند الإفلات
                                          setState(() {
                                            _seekDragMs = value;
                                            _showControls = true;
                                          });
                                          _restartHideTimer();
                                        },
                                        onChangeEnd: (value) {
                                          _showControls = true;
                                          _restartHideTimer();
                                          controller
                                              .seekTo(Duration(
                                                  milliseconds: value.toInt()))
                                              .then((_) {
                                            if (mounted) {
                                              setState(
                                                  () => _seekDragging = false);
                                            }
                                          }).catchError((_) {
                                            if (mounted) {
                                              setState(
                                                  () => _seekDragging = false);
                                            }
                                          });
                                        },
                                        activeColor: semantic.mediaAccent,
                                        inactiveColor: semantic.mediaForeground
                                            .withValues(alpha: 0.25),
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => _seekRelative(
                                        const Duration(seconds: 10)),
                                    icon: Icon(Icons.forward_10_rounded,
                                        color: semantic.mediaForeground,
                                        size: 26),
                                    tooltip: 'تقديم 10 ثوانٍ',
                                  ),
                                ],
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _formatDuration(_seekDragging
                                        ? Duration(
                                            milliseconds: _seekDragMs.toInt())
                                        : position),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: semantic.mediaForeground
                                          .withValues(alpha: 0.9),
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      PopupMenuButton<double>(
                                        tooltip: 'سرعة التشغيل',
                                        onSelected: _setSpeed,
                                        itemBuilder: (context) => [
                                          for (final v
                                              in const [0.5, 1.0, 1.25, 1.5, 2.0])
                                            PopupMenuItem(
                                              value: v,
                                              child: Text(v == 1.0
                                                  ? 'عادية (1x)'
                                                  : '${v}x'),
                                            ),
                                        ],
                                        child: Padding(
                                          padding:
                                              const EdgeInsets.all(8),
                                          child: Text(
                                            '${(controller.value.playbackSpeed).toString().replaceFirst(RegExp(r'\.0$'), '')}x',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: semantic.mediaForeground,
                                            ),
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: _toggleMute,
                                        icon: Icon(
                                          _volumeMuted
                                              ? Icons.volume_off_rounded
                                              : Icons.volume_up_rounded,
                                          color: semantic.mediaForeground,
                                          size: 20,
                                        ),
                                        tooltip: _volumeMuted
                                            ? 'إلغاء الكتم'
                                            : 'كتم',
                                      ),
                                    ],
                                  ),
                                  Text(
                                    _formatDuration(duration),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: semantic.mediaForeground
                                          .withValues(alpha: 0.9),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
