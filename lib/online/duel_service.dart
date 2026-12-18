import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/quiz_question.dart';

class DuelProfile {
  const DuelProfile({required this.rankIndex, required this.points});
  final int rankIndex;
  final int points;

  String get rank => const [
        'Bronze', 'Silver', 'Or', 'Platine', 'Diamant', 'Maître',
        'Champion maître', 'Empereur'
      ][rankIndex.clamp(0, 7).toInt()];
}

class DuelMatch {
  const DuelMatch({
    required this.id,
    required this.playerOne,
    required this.playerTwo,
    required this.questions,
    required this.duration,
    required this.status,
    this.playerOneScore,
    this.playerTwoScore,
    this.playerOneElapsed,
    this.playerTwoElapsed,
    this.winnerId,
  });

  final String id;
  final String playerOne;
  final String playerTwo;
  final List<QuizQuestion> questions;
  final int duration;
  final String status;
  final int? playerOneScore;
  final int? playerTwoScore;
  final int? playerOneElapsed;
  final int? playerTwoElapsed;
  final String? winnerId;

  factory DuelMatch.fromMap(Map<String, dynamic> map) {
    final rawQuestions = (map['questions'] as List).cast<Map<String, dynamic>>();
    return DuelMatch(
      id: map['id'] as String,
      playerOne: map['player_one'] as String,
      playerTwo: map['player_two'] as String,
      questions: rawQuestions.map(QuizQuestion.fromJson).toList(),
      duration: map['duration'] as int,
      status: map['status'] as String,
      playerOneScore: map['player_one_score'] as int?,
      playerTwoScore: map['player_two_score'] as int?,
      playerOneElapsed: map['player_one_elapsed_ms'] as int?,
      playerTwoElapsed: map['player_two_elapsed_ms'] as int?,
      winnerId: map['winner_id'] as String?,
    );
  }
}

class DuelService {
  DuelService(this.client);
  final SupabaseClient client;
  static const ranks = [
    'Bronze', 'Silver', 'Or', 'Platine', 'Diamant', 'Maître',
    'Champion maître', 'Empereur'
  ];

  Future<String> ensureUser() async {
    var user = client.auth.currentUser;
    if (user == null) {
      final response = await client.auth.signInAnonymously();
      user = response.user;
    }
    if (user == null) throw Exception('Connexion anonyme impossible.');
    return user.id;
  }

  Future<DuelProfile> loadProfile() async {
    final id = await ensureUser();
    final row = await client.from('duel_profiles').select().eq('user_id', id).maybeSingle();
    if (row == null) return const DuelProfile(rankIndex: 0, points: 0);
    return DuelProfile(
      rankIndex: (row['rank_index'] as num).toInt().clamp(0, 7).toInt(),
      points: (row['points'] as num).toInt().clamp(0, 100).toInt(),
    );
  }

  List<Map<String, dynamic>> makeQuestionPayload(List<QuizQuestion> bank, int duration) {
    final usable = bank.where((q) => q.answers.length >= 2).toList()..shuffle(Random());
    final count = min(duration * 4, usable.length);
    return usable.take(count).map((q) => <String, dynamic>{
      'category': q.category.name,
      'question': q.question,
      'answers': q.answers,
      'correct': q.correctIndex,
      'explanation': q.explanation,
    }).toList();
  }

  Future<String?> tryJoinQueue({
    required String nickname,
    required int duration,
    required List<Map<String, dynamic>> questions,
  }) async {
    await ensureUser();
    final result = await client.rpc('join_duel_queue', params: {
      'p_nickname': nickname,
      'p_duration': duration,
      'p_questions': questions,
    });
    return result?.toString();
  }

  Future<void> leaveQueue() async {
    await client.rpc('leave_duel_queue');
  }

  Future<DuelMatch> loadMatch(String id) async {
    final row = await client.from('duel_matches').select().eq('id', id).single();
    return DuelMatch.fromMap(row);
  }

  Future<void> submitResult({required String matchId, required int score, required int elapsedMs}) async {
    await client.rpc('submit_duel_result', params: {
      'p_match_id': matchId,
      'p_score': score,
      'p_elapsed_ms': elapsedMs,
    });
  }
}
