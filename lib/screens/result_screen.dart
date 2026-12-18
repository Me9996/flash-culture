import 'package:flutter/material.dart';

import '../logic/session_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/pattern_background.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.controller});

  final SessionController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final total = c.questions.length;
    final answered = c.answeredCount;
    final perfect = total > 0 && answered == total && c.score == total;
    final ratio = answered == 0 ? 0.0 : c.score / answered;

    final title = perfect
        ? 'Incroyable !'
        : c.timedOut
            ? 'Temps écoulé !'
            : ratio >= 0.5
                ? 'Bien joué !'
                : 'Chaque découverte compte !';
    final message = c.timedOut
        ? 'Tu as répondu à $answered question${answered > 1 ? 's' : ''} sur $total avant la fin du chrono.'
        : perfect
            ? 'Carton plein. Tu as tout bon !'
            : 'Tu as appris de nouvelles choses. Reviens pour une autre mini-session.';

    return Scaffold(
      body: PatternBackground(
        gradient: const [Color(0xFFF9FBFF), Color(0xFFFFF7EA)],
        accent: AppColors.gold,
        kind: PatternKind.stars,
        opacity: 0.07,
        child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                children: [
                  Container(
                    height: 86,
                    width: 86,
                    decoration: BoxDecoration(
                      color: AppColors.gold.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.auto_awesome_rounded,
                        color: AppColors.goldDeep, size: 43),
                  ),
                  const SizedBox(height: 25),
                  Text(title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          color: AppColors.ink)),
                  const SizedBox(height: 8),
                  Text(message,
                      textAlign: TextAlign.center,
                      style:
                          const TextStyle(color: AppColors.body, height: 1.5)),
                  const SizedBox(height: 30),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      children: [
                        Text('${c.score} / $answered',
                            style: const TextStyle(
                                fontSize: 48,
                                color: AppColors.goldDeep,
                                fontWeight: FontWeight.w900)),
                        const SizedBox(height: 3),
                        const Text('BONNES RÉPONSES',
                            style: TextStyle(
                                color: AppColors.muted,
                                fontSize: 11,
                                letterSpacing: 1.4,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 19),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _Stat(label: 'Répondues', value: '$answered / $total'),
                            _Stat(
                                label: 'Temps alloué',
                                value: formatClock(c.allotted)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: c.backToHome,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.gold,
                        foregroundColor: AppColors.ink,
                        padding: const EdgeInsets.symmetric(vertical: 17),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15)),
                      ),
                      child: const Text('Faire une autre pause',
                          style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.ink)),
        const SizedBox(height: 4),
        Text(label,
            style: const TextStyle(color: AppColors.muted, fontSize: 12)),
      ],
    );
  }
}
