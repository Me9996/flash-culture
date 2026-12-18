import 'package:flutter/material.dart';

import '../logic/session_controller.dart';
import '../models/quiz_question.dart';
import '../theme/app_theme.dart';
import '../widgets/external_link.dart';

/// Demande confirmation avant de quitter une session en cours.
/// Le chrono est mis en pause pendant la boîte de dialogue.
Future<void> confirmQuit(
    BuildContext context, SessionController controller) async {
  controller.pauseTimer();
  final quit = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Quitter la session ?'),
      content: const Text('Ta progression sera perdue.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Continuer'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Quitter'),
        ),
      ],
    ),
  );
  if (quit == true) {
    controller.backToHome();
  } else {
    controller.resumeTimer();
  }
}

class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key, required this.controller});

  final SessionController controller;

  void _onAnswer(BuildContext context, int index) {
    controller.choose(index);
    // Précharge l’image de la question suivante pour éviter l’attente.
    final url = controller.nextQuestion?.imageUrl;
    if (url != null && !url.startsWith('assets/')) {
      precacheImage(NetworkImage(url), context, onError: (_, __) {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final question = c.currentQuestion;
    final visual = question.category;
    final progress = (c.questionIndex + 1) / c.questions.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF1FAF5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE6F4EC),
        leading: IconButton(
          onPressed: () => confirmQuit(context, c),
          icon: const Icon(Icons.close_rounded),
          tooltip: 'Quitter la session',
        ),
        title: const Text(
          'FLASH CULTURE',
          style: TextStyle(
              fontSize: 13, letterSpacing: 1.4, fontWeight: FontWeight.w900),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: _TimerChip(controller: c)),
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [visual.backgroundStart, visual.backgroundEnd],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.12,
                child: Image.asset(
                  'assets/images/motifs_verre_vert.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Positioned(
            top: 28,
            right: 8,
            child: IgnorePointer(
              child: Icon(visual.icon,
                  size: 166, color: visual.accent.withValues(alpha: 0.075)),
            ),
          ),
          Positioned(
            left: -18,
            bottom: 34,
            child: IgnorePointer(
              child: Icon(visual.icon,
                  size: 108, color: visual.accent.withValues(alpha: 0.055)),
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 14, 22, 22),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 6,
                            backgroundColor: const Color(0xFFE6ECF3),
                            valueColor:
                                AlwaysStoppedAnimation<Color>(visual.accent),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 7),
                                decoration: BoxDecoration(
                                  color: visual.accent.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  visual.label.toUpperCase(),
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: visual.accent,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${c.questionIndex + 1} / ${c.questions.length}',
                              style: const TextStyle(
                                  color: AppColors.body, fontSize: 12),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'QUESTION DU MOMENT',
                          style: TextStyle(
                            color: AppColors.body,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.3,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (visual.isNews && question.updatedAt != null)
                          Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: visual.accent.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color: visual.accent.withValues(alpha: 0.20)),
                            ),
                            child: Text(
                              'ACTUALITÉ · INFO DU ${question.updatedAt}',
                              style: TextStyle(
                                color: visual.accent,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        Text(
                          question.question,
                          style: const TextStyle(
                            fontSize: 27,
                            height: 1.2,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                            color: AppColors.ink,
                          ),
                        ),
                        if (question.imageUrl != null) ...[
                          const SizedBox(height: 18),
                          _QuestionImage(url: question.imageUrl!),
                          _ImageCredit(question: question),
                        ],
                        const SizedBox(height: 24),
                        for (var i = 0; i < question.answers.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _AnswerOption(
                              index: i,
                              text: question.answers[i],
                              answered: c.answered,
                              isCorrect: i == question.correctIndex,
                              isSelected: i == c.selectedAnswer,
                              onTap: () => _onAnswer(context, i),
                            ),
                          ),
                        if (c.answered) ...[
                          const SizedBox(height: 7),
                          _ExplanationCard(
                            question: question,
                            isCorrect: c.selectedAnswer == question.correctIndex,
                          ),
                        ],
                        const SizedBox(height: 22),
                        if (c.answered)
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: c.next,
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.gold,
                                foregroundColor: AppColors.ink,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 17),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15)),
                              ),
                              child: Text(
                                c.isLastQuestion
                                    ? 'Voir mon résultat'
                                    : 'Question suivante',
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w800),
                              ),
                            ),
                          )
                        else
                          const Center(
                            child: Text(
                              'Choisis une réponse pour découvrir le fait.',
                              style: TextStyle(
                                  color: AppColors.body, fontSize: 12),
                            ),
                          ),
                      ],
                    ),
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

class _TimerChip extends StatelessWidget {
  const _TimerChip({required this.controller});

