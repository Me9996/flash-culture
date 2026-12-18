import 'dart:math';

import 'package:flash_culture/logic/session_builder.dart';
import 'package:flash_culture/models/quiz_category.dart';
import 'package:flash_culture/models/quiz_question.dart';
import 'package:flutter_test/flutter_test.dart';

List<QuizQuestion> _bank() => [
      for (final c in [QuizCategory.animaux, QuizCategory.espace])
        for (var i = 0; i < 8; i++)
          QuizQuestion(
            category: c,
            question: '${c.name} $i',
            answers: const ['a', 'b', 'c', 'd'],
            correctIndex: 0,
            explanation: 'x',
            keepOrder: i == 0,
          ),
    ];

void main() {
  final both = {QuizCategory.animaux, QuizCategory.espace};

  test('aucun doublon et jamais plus que le stock', () {
    final s = SessionBuilder.build(
        bank: _bank(), categories: both, requested: 60, random: Random(1));
    expect(s.length, 16);
    expect(s.map((q) => q.question).toSet().length, 16);
  });

  test('la bonne réponse reste associée à son texte', () {
    final s = SessionBuilder.build(
        bank: _bank(), categories: both, requested: 16, random: Random(2));
    for (final q in s) {
      expect(q.answers[q.correctIndex], 'a');
    }
  });

  test('keepOrder conserve l’ordre des réponses', () {
    final s = SessionBuilder.build(
        bank: _bank(), categories: both, requested: 16, random: Random(3));
    for (final q in s.where((q) => q.keepOrder)) {
      expect(q.answers, ['a', 'b', 'c', 'd']);
      expect(q.correctIndex, 0);
    }
  });

  test('positions A/B/C/D équilibrées', () {
    final s = SessionBuilder.build(
        bank: _bank(), categories: both, requested: 16, random: Random(4));
    final counts = List.filled(4, 0);
    for (final q in s.where((q) => !q.keepOrder)) {
      counts[q.correctIndex]++;
    }
    expect(counts.every((n) => n == 3 || n == 4), isTrue);
  });

  test('les domaines sont répartis', () {
    final s = SessionBuilder.build(
        bank: _bank(), categories: both, requested: 8, random: Random(5));
    expect(s.where((q) => q.category == QuizCategory.animaux).length, 4);
  });

  test('fromJson rejette une question incohérente', () {
    expect(
      () => QuizQuestion.fromJson({
        'category': 'animaux',
        'question': 'Q ?',
        'answers': ['a', 'b'],
        'correct': 5,
        'explanation': 'x',
      }),
      throwsFormatException,
    );
  });
}
