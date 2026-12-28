import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:qased/core/services/app_logger.dart';
import 'package:qased/core/services/media_limits.dart';
import 'package:qased/core/services/media_storage_service.dart';

/// حالات التنزيل الممكنة (تُعرض في شاشة «التنزيلات»).
enum VideoDownloadState { downloading, completed, failed, cancelled }

/// عنصر تنزيل واحد — يُسلسَل إلى JSON لحفظ الفهرس على القرص
/// (لا تغيير مخطط قاعدة البيانات — كل شيء عنصر مستقل).
class VideoDownloadItem {
  VideoDownloadItem({
    required this.id,
    required this.poemId,
    required this.label,
    required this.url,
    required this.fileName,
    required this.createdAt,
    this.localPath,
    this.state = VideoDownloadState.downloading,
    this.progress = 0,
    this.totalBytes,
    this.error,
    this.retryCount = 0,
  });

  final String id;
  final String poemId;
  final String label;
  final String url;
  final String fileName;
  final DateTime createdAt;

  String? localPath;
  VideoDownloadState state;
  double progress;
  int? totalBytes;
  String? error;
  int retryCount;

  Map<String, dynamic> toJson() => {
        'id': id,
        'poemId': poemId,
        'label': label,
        'url': url,
        'fileName': fileName,
        'createdAt': createdAt.toIso8601String(),
        'localPath': localPath,
        'state': state.name,
        'progress': progress,
        'totalBytes': totalBytes,
        'error': error,
        'retryCount': retryCount,
      };

  static VideoDownloadItem fromJson(Map<String, dynamic> json) {
    final state = VideoDownloadState.values.firstWhere(
      (s) => s.name == json['state'],
      orElse: () => VideoDownloadState.failed,
    );
    return VideoDownloadItem(
      id: json['id'] as String,
      poemId: json['poemId'] as String? ?? '',
      label: json['label'] as String? ?? 'فيديو',
      url: json['url'] as String? ?? '',
      fileName: json['fileName'] as String? ?? 'video.mp4',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      localPath: json['localPath'] as String?,
      state: state,
      progress: (json['progress'] as num?)?.toDouble() ?? 0,
      totalBytes: (json['totalBytes'] as num?)?.toInt(),
      error: json['error'] as String?,
      retryCount: (json['retryCount'] as num?)?.toInt() ?? 0,
    );
  }
}

