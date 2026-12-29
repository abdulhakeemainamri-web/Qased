import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/profile/profile_screen.dart';
import '../providers/auth_provider.dart';

/// نقطة النقر المركزية على هوية مستخدم في أي مكان في التطبيق.
///
/// القاعدة: التنقل بالمعرّف الثابت فقط — لا بالاسم النصي أبدًا.
/// الضغط على معرّف المستخدم الحالي يفتح صفحته كمالك؛ لغيره يفتحها كزائر
/// (دون زر «تعديل الملف الشخصي» أو تبويبات المحفوظات/الإعجابات).
Future<void> openProfile(BuildContext context, String userId) {
  final currentId = context.read<AuthProvider>().currentUser?.id;
  final isSelf = currentId != null && currentId == userId;
  return Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => ProfileScreen(userId: isSelf ? null : userId),
    ),
  );
}

/// هل يمكن فتح الملف الشخصي لهذا المعرّف؟ (لا هوية صلبة ⇒ لا تنقل)
bool canOpenProfile(String? userId) =>
    userId != null && userId.trim().isNotEmpty;
