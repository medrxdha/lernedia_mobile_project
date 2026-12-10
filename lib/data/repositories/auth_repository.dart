abstract class AuthRepository {
  Future<Map<String, dynamic>> getAllUsers();
  Future<Map<String, dynamic>?> findUser(String email);
  Future<void> saveUser(String email, Map<String, dynamic> data);
  
  Future<SessionData?> getSession();
  Future<void> saveSession(SessionData session);
  Future<void> clearSession();
}

class SessionData {
  final String email;
  final DateTime loginAt;

  const SessionData({required this.email, required this.loginAt});
}