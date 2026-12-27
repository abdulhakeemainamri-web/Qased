import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qased/core/services/app_logger.dart';
import 'package:qased/core/services/media_storage_service.dart';
import 'package:qased/core/theme/app_semantic_colors.dart';
import 'package:video_player/video_player.dart';
import 'package:qased/core/services/media_playback_manager.dart';

/// مشغّل فيديو مدمج لبطاقات المنشورات وصفحة التفاصيل.
///
/// إصلاحات v2 (إعادة تصميم البطاقات):
/// - لا ارتفاع ثابت (كان 240px قسراً فيُقصّ أو يُمدّد حسب نسبة الفيديو)؛
///   العرض الآن يتبع نسبة أبعاد الفيديو الحقيقية مقيّدة بين 1:1 و 16:9.
/// - وضع `lazy` الحقيقي: في المغذية لا يُنشأ المتحكم ولا يُحمَّل الفيديو
///   إلا عند نقر زر التشغيل (أداء التمرير + بيانات)، بينما صفحة التفاصيل
///   تمرّر `lazy: false` فيبدأ فوراً كما كان.
/// - شارة مدة تظهر أثناء الإيقاف المؤقت، وحالات تحميل/خطأ بنفس أبعاد المشغّل.
class VideoPlayerWidget extends StatefulWidget {
  final String videoUrl;
  final bool lazy;

  const VideoPlayerWidget({
    super.key,
    required this.videoUrl,
    this.lazy = true,
  });

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  final String _playerId = MediaPlaybackManager.instance.newPlayerId();
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _isPlaying = false;
  bool _isError = false;
  bool _isStarting = false;
  bool _showControls = true;

  static const double _radius = 14;
  static const double _placeholderRatio = 16 / 9;

