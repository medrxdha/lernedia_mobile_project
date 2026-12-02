class QuizQuestion {
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String revisitTitle;
  final String revisitSummary;

  const QuizQuestion({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.revisitTitle,
    required this.revisitSummary,
  });
}

const List<QuizQuestion> dummyQuizQuestions = [
  QuizQuestion(
    prompt: 'question 1: Which option is the best answer here?',
    options: [
      'option 1.',
      'option 2 (correct).',
      'option 3.',
      'option 4.',
    ],
    correctIndex: 1,
    explanation:
        'Short explanation for question 1 describing why option B is correct.',
    revisitTitle: 'Key takeaway for question 1.',
    revisitSummary:
        'Review the main concept behind question 1 during your next session.',
  ),


  QuizQuestion(
    prompt: 'question 2: What is the capital of France?',
    options: [
      'Marseille.',
      'Lyon.',
      'Paris.',
      'Bordeaux.',
    ],
    correctIndex: 2,
    explanation:
        'Paris became France\'s capital due to its strategic location along the Seine River, early defense advantages, and political choices made by Frankish and later French rulers starting in 508 AD',
    revisitTitle: 'Key takeaway for question 2.',
    revisitSummary:
        'Review the main concept behind question 2 during your next session.',
  ),
  
];