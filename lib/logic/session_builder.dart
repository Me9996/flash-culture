import 'dart:math';

import '../models/quiz_category.dart';
import '../models/quiz_question.dart';

class SessionBuilder {
  SessionBuilder._();

  /// Nombre de positions possibles pour la bonne réponse (A, B, C, D).
  static const answerSlots = 4;

  /// Construit une session SANS doublon : les domaines choisis sont répartis
  /// à tour de rôle, puis l’ordre est mélangé. S’il y a moins de questions
  /// disponibles que demandé, la session est simplement plus courte.
  static List<QuizQuestion> build({
    required List<QuizQuestion> bank,
    required Set<QuizCategory> categories,
    required int requested,
    Random? random,
  }) {
    final rng = random ?? Random();

    final pools = <QuizCategory, List<QuizQuestion>>{
      for (final category in categories)
        category: bank.where((q) => q.category == category).toList()
          ..shuffle(rng),
    }..removeWhere((_, list) => list.isEmpty);

    final order = pools.keys.toList()..shuffle(rng);
    final picked = <QuizQuestion>[];
    var round = 0;
    while (picked.length < requested) {
      var tookAny = false;
      for (final category in order) {
        if (picked.length >= requested) break;
        final pool = pools[category]!;
        if (round < pool.length) {
          picked.add(pool[round]);
          tookAny = true;
        }
      }
      if (!tookAny) break;
      round++;
    }
    picked.shuffle(rng);

    // Positions A/B/C/D équilibrées parmi les questions qui peuvent être
    // mélangées (celles à ordre fixe gardent leur ordre naturel).
    final shufflable = picked.where((q) => !q.keepOrder).length;
    final positions = List<int>.generate(shufflable, (i) => i % answerSlots)
      ..shuffle(rng);
    var next = 0;
    return [
      for (final q in picked)
        q.keepOrder ? q : q.withCorrectAnswerAt(positions[next++], rng),
    ];
  }
}