  final SessionController controller;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Duration>(
      valueListenable: controller.remaining,
      builder: (context, left, _) {
        final paused = controller.answered;
        return Semantics(
          label: paused
              ? 'Chrono en pause, ${formatClock(left)} restantes'
              : 'Temps restant ${formatClock(left)}',
          excludeSemantics: true,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF0F6),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(
                  paused
                      ? Icons.pause_circle_outline_rounded
                      : Icons.timer_outlined,
                  size: 16,
                  color: AppColors.goldInk,
                ),
                const SizedBox(width: 5),
                Text(
                  formatClock(left),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _QuestionImage extends StatelessWidget {
  const _QuestionImage({required this.url});

  final String url;

  static Widget _error(BuildContext context, Object error, StackTrace? trace) {
    return const SizedBox(
      height: 150,
      child: Center(
        child: Text(
          'Image indisponible — tu peux quand même répondre.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.body),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAsset = url.startsWith('assets/');
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxHeight: 230),
        color: const Color(0xFFE9EEF4),
        child: isAsset
            ? Image.asset(url,
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: _error)
            : Image.network(
                url,
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const SizedBox(
                    height: 190,
                    child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                },
                errorBuilder: _error,
              ),
      ),
    );
  }
}

class _ImageCredit extends StatelessWidget {
  const _ImageCredit({required this.question});

  final QuizQuestion question;

  @override
  Widget build(BuildContext context) {
    final credit = question.imageCredit;
    if (credit == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 10,
        children: [
          Text(credit,
              style: const TextStyle(
                  fontSize: 11, color: AppColors.body, height: 1.4)),
          if (question.imageCreditUrl != null)
            ExternalLink(
                label: 'Source', url: question.imageCreditUrl!, fontSize: 11),
          if (question.imageLicenseUrl != null)
            ExternalLink(
                label: 'Licence', url: question.imageLicenseUrl!, fontSize: 11),
        ],
      ),
    );
  }
}

class _AnswerOption extends StatelessWidget {
  const _AnswerOption({
    required this.index,
    required this.text,
    required this.answered,
    required this.isCorrect,
    required this.isSelected,
    required this.onTap,
  });

  final int index;
  final String text;
  final bool answered;
  final bool isCorrect;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    var border = AppColors.line;
    var background = Colors.white;
    var verdict = '';
    if (answered && isCorrect) {
      border = AppColors.success;
      background = const Color(0xFFE7F5ED);
      verdict = ', bonne réponse';
    } else if (answered && isSelected) {
      border = AppColors.danger;
      background = const Color(0xFFFFEAEA);
      verdict = ', réponse erronée';
    }
    final letter = String.fromCharCode(65 + index);

    return Semantics(
      button: true,
      enabled: !answered,
      excludeSemantics: true,
      label: 'Réponse $letter : $text$verdict',
      onTap: answered ? null : onTap,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: answered ? null : onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
            decoration: BoxDecoration(
              border: Border.all(color: border, width: 1.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF1F4F8),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    letter,
                    style: const TextStyle(
                        color: AppColors.goldInk,
                        fontSize: 12,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w600),
                  ),
                ),
                if (answered && isCorrect)
                  const Icon(Icons.check_circle_rounded,
                      color: AppColors.success, size: 20)
                else if (answered && isSelected)
                  const Icon(Icons.cancel_rounded,
                      color: AppColors.danger, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ExplanationCard extends StatelessWidget {
  const _ExplanationCard({required this.question, required this.isCorrect});

  final QuizQuestion question;
  final bool isCorrect;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F5F4),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isCorrect
              ? AppColors.success.withValues(alpha: 0.5)
              : AppColors.gold.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isCorrect
                    ? Icons.check_circle_rounded
                    : Icons.lightbulb_rounded,
                color: isCorrect ? AppColors.success : AppColors.goldDeep,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                isCorrect ? 'Bien joué !' : 'Le savais-tu ?',
                style: const TextStyle(
                    fontWeight: FontWeight.w800, color: AppColors.ink),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            question.explanation,
            style: const TextStyle(
                color: Color(0xFF445165), fontSize: 13, height: 1.45),
          ),
          if (question.sourceLabel != null) ...[
            const SizedBox(height: 12),
            const Divider(height: 1, color: Color(0xFFD9E2E8)),
            const SizedBox(height: 9),
            Text(
              'SOURCE : ${question.sourceLabel}',
              style: const TextStyle(
                color: Color(0xFF445165),
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (question.sourceUrl != null)
              ExternalLink(label: 'Ouvrir la source', url: question.sourceUrl!),
          ],
        ],
      ),
    );
  }
}
