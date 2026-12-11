import '../../../models/quiz_question.dart';

abstract class QuizState {}

class QuizInitial extends QuizState {}

class QuizLoading extends QuizState {}

class QuizLoaded extends QuizState {
  final List<QuizQuestion> questions;
  final int currentIndex;
  final int? selectedIndex;
  final bool hasChecked;
  final List<bool> results;

  QuizLoaded({
    required this.questions,
    this.currentIndex = 0,
    this.selectedIndex,
    this.hasChecked = false,
    this.results = const [],
  });

  QuizQuestion get currentQuestion => questions[currentIndex];
  bool get isCorrect => selectedIndex == currentQuestion.correctIndex;
  bool get isLastQuestion => currentIndex == questions.length - 1;

  QuizLoaded copyWith({
    int? currentIndex,
    int? selectedIndex,
    bool clearSelection = false,
    bool? hasChecked,
    List<bool>? results,
  }) {
    return QuizLoaded(
      questions: questions,
      currentIndex: currentIndex ?? this.currentIndex,
      selectedIndex:
          clearSelection ? null : (selectedIndex ?? this.selectedIndex),
      hasChecked: hasChecked ?? this.hasChecked,
      results: results ?? this.results,
    );
  }
}

class QuizCompleted extends QuizState {
  final List<QuizQuestion> questions;
  final List<bool> results;

  QuizCompleted({
    required this.questions,
    required this.results,
  });
}

class QuizError extends QuizState {
  final String message;
  QuizError(this.message);
}