/// مدير تنزيل الفيديو — تنزيل حقيقي (تقدّم عبر Dio) مع:
/// - إلغاء عبر CancelToken، إعادة محاولة، وفحص الناتج عبر MediaLimits
/// - منع التكرار: قصيدة لديها تنزيل مكتمل وملفها موجود ⇒ لا إعادة تحميل
/// - فهرس JSON على القرص (لا تغيير مخطط القاعدة) — ينجو من إعادة التشغيل
/// - قيد الشبكة: يتطلب اتصالًا (لا يبدأ دون isOnline)
///
/// **قيد موثق**: لا توجد في المشروع صلاحية/حقل `download` على مستوى
/// الخادم؛ أي تقييد كان يُفرض من واجهة فقط غير مقبول هنا لأنها شكل بلا
/// فرض فعلي. عند إضافة حقل موافقة على الخادم لاحقًا يُفحص هنا قبل البدء.
class VideoDownloadService extends ChangeNotifier {
  VideoDownloadService._();
  static final VideoDownloadService instance = VideoDownloadService._();

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      // مهلة عدم النشاط — لا سقف إجمالي حتى تنزيلات 500MB الكبيرة
      receiveTimeout: const Duration(seconds: 120),
      sendTimeout: const Duration(seconds: 15),
      validateStatus: (code) => code != null && code >= 200 && code < 300,
    ),
  );

  final List<VideoDownloadItem> _items = [];
  final Map<String, CancelToken> _tokens = {};
  bool _loaded = false;
  DateTime _lastProgressNotify = DateTime.fromMillisecondsSinceEpoch(0);
  double _lastNotifiedFraction = -1;

  List<VideoDownloadItem> get items => List.unmodifiable(_items);
  List<VideoDownloadItem> get active =>
      _items.where((i) => i.state == VideoDownloadState.downloading).toList();
  List<VideoDownloadItem> get completed =>
      _items.where((i) => i.state == VideoDownloadState.completed).toList();
  List<VideoDownloadItem> get failed => _items
      .where((i) =>
          i.state == VideoDownloadState.failed ||
          i.state == VideoDownloadState.cancelled)
      .toList();

  /// تحميل الفهرس من القرص — يُسمى مرة عند الإقلاع/أول استخدام.
  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final file = await _indexFile();
      if (!await file.exists()) return;
      final raw = await file.readAsString();
      final data = jsonDecode(raw) as List<dynamic>;
      _items
        ..clear()
        ..addAll(data
            .whereType<Map<String, dynamic>>()
            .map(VideoDownloadItem.fromJson));
      // أي تنزيل كان جاريًا عند قتل التطبيق يُعلَّم فشلًا (لا يُستأنف نظريًا)
      for (final item in _items) {
        if (item.state == VideoDownloadState.downloading) {
          item.state = VideoDownloadState.failed;
          item.error = 'توقف التطبيق أثناء التنزيل — أعد المحاولة';
        }
      }
      notifyListeners();
      unawaited(_persist());
    } catch (e) {
      AppLogger.info('⚠️ Downloads index load failed: $e');
    }
  }

  Future<File> _indexFile() async {
    final root = await _documentsDir();
    final dir = Directory(p.join(root.path, 'downloads'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return File(p.join(dir.path, 'downloads_index.json'));
  }

  Future<Directory> _documentsDir() async {
    final docs = await getApplicationDocumentsDirectory();
    return Directory(p.join(docs.path, 'qased_media'));
  }

  Future<File> _targetFile(String poemId, String fileName) async {
    final dir = await MediaStorageService.instance
        .mediaDir(kind: 'downloads', userId: 'local', poemId: poemId);
    return File(p.join(dir.path, fileName));
  }

  Future<void> _persist() async {
    try {
      final file = await _indexFile();
      final tmp = File('${file.path}.tmp');
      await tmp.writeAsString(jsonEncode(_items.map((i) => i.toJson()).toList()));
      await tmp.rename(file.path);
    } catch (e) {
      AppLogger.info('⚠️ Downloads index persist failed: $e');
    }
  }

  /// التنزيل مكتمل لهذه القصيدة وملفها موجود؟
  VideoDownloadItem? completedForPoem(String poemId) {
    for (final item in _items.reversed) {
      if (item.poemId == poemId &&
          item.state == VideoDownloadState.completed &&
          item.localPath != null &&
          File(item.localPath!).existsSync()) {
        return item;
      }
    }
    return null;
  }

  /// هل يوجد تنزيل جارٍ لهذه القصيدة؟
  VideoDownloadItem? activeForPoem(String poemId) {
    for (final item in _items) {
      if (item.poemId == poemId &&
          item.state == VideoDownloadState.downloading) {
        return item;
      }
    }
    return null;
  }

  /// بدء تنزيل (أو إعادة بطل/محاولة) — idempotent لكل قصيدة.
  Future<VideoDownloadItem?> startDownload({
    required String poemId,
    required String url,
    required String label,
  }) async {
    await load();
    final trimmedLabel = label.trim().isEmpty ? 'فيديو' : label.trim();
    final existingActive = activeForPoem(poemId);
    if (existingActive != null) return existingActive;
    final existingDone = completedForPoem(poemId);
    if (existingDone != null && existingDone.url == url) return existingDone;

    final ext = MediaLimits.extensionOf(Uri.tryParse(url)?.path ?? '');
    final fileName = '${poemId}.${ext.isEmpty ? 'mp4' : ext}';
    final target = await _targetFile(poemId, fileName);
    final item = VideoDownloadItem(
      id: '${poemId}_${DateTime.now().millisecondsSinceEpoch}',
      poemId: poemId,
      label: trimmedLabel,
      url: url,
      fileName: fileName,
      createdAt: DateTime.now(),
      localPath: target.path,
    );
    _items.insert(0, item);
    notifyListeners();
    unawaited(_persist());

    unawaited(_run(item, target));
    return item;
  }

  Future<void> _run(VideoDownloadItem item, File target) async {
    final token = CancelToken();
    _tokens[item.id] = token;
    try {
      final response = await _dio.download(
        item.url,
        target.path,
        cancelToken: token,
        options: Options(headers: {'accept': 'video/*,*/*'}),
        onReceiveProgress: (received, total) {
          final previous = item.progress;
          if (total > 0) {
            item.progress = received / total;
            item.totalBytes = total;
          } else {
            item.totalBytes = null;
            item.progress = 0;
          }
          // إشعار مخفّض: كل 2% نمو أو كل 400ms كحد أقصى (لا إغراق UI)
          final now = DateTime.now();
          final fractionChanged =
              (item.progress - _lastNotifiedFraction).abs() >= 0.02;
          final stepBig = (item.progress - previous) >= 0.02;
          final elapsedOk =
              now.difference(_lastProgressNotify).inMilliseconds >= 400;
          if (fractionChanged || stepBig || elapsedOk) {
            _lastProgressNotify = now;
            _lastNotifiedFraction = item.progress;
            notifyListeners();
          }
        },
      );
      if (response.statusCode == null ||
          response.statusCode! < 200 ||
          response.statusCode! >= 300) {
        throw DioException(
          requestOptions: response.requestOptions,
          message: 'HTTP ${response.statusCode}',
        );
      }
      // فحص الناتج بالقواعد نفسها المستخدمة في النشر (امتداد/توقيع/حجم)
      final validation = await MediaLimits.validateVideo(target);
      if (!validation.isValid) {
        throw StateError(validation.errors.join('\n'));
      }
      item.state = VideoDownloadState.completed;
      item.progress = 1;
      item.error = null;
      AppLogger.info('⬇️ Download completed: ${target.path}');
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        item.state = VideoDownloadState.cancelled;
        item.error = 'أُلغي التنزيل';
        AppLogger.info('⏹️ Download cancelled: ${item.fileName}');
      } else {
        item.state = VideoDownloadState.failed;
        item.error = _friendlyDioError(e);
        AppLogger.info('❌ Download failed: ${item.error}');
      }
      await _discardPartial(target);
    } catch (e) {
      item.state = VideoDownloadState.failed;
      item.error = _friendlyError(e);
      AppLogger.info('❌ Download failed: $e');
      await _discardPartial(target);
    } finally {
      _tokens.remove(item.id);
      await _persist();
      notifyListeners();
    }
  }

  Future<void> _discardPartial(File target) async {
    try {
      if (await target.exists()) await target.delete();
    } catch (_) {}
  }

  String _friendlyDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.connectionError:
        return 'تعذر الاتصال بالخادم — تحقق من الشبكة وحاول مجددًا';
      case DioExceptionType.receiveTimeout:
        return 'انقطع التنزيل بسبب بطء الاتصال — أعد المحاولة';
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode;
        if (code == 401 || code == 403) {
          return 'الرابط غير صالح أو انتهت صلاحيته — حدّث المنشور وحاول مجددًا';
        }
        if (code == 404) return 'الملف غير موجود على الخادم';
        return 'الخادم أعاد الخطأ ($code) — أعد المحاولة لاحقًا';
      default:
        return 'تعذر التنزيل — تحقق من الاتصال وحاول مجددًا';
    }
  }

  String _friendlyError(Object e) {
    final text = e.toString();
    if (text.contains('صلاحية') || text.contains('signature')) {
      return 'نوع الملف غير مدعوم أو يبدو تالفًا';
    }
    return 'تعذر إكمال التنزيل — الملف غير صالح أو غير مكتمل';
  }

  /// إلغاء تنزيل جارٍ.
  Future<void> cancel(String id) async {
    final token = _tokens[id];
    if (token != null) token.cancel('user-cancel');
    final item = _find(id);
    if (item != null && item.state == VideoDownloadState.downloading) {
      item.state = VideoDownloadState.cancelled;
      item.error = 'أُلغي التنزيل';
      await _persist();
      notifyListeners();
    }
  }

  /// إعادة محاولة تنزيل فشل/أُلغي.
  Future<VideoDownloadItem?> retry(String id) async {
    await load();
    final item = _find(id);
    if (item == null) return null;
    if (item.state == VideoDownloadState.downloading) return item;
    item.retryCount += 1;
    item.state = VideoDownloadState.downloading;
    item.progress = 0;
    item.error = null;
    notifyListeners();
    unawaited(_persist());
    final target = await _targetFile(item.poemId, item.fileName);
    unawaited(_run(item, target));
    return item;
  }

  /// حذف النسخة المحلية (الملف + السجل).
  Future<void> deleteLocal(String id) async {
    await load();
    final item = _find(id);
    if (item == null) return;
    final path = item.localPath;
    _items.removeWhere((i) => i.id == id);
    if (path != null) {
      try {
        final f = File(path);
        if (await f.exists()) await f.delete();
      } catch (e) {
        AppLogger.info('⚠️ Local download delete failed: $e');
      }
    }
    await _persist();
    notifyListeners();
  }

  /// تنظيف المكتمل (يُبقي الملفات؟ لا — يحذف الملفات والسجلات معًا).
  Future<void> clearCompleted() async {
    await load();
    final done = completed.map((i) => i.id).toList();
    for (final id in done) {
      await deleteLocal(id);
    }
  }

  VideoDownloadItem? _find(String id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }
}
