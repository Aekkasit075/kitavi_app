import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../core/app_constants.dart';

/// ผู้ใช้ที่เข้าสู่ระบบแล้ว
class AuthUser {
  const AuthUser({required this.name, required this.email, this.photoUrl});

  final String name;
  final String email;
  final String? photoUrl;
}

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// การสมัคร/เข้าสู่ระบบ
/// - Google: เข้าสู่ระบบด้วยบัญชี Google จริง (แพ็กเกจ google_sign_in)
/// - อีเมล/รหัสผ่าน: เก็บบัญชีในหน่วยความจำ (ยังไม่เชื่อมฐานข้อมูล — ปิดแอพแล้วบัญชีที่สมัครไว้จะหาย)
///   มีบัญชีทดสอบ demo@kitavi.com / 123456 ให้เสมอ
class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final Map<String, _Account> _accounts = {
    DemoAccount.email: const _Account('ผู้ใช้ Kitavi', DemoAccount.password),
  };

  final GoogleSignIn _google = GoogleSignIn(scopes: const ['email', 'profile']);

  Future<AuthUser> signIn(String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final key = email.trim().toLowerCase();
    final account = _accounts[key];
    if (account == null || account.password != password) {
      throw const AuthException('อีเมลหรือรหัสผ่านไม่ถูกต้อง กรุณาลองอีกครั้ง');
    }
    return AuthUser(name: account.name, email: key);
  }

  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) {
      throw const AuthException('อีเมลนี้ถูกใช้สมัครแล้ว กรุณาเข้าสู่ระบบ');
    }
    _accounts[key] = _Account(name.trim(), password);
    return AuthUser(name: name.trim(), email: key);
  }

  /// เข้าสู่ระบบด้วย Google — คืนค่า null ถ้าผู้ใช้กดยกเลิก
  Future<AuthUser?> signInWithGoogle() async {
    try {
      final account = await _google.signIn();
      if (account == null) return null;
      return AuthUser(
        name: (account.displayName ?? '').isEmpty ? account.email : account.displayName!,
        email: account.email,
        photoUrl: account.photoUrl,
      );
    } on PlatformException catch (e) {
      throw AuthException(
        'เข้าสู่ระบบด้วย Google ไม่สำเร็จ (${e.code}) — ตรวจการตั้งค่า OAuth client และ SHA-1 ใน KITAVI_README.md',
      );
    }
  }

  Future<void> signOut() async {
    try {
      await _google.signOut();
    } catch (_) {
      // ไม่ได้เข้าสู่ระบบด้วย Google — ข้ามได้
    }
  }
}

class _Account {
  const _Account(this.name, this.password);

  final String name;
  final String password;
}
