import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/database/db_helper.dart';
import '../../../models/quiz_question.dart';
import 'quiz_state.dart';

class QuizCubit extends Cubit<QuizState> {
  QuizCubit() : super(QuizInitial());

  Future<void> loadQuestions({
    List<QuizQuestion>? initialQuestions,
    String? topic,
  }) async {
    if (initialQuestions != null && initialQuestions.isNotEmpty) {
      emit(QuizLoaded(questions: initialQuestions));
      return;
    }

    emit(QuizLoading());
    try {
      final db = await DBHelper.instance.getDatabase();
      final rows = topic == null
          ? await db.query('quiz_questions', orderBy: 'id ASC')
          : await db.query(
              'quiz_questions',
              where: 'topic = ?',
              whereArgs: [topic],
              orderBy: 'id ASC',
            );

      final questions = rows.map((row) {
        final rowTopic = row['topic'] as String;
        return QuizQuestion(
          prompt: row['question'] as String,
          options: [
            row['option_a'] as String,
            row['option_b'] as String,
            row['option_c'] as String,
            row['option_d'] as String,
          ],
          correctIndex: row['correct_index'] as int,
          explanation: 'Topic: $rowTopic',
          revisitTitle: '$rowTopic review',
          revisitSummary: 'Review $rowTopic notes in your Library.',
        );
      }).toList();

      if (questions.isEmpty) {
        emit(QuizError('No quiz questions found.'));
      } else {
        emit(QuizLoaded(questions: questions));
      }
    } catch (e) {
      emit(QuizError('Failed to load quiz questions: $e'));
    }
  }

  void selectOption(int index) {
    final current = state;
    if (current is! QuizLoaded || current.hasChecked) return;
    emit(current.copyWith(selectedIndex: index));
  }

  void checkAnswer() {
    final current = state;
    if (current is! QuizLoaded ||
        current.selectedIndex == null ||
        current.hasChecked) {
      return;
    }

    final updatedResults = List<bool>.from(current.results)
      ..add(current.isCorrect);
    emit(current.copyWith(hasChecked: true, results: updatedResults));
  }

  Future<void> nextQuestion({String topic = 'General'}) async {
    final current = state;
    if (current is! QuizLoaded) return;

    if (!current.isLastQuestion) {
      emit(current.copyWith(
        currentIndex: current.currentIndex + 1,
        clearSelection: true,
        hasChecked: false,
      ));
      return;
    }

    try {
      final db = await DBHelper.instance.getDatabase();
      final score = current.results.where((r) => r).length;
      await db.insert('quiz_attempts', {
        'topic': topic,
        'score': score,
        'total_questions': current.questions.length,
        'created_at': DateTime.now().toIso8601String(),
      });
      await db.rawUpdate(
        'UPDATE user_profile SET quizzes_taken = quizzes_taken + 1 '
        'WHERE id = (SELECT MIN(id) FROM user_profile)',
      );
    } catch (_) {
      // Keep navigation smooth even if attempt logging fails
    }

    emit(QuizCompleted(
      questions: current.questions,
      results: current.results,
    ));
  }
}