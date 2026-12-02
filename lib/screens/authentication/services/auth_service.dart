import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import '../repositories/auth_repository.dart';
import '../repositories/local_auth_repository.dart';

class AuthService {
  AuthService(this._repo);

  final AuthRepository _repo;

  static final AuthService instance = AuthService(LocalAuthRepository());

  static const _sessionValidity = Duration(days: 30);
  static const _defaultCountryCode = '213';

  // Registration 
  Future<AuthResult> register({
    required String email,
    required String fullName,
    required String phoneNumber,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final normalizedName = fullName.trim();
    final normalizedPhone = _normalizePhone(phoneNumber);

    if (normalizedName.isEmpty) {
      return AuthResult.failure('Full name is required.');
    }
    if (normalizedPhone.isEmpty) {
      return AuthResult.failure('Phone number is required.');
    }
    if (await _repo.findUser(normalizedEmail) != null) {
      return AuthResult.failure('An account with this email already exists.');
    }

    final salt = _generateSalt();
    final createdAt = DateTime.now();

    await _repo.saveUser(normalizedEmail, {
      'fullName': normalizedName,
      'phoneNumber': normalizedPhone,
      'salt': salt,
      'hash': _hashPassword(password, salt),
      'createdAt': createdAt.toIso8601String(),
    });

    await _repo.saveSession(
      SessionData(email: normalizedEmail, loginAt: createdAt),
    );

    return AuthResult.success(AuthUser(
      email: normalizedEmail,
      fullName: normalizedName,
      phoneNumber: normalizedPhone,
      createdAt: createdAt,
    ));
  }

  // Login
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final raw = await _repo.findUser(normalizedEmail);
    if (raw == null) {
      return AuthResult.failure('No account found for that email.');
    }

    final salt = raw['salt'] as String;
    final expected = raw['hash'] as String;
    if (_hashPassword(password, salt) != expected) {
      return AuthResult.failure('Incorrect password.');
    }

    final loginAt = DateTime.now();
    await _repo.saveSession(
      SessionData(email: normalizedEmail, loginAt: loginAt),
    );

    return AuthResult.success(AuthUser(
      email: normalizedEmail,
      fullName: raw['fullName'] as String? ?? '',
      phoneNumber: raw['phoneNumber'] as String? ?? '',
      createdAt: _parseDate(raw['createdAt']),
    ));
  }

  // Logout 
  Future<void> logout() => _repo.clearSession();

  // Session
  Future<AuthUser?> currentUser() async {
    final session = await _repo.getSession();
    if (session == null) return null;

    if (DateTime.now().difference(session.loginAt) > _sessionValidity) {
      await _repo.clearSession();
      return null;
    }

    final raw = await _repo.findUser(session.email);
    if (raw == null) {
      // Session references a deleted user — treat as logged out.
      await _repo.clearSession();
      return null;
    }

    return AuthUser(
      email: session.email,
      fullName: raw['fullName'] as String? ?? '',
      phoneNumber: raw['phoneNumber'] as String? ?? '',
      createdAt: _parseDate(raw['createdAt']),
    );
  }

  Future<String?> currentUserEmail() async => (await currentUser())?.email;

  Future<bool> isLoggedIn() async => (await currentUser()) != null;

  // Queries used by the register form 
  Future<bool> checkEmailExists(String email) async {
    return await _repo.findUser(email.trim().toLowerCase()) != null;
  }

  // Internals
  DateTime _parseDate(Object? raw) {
    if (raw is String) {
      return DateTime.tryParse(raw) ??
          DateTime.fromMillisecondsSinceEpoch(0);
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  String _generateSalt() {
    final rand = Random.secure();
    return base64Url.encode(
      List<int>.generate(16, (_) => rand.nextInt(256)),
    );
  }

  String _hashPassword(String password, String salt) {
    return sha256.convert(utf8.encode('$salt:$password')).toString();
  }

  /// Strips formatting, converts local `0…` to `+<countryCode>…`,
  /// and prepends the country code to bare digits. Result is E.164.
  String _normalizePhone(String input) {
    var cleaned = input.replaceAll(RegExp(r'[\s\-().]'), '');
    if (cleaned.startsWith('0') && !cleaned.startsWith('+')) {
      cleaned = '+$_defaultCountryCode${cleaned.substring(1)}';
    }
    if (!cleaned.startsWith('+')) {
      cleaned = '+$_defaultCountryCode$cleaned';
    }
    return cleaned;
  }
}

// Public data types
class AuthUser {
  final String email;
  final String fullName;
  final String phoneNumber;
  final DateTime createdAt;

  const AuthUser({
    required this.email,
    required this.fullName,
    required this.phoneNumber,
    required this.createdAt,
  });
}

class AuthResult {
  final bool success;
  final String? error;
  final AuthUser? user;

  const AuthResult._({required this.success, this.error, this.user});

  factory AuthResult.success([AuthUser? user]) =>
      AuthResult._(success: true, user: user);

  factory AuthResult.failure(String message) =>
      AuthResult._(success: false, error: message);
}