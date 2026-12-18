# Mode Duel en ligne — Flash Culture

Le projet contient maintenant l'interface et la logique du duel 1 contre 1. Le vrai matchmaking nécessite un projet Supabase (gratuit pour commencer, dans les limites du forfait).

## Règles intégrées

- Durées proposées : 1, 2 ou 5 minutes.
- 4 questions par minute (4, 8 ou 20 questions).
- Questions tirées au hasard dans toute la banque, tous domaines mélangés.
- Les deux joueurs reçoivent le même tirage et le même ordre de réponses.
- La victoire dépend d'abord du nombre de bonnes réponses ; à score égal, le temps le plus court gagne.
- Rangs : Bronze, Silver, Or, Platine, Diamant, Maître, Champion maître, Empereur.
- Victoire : +25 à +75 points. Défaite : -10 à -30 points.
- Les points passent de 0 à 100 ; la progression et la rétrogradation de rang sont gérées côté base de données.

## Configuration Supabase requise pour le vrai mode en ligne

1. Créer un projet sur https://supabase.com/.
2. Dans Authentication > Sign In / Providers, activer Anonymous Sign-Ins.
3. Ouvrir SQL Editor et exécuter tout le fichier `supabase/duel_setup.sql`.
4. Dans Project Settings > API, copier l'URL du projet et la clé `anon` / publishable.
5. Depuis le dossier `flash_culture`, lancer (remplacer les deux valeurs) :

```powershell
flutter pub get
flutter run -d edge --dart-define=SUPABASE_URL=https://TON-PROJET.supabase.co --dart-define=SUPABASE_ANON_KEY=TA_CLE_ANON
```

Ne jamais utiliser la clé `service_role` dans l'application Flutter. La clé `anon` est prévue pour l'application cliente et les accès sont limités par les politiques RLS et les fonctions SQL.

## Limites de cette première version

- Le matchmaking recherche un adversaire ayant choisi la même durée.
- La banque de questions du joueur qui entre le premier dans la file est partagée avec les deux joueurs.
- Cette première version est un MVP : avant un lancement public avec classement compétitif, il faudra déplacer la sélection et la validation des réponses côté serveur afin de mieux empêcher la triche, ajouter une protection contre les abandons et prévoir une gestion des pseudos/comptes.
