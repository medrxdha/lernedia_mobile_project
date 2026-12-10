abstract class UserRepository {
  Future<void> saveOnboardingProfile({
    required int userId,
    required String occupation,
    required String age,
    required String learningGoal,
  });

  Future<void> saveUserTopics({
    required int userId,
    required List<String> topicNames,
  });

  Future<List<String>> getUserTopics(int userId);
}