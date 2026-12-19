import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import 'logger_service.dart';

/// معلومات الصورة المختارة
class PickedImageInfo {
  final File file;
  final String fileName;
  final int sizeInBytes;
  final String mimeType;

  PickedImageInfo({
    required this.file,
    required this.fileName,
    required this.sizeInBytes,
    required this.mimeType,
  });

  /// الحجم المقروء
  String get readableSize {
    final mb = sizeInBytes / (1024 * 1024);
    if (mb < 1) {
      return '${(sizeInBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${mb.toStringAsFixed(1)} MB';
  }
}

/// معلومات تقدم الرفع
class UploadProgress {
  final int bytesTransferred;
  final int totalBytes;

  UploadProgress({
    required this.bytesTransferred,
    required this.totalBytes,
  });

  /// نسبة التقدم (من 0 إلى 1)
  double get progress => totalBytes > 0 ? bytesTransferred / totalBytes : 0;

  /// نسبة التقدم كنسبة مئوية
  int get progressPercent => (progress * 100).toInt();
}

/// خدمة رفع الصور
class ImageUploadService {
  static final ImageUploadService _instance = ImageUploadService._internal();

  factory ImageUploadService() {
    return _instance;
  }

  ImageUploadService._internal();

  final _logger = LoggerService();
  final _imagePicker = ImagePicker();
  final _storage = FirebaseStorage.instance;

  /// الحد الأقصى لحجم الصورة (بالـ MB)
  static const int maxImageSizeMB = 10;

  /// الجودة المطلوبة للضغط (0-100)
  static const int compressionQuality = 85;

  /// اختيار صورة من الاستديو
  Future<PickedImageInfo?> pickImageFromGallery() async {
    try {
      _logger.info('📸 فتح استديو الصور...');

      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: compressionQuality,
      );

      if (pickedFile == null) {
        _logger.info('ℹ️ تم إلغاء اختيار الصورة');
        return null;
      }

      return _createImageInfo(pickedFile);
    } catch (e) {
      _logger.error('❌ خطأ في اختيار الصورة من الاستديو', e);
      return null;
    }
  }

