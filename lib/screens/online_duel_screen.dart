import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/quiz_question.dart';
import '../online/duel_service.dart';
import '../theme/app_theme.dart';

class OnlineDuelScreen extends StatefulWidget {
  const OnlineDuelScreen({super.key, required this.questions, required this.onlineConfigured});
  final List<QuizQuestion> questions;
  final bool onlineConfigured;

  @override
  State<OnlineDuelScreen> createState() => _OnlineDuelScreenState();
}

class _OnlineDuelScreenState extends State<OnlineDuelScreen> {
  static const durations = [1, 2, 5];
  static const ranks = DuelService.ranks;
  final _nickname = TextEditingController(text: 'Joueur');
  DuelService? _service;
  int _duration = 2;
  DuelProfile _profile = const DuelProfile(rankIndex: 0, points: 0);
  bool _loading = true;
  bool _searching = false;
  String? _error;
  DuelMatch? _match;
  int _questionIndex = 0;
  int _score = 0;
  int _secondsLeft = 0;
  int _elapsedMs = 0;
  int? _selected;
  Timer? _timer;
  bool _finished = false;
  Map<String, dynamic>? _finalMatch;

  @override
  void initState() {
    super.initState();
    if (widget.onlineConfigured) {
      _service = DuelService(Supabase.instance.client);
      _loadProfile();
    } else {
      _loading = false;
      _error = 'Le mode en ligne doit être configuré avant de pouvoir chercher un adversaire.';
    }
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await _service!.loadProfile();
      if (mounted) setState(() { _profile = profile; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = 'Connexion impossible : $e'; _loading = false; });
    }
  }

  Future<void> _findOpponent() async {
    setState(() { _searching = true; _error = null; });
    try {
      final payload = _service!.makeQuestionPayload(widget.questions, _duration);
      if (payload.isEmpty) throw Exception('Aucune question disponible.');
      final deadline = DateTime.now().add(const Duration(minutes: 3));
      String? matchId;
      while (mounted && DateTime.now().isBefore(deadline) && matchId == null) {
        matchId = await _service!.tryJoinQueue(
          nickname: _nickname.text.trim().isEmpty ? 'Joueur' : _nickname.text.trim(),
          duration: _duration,
          questions: payload,
        );
        if (matchId == null) await Future.delayed(const Duration(seconds: 2));
      }
      if (matchId == null) {
        await _service!.leaveQueue();
        throw Exception('Aucun adversaire trouvé. Réessaie dans un instant.');
      }
      final match = await _service!.loadMatch(matchId);
      if (!mounted) return;
      setState(() {
        _match = match;
        _secondsLeft = match.duration * 60;
        _questionIndex = 0;
        _score = 0;
        _elapsedMs = 0;
        _selected = null;
        _finished = false;
      });
      _startClock();
    } catch (e) {
      if (mounted) setState(() { _error = '$e'; _searching = false; });
    }
  }

  void _startClock() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _finished) { timer.cancel(); return; }
      setState(() {
        _secondsLeft--;
        _elapsedMs += 1000;
      });
      if (_secondsLeft <= 0) _finishGame();
    });
  }

  void _answer(int index) {
    if (_selected != null || _finished || _match == null) return;
    final question = _match!.questions[_questionIndex];
    setState(() {
      _selected = index;
      if (index == question.correctIndex) _score++;
    });
    Future.delayed(const Duration(milliseconds: 350), () {
      if (!mounted || _finished) return;
      if (_questionIndex + 1 >= _match!.questions.length) {
        _finishGame();
      } else {
        setState(() { _questionIndex++; _selected = null; });
      }
    });
  }

  Future<void> _finishGame() async {
    if (_finished || _match == null) return;
    _finished = true;
    _timer?.cancel();
    setState(() {});
    try {
      await _service!.submitResult(matchId: _match!.id, score: _score, elapsedMs: _elapsedMs);
      Map<String, dynamic>? row;
      final deadline = DateTime.now().add(const Duration(seconds: 45));
      while (mounted && DateTime.now().isBefore(deadline)) {
        row = (await _service!.loadMatch(_match!.id)).status == 'finished'
            ? await Supabase.instance.client.from('duel_matches').select().eq('id', _match!.id).single()
            : null;
        if (row != null) break;
        await Future.delayed(const Duration(seconds: 2));
      }
      final profile = await _service!.loadProfile();
      if (mounted) setState(() { _finalMatch = row; _profile = profile; _searching = false; });
    } catch (e) {
      if (mounted) setState(() { _error = 'Résultat envoyé, mais récupération du classement impossible : $e'; _searching = false; });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _nickname.dispose();
    if (_searching && _match == null && _service != null) _service!.leaveQueue();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.onlineConfigured) return _buildSetupRequired();
    if (_match != null && _finalMatch == null) return _finished ? _buildWaitingResult() : _buildGame();
    if (_finalMatch != null) return _buildResult();
    return Scaffold(
      appBar: AppBar(title: const Text('DUEL EN LIGNE'), centerTitle: true),
      body: SafeArea(child: Center(child: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 12),
            const Icon(Icons.sports_martial_arts_rounded, size: 58, color: AppColors.teal),
            const SizedBox(height: 12),
            const Text('Défie un joueur', textAlign: TextAlign.center, style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: AppColors.ink)),
            const SizedBox(height: 8),
            const Text('Les deux joueurs reçoivent exactement les mêmes questions, tirées au hasard dans tous les domaines.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.body, height: 1.5)),
            const SizedBox(height: 24),
            _rankCard(),
            const SizedBox(height: 22),
            const Text('PSEUDO', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.muted, fontSize: 11, letterSpacing: 1)),
            const SizedBox(height: 8),
            TextField(controller: _nickname, maxLength: 18, decoration: const InputDecoration(hintText: 'Ton pseudo', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            const Text('DURÉE DU DUEL', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.muted, fontSize: 11, letterSpacing: 1)),
            const SizedBox(height: 10),
            SegmentedButton<int>(segments: [for (final m in durations) ButtonSegment(value: m, label: Text('$m min'))], selected: {_duration}, onSelectionChanged: (v) => setState(() => _duration = v.first)),
            const SizedBox(height: 8),
            Text('${_duration * 4} questions · domaines mélangés · mêmes questions pour les deux joueurs', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
            const SizedBox(height: 20),
            if (_error != null) Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFFFEEEE), borderRadius: BorderRadius.circular(12)), child: Text(_error!, style: const TextStyle(color: AppColors.danger))),
            FilledButton.icon(onPressed: _loading || _searching || !widget.onlineConfigured ? null : _findOpponent, icon: _searching ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.search_rounded), label: Text(_searching ? 'Recherche d’un adversaire…' : 'Trouver un adversaire'), style: FilledButton.styleFrom(backgroundColor: AppColors.teal, padding: const EdgeInsets.symmetric(vertical: 17))),
            if (_searching) TextButton(onPressed: () async { await _service!.leaveQueue(); if (mounted) setState(() => _searching = false); }, child: const Text('Annuler la recherche')),
            const SizedBox(height: 12),
            const Text('Une connexion Internet est nécessaire. Le mode en ligne doit être configuré avec le projet Supabase fourni.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, fontSize: 11)),
          ],
        )),
      ))),
    );
  }

  Widget _buildSetupRequired() => Scaffold(
    appBar: AppBar(title: const Text('DUEL EN LIGNE'), centerTitle: true),
    body: SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Icon(Icons.cloud_off_rounded, size: 58, color: AppColors.teal),
      const SizedBox(height: 16),
      const Text('Le duel en ligne doit être connecté', textAlign: TextAlign.center, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: AppColors.ink)),
      const SizedBox(height: 12),
      const Text('Le mode 1 contre 1 utilise Supabase pour mettre les joueurs en relation, partager les mêmes questions et enregistrer les rangs. Le reste de Flash Culture continue de fonctionner sans ce réglage.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.body, height: 1.5)),
      const SizedBox(height: 20),
      const Text('À CONFIGURER', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.muted, letterSpacing: 1)),
      const SizedBox(height: 10),
      const Text('1. Créer un projet Supabase.\n2. Activer les connexions anonymes dans Authentication.\n3. Exécuter le fichier supabase/duel_setup.sql dans le SQL Editor.\n4. Relancer Flutter avec l’URL du projet et la clé anon.', style: TextStyle(color: AppColors.ink, height: 1.7)),
      const SizedBox(height: 12),
      Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFFF2F6FA), borderRadius: BorderRadius.circular(12)), child: const SelectableText('flutter run -d edge --dart-define=SUPABASE_URL=https://TON-PROJET.supabase.co --dart-define=SUPABASE_ANON_KEY=TA_CLE_ANON', style: TextStyle(fontSize: 12, fontFamily: 'monospace'))),
      const SizedBox(height: 16),
      const Text('Ne mets jamais la clé service_role dans l’application. Utilise uniquement la clé anon publique.', style: TextStyle(color: AppColors.danger, fontSize: 12, fontWeight: FontWeight.w600)),
    ]))))),
  );

  Widget _rankCard() => Container(
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF25334B), Color(0xFF405675)]), borderRadius: BorderRadius.circular(18)),
    child: _loading ? const Center(child: CircularProgressIndicator(color: Colors.white)) : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('TON RANG', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
      const SizedBox(height: 5),
      Row(children: [const Icon(Icons.military_tech_rounded, color: Color(0xFFFFD36A), size: 32), const SizedBox(width: 8), Text(_profile.rank, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)), const Spacer(), Text('${_profile.points}/100', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))]),
      const SizedBox(height: 10),
      ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: _profile.points / 100, minHeight: 8, backgroundColor: Colors.white24, color: const Color(0xFFFFD36A))),
      const SizedBox(height: 8),
      const Text('Victoire : +25 à +75 points · Défaite : −10 à −30 points', style: TextStyle(color: Colors.white70, fontSize: 11)),
    ]),
  );

  Widget _buildGame() {
    final match = _match!;
    final q = match.questions[_questionIndex];
    final minutes = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsLeft % 60).toString().padLeft(2, '0');
    return Scaffold(appBar: AppBar(title: const Text('DUEL EN COURS'), automaticallyImplyLeading: false), body: SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(22), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 620), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [Expanded(child: _scoreBox('TOI', '$_score')), const SizedBox(width: 10), Expanded(child: _scoreBox('ADVERSAIRE', '…'))]),
      const SizedBox(height: 18),
      Text('$minutes:$seconds', textAlign: TextAlign.center, style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: AppColors.ink)),
      Text('QUESTION ${_questionIndex + 1}/${match.questions.length}', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.bold, letterSpacing: 1)),
      const SizedBox(height: 25),
      Text(q.category.label.toUpperCase(), style: const TextStyle(color: AppColors.teal, fontWeight: FontWeight.w800, letterSpacing: 1)),
      const SizedBox(height: 10),
      Text(q.question, style: const TextStyle(color: AppColors.ink, fontSize: 23, height: 1.3, fontWeight: FontWeight.w800)),
      const SizedBox(height: 22),
      for (var i = 0; i < q.answers.length; i++) Padding(padding: const EdgeInsets.only(bottom: 10), child: OutlinedButton(onPressed: _selected == null ? () => _answer(i) : null, style: OutlinedButton.styleFrom(backgroundColor: _selected == i ? (i == q.correctIndex ? const Color(0xFFE5F5EC) : const Color(0xFFFFEEEE)) : Colors.white, padding: const EdgeInsets.all(16), alignment: Alignment.centerLeft, side: BorderSide(color: _selected == i ? (i == q.correctIndex ? AppColors.success : AppColors.danger) : AppColors.line)), child: Text(q.answers[i], style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w600)))),
      const SizedBox(height: 8),
      Text('Les réponses sont définitives : réfléchis vite !', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
    ]))))));
  }

  Widget _buildWaitingResult() => Scaffold(
    appBar: AppBar(title: const Text('DUEL TERMINÉ'), automaticallyImplyLeading: false),
    body: const Center(child: Padding(padding: EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [
      CircularProgressIndicator(),
      SizedBox(height: 18),
      Text('En attente de ton adversaire…', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: AppColors.ink)),
      SizedBox(height: 8),
      Text('Ton score est envoyé. Le résultat et les points seront affichés dès que l’autre joueur aura terminé.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.body, height: 1.5)),
    ]))),
  );

  Widget _scoreBox(String label, String score) => Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.line)), child: Column(children: [Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 10, fontWeight: FontWeight.bold)), Text(score, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: AppColors.ink))]));

  Widget _buildResult() {
    final row = _finalMatch!;
    final myId = Supabase.instance.client.auth.currentUser!.id;
    final myScore = myId == row['player_one'] ? row['player_one_score'] as int : row['player_two_score'] as int;
    final otherScore = myId == row['player_one'] ? row['player_two_score'] as int : row['player_one_score'] as int;
    final winner = row['winner_id'] as String?;
    final draw = winner == null;
    final won = winner == myId;
    final title = draw ? 'ÉGALITÉ' : (won ? 'VICTOIRE !' : 'DÉFAITE');
    final delta = (myId == row['player_one'] ? row['points_change_one'] : row['points_change_two']) as int? ?? 0;
    return Scaffold(appBar: AppBar(title: const Text('RÉSULTAT DU DUEL'), automaticallyImplyLeading: false), body: SafeArea(child: Center(child: Padding(padding: const EdgeInsets.all(24), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Icon(draw ? Icons.handshake_rounded : (won ? Icons.emoji_events_rounded : Icons.sentiment_dissatisfied_rounded), size: 72, color: draw ? AppColors.teal : (won ? AppColors.goldDeep : AppColors.muted)),
      const SizedBox(height: 14), Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: AppColors.ink)),
      const SizedBox(height: 18), Row(children: [Expanded(child: _scoreBox('TON SCORE', '$myScore')), const SizedBox(width: 12), Expanded(child: _scoreBox('ADVERSAIRE', '$otherScore'))]),
      const SizedBox(height: 22), Text('${delta >= 0 ? '+' : ''}$delta points', textAlign: TextAlign.center, style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: delta >= 0 ? AppColors.success : AppColors.danger)),
      const SizedBox(height: 8), Text('${_profile.rank} · ${_profile.points}/100', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.body, fontWeight: FontWeight.bold)),
      const SizedBox(height: 25), FilledButton(onPressed: () => setState(() { _match = null; _finalMatch = null; _searching = false; _error = null; }), child: const Text('Retour au salon')),
    ]))))));
  }
}
