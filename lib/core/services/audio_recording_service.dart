import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'logger_service.dart';
import 'media_limits.dart';

/// حالات تسجيل الصوت
enum RecordingState {
  idle,
  recording,
  paused,
  playing,
}

/// معلومات التسجيل
class AudioRecording {
  final String id;
  final String filePath;
  final Duration duration;
  final DateTime createdAt;
  final String fileName;

  AudioRecording({
    required this.id,
    required this.filePath,
    required this.duration,
    required this.createdAt,
    required this.fileName,
  });

  /// حجم الملف بالـ MB
  double get fileSizeInMB => File(filePath).lengthSync() / (1024 * 1024);

  /// الحجم المقروء
  String get readableSize {
    final mb = fileSizeInMB;
    if (mb < 1) {
      return '${(mb * 1024).toStringAsFixed(1)} KB';
    }
    return '${mb.toStringAsFixed(1)} MB';
  }
}

/// خدمة تسجيل الصوت والتشغيل
class AudioRecordingService {
  static final AudioRecordingService _instance =
      AudioRecordingService._internal();

  factory AudioRecordingService() {
    return _instance;
  }

  AudioRecordingService._internal();

  final _logger = LoggerService();
  final _audioRecorder = AudioRecorder();
  final _audioPlayer = AudioPlayer();

  /// يُستدعى مرة واحدة عند بلوغ الحد الأقصى للتسجيل (30 دقيقة):
  /// تُوقف الخدمة التسجيل تلقائيًا وتسلّم النسخة المحفوظة للواجهة.
  void Function(AudioRecording recording)? onAutoStopped;

  RecordingState _state = RecordingState.idle;
  String? _currentRecordingPath;
  Duration _currentDuration = Duration.zero;
  final List<AudioRecording> _recordings = [];

  /// getter للحالة الحالية
  RecordingState get state => _state;

  /// getter للمسار الحالي للتسجيل
  String? get currentRecordingPath => _currentRecordingPath;

  /// getter للمدة الحالية
  Duration get currentDuration => _currentDuration;

  /// getter لقائمة التسجيلات
  List<AudioRecording> get recordings => List.from(_recordings);

  /// بدء التسجيل
  Future<bool> startRecording() async {
    try {
      if (_state != RecordingState.idle) {
        _logger.warning('⚠️ التسجيل قيد الاستخدام بالفعل');
        return false;
      }

      // التحقق من الصلاحيات
      if (!await _audioRecorder.hasPermission()) {
        _logger.error('❌ لا توجد صلاحيات للتسجيل الصوتي');
        return false;
      }

      // الحصول على مسار التخزين
      final dir = await getApplicationDocumentsDirectory();
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final fileName = 'poem_$timestamp.m4a';
      _currentRecordingPath = '${dir.path}/$fileName';

      // بدء التسجيل
      await _audioRecorder.start(
        RecordConfig(encoder: AudioEncoder.aacLc),
        path: _currentRecordingPath!,
      );

      _state = RecordingState.recording;
      _currentDuration = Duration.zero;

      // تحديث المدة
      _updateDuration();

      _logger.info('🎤 بدأ التسجيل: $_currentRecordingPath');
      return true;
    } catch (e) {
      _logger.error('❌ خطأ في بدء التسجيل', e);
      return false;
    }
  }

  /// إيقاف مؤقت للتسجيل
  Future<bool> pauseRecording() async {
    try {
      if (_state != RecordingState.recording) {
        _logger.warning('⚠️ لا يوجد تسجيل قيد التشغيل');
        return false;
      }

      await _audioRecorder.pause();
      _state = RecordingState.paused;

      _logger.info('⏸️ تم إيقاف التسجيل مؤقتاً');
      return true;
    } catch (e) {
      _logger.error('❌ خطأ في إيقاف التسجيل', e);
      return false;
    }
  }

