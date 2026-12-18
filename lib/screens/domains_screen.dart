import 'package:flutter/material.dart';

import '../logic/session_controller.dart';
import '../models/quiz_category.dart';
import '../theme/app_theme.dart';
import '../widgets/pattern_background.dart';

class DomainsScreen extends StatelessWidget {
  const DomainsScreen({super.key, required this.controller});

  final SessionController controller;

  void _toggle(BuildContext context, QuizCategory category, bool value) {
    if (!controller.toggleCategory(category, value)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tu peux choisir 4 domaines maximum.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final minutes = c.minutes ?? 1;
    final planned = c.plannedCount;
    final hasSelection = c.selectedCategories.isNotEmpty;
    final shortage = hasSelection && planned < c.requestedCount;

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFD),
      appBar: AppBar(
        leading: IconButton(
          onPressed: c.backToDuration,
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Changer la durée',
        ),
        title: const Text(
          'FLASH CULTURE',
          style: TextStyle(
              fontSize: 13, letterSpacing: 1.4, fontWeight: FontWeight.w900),
        ),
        centerTitle: true,
      ),
      body: PatternBackground(
        gradient: const [Color(0xFFF7FAFD), Color(0xFFF2F8F7)],
        accent: AppColors.teal,
        kind: PatternKind.dots,
        opacity: 0.025,
        glassMotifs: true,
        child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 30),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 650),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'À toi de choisir\ntes sujets !',
                    style: TextStyle(
                      color: AppColors.ink,
                      fontSize: 37,
                      height: 1.1,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1.1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Sélectionne jusqu’à 4 domaines. Ton quiz sera composé uniquement de ces sujets.',
                    style: TextStyle(
                        color: AppColors.body, fontSize: 14, height: 1.5),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF5F3),
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(color: const Color(0xFFD5EAE6)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.timer_rounded, color: AppColors.teal),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '$minutes min · ${c.requestedCount} questions',
                            style: const TextStyle(
                              color: AppColors.tealDark,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: c.backToDuration,
                          child: const Text('Modifier'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'TES DOMAINES',
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.3,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 11, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.goldSoft,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${c.selectedCategories.length}/${SessionController.maxCategories}',
                          style: const TextStyle(
                            color: AppColors.goldInk,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tu peux choisir entre 1 et 4 thèmes. Les questions d’actualité affichent leur date et leur source.',
                    style: TextStyle(
                        color: AppColors.muted, fontSize: 12, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 9,
                    runSpacing: 9,
                    children: [
                      for (final category in QuizCategory.values)
                        _chip(context, category),
                    ],
                  ),
                  if (hasSelection) ...[
                    const SizedBox(height: 18),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: shortage ? AppColors.goldSoft : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: shortage
                              ? const Color(0xFFF0D9A6)
                              : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            shortage
                                ? Icons.info_outline_rounded
                                : Icons.check_circle_outline_rounded,
                            size: 19,
                            color:
                                shortage ? AppColors.goldInk : AppColors.teal,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              shortage
                                  ? 'Seulement ${c.availableCount} questions pour cette sélection : ton quiz en comptera $planned (${formatClock(SessionController.allottedTime(planned))}), sans répétition. Ajoute un domaine pour l’allonger.'
                                  : '${c.availableCount} questions disponibles pour cette sélection, aucune ne sera répétée.',
                              style: const TextStyle(
                                  color: AppColors.body,
                                  fontSize: 12,
                                  height: 1.45),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 26),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: hasSelection ? c.start : null,
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(
                        hasSelection
                            ? 'Lancer mon quiz · $planned questions'
                            : 'Choisis au moins un domaine',
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.teal,
                        disabledBackgroundColor: const Color(0xFFE2E8F0),
                        foregroundColor: Colors.white,
                        disabledForegroundColor: AppColors.muted,
                        padding: const EdgeInsets.symmetric(
                            vertical: 17, horizontal: 18),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Center(
                    child: Text(
                      'ÉTAPE 2 SUR 2 · CHOIX DES DOMAINES',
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
      ),
    );
  }

  Widget _chip(BuildContext context, QuizCategory category) {
    final selected = controller.selectedCategories.contains(category);
    return FilterChip(
      label: Text('${category.label} · ${controller.categoryCount(category)}'),
      selected: selected,
      onSelected: (value) => _toggle(context, category, value),
      showCheckmark: true,
      selectedColor: const Color(0xFFE2F2EF),
      backgroundColor: Colors.white,
      checkmarkColor: AppColors.teal,
      labelStyle: TextStyle(
        color: selected ? AppColors.tealDark : const Color(0xFF344054),
        fontSize: 13,
        fontWeight: selected ? FontWeight.bold : FontWeight.w500,
      ),
      side: BorderSide(
        color: selected ? const Color(0xFF72B8AF) : AppColors.line,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    );
  }
}
