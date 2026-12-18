import 'package:flutter/material.dart';

import 'logic/session_controller.dart';
import 'models/quiz_question.dart';
import 'screens/domains_screen.dart';
import 'screens/duration_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/result_screen.dart';
import 'theme/app_theme.dart';

class FlashCultureApp extends StatelessWidget {
  const FlashCultureApp({super.key, required this.questions, this.onlineConfigured = false});

  final List<QuizQuestion> questions;
  final bool onlineConfigured;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flash Culture',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: AppShell(questions: questions, onlineConfigured: onlineConfigured),
    );
  }
}

/// Héberge le contrôleur de session et gère le bouton retour du système :
/// chaque écran revient à l’étape précédente au lieu de quitter l’app.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.questions, required this.onlineConfigured});

  final List<QuizQuestion> questions;
  final bool onlineConfigured;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  late final SessionController _controller;

  @override
  void initState() {
    super.initState();
    _controller = SessionController(widget.questions);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _controller.onLifecycleChanged(state);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  Widget _screenFor(AppScreen screen) {
    return switch (screen) {
      AppScreen.duration => DurationScreen(
          key: const ValueKey('duration'), controller: _controller,
          questions: widget.questions, onlineConfigured: widget.onlineConfigured),
      AppScreen.domains => DomainsScreen(
          key: const ValueKey('domains'), controller: _controller),
      AppScreen.quiz =>
        QuizScreen(key: const ValueKey('quiz'), controller: _controller),
      AppScreen.result =>
        ResultScreen(key: const ValueKey('result'), controller: _controller),
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final screen = _controller.screen;
        return PopScope(
          canPop: screen == AppScreen.duration,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            if (screen == AppScreen.quiz) {
              confirmQuit(context, _controller);
            } else {
              _controller.handleBack();
            }
          },
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 320),
            switchInCurve: Curves.easeOutCubic,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.04, 0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: _screenFor(screen),
          ),
        );
      },
    );
  }
}
