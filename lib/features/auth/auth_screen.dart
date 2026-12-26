import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:animate_do/animate_do.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/widgets/theme_extensions.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _formKey = GlobalKey<FormState>();

  final _loginEmailController = TextEditingController();
  final _loginPasswordController = TextEditingController();

  final _signupNameController = TextEditingController();
  final _signupEmailController = TextEditingController();
  final _signupPasswordController = TextEditingController();
  final _signupConfirmPasswordController = TextEditingController();

  bool _isLoginPasswordVisible = false;
  bool _isSignupPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  String _selectedUserType = 'poet';
  
  bool _isLoggingIn = false;
  bool _isSigningUp = false;
  
  String? _loginEmailError;
  String? _loginPasswordError;
  String? _signupNameError;
  String? _signupEmailError;
  String? _signupPasswordError;
  String? _signupConfirmPasswordError;
  
  late FocusNode _loginEmailFocus;
  late FocusNode _loginPasswordFocus;
  late FocusNode _signupNameFocus;
  late FocusNode _signupEmailFocus;
  late FocusNode _signupPasswordFocus;
  late FocusNode _signupConfirmPasswordFocus;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    _loginEmailFocus = FocusNode();
    _loginPasswordFocus = FocusNode();
    _signupNameFocus = FocusNode();
    _signupEmailFocus = FocusNode();
    _signupPasswordFocus = FocusNode();
    _signupConfirmPasswordFocus = FocusNode();
    
    _loginEmailController.addListener(_validateLoginEmail);
    _loginPasswordController.addListener(_validateLoginPassword);
    _signupNameController.addListener(_validateSignupName);
    _signupEmailController.addListener(_validateSignupEmail);
    _signupPasswordController.addListener(_validateSignupPassword);
    _signupConfirmPasswordController.addListener(_validateConfirmPassword);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _signupNameController.dispose();
    _signupEmailController.dispose();
    _signupPasswordController.dispose();
    _signupConfirmPasswordController.dispose();
    
    _loginEmailFocus.dispose();
    _loginPasswordFocus.dispose();
    _signupNameFocus.dispose();
    _signupEmailFocus.dispose();
    _signupPasswordFocus.dispose();
    _signupConfirmPasswordFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isDark
                  ? [
                      Theme.of(context).scaffoldBackgroundColor,
                      Theme.of(context).scaffoldBackgroundColor,
                    ]
                  : [
                      AppColors.backgroundLight,
                      AppColors.secondaryCream,
                    ],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                _buildTabs(),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildLoginForm(),
                      _buildSignupForm(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return FadeInDown(
      duration: const Duration(milliseconds: 800),
      child: Container(
        padding: const EdgeInsets.all(30),
        child: Column(
          children: [
            // الأيقونة
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                gradient: AppColors.goldGradient,
                shape: BoxShape.circle,
                boxShadow: [AppColors.goldShadow],
              ),
              child: const Icon(
                Icons.auto_stories_rounded,
                size: 50,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 20),

            // العنوان
            const Text(
              'قاصد',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryGold,
                fontFamily: 'Amiri',
              ),
            ),

            const SizedBox(height: 5),

            const Text(
              'منصة الشعراء العرب',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
                fontFamily: 'Cairo',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabs() {
    return FadeInUp(
      duration: const Duration(milliseconds: 800),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [AppColors.cardShadow],
        ),
        child: TabBar(
          controller: _tabController,
          indicator: BoxDecoration(
            gradient: AppColors.goldGradient,
            borderRadius: BorderRadius.circular(15),
          ),
          labelColor: Colors.white,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            fontFamily: 'Cairo',
          ),
          tabs: const [
            Tab(text: 'تسجيل الدخول'),
            Tab(text: 'حساب جديد'),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    return FadeIn(
      duration: const Duration(milliseconds: 800),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 30),

              _buildTextField(
                controller: _loginEmailController,
                label: 'البريد الإلكتروني',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                focusNode: _loginEmailFocus,
                errorText: _loginEmailError,
              ),

              const SizedBox(height: 20),

              _buildTextField(
                controller: _loginPasswordController,
                label: 'كلمة المرور',
                icon: Icons.lock_outline,
                isPassword: true,
                focusNode: _loginPasswordFocus,
                isPasswordVisible: _isLoginPasswordVisible,
                onPasswordVisibilityToggle: () {
                  setState(() {
                    _isLoginPasswordVisible = !_isLoginPasswordVisible;
                  });
                  HapticFeedback.lightImpact();
                },
                errorText: _loginPasswordError,
              ),

              const SizedBox(height: 15),

              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: _handleForgotPassword,
                  child: const Text(
                    'نسيت كلمة المرور؟',
                    style: TextStyle(
                      color: AppColors.primaryGold,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              _buildButton(
                text: 'تسجيل الدخول',
                onPressed: _handleLogin,
                isLoading: _isLoggingIn,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSignupForm() {
    return FadeIn(
      duration: const Duration(milliseconds: 800),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          child: Column(
            children: [
              const SizedBox(height: 30),

              _buildUserTypeSelector(),

              const SizedBox(height: 20),

              _buildTextField(
                controller: _signupNameController,
                label: 'الاسم الكامل',
                icon: Icons.person_outline,
                focusNode: _signupNameFocus,
                errorText: _signupNameError,
              ),

              const SizedBox(height: 20),

              _buildTextField(
                controller: _signupEmailController,
                label: 'البريد الإلكتروني',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                focusNode: _signupEmailFocus,
                errorText: _signupEmailError,
              ),

              const SizedBox(height: 20),

              _buildTextField(
                controller: _signupPasswordController,
                label: 'كلمة المرور',
                icon: Icons.lock_outline,
                isPassword: true,
                focusNode: _signupPasswordFocus,
                isPasswordVisible: _isSignupPasswordVisible,
                onPasswordVisibilityToggle: () {
                  setState(() {
                    _isSignupPasswordVisible = !_isSignupPasswordVisible;
                  });
                  HapticFeedback.lightImpact();
                },
                errorText: _signupPasswordError,
                showPasswordStrength: true,
                passwordValue: _signupPasswordController.text,
              ),

              const SizedBox(height: 20),

              _buildTextField(
                controller: _signupConfirmPasswordController,
                label: 'تأكيد كلمة المرور',
                icon: Icons.lock_outline,
                isPassword: true,
                focusNode: _signupConfirmPasswordFocus,
                isPasswordVisible: _isConfirmPasswordVisible,
                onPasswordVisibilityToggle: () {
                  setState(() {
                    _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                  });
                  HapticFeedback.lightImpact();
                },
                errorText: _signupConfirmPasswordError,
              ),

              const SizedBox(height: 30),

              _buildButton(
                text: 'إنشاء حساب',
                onPressed: _handleSignup,
                isLoading: _isSigningUp,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserTypeSelector() {
    return Builder(
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: ctx.cardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: ctx.borderColor,
            width: 1,
          ),
          boxShadow: [AppColors.cardShadow],
        ),
        child: Row(
          children: [
            Expanded(
              child: _buildUserTypeOption(
                type: 'poet',
                label: 'شاعر',
                icon: Icons.edit_note_rounded,
              ),
            ),
            Expanded(
              child: _buildUserTypeOption(
                type: 'reader',
                label: 'قارئ',
                icon: Icons.menu_book_rounded,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserTypeOption({
    required String type,
    required String label,
    required IconData icon,
  }) {
    final isSelected = _selectedUserType == type;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedUserType = type;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          gradient: isSelected ? AppColors.goldGradient : null,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : AppColors.textSecondary,
              size: 22,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : AppColors.textSecondary,
                fontFamily: 'Cairo',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
    TextInputType? keyboardType,
    FocusNode? focusNode,
    String? errorText,
    bool? isPasswordVisible,
    VoidCallback? onPasswordVisibilityToggle,
    bool showPasswordStrength = false,
    String? passwordValue,
  }) {
    final hasError = errorText != null && errorText.isNotEmpty;
    
    return Builder(
      builder: (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              color: ctx.cardBackground,
              borderRadius: BorderRadius.circular(12),
              border: hasError
                  ? Border.all(color: Colors.red[400]!, width: 1.5)
                  : Border.all(
                      color: ctx.borderColor,
                      width: 1,
                    ),
              boxShadow: hasError
                  ? [
                      BoxShadow(
                        color: Colors.red.withValues(alpha: 0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : [AppColors.cardShadow],
            ),
            child: TextFormField(
              controller: controller,
              obscureText: isPassword && !(isPasswordVisible ?? false),
              keyboardType: keyboardType,
              focusNode: focusNode,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 16,
                color: ctx.primaryText,
              ),
              decoration: InputDecoration(
                labelText: label,
                labelStyle: TextStyle(
                  fontFamily: 'Cairo',
                  color: ctx.secondaryText,
                ),
                prefixIcon: Icon(icon, color: AppColors.primaryGold),
                suffixIcon: isPassword
                    ? IconButton(
                        icon: Icon(
                          (isPasswordVisible ?? false)
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: ctx.secondaryText,
                        ),
                        onPressed: onPasswordVisibilityToggle,
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: ctx.cardBackground,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                errorText: null,
              ),
            ),
          ),
        if (hasError) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.error_outline, color: Colors.red[400], size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  errorText,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.red[400],
                    fontFamily: 'Cairo',
                  ),
                ),
              ),
            ],
          ),
        ],
        if (showPasswordStrength && isPassword && passwordValue != null) ...[
          const SizedBox(height: 12),
          _buildPasswordStrengthIndicator(passwordValue),
        ],
        ],
      ),
    );
  }

  Widget _buildPasswordStrengthIndicator(String password) {
    final strength = _getPasswordStrength(password);
    final color = _getPasswordStrengthColor(strength);
    final label = _getPasswordStrengthLabel(strength);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: strength / 3,
            minHeight: 4,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: color,
            fontFamily: 'Cairo',
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  int _getPasswordStrength(String password) {
    int strength = 0;
    if (password.length >= 8) {
      strength++;
    }
    if (RegExp(r'[a-z]').hasMatch(password) &&
        RegExp(r'[A-Z]').hasMatch(password)) {
      strength++;
    }
    if (RegExp(r'[0-9]').hasMatch(password)) {
      strength++;
    }
    return strength;
  }

  Color _getPasswordStrengthColor(int strength) {
    switch (strength) {
      case 1:
        return Colors.red[400]!;
      case 2:
        return Colors.orange[400]!;
      case 3:
        return Colors.green[400]!;
      default:
        return Colors.grey[400]!;
    }
  }

  String _getPasswordStrengthLabel(int strength) {
    switch (strength) {
      case 1:
        return 'ضعيفة جداً';
      case 2:
        return 'متوسطة';
      case 3:
        return 'قوية';
      default:
        return 'أضف أحرفاً وأرقاماً';
    }
  }

  Widget _buildButton({
    required String text,
    required VoidCallback onPressed,
    bool isLoading = false,
  }) {
    return Container(
      width: double.infinity,
      height: 55,
      decoration: BoxDecoration(
        gradient: AppColors.goldGradient,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [AppColors.goldShadow],
      ),
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          disabledBackgroundColor: Colors.transparent,
        ),
        child: isLoading
            ? const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                text,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'Cairo',
                ),
              ),
      ),
    );
  }

  void _handleLogin() async {
    if (!_validateLoginForm()) return;

    final email = _loginEmailController.text.trim();
    final password = _loginPasswordController.text.trim();

    setState(() => _isLoggingIn = true);
    HapticFeedback.mediumImpact();

    try {
      final authProvider = context.read<AuthProvider>();
      final success = await authProvider.signIn(email, password);

      if (!mounted) return;

      if (success) {
        _showSuccessSnackbar('تم تسجيل الدخول بنجاح');
        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/home');
        }
        return;
      }

      // فشل السحابة — عرض خيار الدخول المحلي الصريح (لا fallback تلقائي)
      final reason =
          authProvider.errorMessage ?? 'فشل تسجيل الدخول. حاول مرة أخرى';
      final useLocal = await _offerLocalLogin(reason);
      if (!mounted || useLocal != true) {
        if (mounted) _showErrorSnackbar(reason);
        return;
      }

      final localOk = await authProvider.signInLocal(email);
      if (!mounted) return;
      if (localOk) {
        _showSuccessSnackbar('تم الدخول بحساب محلي على هذا الجهاز');
        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/home');
        }
      } else {
        _showErrorSnackbar(
          authProvider.errorMessage ?? 'لا يوجد حساب محلي بهذا البريد',
        );
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackbar('حدث خطأ: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoggingIn = false);
      }
    }
  }

  /// حوار الدخول المحلي الصريح — يظهر فقط بعد فشل الدخول السحابي وبموافقة
  /// المستخدم. لا يُتحقق من كلمة المرور محليًا (لا تُخزَّن كلمات مرور).
  Future<bool?> _offerLocalLogin(String reason) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.cloud_off, color: Colors.orange, size: 22),
            SizedBox(width: 8),
            Expanded(child: Text('تعذر تسجيل الدخول السحابي')),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                reason,
                style: const TextStyle(
                  fontSize: 14,
                  fontFamily: 'Cairo',
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.storage, color: Colors.blue, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'يمكنك الدخول بحساب محلي موجود على هذا الجهاز (وضع التطوير) — '
                        'يُفتح بالبريد فقط دون كلمة مرور، وحالته "محلي" وليست سحابية.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'إلغاء',
              style: TextStyle(fontFamily: 'Cairo'),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'دخول محلي',
              style: TextStyle(
                color: Colors.blue,
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo',
              ),
            ),
          ),
        ],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  void _handleSignup() async {
    if (!_validateSignupForm()) return;

    final name = _signupNameController.text.trim();
    final email = _signupEmailController.text.trim();
    final password = _signupPasswordController.text.trim();

    setState(() => _isSigningUp = true);
    HapticFeedback.mediumImpact();

    try {
      final authProvider = context.read<AuthProvider>();
      final success = await authProvider.signUp(
        email: email,
        password: password,
        fullName: name,
        userType: _selectedUserType,
      );

      if (!mounted) return;

      if (success) {
        _showSuccessSnackbar('تم إنشاء الحساب بنجاح');
        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/home');
        }
        return;
      }

      // فشل السحابة — عرض خيار الحساب المحلي الصريح (لا fallback تلقائي)
      final reason =
          authProvider.errorMessage ?? 'فشل إنشاء الحساب. حاول مرة أخرى';
      final useLocal = await _offerLocalSignup(reason);
      if (!mounted || useLocal != true) {
        if (mounted) _showErrorSnackbar(reason);
        return;
      }

      final localOk = await authProvider.signUpLocal(
        email: email,
        fullName: name,
        userType: _selectedUserType,
      );
      if (!mounted) return;
      if (localOk) {
        _showSuccessSnackbar('تم إنشاء حساب محلي على هذا الجهاز (بدون سحابة)');
        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/home');
        }
      } else {
        _showErrorSnackbar(
          authProvider.errorMessage ?? 'فشل إنشاء الحساب المحلي',
        );
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackbar('حدث خطأ: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isSigningUp = false);
      }
    }
  }

  /// حوار إنشاء الحساب المحلي الصريح — يظهر فقط بعد فشل التسجيل السحابي
  /// وبموافقة المستخدم. يُحفظ محليًا فقط بحالة "محلي" (localOnly).
  Future<bool?> _offerLocalSignup(String reason) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.cloud_off, color: Colors.orange, size: 22),
            SizedBox(width: 8),
            Expanded(child: Text('تعذر إنشاء الحساب السحابي')),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                reason,
                style: const TextStyle(
                  fontSize: 14,
                  fontFamily: 'Cairo',
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.storage, color: Colors.blue, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'يمكنك إنشاء حساب محلي يُحفظ على هذا الجهاز فقط (وضع التطوير) — '
                        'لن يُنشأ في السحابة، وحالته "محلي" وليست سحابية، ولا تُخزَّن كلمة المرور.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'إلغاء',
              style: TextStyle(fontFamily: 'Cairo'),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'إنشاء حساب محلي',
              style: TextStyle(
                color: Colors.blue,
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo',
              ),
            ),
          ),
        ],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(email);
  }

  bool _validateLoginForm() {
    bool isValid = true;

    final email = _loginEmailController.text.trim();
    if (email.isEmpty) {
      setState(() => _loginEmailError = 'البريد الإلكتروني مطلوب');
      isValid = false;
    } else if (!_isValidEmail(email)) {
      setState(() => _loginEmailError = 'البريد الإلكتروني غير صحيح');
      isValid = false;
    } else {
      setState(() => _loginEmailError = null);
    }

    final password = _loginPasswordController.text.trim();
    if (password.isEmpty) {
      setState(() => _loginPasswordError = 'كلمة المرور مطلوبة');
      isValid = false;
    } else if (password.length < 6) {
      setState(() => _loginPasswordError = 'كلمة المرور قصيرة جداً');
      isValid = false;
    } else {
      setState(() => _loginPasswordError = null);
    }

    return isValid;
  }

  bool _validateSignupForm() {
    bool isValid = true;

    final name = _signupNameController.text.trim();
    if (name.isEmpty) {
      setState(() => _signupNameError = 'الاسم مطلوب');
      isValid = false;
    } else if (name.length < 3) {
      setState(() => _signupNameError = 'الاسم قصير جداً');
      isValid = false;
    } else {
      setState(() => _signupNameError = null);
    }

    final email = _signupEmailController.text.trim();
    if (email.isEmpty) {
      setState(() => _signupEmailError = 'البريد الإلكتروني مطلوب');
      isValid = false;
    } else if (!_isValidEmail(email)) {
      setState(() => _signupEmailError = 'البريد الإلكتروني غير صحيح');
      isValid = false;
    } else {
      setState(() => _signupEmailError = null);
    }

    final password = _signupPasswordController.text.trim();
    if (password.isEmpty) {
      setState(() => _signupPasswordError = 'كلمة المرور مطلوبة');
      isValid = false;
    } else if (password.length < 8) {
      setState(() => _signupPasswordError = 'كلمة المرور قصيرة جداً (8 أحرف على الأقل)');
      isValid = false;
    } else {
      setState(() => _signupPasswordError = null);
    }

    final confirmPassword = _signupConfirmPasswordController.text.trim();
    if (confirmPassword.isEmpty) {
      setState(() => _signupConfirmPasswordError = 'تأكيد كلمة المرور مطلوب');
      isValid = false;
    } else if (password != confirmPassword) {
      setState(() => _signupConfirmPasswordError = 'كلمات المرور غير متطابقة');
      isValid = false;
    } else {
      setState(() => _signupConfirmPasswordError = null);
    }

    return isValid;
  }

  void _validateLoginEmail() {
    if (_loginEmailController.text.isEmpty) {
      setState(() => _loginEmailError = null);
    } else if (!_isValidEmail(_loginEmailController.text.trim())) {
      setState(() => _loginEmailError = 'البريد الإلكتروني غير صحيح');
    } else {
      setState(() => _loginEmailError = null);
    }
  }

  void _validateLoginPassword() {
    if (_loginPasswordController.text.isEmpty) {
      setState(() => _loginPasswordError = null);
    } else if (_loginPasswordController.text.length < 6) {
      setState(() => _loginPasswordError = 'كلمة المرور قصيرة جداً');
    } else {
      setState(() => _loginPasswordError = null);
    }
  }

  void _validateSignupName() {
    if (_signupNameController.text.isEmpty) {
      setState(() => _signupNameError = null);
    } else if (_signupNameController.text.length < 3) {
      setState(() => _signupNameError = 'الاسم قصير جداً');
    } else {
      setState(() => _signupNameError = null);
    }
  }

  void _validateSignupEmail() {
    if (_signupEmailController.text.isEmpty) {
      setState(() => _signupEmailError = null);
    } else if (!_isValidEmail(_signupEmailController.text.trim())) {
      setState(() => _signupEmailError = 'البريد الإلكتروني غير صحيح');
    } else {
      setState(() => _signupEmailError = null);
    }
  }

  void _validateSignupPassword() {
    if (_signupPasswordController.text.isEmpty) {
      setState(() => _signupPasswordError = null);
    } else if (_signupPasswordController.text.length < 8) {
      setState(() => _signupPasswordError = 'كلمة المرور قصيرة جداً');
    } else {
      setState(() => _signupPasswordError = null);
    }
  }

  void _validateConfirmPassword() {
    if (_signupConfirmPasswordController.text.isEmpty) {
      setState(() => _signupConfirmPasswordError = null);
    } else if (_signupPasswordController.text != _signupConfirmPasswordController.text) {
      setState(() => _signupConfirmPasswordError = 'كلمات المرور غير متطابقة');
    } else {
      setState(() => _signupConfirmPasswordError = null);
    }
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message, style: const TextStyle(fontFamily: 'Cairo'))),
          ],
        ),
        backgroundColor: Colors.red[600],
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _showSuccessSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message, style: const TextStyle(fontFamily: 'Cairo'))),
          ],
        ),
        backgroundColor: Colors.green[600],
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red),
            SizedBox(width: 8),
            Text('خطأ'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message,
                style: const TextStyle(
                  fontSize: 14,
                  fontFamily: 'Cairo',
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              if (message.contains('network-request-failed') || 
                  message.contains('الشبكة') ||
                  message.contains('اتصال'))
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue[200]!),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info, color: Colors.blue, size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'في وضع التطوير، استخدم أي بيانات للاختبار',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'حسناً',
              style: TextStyle(fontFamily: 'Cairo'),
            ),
          ),
        ],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  void _handleForgotPassword() {
    showDialog(
      context: context,
      builder: (context) {
        final emailController = TextEditingController();
        return AlertDialog(
          title: const Text('استعادة كلمة المرور'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'أدخل بريدك الإلكتروني لاستلام رابط إعادة تعيين كلمة المرور',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'البريد الإلكتروني',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () async {
                final email = emailController.text.trim();
                if (email.isEmpty) {
                  _showErrorDialog('الرجاء إدخال البريد الإلكتروني');
                  return;
                }

                if (!_isValidEmail(email)) {
                  _showErrorDialog('البريد الإلكتروني غير صحيح');
                  return;
                }

                final authProvider = context.read<AuthProvider>();
                try {
                  final success = await authProvider.resetPassword(email);

                  if (mounted) {
                    // ignore: use_build_context_synchronously
                    Navigator.pop(context);
                    if (success) {
                      _showSuccessDialog(
                        'تم إرسال رابط إعادة تعيين كلمة المرور إلى بريدك الإلكتروني',
                      );
                    } else {
                      _showErrorDialog(
                        authProvider.errorMessage ??
                            'فشل إرسال رابط استعادة كلمة المرور',
                      );
                    }
                  }
                } catch (e) {
                  if (mounted) {
                    // ignore: use_build_context_synchronously
                    Navigator.pop(context);
                    _showErrorDialog('حدث خطأ: $e');
                  }
                }
              },
              child: const Text('إرسال رابط الاستعادة'),
            ),
          ],
        );
      },
    );
  }

  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('نجاح'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }
}
