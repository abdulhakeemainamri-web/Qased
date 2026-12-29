import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:animate_do/animate_do.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_semantic_colors.dart';
import '../../core/models/user_model.dart';
import '../../core/services/media_storage_service.dart';
import '../../core/services/storage_upload_service.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/widgets/offline_indicator.dart';
import '../../core/widgets/user_avatar.dart';
import '../../core/data/di/service_locator.dart';

class EditProfileScreen extends StatefulWidget {
  final UserModel user;

  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _usernameController;
  late TextEditingController _bioController;
  late TextEditingController _countryController;
  late TextEditingController _schoolsController;

  File? _selectedImage;
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  late StorageUploadService _storageUploadService;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _storageUploadService = StorageUploadService();
    _nameController = TextEditingController(text: widget.user.name);
    _usernameController =
        TextEditingController(text: widget.user.username ?? '');
    _bioController = TextEditingController(text: widget.user.bio);
    _countryController = TextEditingController(text: widget.user.country);
    _schoolsController = TextEditingController(
      text: widget.user.poeticSchools.join(', '),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    _countryController.dispose();
    _schoolsController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 500,
        maxHeight: 500,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        // نسخة دائمة خاصة بالمستخدم: تعمل المعاينة والحفظ دون اتصال،
        // ولا تعتمد على كاش المنتقي المؤقت ولا على رابط سحابي.
        final durable = await MediaStorageService.instance.importFile(
          File(pickedFile.path),
          kind: 'avatar',
          userId: widget.user.id,
          fileName: 'avatar.jpg',
        );
        if (!mounted) return;
        setState(() {
          _selectedImage = durable;
          _errorMessage = null;
        });
        HapticFeedback.lightImpact();
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'خطأ في اختيار الصورة: $e';
      });
    }
  }

  /// تنسيق اسم المستخدم: ٣–٢٠ حرفًا (حروف/أرقام/_/.) — يدعم العربية.
  static final RegExp _usernamePattern =
      RegExp(r'^[\p{L}\p{N}_.]{3,20}$', unicode: true);

  String? _usernameFormatError(String value) {
    if (value.isEmpty) return null; // الحقل اختياري — الفارغ يعني «بدون تغيير»
    if (!_usernamePattern.hasMatch(value)) {
      return 'اسم المستخدم: 3–20 حرفًا من الحروف أو الأرقام أو _ أو . فقط';
    }
    if (value.startsWith('.') || value.endsWith('.') ||
        value.startsWith('_') || value.endsWith('_')) {
      return 'لا يبدأ/ينتهي باسم المستخدم بنقطة أو شرطة سفلية';
    }
    if (value.contains('..') || value.contains('__')) {
      return 'لا يُسمح بتكرار النقطة أو الشرطة السفلية متتاليتين';
    }
    return null;
  }

  Future<void> _saveProfile() async {
    if (_nameController.text.isEmpty) {
      setState(() {
        _errorMessage = 'الاسم لا يمكن أن يكون فارغاً';
      });
      return;
    }

    final username = _usernameController.text.trim();
    final formatError = _usernameFormatError(username);
    if (formatError != null) {
      setState(() => _errorMessage = formatError);
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      final authProvider = context.read<AuthProvider>();
      final userId = authProvider.currentUser?.id;

      if (userId == null) {
        throw Exception('لم يتم تسجيل الدخول');
      }

      // تفرد اسم المستخدم — محلي أولًا ثم سحابي (best-effort) قبل الحفظ
      final currentUsername = widget.user.username ?? '';
      if (username.isNotEmpty &&
          username.toLowerCase() != currentUsername.toLowerCase()) {
        final repo = ServiceLocator.instance.usersRepository;
        final taken = await repo.isUsernameTaken(username, userId);
        if (taken) {
          throw Exception('اسم المستخدم «$username» مستخدم بالفعل — اختر غيره');
        }
      }

      String? avatarUrl = widget.user.avatar;

      if (_selectedImage != null) {
        // المحلية الدائمة أولاً (تظهر فوراً دون اتصال)، ثم الرفع عند التوفر:
        // عند الانقطاع/الحساب المحلي يبقى المسار المحلي في سجل المستخدم
        // معلّقاً للمزامنة — لا تُستبدل الصورة الجديدة بالقديمة أبداً.
        final localAvatar = await MediaStorageService.instance.importFile(
          _selectedImage!,
          kind: 'avatar',
          userId: userId,
          fileName: 'avatar.jpg',
        );
        avatarUrl = localAvatar.path;
        if (authProvider.status != AuthStatus.localOnly &&
            authProvider.isOnline) {
          try {
            avatarUrl = await _storageUploadService.uploadProfilePhoto(
              localAvatar,
              userId,
            );
          } catch (e) {
            setState(() {
              _errorMessage =
                  'حُفظت الصورة على جهازك وستُزامن عند عودة الاتصال.';
            });
          }
        } else {
          setState(() {
            _errorMessage =
                'حُفظت الصورة على جهازك وستُزامن عند عودة الاتصال.';
          });
        }
      }

      final schools = _schoolsController.text
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();

      final success = await authProvider.updateProfile(
        fullName: _nameController.text,
        bio: _bioController.text,
        country: _countryController.text,
        avatar: avatarUrl,
        poeticSchools: schools,
        username: username.isEmpty ? null : username,
      );

      if (!success) {
        throw Exception(authProvider.errorMessage ?? 'فشل تحديث الملف الشخصي');
      }

      if (mounted) {
        setState(() {
          _successMessage = 'تم تحديث الملف الشخصي بنجاح';
          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم حفظ البيانات بنجاح'),
            duration: Duration(seconds: 2),
          ),
        );

        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) Navigator.pop(context);
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'خطأ في حفظ البيانات: $e';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: context.primaryBackground,
        appBar: AppBar(
          title: const Text(
            'تعديل الملف الشخصي',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
          backgroundColor: context.appBarBackground,
          elevation: 0,
          iconTheme: IconThemeData(color: context.primaryText),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              OfflineIndicator(
                padding:
                    const EdgeInsets.symmetric(horizontal: -16, vertical: 8),
              ),
              FadeInDown(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: context.cardBackground,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [context.cardShadow],
                  ),
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          GestureDetector(
                            onTap: _pickImage,
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: context.brandTextColor,
                                  width: 3,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: context.brandTextColor
                                        .withValues(alpha: 0.2),
                                    blurRadius: 20,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: UserAvatar(
                                radius: 70,
                                imageRef: _selectedImage != null
                                    ? _selectedImage!.path
                                    : widget.user.avatar,
                                name: widget.user.name,
                                userId: widget.user.id,
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: context.brandTextColor,
                                boxShadow: [
                                  BoxShadow(
                                    color: context.semanticColors.shadowColor,
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.all(8),
                              child: Icon(
                                Icons.camera_alt,
                                color: context.brandOnFilledColor,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'اختر صورة من المعرض',
                        style: TextStyle(
                          color: context.secondaryText,
                          fontSize: 12,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              FadeInUp(
                delay: const Duration(milliseconds: 100),
                child: _buildTextField(
                  controller: _nameController,
                  label: 'الاسم',
                  icon: Icons.person_outline,
                  hint: 'ادخل اسمك الكامل',
                ),
              ),
              const SizedBox(height: 16),
              FadeInUp(
                delay: const Duration(milliseconds: 125),
                child: _buildTextField(
                  controller: _usernameController,
                  label: 'اسم المستخدم (اختياري)',
                  icon: Icons.alternate_email,
                  hint: 'مثال: nawwar_poet — 3–20 حرفًا',
                ),
              ),
              const SizedBox(height: 16),
              FadeInUp(
                delay: const Duration(milliseconds: 150),
                child: _buildTextField(
                  controller: _bioController,
                  label: 'النبذة التعريفية',
                  icon: Icons.info_outline,
                  hint: 'أخبرنا عن نفسك...',
                  maxLines: 4,
                ),
              ),
              const SizedBox(height: 16),
              FadeInUp(
                delay: const Duration(milliseconds: 200),
                child: _buildTextField(
                  controller: _countryController,
                  label: 'البلد',
                  icon: Icons.location_on_outlined,
                  hint: 'أين تقيم؟',
                ),
              ),
              const SizedBox(height: 16),
              FadeInUp(
                delay: const Duration(milliseconds: 250),
                child: _buildTextField(
                  controller: _schoolsController,
                  label: 'المدارس الشعرية',
                  icon: Icons.school_outlined,
                  hint: 'مثال: الشعر الحديث، الشعر الكلاسيكي',
                  maxLines: 2,
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'فصل بين المدارس بفواصل (،)',
                  style: TextStyle(
                    color: context.secondaryText,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              if (_errorMessage != null)
                FadeIn(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: context.errorColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: context.errorColor.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: context.errorColor),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: TextStyle(
                              color: context.errorColor,
                              fontFamily: 'Cairo',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (_successMessage != null)
                FadeIn(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: context.successColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: context.successColor.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle_outline,
                            color: context.successColor),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _successMessage!,
                            style: TextStyle(
                              color: context.successColor,
                              fontFamily: 'Cairo',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              FadeInUp(
                delay: const Duration(milliseconds: 300),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed:
                            _isLoading ? null : () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: context.secondaryBackground,
                          disabledBackgroundColor: context.disabledColor,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'إلغاء',
                          style: TextStyle(
                            color: context.primaryText,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: context.brandGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _saveProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isLoading
                              ? SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      context.brandOnGradientColor,
                                    ),
                                  ),
                                )
                              : Text(
                                  'حفظ التغييرات',
                                  style: TextStyle(
                                    color: context.brandOnGradientColor,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Cairo',
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String hint,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: context.cardBackground,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [context.subtleShadow],
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        textDirection: TextDirection.rtl,
        style: TextStyle(
          color: context.primaryText,
          fontFamily: 'Cairo',
        ),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          hintTextDirection: TextDirection.rtl,
          hintStyle: TextStyle(
            color: context.hintText,
            fontFamily: 'Cairo',
          ),
          prefixIcon: Icon(icon, color: context.brandTextColor),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: context.borderColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: context.dividerColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: context.brandTextColor, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          labelStyle: TextStyle(
            color: context.secondaryText,
            fontWeight: FontWeight.w500,
            fontFamily: 'Cairo',
          ),
        ),
      ),
    );
  }
}
