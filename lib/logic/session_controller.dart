import 'dart:async';

import 'package:flutter/widgets.dart';

import '../models/quiz_category.dart';
import '../models/quiz_question.dart';
import 'session_builder.dart';

enum AppScreen { duration, domains, quiz, result }

String formatClock(Duration d) {
  final total = (d.inMilliseconds + 999) ~/ 1000; // arrondi au supérieur
  final minutes = (total ~/ 60).toString().padLeft(2, '0');
  final seconds = (total % 60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

/// Toute la logique de l’app : écran courant, sélection, session, score, chrono.
class SessionController extends ChangeNotifier {
  SessionController(this._bank);

  static const maxCategories = 4;
  static const questionsPerMinute = 4;

  final List<QuizQuestion> _bank;

  // Navigation et sélection
  AppScreen screen = AppScreen.duration;
  int? minutes;
  final Set<QuizCategory> selectedCategories = {};

  // Session
  List<QuizQuestion> questions = const [];
  int questionIndex = 0;
  int score = 0;
  int answeredCount = 0;
  int? selectedAnswer;
  bool answered = false;
  bool timedOut = false;

  /// Temps restant, séparé pour ne reconstruire que la pastille du chrono.
  final ValueNotifier<Duration> remaining = ValueNotifier(Duration.zero);

  Timer? _ticker;
  Duration _total = Duration.zero;
  Duration _elapsedBeforePause = Duration.zero;
  DateTime? _resumedAt;

  // --- Informations dérivées -------------------------------------------

  int get requestedCount => (minutes ?? 0) * questionsPerMinute;

  int get availableCount =>
      _bank.where((q) => selectedCategories.contains(q.category)).length;

  int categoryCount(QuizCategory category) =>
      _bank.where((q) => q.category == category).length;

  /// Nombre de questions réellement jouées : jamais plus que le stock.
  int get plannedCount =>
      requestedCount < availableCount ? requestedCount : availableCount;

  static Duration allottedTime(int questionCount) =>
      Duration(seconds: questionCount * 60 ~/ questionsPerMinute);

  QuizQuestion get currentQuestion => questions[questionIndex];

  QuizQuestion? get nextQuestion =>
      questionIndex + 1 < questions.length ? questions[questionIndex + 1] : null;

  bool get isLastQuestion => questionIndex + 1 >= questions.length;

  Duration get allotted => _total;

  // --- Navigation ------------------------------------------------------

  void selectDuration(int value) {
    minutes = value;
    selectedCategories.clear();
    screen = AppScreen.domains;
    notifyListeners();
  }

  void backToDuration() {
    selectedCategories.clear();
    screen = AppScreen.duration;
    notifyListeners();
  }

  void backToHome() {
    _stopTicker();
    pauseTimer();
    minutes = null;
    selectedCategories.clear();
    screen = AppScreen.duration;
    notifyListeners();
  }

  /// Retour système hors quiz (le quiz demande une confirmation côté UI).
  void handleBack() {
    switch (screen) {
      case AppScreen.domains:
        backToDuration();
      case AppScreen.result:
        backToHome();
      case AppScreen.quiz:
      case AppScreen.duration:
        break;
    }
  }

  /// Renvoie false si la limite de domaines est atteinte.
  bool toggleCategory(QuizCategory category, bool selected) {
    if (selected && selectedCategories.length >= maxCategories) return false;
    if (selected) {
      selectedCategories.add(category);
    } else {
      selectedCategories.remove(category);
    }
    notifyListeners();
    return true;
  }

  // --- Session ---------------------------------------------------------

  void start() {
    final m = minutes;
    if (m == null || selectedCategories.isEmpty) return;

    final session = SessionBuilder.build(
      bank: _bank,
      categories: selectedCategories,
      requested: m * questionsPerMinute,
    );
    if (session.isEmpty) return;

    questions = session;
    questionIndex = 0;
    score = 0;
    answeredCount = 0;
    selectedAnswer = null;
    answered = false;
    timedOut = false;

    _total = allottedTime(session.length);
    _elapsedBeforePause = Duration.zero;
    _resumedAt = DateTime.now();
    remaining.value = _total;

    _stopTicker();
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());

    screen = AppScreen.quiz;
    notifyListeners();
  }

  void choose(int index) {
    if (screen != AppScreen.quiz || answered) return;
    selectedAnswer = index;
    answered = true;
    answeredCount++;
    if (index == currentQuestion.correctIndex) score++;
    pauseTimer(); // le chrono s’arrête pendant la lecture de l’explication
    notifyListeners();
  }

  void next() {
    if (isLastQuestion) {
      _finish(timedOut: false);
      return;
    }
    questionIndex++;
    selectedAnswer = null;
    answered = false;
    resumeTimer();
    notifyListeners();
  }

  // --- Chrono (basé sur l’horloge, pas sur un compteur qui dérive) -----

  void pauseTimer() {
    final at = _resumedAt;
    if (at != null) {
      _elapsedBeforePause += DateTime.now().difference(at);
      _resumedAt = null;
    }
  }

  void resumeTimer() {
    if (screen == AppScreen.quiz && !answered && _resumedAt == null) {
      _resumedAt = DateTime.now();
    }
  }

  void onLifecycleChanged(AppLifecycleState state) {
    if (screen != AppScreen.quiz) return;
    if (state == AppLifecycleState.resumed) {
      resumeTimer();
    } else {
      pauseTimer();
    }
  }

  Duration _computeRemaining() {
    var elapsed = _elapsedBeforePause;
    final at = _resumedAt;
    if (at != null) elapsed += DateTime.now().difference(at);
    final left = _total - elapsed;
    return left.isNegative ? Duration.zero : left;
  }

  int _ceilSeconds(Duration d) => (d.inMilliseconds + 999) ~/ 1000;

  void _tick() {
    if (screen != AppScreen.quiz) return;
    final left = _computeRemaining();
    if (left == Duration.zero) {
      _finish(timedOut: true);
      return;
    }
    if (_ceilSeconds(left) != _ceilSeconds(remaining.value)) {
      remaining.value = left;
    }
  }

  void _finish({required bool timedOut}) {
    _stopTicker();
    pauseTimer();
    this.timedOut = timedOut;
    if (timedOut) remaining.value = Duration.zero;
    screen = AppScreen.result;
    notifyListeners();
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  @override
  void dispose() {
    _stopTicker();
    remaining.dispose();
    super.dispose();
  }
}
