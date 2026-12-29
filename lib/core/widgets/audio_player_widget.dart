import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:qased/core/services/app_logger.dart';
import 'package:qased/core/services/media_storage_service.dart';
import 'package:qased/core/theme/app_semantic_colors.dart';
import 'package:qased/core/services/media_playback_manager.dart';

/// مشغّل صوتي مدمج لبطاقات المنشورات وصفحة التفاصيل.
///
/// تصميم v2 (إعادة تصميم البطاقات): ارتفاع يتبع المحتوى بدل الثابت القديم
/// (140px)، بلا عناصر زخرفية وهمية، وبلا حالة تحميل عالقة — النسخة السابقة
/// كانت تظهر مؤشر تحميل للأبد عند `lazy = true` (الافتراضي) لأن أحداً لم
/// يكن يطفئه. الآن يُحمَّل عند أول تشغيل فقط، وتُغلق الاشتراكات عند التخلص.
class AudioPlayerWidget extends StatefulWidget {
  final String audioUrl;

  /// عنوان قصير يظهر بجانب زر التشغيل (مثلاً: «تلاوة صوتية»).
  final String? title;

  const AudioPlayerWidget({
    super.key,
    required this.audioUrl,
    this.title,
  });

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  final String _playerId = MediaPlaybackManager.instance.newPlayerId();
  final AudioPlayer _player = AudioPlayer();

  bool _isPlaying = false;
  bool _isBuffering = false;
  bool _isError = false;
  bool _started = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  StreamSubscription<Duration>? _durationSub;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<PlayerState>? _stateSub;
  StreamSubscription<void>? _completeSub;

  @override
  void initState() {
    super.initState();
    // ربط مع المدير: مشغّل آخر يُشغَّل ⇒ يُطلب إيقاف هذا المشغّل
    MediaPlaybackManager.instance.register(_playerId, _pauseIfActive);
    _durationSub = _player.onDurationChanged.listen((d) {
      if (mounted) setState(() => _duration = d);
    });
    _positionSub = _player.onPositionChanged.listen((p) {
      if (mounted) setState(() => _position = p);
    });
    _stateSub = _player.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
          if (state == PlayerState.playing) _started = true;
        });
      }
    });
    _completeSub = _player.onPlayerComplete.listen((_) {
      MediaPlaybackManager.instance.deactivate(_playerId);
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _position = Duration.zero;
          _started = false;
        });
      }
    });
  }

  @override
  void didUpdateWidget(AudioPlayerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.audioUrl != widget.audioUrl) {
      _player.stop();
      setState(() {
        _isPlaying = false;
        _isBuffering = false;
        _isError = false;
        _started = false;
        _duration = Duration.zero;
        _position = Duration.zero;
      });
    }
  }

  /// إيقاف من قِبل المدير (دون setState — المستمع يحدث الحالة)
  void _pauseIfActive() {
    if (_isPlaying) {
      _player.pause();
    }
  }

  @override
  void dispose() {
    MediaPlaybackManager.instance.unregister(_playerId);
    _durationSub?.cancel();
    _positionSub?.cancel();
    _stateSub?.cancel();
    _completeSub?.cancel();
    _player.dispose();
    super.dispose();
  }

  Future<void> _togglePlayPause() async {
    if (_isBuffering) return;
    try {
      setState(() {
        _isError = false;
        _isBuffering = true;
      });
      if (_isPlaying) {
        MediaPlaybackManager.instance.deactivate(_playerId);
        await _player.pause();
      } else if (!_started || _position >= _duration) {
        // مصدر محلي دائم عند غياب الرابط السحابي (دون اتصال)،
        // ورابط شبكة عند توفره — يُختار حسب طبيعة المرجع فعلياً.
        await _player.play(MediaStorageService.isRemoteRef(widget.audioUrl)
            ? UrlSource(widget.audioUrl)
            : DeviceFileSource(
                MediaStorageService.stripFileScheme(widget.audioUrl),
              ));
        MediaPlaybackManager.instance.activate(_playerId);
      } else {
        MediaPlaybackManager.instance.activate(_playerId);
        await _player.resume();
      }
    } catch (e) {
      AppLogger.info('Audio play error: $e');
      if (mounted) setState(() => _isError = true);
    } finally {
      if (mounted) setState(() => _isBuffering = false);
    }
  }

  String _format(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final theme = Theme.of(context);

    if (_isError) {
      return Container(
        decoration: BoxDecoration(
          color: semantic.surfaceSubtle,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: semantic.borderSubtle),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Icon(Icons.error_outline, size: 20, color: context.errorColor),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'تعذّر تشغيل التسجيل الصوتي',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: context.errorColor,
                ),
              ),
            ),
            IconButton(
              onPressed: _togglePlayPause,
              icon: const Icon(Icons.refresh),
              color: semantic.brandText,
              tooltip: 'إعادة المحاولة',
            ),
          ],
        ),
      );
    }

    final isEnded =
        _duration > Duration.zero && _position >= _duration && !_isPlaying;

    return Semantics(
      button: true,
      label: _isPlaying ? 'إيقاف مؤقت' : 'تشغيل التسجيل الصوتي',
      child: Container(
        decoration: BoxDecoration(
          color: semantic.surfaceSubtle,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: semantic.borderSubtle),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Material(
              color: Colors.transparent,
              shape: const CircleBorder(),
              child: InkWell(
                onTap: _togglePlayPause,
                customBorder: const CircleBorder(),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: semantic.brandText,
                    boxShadow: [
                      BoxShadow(
                        color: semantic.brandText.withValues(alpha: 0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: _isBuffering
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: semantic.brandOnFilled,
                          ),
                        )
                      : Icon(
                          _isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: semantic.brandOnFilled,
                          size: 24,
                        ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.title ?? 'تلاوة صوتية',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: semantic.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${_format(_position)} / ${_format(_duration)}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: semantic.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 2.5,
                      thumbShape:
                          const RoundSliderThumbShape(enabledThumbRadius: 7),
                      overlayShape:
                          const RoundSliderOverlayShape(overlayRadius: 14),
                    ),
                    child: Slider(
                      value: _position.inMilliseconds
                          .clamp(0, _duration.inMilliseconds)
                          .toDouble(),
                      max: _duration.inMilliseconds > 0
                          ? _duration.inMilliseconds.toDouble()
                          : 1,
                      onChanged: _duration > Duration.zero
                          ? (value) => _player.seek(
                                Duration(milliseconds: value.toInt()),
                              )
                          : null,
                      activeColor: semantic.brandText,
                      inactiveColor: semantic.borderSubtle,
                    ),
                  ),
                ],
              ),
            ),
            if (isEnded) ...[
              const SizedBox(width: 4),
              Icon(Icons.replay_rounded,
                  size: 18, color: semantic.textSecondary),
            ],
          ],
        ),
      ),
    );
  }
}
