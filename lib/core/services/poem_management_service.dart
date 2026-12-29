import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:qased/core/data/di/service_locator.dart';
import 'package:qased/core/models/poem_model.dart';
import 'package:qased/core/providers/auth_provider.dart';
import 'package:qased/core/services/app_logger.dart';
import 'package:qased/core/services/storage_upload_service.dart';
import 'package:qased/core/services/media_storage_service.dart';
import 'package:qased/features/poem_details/edit_poem_screen.dart';

/// إدارة المنشور للمالك (تعديل/حذف) — مستعملة من البطاقة ومن صفحة
/// التفاصيل بنفس الضوابط:
///
/// - الملكية شرط أول: لا تعديل/حذف لمنشور غيرك (تتحقق هنا وفي
///   المستودع/المصدر المحلي وعبر RLS على الخادم — دفاع متطبق).
/// - الحذف: تأكيد صريح ← tombstone محلي + طابور حذف سحابي ← إلغاء
///   أي رفع معلّق للقصيدة ← حذف كائنات التخزين السحابية أفضل-جهد
///   (بعد نجاح حذف البيانات، بلا ملفات يتيمة متعمدة وبلا لمس ملفات غيرك:
///   المسارات تُشتق من روابط القصيدة نفسها وتُحذف من مجلد المالك فقط
///   بفعل سياسات الدلو).
/// - التعديل يفتح [EditPoemScreen] ويعيد النسخة المحدّثة أو null.
class PoemManagementService {
  PoemManagementService._();

  /// هل المستخدم الحالي هو مالك القصيدة؟ (poetId == حسابه المحلي)
  static bool isOwner(BuildContext context, PoemModel poem) {
    final uid = context.read<AuthProvider>().currentUser?.id;
    return uid != null && uid.isNotEmpty && uid == poem.poetId;
  }

  static void _snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontFamily: 'Cairo')),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  /// فتح شاشة التعديل — تعيد القصيدة المحدّثة عند الحفظ، null عند الإلغاء.
  static Future<PoemModel?> openEdit(
    BuildContext context,
    PoemModel poem,
  ) async {
    if (!isOwner(context, poem)) {
      _snack(context, 'لا يمكنك تعديل قصيدة لشاعر آخر');
      return null;
    }
    return Navigator.of(context).push<PoemModel>(
      MaterialPageRoute(builder: (_) => EditPoemScreen(poem: poem)),
    );
  }

  /// تأكيد وحذف آمن للقصيدة. يعيد true عند تنفيذ الحذف فعلياً.
  static Future<bool> confirmAndDelete(
    BuildContext context,
    PoemModel poem,
  ) async {
    if (!isOwner(context, poem)) {
      _snack(context, 'لا يمكنك حذف قصيدة لشاعر آخر');
      return false;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف القصيدة؟'),
        content: Text(
          'سيُحذف «${poem.title}» نهائياً من جهازك ومن السحابة '
          'مع وسائطه. لا يمكن التراجع عن هذا الإجراء.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return false;

    try {
      final locator = ServiceLocator.instance;
      // 1) tombstone محلي + طابور حذف سحابي (المصدر التشغيلي أولاً)
      await locator.poemsRepository.deletePoem(poem.id);
      // 2) إلغاء أي رفع وسائط معلّق لهذه القصيدة حتى لا تُرفع بعد حذفها
      await locator.mediaUploadManager.cancelForPoem(poem.id);
      // 2ب) تنظيف النسخ الدائمة المحلية + صفوف poem_media (لا نملك
      //     حذفًا فيزيائيًا للقصيدة — tombstone فقط — فبدون هذا تتراكم)
      await locator.poemsRepository.clearUploadedMedia(poem.id,
          types: const ['image', 'video', 'audio', 'music', 'thumbnail']);
      await MediaStorageService.deletePoemSubtree(
        userId: poem.poetId,
        poemId: poem.id,
      );
      // 3) تنظيف كائنات التخزين أفضل-جهد (روابط هذه القصيدة فقط)
      final urls = <String>[
        if (poem.videoUrl != null && poem.videoUrl!.isNotEmpty) poem.videoUrl!,
        if (poem.audioUrl != null && poem.audioUrl!.isNotEmpty) poem.audioUrl!,
        if (poem.videoThumbnail != null && poem.videoThumbnail!.isNotEmpty)
          poem.videoThumbnail!,
        ...poem.images,
      ].where((u) => u.startsWith('http')).toList();
      final paths = urls
          .map(StorageUploadService.objectPathFromSignedUrl)
          .whereType<String>()
          .toList();
      if (paths.isNotEmpty) {
        await StorageUploadService().deleteObjects(paths);
      }
      if (context.mounted) _snack(context, 'تم حذف القصيدة');
      AppLogger.info('🗑️ Poem deleted: ${poem.id}');
      return true;
    } catch (e) {
      AppLogger.info('❌ Delete poem failed: $e');
      if (context.mounted) _snack(context, 'فشل حذف القصيدة — حاول مجدداً');
      return false;
    }
  }
}
