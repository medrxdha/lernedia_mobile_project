import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

import '../repositories/auth_repository.dart';
import '../repositories/sqlite_auth_repository.dart';

class AuthService {
  AuthService(this._repo);
  final AuthRepository _repo;

  static final AuthService instance = AuthService(SqliteAuthRepository());

  static const _sessionValidity = Duration(days: 30);
  static const _defaultCountryCode = '213';

  static final _pbkdf2 = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 210000,
    bits: 256,
  );

  Future<AuthResult> register({
    required String email,
    required String fullName,
    required String phoneNumber,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final normalizedName = fullName.trim();
    final normalizedPhone = _normalizePhone(phoneNumber);

    if (normalizedName.isEmpty) return AuthResult.failure('Full name is required.');
    if (normalizedPhone.isEmpty) return AuthResult.failure('Phone number is required.');
    
    if (await _repo.findUser(normalizedEmail) != null) {
      return AuthResult.failure('An account with this email already exists.');
    }

    final salt = _generateSalt();
    final hash = await Isolate.run(() => _derive(password, salt));
    final createdAt = DateTime.now();

    await _repo.saveUser(normalizedEmail, {
      'fullName': normalizedName,
      'phoneNumber': normalizedPhone,
      'salt': salt,
      'hash': hash,
      'createdAt': createdAt.toIso8601String(),
    });

    await _repo.saveSession(SessionData(email: normalizedEmail, loginAt: createdAt));

    final stored = await _repo.findUser(normalizedEmail);
    return AuthResult.success(AuthUser(
      id: (stored?['id'] as int?) ?? 0,
      email: normalizedEmail,
      fullName: normalizedName,
      phoneNumber: normalizedPhone,
      createdAt: createdAt,
    ));
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final raw = await _repo.findUser(normalizedEmail);
    if (raw == null) return AuthResult.failure('No account found for that email.');

    final salt = raw['salt'] as String;
    final expected = raw['hash'] as String;
    final actual = await Isolate.run(() => _derive(password, salt));

    if (!_constantTimeEquals(actual, expected)) {
      return AuthResult.failure('Incorrect password.');
    }

    final loginAt = DateTime.now();
    await _repo.saveSession(SessionData(email: normalizedEmail, loginAt: loginAt));

    return AuthResult.success(AuthUser(
      id: (raw['id'] as int?) ?? 0,
      email: normalizedEmail,
      fullName: raw['fullName'] as String? ?? '',
      phoneNumber: raw['phoneNumber'] as String? ?? '',
      createdAt: _parseDate(raw['createdAt']),
    ));
  }

  Future<void> logout() => _repo.clearSession();

  Future<AuthUser?> currentUser() async {
    final session = await _repo.getSession();
    if (session == null) return null;

    if (DateTime.now().difference(session.loginAt) > _sessionValidity) {
      await _repo.clearSession();
      return null;
    }

    final raw = await _repo.findUser(session.email);
    if (raw == null) {
      await _repo.clearSession();
      return null;
    }

    return AuthUser(
      id: (raw['id'] as int?) ?? 0,
      email: session.email,
      fullName: raw['fullName'] as String? ?? '',
      phoneNumber: raw['phoneNumber'] as String? ?? '',
      createdAt: _parseDate(raw['createdAt']),
    );
  }

  Future<String?> currentUserEmail() async => (await currentUser())?.email;
  Future<bool> isLoggedIn() async => (await currentUser()) != null;
  Future<bool> checkEmailExists(String email) async => await _repo.findUser(email.trim().toLowerCase()) != null;

  static Future<String> _derive(String password, String saltB64) async {
    final key = await _pbkdf2.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: base64Url.decode(base64Url.normalize(saltB64)),
    );
    return base64Url.encode(await key.extractBytes());
  }

  static bool _constantTimeEquals(String a, String b) {
    final ab = utf8.encode(a);
    final bb = utf8.encode(b);
    if (ab.length != bb.length) return false;
    var diff = 0;
    for (var i = 0; i < ab.length; i++) { diff |= ab[i] ^ bb[i]; }
    return diff == 0;
  }

  DateTime _parseDate(Object? raw) {
    if (raw is String) return DateTime.tryParse(raw) ?? DateTime.fromMillisecondsSinceEpoch(0);
    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  String _generateSalt() {
    final rand = Random.secure();
    return base64Url.encode(List<int>.generate(16, (_) => rand.nextInt(256)));
  }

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

class AuthUser {
  final int id; // Added ID
  final String email;
  final String fullName;
  final String phoneNumber;
  final DateTime createdAt;

  const AuthUser({
    required this.id,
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

  factory AuthResult.success([AuthUser? user]) => AuthResult._(success: true, user: user);
  factory AuthResult.failure(String message) => AuthResult._(success: false, error: message);
}