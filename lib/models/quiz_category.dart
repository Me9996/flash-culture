import 'package:flutter/material.dart';

/// Les catégories sont un enum : plus de chaînes de caractères à garder
/// identiques à la lettre entre la liste, les thèmes et les questions.
/// Le nom Dart (`animaux`, `geographie`…) est l’identifiant utilisé dans
/// `assets/questions.json`.
enum QuizCategory {
  animaux('Animaux', Color(0xFFF0FAF3), Color(0xFFE2F3E9), Color(0xFF2C8A5B),
      Icons.pets_rounded),
  espace('Espace', Color(0xFFF1F1FF), Color(0xFFE5E8FF), Color(0xFF555AC8),
      Icons.rocket_launch_rounded),
  football('Football', Color(0xFFF0F9EA), Color(0xFFE1F2D9), Color(0xFF36834D),
      Icons.sports_soccer_rounded),
  sport('Sport', Color(0xFFF0F9EA), Color(0xFFE1F2D9), Color(0xFF36834D),
      Icons.emoji_events_rounded),
  histoire('Histoire', Color(0xFFFFF6EA), Color(0xFFF6E7D2), Color(0xFFAA6B35),
      Icons.account_balance_rounded),
  geographie('Géographie', Color(0xFFEEF8FC), Color(0xFFDCEFF7),
      Color(0xFF287B9A), Icons.public_rounded),
  sciences('Sciences', Color(0xFFEBF9FA), Color(0xFFD9F0F1), Color(0xFF21818A),
      Icons.biotech_rounded),
  technologie('Technologie', Color(0xFFF2F3FA), Color(0xFFE3E7F5),
      Color(0xFF58678E), Icons.memory_rounded),
  nature('Nature & environnement', Color(0xFFF2F8EC), Color(0xFFE4F0D8),
      Color(0xFF63843D), Icons.eco_rounded),
  corps('Corps humain', Color(0xFFEBF9FA), Color(0xFFD9F0F1), Color(0xFF21818A),
      Icons.favorite_rounded),
  arts('Arts', Color(0xFFFFF1F4), Color(0xFFF8E3EA), Color(0xFFAD5476),
      Icons.palette_rounded),
  cinema('Cinéma & séries', Color(0xFFFFF1F4), Color(0xFFF8E3EA),
      Color(0xFFAD5476), Icons.movie_rounded),
  musique('Musique', Color(0xFFF9F1FF), Color(0xFFEFE1F8), Color(0xFF8553A8),
      Icons.music_note_rounded),
  litterature('Littérature', Color(0xFFFFF8E9), Color(0xFFF6EDD6),
      Color(0xFF967334), Icons.auto_stories_rounded),
  cuisine('Cuisine', Color(0xFFFFF4EC), Color(0xFFF9E5D7), Color(0xFFC06D3E),
      Icons.restaurant_rounded),
  mythologie('Mythologie', Color(0xFFF3F0FF), Color(0xFFE6E0F7),
      Color(0xFF6D5AA5), Icons.auto_awesome_rounded),
  inventions('Inventions', Color(0xFFF2F3FA), Color(0xFFE3E7F5),
      Color(0xFF58678E), Icons.build_rounded),
  culture('Culture générale', Color(0xFFFFF8E8), Color(0xFFFFEFCB),
      Color(0xFFB7791F), Icons.lightbulb_rounded),
  architecture('Architecture', Color(0xFFF1F4F7), Color(0xFFE2E9EF),
      Color(0xFF597184), Icons.apartment_rounded),
  mathematiques('Mathématiques', Color(0xFFF0F4FF), Color(0xFFDFE8FB),
      Color(0xFF3F63B8), Icons.calculate_rounded),
  langues('Langues & mots', Color(0xFFEFF9F6), Color(0xFFDAF1EA),
      Color(0xFF2E8B76), Icons.translate_rounded),
  philosophie('Philosophie', Color(0xFFF6F2EC), Color(0xFFEAE2D6),
      Color(0xFF7A6247), Icons.psychology_rounded),
  economie('Économie', Color(0xFFF7F8EA), Color(0xFFECEFCF), Color(0xFF7C8A1E),
      Icons.trending_up_rounded),
  jeux('Jeux vidéo', Color(0xFFFBEFFA), Color(0xFFF2DDF0), Color(0xFFB2479F),
      Icons.sports_esports_rounded),
  institutions('Institutions & droit', Color(0xFFF0F2F7), Color(0xFFE1E5EF),
      Color(0xFF45548A), Icons.gavel_rounded),
  actualites('Actualités & événements récents', Color(0xFFFFF4EF),
      Color(0xFFFFE7DD), Color(0xFFBE6748), Icons.newspaper_rounded);

  const QuizCategory(
    this.label,
    this.backgroundStart,
    this.backgroundEnd,
    this.accent,
    this.icon,
  );

  final String label;
  final Color backgroundStart;
  final Color backgroundEnd;
  final Color accent;
  final IconData icon;

  bool get isNews => this == QuizCategory.actualites;
}
