import 'dart:math';

import 'quiz_category.dart';

class QuizQuestion {
  const QuizQuestion({
    required this.category,
    required this.question,
    required this.answers,
    required this.correctIndex,
    required this.explanation,
    this.keepOrder = false,
    this.imageUrl,
    this.imageCredit,
    this.imageCreditUrl,
    this.imageLicenseUrl,
    this.sourceLabel,
    this.sourceUrl,
    this.updatedAt,
    this.validUntil,
  });

  /// Construit une question depuis le JSON, en échouant tôt (avec un message
  /// clair) si la donnée est incohérente.
  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    final question = json['question'] as String? ?? '';
    final categoryId = json['category'] as String? ?? '';
    final category = QuizCategory.values.asNameMap()[categoryId];
    if (category == null) {
      throw FormatException(
          'Catégorie inconnue « $categoryId » pour la question : $question');
    }
    final answers = List<String>.from(json['answers'] as List? ?? const []);
    final correct = json['correct'] as int? ?? -1;
    if (question.isEmpty ||
        answers.length < 2 ||
        correct < 0 ||
        correct >= answers.length) {
      throw FormatException('Question invalide : « $question »');
    }

    DateTime? validUntil;
    final until = json['validUntil'] as String?;
    if (until != null) {
      final d = DateTime.parse(until);
      validUntil = DateTime(d.year, d.month, d.day, 23, 59, 59);
    }

    return QuizQuestion(
      category: category,
      question: question,
      answers: answers,
      correctIndex: correct,
      explanation: json['explanation'] as String? ?? '',
      keepOrder: json['keepOrder'] as bool? ?? false,
      imageUrl: json['imageUrl'] as String?,
      imageCredit: json['imageCredit'] as String?,
      imageCreditUrl: json['imageCreditUrl'] as String?,
      imageLicenseUrl: json['imageLicenseUrl'] as String?,
      sourceLabel: json['sourceLabel'] as String?,
      sourceUrl: json['sourceUrl'] as String?,
      updatedAt: json['updatedAt'] as String?,
      validUntil: validUntil,
    );
  }

  final QuizCategory category;
  final String question;
  final List<String> answers;
  final int correctIndex;
  final String explanation;

  /// Vrai quand l’ordre des réponses a un sens (nombres, dates…) :
  /// la question n’est alors jamais mélangée.
  final bool keepOrder;

  /// URL réseau, ou chemin `assets/...` pour une image embarquée.
  final String? imageUrl;
  final String? imageCredit;
  final String? imageCreditUrl;
  final String? imageLicenseUrl;
  final String? sourceLabel;
  final String? sourceUrl;
  final String? updatedAt;

  /// Date limite de validité (surtout pour les questions d’actualité).
  final DateTime? validUntil;

  bool isValidOn(DateTime now) => validUntil == null || !now.isAfter(validUntil!);

  /// Place la bonne réponse à la position voulue sans casser l’association.
  /// Robuste quel que soit le nombre de réponses.
  QuizQuestion withCorrectAnswerAt(int target, Random random) {
    if (keepOrder) return this;
    final wrong = <String>[
      for (var i = 0; i < answers.length; i++)
        if (i != correctIndex) answers[i],
    ]..shuffle(random);
    final position = min(target, answers.length - 1);
    wrong.insert(position, answers[correctIndex]);
    return QuizQuestion(
      category: category,
      question: question,
      answers: wrong,
      correctIndex: position,
      explanation: explanation,
      keepOrder: keepOrder,
      imageUrl: imageUrl,
      imageCredit: imageCredit,
      imageCreditUrl: imageCreditUrl,
      imageLicenseUrl: imageLicenseUrl,
      sourceLabel: sourceLabel,
      sourceUrl: sourceUrl,
      updatedAt: updatedAt,
      validUntil: validUntil,
    );
  }
}
