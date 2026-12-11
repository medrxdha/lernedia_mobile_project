class ProfileModel {
  final int id;
  final String fullName;
  final String email;
  final String phone;
  final String occupation;
  final String age;
  final String learningGoal;
  final int quizzesTaken;
  final int dayStreak;

  const ProfileModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.occupation,
    required this.age,
    required this.learningGoal,
    required this.quizzesTaken,
    required this.dayStreak,
  });

  factory ProfileModel.fromMap(Map<String, dynamic> map) {
    return ProfileModel(
      id: map['id'] as int,
      fullName: map['full_name'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String,
      occupation: map['occupation'] as String,
      age: map['age'] as String,
      learningGoal: map['learning_goal'] as String,
      quizzesTaken: map['quizzes_taken'] as int,
      dayStreak: map['day_streak'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'occupation': occupation,
      'age': age,
      'learning_goal': learningGoal,
      'quizzes_taken': quizzesTaken,
      'day_streak': dayStreak,
    };
  }

  ProfileModel copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? occupation,
    String? age,
    String? learningGoal,
    int? quizzesTaken,
    int? dayStreak,
  }) {
    return ProfileModel(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      occupation: occupation ?? this.occupation,
      age: age ?? this.age,
      learningGoal: learningGoal ?? this.learningGoal,
      quizzesTaken: quizzesTaken ?? this.quizzesTaken,
      dayStreak: dayStreak ?? this.dayStreak,
    );
  }
}

class TopicProgressModel {
  final int id;
  final String title;
  final int completed;
  final int total;

  const TopicProgressModel({
    required this.id,
    required this.title,
    required this.completed,
    required this.total,
  });

  double get ratio => total == 0 ? 0 : (completed / total).clamp(0.0, 1.0);
  int get percent => (ratio * 100).round();

  factory TopicProgressModel.fromMap(Map<String, dynamic> map) {
    return TopicProgressModel(
      id: map['id'] as int,
      title: map['title'] as String,
      completed: map['completed'] as int,
      total: map['total'] as int,
    );
  }
}

class ProfileBundle {
  final ProfileModel profile;
  final List<TopicProgressModel> topics;

  const ProfileBundle({required this.profile, required this.topics});
}