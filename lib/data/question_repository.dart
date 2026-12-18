import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/quiz_question.dart';

class QuestionRepository {
  QuestionRepository._();

  static const assetPath = 'assets/questions.json';

  /// Charge les questions et écarte celles dont la validité est dépassée
  /// (actualités périmées).
  static Future<List<QuizQuestion>> load({
    AssetBundle? bundle,
    DateTime? now,
  }) async {
    final raw = await (bundle ?? rootBundle).loadString(assetPath);
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    final today = now ?? DateTime.now();
    return list
        .map(QuizQuestion.fromJson)
        .where((q) => q.isValidOn(today))
        .toList(growable: false);
  }
}
