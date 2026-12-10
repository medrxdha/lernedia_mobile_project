import '../repositories/user_repository.dart';
import '../repositories/sqlite_user_repository.dart';
import 'auth_service.dart';

class UserService {
  UserService(this._repo);
  
  final UserRepository _repo;

  // Singleton instance for the app to use
  static final UserService instance = UserService(SqliteUserRepository());

  Future<void> saveOnboardingProfile({
    required String occupation,
    required String age,
    required String learningGoal,
  }) async {
    // 1. Business Logic: Get the current user
    final user = await AuthService.instance.currentUser();
    if (user == null) throw Exception('User not logged in');

    // 2. Pass to Data Layer
    await _repo.saveOnboardingProfile(
      userId: user.id,
      occupation: occupation,
      age: age,
      learningGoal: learningGoal,
    );
  }

  Future<void> saveUserTopics(List<String> topicNames) async {
    final user = await AuthService.instance.currentUser();
    if (user == null) throw Exception('User not logged in');

    await _repo.saveUserTopics(
      userId: user.id,
      topicNames: topicNames,
    );
  }

  Future<List<String>> getUserTopics() async {
    final user = await AuthService.instance.currentUser();
    if (user == null) return [];

    return await _repo.getUserTopics(user.id);
  }
}