  /// التقاط صورة من الكاميرا
  Future<PickedImageInfo?> pickImageFromCamera() async {
    try {
      _logger.info('📷 فتح الكاميرا...');

      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: compressionQuality,
      );

      if (pickedFile == null) {
        _logger.info('ℹ️ تم إلغاء التقاط الصورة');
        return null;
      }

      return _createImageInfo(pickedFile);
    } catch (e) {
      _logger.error('❌ خطأ في التقاط الصورة من الكاميرا', e);
      return null;
    }
  }

  /// إنشاء معلومات الصورة
  PickedImageInfo _createImageInfo(XFile pickedFile) {
    final file = File(pickedFile.path);
    final sizeInBytes = file.lengthSync();

    return PickedImageInfo(
      file: file,
      fileName: pickedFile.name,
      sizeInBytes: sizeInBytes,
      mimeType: pickedFile.mimeType ?? 'image/jpeg',
    );
  }

  /// التحقق من حجم الصورة
  bool validateImageSize(PickedImageInfo imageInfo) {
    final sizeMB = imageInfo.sizeInBytes / (1024 * 1024);

    if (sizeMB > maxImageSizeMB) {
      _logger.warning(
        '⚠️ حجم الصورة ${sizeMB.toStringAsFixed(1)} MB أكبر من الحد المسموح ($maxImageSizeMB MB)',
      );
      return false;
    }

    _logger.info('✅ تم التحقق من حجم الصورة: ${imageInfo.readableSize}');
    return true;
  }

  /// رفع الصورة إلى Firebase Storage
  Future<String?> uploadImage({
    required PickedImageInfo imageInfo,
    required String uploadPath, // مثال: 'poems/poem_123/images'
    Function(UploadProgress)? onProgress,
  }) async {
    try {
      // التحقق من الحجم
      if (!validateImageSize(imageInfo)) {
        return null;
      }

      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final storagePath = '$uploadPath/${timestamp}_${imageInfo.fileName}';

      _logger.info('☁️ جاري رفع الصورة إلى: $storagePath');

      final reference = _storage.ref(storagePath);
      final uploadTask = reference.putFile(
        imageInfo.file,
        SettableMetadata(contentType: imageInfo.mimeType),
      );

      // مراقبة التقدم
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        final progress = UploadProgress(
          bytesTransferred: snapshot.bytesTransferred,
          totalBytes: snapshot.totalBytes,
        );

        onProgress?.call(progress);
        _logger.debug('📊 تقدم الرفع: ${progress.progressPercent}%');
      });

      // انتظار انتهاء الرفع
      await uploadTask;

      // الحصول على الـ URL
      final downloadUrl = await reference.getDownloadURL();

      _logger.info('✅ تم رفع الصورة بنجاح');
      return downloadUrl;
    } catch (e) {
      _logger.error('❌ خطأ في رفع الصورة', e);
      return null;
    }
  }

  /// رفع عدة صور
  Future<List<String>> uploadMultipleImages({
    required List<PickedImageInfo> images,
    required String uploadPath,
    Function(int current, int total, UploadProgress)? onProgress,
  }) async {
    final uploadedUrls = <String>[];

    for (int i = 0; i < images.length; i++) {
      final url = await uploadImage(
        imageInfo: images[i],
        uploadPath: uploadPath,
        onProgress: (progress) {
          onProgress?.call(i + 1, images.length, progress);
        },
      );

      if (url != null) {
        uploadedUrls.add(url);
      }
    }

    _logger.info('✅ تم رفع ${uploadedUrls.length} من ${images.length} صورة');
    return uploadedUrls;
  }

  /// حذف صورة من Firebase Storage
  Future<bool> deleteImage(String imageUrl) async {
    try {
      final reference = _storage.refFromURL(imageUrl);
      await reference.delete();

      _logger.info('🗑️ تم حذف الصورة');
      return true;
    } catch (e) {
      _logger.error('❌ خطأ في حذف الصورة', e);
      return false;
    }
  }

  /// الحصول على الصور المحفوظة محليًا
  Future<List<File>> getLocalImages() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final imagesDir = Directory('${directory.path}/images');

      if (!await imagesDir.exists()) {
        await imagesDir.create(recursive: true);
        return [];
      }

      final images = imagesDir
          .listSync()
          .whereType<File>()
          .where((file) =>
              file.path.endsWith('.jpg') ||
              file.path.endsWith('.jpeg') ||
              file.path.endsWith('.png'))
          .toList();

      _logger.info('ℹ️ عدد الصور المحفوظة محليًا: ${images.length}');
      return images;
    } catch (e) {
      _logger.error('❌ خطأ في الحصول على الصور المحفوظة', e);
      return [];
    }
  }

  /// حذف صورة محفوظة محليًا
  Future<bool> deleteLocalImage(File imageFile) async {
    try {
      if (await imageFile.exists()) {
        await imageFile.delete();
        _logger.info('🗑️ تم حذف الصورة المحفوظة محليًا');
        return true;
      }
      return false;
    } catch (e) {
      _logger.error('❌ خطأ في حذف الصورة المحفوظة', e);
      return false;
    }
  }

  /// الحصول على مساحة التخزين المستخدمة
  Future<double> getLocalStorageUsed() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final imagesDir = Directory('${directory.path}/images');

      if (!await imagesDir.exists()) {
        return 0;
      }

      double totalSize = 0;
      imagesDir.listSync(recursive: true).forEach((file) {
        if (file is File) {
          totalSize += file.lengthSync();
        }
      });

      return totalSize / (1024 * 1024); // تحويل إلى MB
    } catch (e) {
      _logger.error('❌ خطأ في حساب مساحة التخزين', e);
      return 0;
    }
  }
}