  /// استئناف التسجيل
  Future<bool> resumeRecording() async {
    try {
      if (_state != RecordingState.paused) {
        _logger.warning('⚠️ لا يوجد تسجيل موقوف');
        return false;
      }

      await _audioRecorder.resume();
      _state = RecordingState.recording;

      _logger.info('▶️ استئناف التسجيل');
      return true;
    } catch (e) {
      _logger.error('❌ خطأ في استئناف التسجيل', e);
      return false;
    }
  }

  /// إيقاف التسجيل وحفظ الملف
  Future<AudioRecording?> stopRecording() async {
    try {
      if (_state == RecordingState.idle) {
        _logger.warning('⚠️ لا يوجد تسجيل نشط');
        return null;
      }

      final path = await _audioRecorder.stop();
      _state = RecordingState.idle;

      if (path == null || !File(path).existsSync()) {
        _logger.error('❌ فشل في حفظ التسجيل');
        return null;
      }

      // إنشاء كائن التسجيل
      final recording = AudioRecording(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        filePath: path,
        duration: _currentDuration,
        createdAt: DateTime.now(),
        fileName: 'poem_${DateTime.now().millisecondsSinceEpoch}.m4a',
      );

      _recordings.add(recording);
      _currentRecordingPath = null;
      _currentDuration = Duration.zero;

      _logger.info('✅ تم حفظ التسجيل: ${recording.readableSize}');
      return recording;
    } catch (e) {
      _logger.error('❌ خطأ في إيقاف التسجيل', e);
      return null;
    }
  }

  /// تحديث مدة التسجيل + حد أقصى صارم (MediaLimits.audioMaxSeconds)
  void _updateDuration() async {
    while (_state == RecordingState.recording) {
      _currentDuration = _currentDuration + const Duration(milliseconds: 100);
      if (_currentDuration >=
          Duration(seconds: MediaLimits.audioMaxSeconds)) {
        _logger.info('⏹️ بلوغ الحد الأقصى للتسجيل (30 دقيقة) — إيقاف تلقائي');
        final recording = await stopRecording();
        final cb = onAutoStopped;
        if (recording != null && cb != null) cb(recording);
        return;
      }
      await Future.delayed(const Duration(milliseconds: 100));
    }
  }

  /// تشغيل التسجيل
  Future<bool> playRecording(String filePath) async {
    try {
      if (!File(filePath).existsSync()) {
        _logger.error('❌ ملف التسجيل غير موجود');
        return false;
      }

      _state = RecordingState.playing;
      await _audioPlayer.play(DeviceFileSource(filePath));

      _logger.info('🔊 تشغيل التسجيل');
      return true;
    } catch (e) {
      _logger.error('❌ خطأ في تشغيل التسجيل', e);
      _state = RecordingState.idle;
      return false;
    }
  }

  /// إيقاف التشغيل
  Future<bool> stopPlayback() async {
    try {
      await _audioPlayer.stop();
      _state = RecordingState.idle;

      _logger.info('⏹️ توقف التشغيل');
      return true;
    } catch (e) {
      _logger.error('❌ خطأ في إيقاف التشغيل', e);
      return false;
    }
  }

  /// حذف التسجيل
  Future<bool> deleteRecording(AudioRecording recording) async {
    try {
      final file = File(recording.filePath);
      if (await file.exists()) {
        await file.delete();
      }

      _recordings.removeWhere((r) => r.id == recording.id);

      _logger.info('🗑️ تم حذف التسجيل: ${recording.fileName}');
      return true;
    } catch (e) {
      _logger.error('❌ خطأ في حذف التسجيل', e);
      return false;
    }
  }

  /// الحصول على مجموع حجم التسجيلات
  double getTotalRecordingsSize() {
    double total = 0;
    for (var recording in _recordings) {
      total += recording.fileSizeInMB;
    }
    return total;
  }

  /// تنظيف الموارد
  Future<void> dispose() async {
    await _audioRecorder.dispose();
    await _audioPlayer.dispose();
    _logger.info('🧹 تم تنظيف خدمة التسجيل الصوتي');
  }
}