  @override
  void initState() {
    super.initState();
    // ربط مع المدير: مشغّل آخر يُشغَّل ⇒ يُطلب إيقاف هذا المشغّل
    MediaPlaybackManager.instance.register(_playerId, _pauseIfActive);
    if (!widget.lazy) {
      _createAndInitialize();
    }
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
      });
      if (!widget.lazy) _createAndInitialize();
    }
  }

  void _onVideoStateChanged() {
    if (!mounted) return;
    final controller = _controller;
    if (controller == null) return;
    setState(() {
      _isPlaying = controller.value.isPlaying;
    });
  }

  @override
  void dispose() {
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
  }

  String _formatDuration(Duration duration) {
    final h = duration.inHours;
    final m = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  double get _displayRatio {
    final controller = _controller;
    if (controller == null || !_isInitialized) return _placeholderRatio;
    final ratio = controller.value.aspectRatio;
    if (ratio.isNaN || ratio.isInfinite || ratio <= 0) {
      return _placeholderRatio;
    }
    // تقييد النسبة بين 9:16 (عمودي) و 16:9 (أفقي): قبل كانت القيود
    // تفرض ≥ 1.0 فتتعرض الفيديوهات العمودية للتمدّد — تشويه ممنوع.
    // الحدود تحبس القصوى فقط دون distortion؛ AspectRatio يطابق الحاوية
    // بالضبط نسبة الفيديو، فلا قصّ ولا تمدّد.
    return ratio.clamp(9 / 16, _placeholderRatio);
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

  Widget _shell({required Widget child, double ratio = _placeholderRatio}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_radius),
        color: context.semanticColors.mediaScrim,
        border: Border.all(
          color: context.mediaAccentColor.withValues(alpha: 0.35),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_radius),
        child: AspectRatio(aspectRatio: ratio, child: child),
      ),
    );
  }

  Widget _buildPlaceholder() {
    final semantic = context.semanticColors;
    return _shell(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.videocam_outlined,
            size: 72,
            color: semantic.mediaForeground.withValues(alpha: 0.25),
          ),
          _playButton(context, size: 68),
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
    );
  }

  Widget _buildLoadingState() {
    final semantic = context.semanticColors;
    return _shell(
      child: Center(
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
    );
  }

  Widget _buildErrorState() {
    final semantic = context.semanticColors;
    return _shell(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 40, color: context.errorColor),
            const SizedBox(height: 10),
            Text(
              'خطأ في تحميل الفيديو',
              style: TextStyle(fontSize: 13, color: context.errorColor),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () {
                setState(() => _isError = false);
                _createAndInitialize();
              },
              icon: Icon(Icons.refresh, size: 16, color: semantic.mediaAccent),
              label: Text('إعادة المحاولة',
                  style: TextStyle(color: semantic.mediaAccent)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
        onTap: () => setState(() => _showControls = !_showControls),
        child: Stack(
          alignment: Alignment.center,
          children: [
            VideoPlayer(controller),
            if (!_isPlaying && _showControls) _playButton(context, size: 68),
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
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      if (_isPlaying)
                        InkWell(
                          onTap: _togglePlayPause,
                          customBorder: const CircleBorder(),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: semantic.brandGradient,
                            ),
                            child: Icon(
                              Icons.pause_rounded,
                              color: semantic.brandOnGradient,
                              size: 20,
                            ),
                          ),
                        ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                trackHeight: 3,
                                thumbShape: const RoundSliderThumbShape(
                                    enabledThumbRadius: 6, elevation: 0),
                                overlayShape: const RoundSliderOverlayShape(
                                    overlayRadius: 12),
                              ),
                              child: Slider(
                                value: position.inMilliseconds
                                    .clamp(0, duration.inMilliseconds)
                                    .toDouble(),
                                max: duration.inMilliseconds > 0
                                    ? duration.inMilliseconds.toDouble()
                                    : 1,
                                onChanged: (value) => controller.seekTo(
                                  Duration(milliseconds: value.toInt()),
                                ),
                                activeColor: semantic.mediaAccent,
                                inactiveColor: semantic.mediaForeground
                                    .withValues(alpha: 0.25),
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _formatDuration(position),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: semantic.mediaForeground
                                        .withValues(alpha: 0.9),
                                  ),
                                ),
                                Text(
                                  _formatDuration(duration),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: semantic.mediaForeground
                                        .withValues(alpha: 0.9),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: _enterFullScreen,
                        icon: Icon(
                          Icons.fullscreen,
                          color: semantic.mediaForeground,
                          size: 22,
                        ),
                        tooltip: 'ملء الشاشة',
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

  const FullScreenVideoPlayer({
    super.key,
    required this.controller,
    required this.onExit,
    this.playerId,
  });

  @override
  State<FullScreenVideoPlayer> createState() => _FullScreenVideoPlayerState();
}

class _FullScreenVideoPlayerState extends State<FullScreenVideoPlayer> {
  bool _showControls = true;
  late Future<void> _initializeFuture;

  @override
  void initState() {
    super.initState();
    _initializeFuture = widget.controller.initialize();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    final h = duration.inHours;
    final m = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    return GestureDetector(
      onTap: () => setState(() => _showControls = !_showControls),
      child: Scaffold(
        backgroundColor: semantic.mediaScrim,
        body: FutureBuilder<void>(
          future: _initializeFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return Center(
                child: CircularProgressIndicator(color: semantic.mediaAccent),
              );
            }
            final controller = widget.controller;
            return Stack(
              alignment: Alignment.center,
              children: [
                AspectRatio(
                  aspectRatio: controller.value.aspectRatio,
                  child: VideoPlayer(controller),
                ),
                if (_showControls)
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
                        if (!controller.value.isPlaying)
                          Material(
                            color: Colors.transparent,
                            shape: const CircleBorder(),
                            child: InkWell(
                              onTap: () async {
                                final id = widget.playerId;
                                if (id != null) {
                                  MediaPlaybackManager.instance.activate(id);
                                }
                                await controller.play();
                                if (mounted) setState(() {});
                              },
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
                                  Icons.play_arrow_rounded,
                                  color: semantic.brandOnGradient,
                                  size: 44,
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
                              SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  trackHeight: 4,
                                  thumbShape: const RoundSliderThumbShape(
                                      enabledThumbRadius: 8, elevation: 0),
                                ),
                                child: Slider(
                                  value: controller.value.position.inMilliseconds
                                      .clamp(
                                          0,
                                          controller
                                              .value.duration.inMilliseconds)
                                      .toDouble(),
                                  max: controller.value.duration.inMilliseconds >
                                          0
                                      ? controller.value.duration.inMilliseconds
                                          .toDouble()
                                      : 1,
                                  onChanged: (value) {
                                    controller.seekTo(Duration(
                                        milliseconds: value.toInt()));
                                    setState(() {});
                                  },
                                  activeColor: semantic.mediaAccent,
                                  inactiveColor: semantic.mediaForeground
                                      .withValues(alpha: 0.25),
                                ),
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _formatDuration(
                                        controller.value.position),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: semantic.mediaForeground
                                          .withValues(alpha: 0.9),
                                    ),
                                  ),
                                  Text(
                                    _formatDuration(
                                        controller.value.duration),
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
            );
          },
        ),
      ),
    );
  }
}
