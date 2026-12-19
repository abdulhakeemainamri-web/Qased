import 'dart:io';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:path_provider/path_provider.dart';
import 'local_storage_service.dart';
import 'package:qased/core/services/app_logger.dart';

class ImageCacheService {
  static final ImageCacheService _instance = ImageCacheService._internal();
  late CacheManager _cacheManager;
  final LocalStorageService _localStorage = LocalStorageService();
  
  static const String _cacheDurationKey = 'image_cache_duration_days';
  static const int _defaultCacheDays = 30;
  
  factory ImageCacheService() {
    return _instance;
  }
  
  ImageCacheService._internal() {
    _initializeCacheManager();
  }
  
  void _initializeCacheManager() {
    _cacheManager = CacheManager(
      Config(
        'qased_image_cache',
        stalePeriod: Duration(
          days: _localStorage.getInt(_cacheDurationKey) ?? _defaultCacheDays,
        ),
        maxNrOfCacheObjects: 500,
        repo: JsonCacheInfoRepository(databaseName: 'qased_image_cache'),
      ),
    );
  }
  
  Future<File> getImage(String url, {bool force = false}) async {
    try {
      if (force) {
        return await _cacheManager.getSingleFile(url);
      }
      
      final file = await _cacheManager.getSingleFile(url);
      AppLogger.info('✅ تم جلب الصورة من الـ cache: $url');
      return file;
    } catch (e) {
      AppLogger.info('❌ خطأ في جلب الصورة: $e');
      rethrow;
    }
  }
  
  Future<File?> getCachedImage(String url) async {
    try {
      final file = await _cacheManager.getFileFromCache(url);
      return file?.file;
    } catch (e) {
      AppLogger.info('⚠️ لم يتم العثور على الصورة في الـ cache: $url');
      return null;
    }
  }
  
  Future<void> removeCachedImage(String url) async {
    try {
      await _cacheManager.removeFile(url);
      AppLogger.info('✅ تم حذف الصورة من الـ cache: $url');
    } catch (e) {
      AppLogger.info('❌ خطأ في حذف الصورة: $e');
    }
  }
  
  Future<void> clearAllCache() async {
    try {
      await _cacheManager.emptyCache();
      AppLogger.info('✅ تم حذف جميع الصور المُخزنة');
    } catch (e) {
      AppLogger.info('❌ خطأ في حذف الـ cache: $e');
    }
  }
  
  Future<int> getCacheSize() async {
    try {
      // Calculate size by summing all files in the cache directory.
      final tempDir = await getTemporaryDirectory();
      final cacheDir = Directory('${tempDir.path}/qased_image_cache');

      if (!await cacheDir.exists()) {
        AppLogger.info('📊 حجم الـ cache: 0.00 MB (directory does not exist)');
        return 0;
      }

      int size = 0;
      await for (final entity in cacheDir.list(recursive: true, followLinks: false)) {
        if (entity is File) {
          try {
            size += await entity.length();
          } catch (_) {
            // ignore files that can't be read
          }
        }
      }

      AppLogger.info('📊 حجم الـ cache: ${(size / (1024 * 1024)).toStringAsFixed(2)} MB');
      return size;
    } catch (e) {
      AppLogger.info('❌ خطأ في حساب حجم الـ cache: $e');
      return 0;
    }
  }
  
  Future<void> setCacheDuration(int days) async {
    try {
      await _localStorage.saveInt(_cacheDurationKey, days);
      _initializeCacheManager();
      AppLogger.info('✅ تم تعيين مدة الـ cache إلى $days يوم');
    } catch (e) {
      AppLogger.info('❌ خطأ في تعيين مدة الـ cache: $e');
    }
  }
  
  Future<void> pruneCache() async {
    try {
      await _cacheManager.emptyCache();
      _initializeCacheManager();
      AppLogger.info('✅ تم تنظيف الـ cache');
    } catch (e) {
      AppLogger.info('❌ خطأ في تنظيف الـ cache: $e');
    }
  }
}
