import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../core/app_decorations.dart';
import '../core/app_text.dart';
import '../services/auth_service.dart';
import '../state/settings_controller.dart';
import '../widgets/app_background.dart';
import '../widgets/app_button.dart';
import '../widgets/form_section.dart';

/// หน้าสมัครสมาชิก: ชื่อ อีเมล รหัสผ่าน (หรือสมัครด้วย Google)
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _obscure = true;
  bool _loading = false;
  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmError;
  String? _formError;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  bool _validate() {
    final email = _email.text.trim();
    setState(() {
      _nameError = _name.text.trim().isEmpty ? 'กรุณากรอกชื่อ' : null;
      _emailError = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
          ? null
          : 'รูปแบบอีเมลไม่ถูกต้อง';
      _passwordError = _password.text.length < 6 ? 'รหัสผ่านอย่างน้อย 6 ตัวอักษร' : null;
      _confirmError = _confirm.text != _password.text ? 'รหัสผ่านไม่ตรงกัน' : null;
      _formError = null;
    });
    return _nameError == null &&
        _emailError == null &&
        _passwordError == null &&
        _confirmError == null;
  }

  void _applyUser(AuthUser user) {
    SettingsScope.read(context).update((s) {
      s.displayName = user.name;
      s.email = user.email;
      s.avatarUrl = user.photoUrl;
    });
  }

  Future<void> _register() async {
    FocusScope.of(context).unfocus();
    if (!_validate()) return;
    setState(() => _loading = true);
    try {
      final user = await AuthService.instance.register(
        name: _name.text,
        email: _email.text,
        password: _password.text,
      );
      if (!mounted) return;
      _applyUser(user);
      Navigator.pushReplacementNamed(context, AppRoutes.loginSuccess);
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _formError = e.message;
      });
    }
  }

  Future<void> _google() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _formError = null;
    });
    try {
      final user = await AuthService.instance.signInWithGoogle();
      if (!mounted) return;
      if (user == null) {
        setState(() => _loading = false);
        return;
      }
      _applyUser(user);
      Navigator.pushReplacementNamed(context, AppRoutes.loginSuccess);
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _formError = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: AppBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(28, 16, 28, 24 + bottomInset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(child: Image.asset(AppAssets.logo, width: 76)),
                const SizedBox(height: 6),
                Center(child: Image.asset(AppAssets.wordmark, width: 120)),
                const SizedBox(height: 12),
                const Text(
                  'สร้างบัญชีใหม่',
                  textAlign: TextAlign.center,
                  style: AppText.pageTitle,
                ),
                const SizedBox(height: 4),
                const Text(
                  'เริ่มจัดการวัตถุดิบและวางแผนมื้ออาหารกับ Kitavi',
                  textAlign: TextAlign.center,
                  style: AppText.bodyMuted,
                ),
                const SizedBox(height: 18),
                if (_formError != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.errorBackground,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline_rounded, size: 22, color: AppColors.expired),
                        const SizedBox(width: 10),
                        Expanded(child: Text(_formError!, style: AppText.error)),
                      ],
                    ),
                  ),
                FormSection(
                  label: 'ชื่อที่แสดง',
                  error: _nameError,
                  child: TextField(
                    controller: _name,
                    enabled: !_loading,
                    textInputAction: TextInputAction.next,
                    style: AppText.field,
                    decoration: appFieldDecoration(
                      hint: 'ชื่อของคุณ',
                      hasError: _nameError != null,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                FormSection(
                  label: 'อีเมล',
                  error: _emailError,
                  child: TextField(
                    controller: _email,
                    enabled: !_loading,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    style: AppText.field,
                    decoration: appFieldDecoration(
                      hint: 'you@example.com',
                      hasError: _emailError != null,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                FormSection(
                  label: 'รหัสผ่าน',
                  error: _passwordError,
                  child: TextField(
                    controller: _password,
                    enabled: !_loading,
                    obscureText: _obscure,
                    textInputAction: TextInputAction.next,
                    style: AppText.field,
                    decoration: appFieldDecoration(
                      hint: 'อย่างน้อย 6 ตัวอักษร',
                      hasError: _passwordError != null,
                      suffixIcon: IconButton(
                        tooltip: _obscure ? 'แสดงรหัสผ่าน' : 'ซ่อนรหัสผ่าน',
                        icon: Icon(
                          _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                          color: AppColors.textMuted,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                FormSection(
                  label: 'ยืนยันรหัสผ่าน',
                  error: _confirmError,
                  child: TextField(
                    controller: _confirm,
                    enabled: !_loading,
                    obscureText: _obscure,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _register(),
                    style: AppText.field,
                    decoration: appFieldDecoration(
                      hint: 'กรอกรหัสผ่านอีกครั้ง',
                      hasError: _confirmError != null,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 54,
                  child: FilledButton(
                    onPressed: _loading ? null : _register,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      disabledBackgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      disabledForegroundColor: Colors.white,
                      shape: const StadiumBorder(),
                      textStyle: AppText.button,
                    ),
                    child: _loading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white),
                          )
                        : const Text('สมัครสมาชิก'),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 54,
                  child: OutlinedButton(
                    onPressed: _loading ? null : _google,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.card,
                      foregroundColor: AppColors.textDark,
                      side: const BorderSide(color: AppColors.fieldBorder, width: 1.5),
                      shape: const StadiumBorder(),
                      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(AppAssets.googleLogo, width: 22, height: 22),
                        const SizedBox(width: 10),
                        const Text('สมัครด้วย Google'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text('มีบัญชีอยู่แล้ว?', style: AppText.bodyMuted),
                    TextButton(
                      onPressed: _loading ? null : () => Navigator.of(context).maybePop(),
                      child: const Text(
                        'เข้าสู่ระบบ',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
