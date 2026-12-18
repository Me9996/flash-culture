import 'package:flutter/material.dart';

import '../logic/session_controller.dart';
import '../models/quiz_question.dart';
import 'online_duel_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_slide_in.dart';

class DurationScreen extends StatelessWidget {
  const DurationScreen({super.key, required this.controller, required this.questions, required this.onlineConfigured});

  final SessionController controller;
  final List<QuizQuestion> questions;
  final bool onlineConfigured;

  static const _options = [
    (1, Icons.flash_on_rounded),
    (2, Icons.bolt_rounded),
    (5, Icons.auto_awesome_rounded),
    (10, Icons.timer_rounded),
    (15, Icons.hourglass_bottom_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFF8FFFC),
                    Color(0xFFEAF7F1),
                    Color(0xFFF5FBF8),
                  ],
                ),
              ),
            ),
          ),
          const FadeSlideIn(
            delay: Duration(milliseconds: 100),
            child: _Motifs(),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 650),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _Brand(),
                      const SizedBox(height: 42),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 13, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.goldSoft,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Text(
                          'UNE PETITE PAUSE, UN GRAND APPRENTISSAGE',
                          style: TextStyle(
                            color: AppColors.goldInk,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Tu as\nquelques minutes ?',
                        style: TextStyle(
                          color: AppColors.ink,
                          fontSize: 43,
                          height: 1.08,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1.5,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Choisis le temps dont tu disposes. Ensuite, tu pourras sélectionner les sujets qui t’intéressent.',
                        style: TextStyle(
                            color: AppColors.body, fontSize: 15, height: 1.55),
                      ),
                      const SizedBox(height: 34),
                      const Text(
                        'COMBIEN DE TEMPS AS-TU ?',
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.3,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (final (minutes, icon) in _options)
                            _TimeOption(
                              title: '$minutes min',
                              subtitle:
                                  '${minutes * SessionController.questionsPerMinute} questions',
                              icon: icon,
                              onTap: () => controller.selectDuration(minutes),
                            ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => OnlineDuelScreen(
                                questions: questions,
                                onlineConfigured: onlineConfigured,
                              ),
                            ),
                          ),
                          icon: const Icon(Icons.flash_on_rounded),
                          label: const Text('Duel en ligne · 1 contre 1'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.tealDark,
                            side: const BorderSide(color: AppColors.teal),
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 23),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.lightbulb_outline_rounded,
                                color: AppColors.teal, size: 21),
                            SizedBox(width: 11),
                            Expanded(
                              child: Text(
                                'Chaque minute te permet de répondre à 4 questions. Le chrono se met en pause pendant que tu lis l’explication.',
                                style: TextStyle(
                                  color: AppColors.body,
                                  fontSize: 12,
                                  height: 1.45,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Center(
                        child: Text(
                          'ÉTAPE 1 SUR 2 · CHOIX DE LA DURÉE',
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          height: 48,
          width: 48,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFD36A), Color(0xFFF2B544)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFF2B544).withValues(alpha: 0.22),
                blurRadius: 16,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: const Icon(Icons.bolt_rounded,
              color: Color(0xFF263044), size: 30),
        ),
        const SizedBox(width: 12),
        const Text(
          'FLASH CULTURE',
          style: TextStyle(
            color: AppColors.ink,
            fontSize: 17,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }
}

class _Motifs extends StatelessWidget {
  const _Motifs();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: 0.17,
        child: Image.asset(
          'assets/images/motifs_verre_vert.png',
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
        ),
      ),
    );
  }
}

class _TimeOption extends StatelessWidget {
  const _TimeOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 122,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE0E7EF)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1D3557).withValues(alpha: 0.045),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 34,
                  width: 34,
                  decoration: BoxDecoration(
                    color: AppColors.goldSoft,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, color: AppColors.goldDeep, size: 19),
                ),
                const SizedBox(height: 10),
                Text(title,
                    style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 3),
                Text(subtitle,
                    style:
                        const TextStyle(color: AppColors.muted, fontSize: 11)),
                const SizedBox(height: 8),
                const Row(
                  children: [
                    Text('Choisir',
                        style: TextStyle(
                            color: AppColors.teal,
                            fontSize: 12,
                            fontWeight: FontWeight.bold)),
                    SizedBox(width: 3),
                    Icon(Icons.arrow_forward_rounded,
                        color: AppColors.teal, size: 13),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
