> Étude du 30/12/2026 (agent Opus, lecture du code et recherche web). Propositions à valider par Wael, rien n'est codé.

# Première expérience d'Orderix : audit, état de l'art, plan

## Diagnostic
- **50 % à J1 ne se garantit pas.** En Europe, c'est le niveau du 1 % des meilleurs jeux mobiles.
- **Je propose 40 % comme objectif et 50 % comme ambition.**
- **Trois freins se corrigent vite :** aucun rappel ne peut partir pour J1, deux des trois premiers jeux peuvent bloquer une débutante, et rien n'annonce le lendemain.

Tout vient de la lecture du code. Je n'ai ni lancé le jeu ni modifié de fichier du dépôt. Les minutes sont des estimations. Les chemins partent de `C:\Github\MobileGames\OrderixUnity\Assets\Orderix\`.

## a. Le parcours actuel

| Moment | Écran | Ce qu'elle ressent (déduction) |
|---|---|---|
| 0:00 | « Un instant… », jusqu'à 4 s, toujours 4 s hors ligne | Attente |
| 0:05 | Fiche de La Chaîne : aperçu, règle, rang, « C'EST PARTI » | Elle lit avant de jouer |
| 0:15 | La Chaîne : 21 nombres à toucher, 3 vies, deux touches guidées | Clair, un peu long |
| 1:30 | Cascade : chiffres romains, 4 s puis 1,8 s par objet | Surprise, stress |
| 2:30 | L'Insertion : durées de 5 s à 2 h, 10 s chacune, 2 vies | Encore du tri, défaite possible |
| 4:00 | Accueil, fenêtre « Le puzzle du jour », +30 pièces, accueil, fiche | Quatre touches pour jouer |
| 5:00 | Puzzle du jour, niveau 3, jeu choisi par le calendrier | Chance ou malchance |
| 7:00 | Cadeau, « Série lancée ! », accueil, « INVITER UNE AMIE » | Fière, mais rien pour demain |
| J1 | Aucun rappel. Si elle revient et gagne, on lui propose les rappels | Trop tard |

## b. Les défauts, du plus coûteux au moins coûteux
L'ordre est mon jugement ; aucune mesure ne le confirme encore.

1. **Aucun rappel possible pour J1.** La question attend une série de 2 jours (`App/Meta/Reminders.cs:21, 40`), et rien n'est programmé sans accord (`:78`). La feuille promet aussi un cadeau aujourd'hui caché (`:223`).
2. **Les jeux 2 et 3 peuvent la bloquer.**
   - Les chiffres romains ne sont jamais annoncés (`App/Modes/CascadeView.cs:263`, consigne `App/Modes/ModeView.cs:92`).
   - Un temps écoulé coûte une vie (`CascadeView.cs:398`, `App/Modes/InsertionView.cs:239`).
   - Après une défaite, le parcours guidé relance le même jeu (`App/FirstSession.cs:17`). La seule autre issue vue est la liste des jeux du profil (`App/ProfileScreen.cs:632`).
3. **Demain n'existe pas.** Ni le résultat (`App/ResultScreen.cs:1860`) ni l'accueil (`App/HomeMain.cs:45`) n'en parlent.
4. **Le premier puzzle du jour est tiré par le calendrier** (`ModeView.cs:363-368`). Autour de la sortie prévue : L'Écho le 9 février (il demande le son), Les Cellules le 16 (52 cartes, 160 s estimées).
5. **Trop d'étapes avant le puzzle du jour** (`ResultScreen.cs:1486`, `App/OpeningMoment.cs`, `App/HomeScreen.cs:401`). Derrière la fenêtre, l'accueil affiche encore « PARTIE 3 SUR 3 », déjà gagnée.
6. **Les trois premiers jeux se ressemblent :** trois fois du tri, dont deux chronométrés. La variété des 365 jeux reste invisible.
7. **On ne voit pas où elle part.** Il n'y a aucune mesure par étape. Le premier envoi arrive vers 20 s et la mise en pause n'envoie rien (`App/Meta/Metrics.cs:150, 174`) : la J1 affichée est donc trop flatteuse.
8. **Des textes parlent de choses fermées :** point de saison dès la première défaite (`ResultScreen.cs:2050`), alors que la saison ouvre au jour 7.

## c. Le nouveau parcours
**Principe :** deux jeux faciles et différents, puis le puzzle du jour, puis un rendez-vous. La session médiane en Europe dure 3,3 minutes : le puzzle du jour doit arriver avant.

1. **Lancement direct dans La Chaîne, sans fiche.**
   - Attente de 1,5 s au plus, nulle hors ligne.
   - Manches de 4, 5 et 6 nombres, avec le guide actuel.
   - Après une défaite : « Vous avez compris le principe. On essaie un autre jeu ? », bouton principal « JEU SUIVANT », bouton secondaire « Réessayer ».
   - *Petit à moyen : `FirstSession.cs`, `GameScreen.cs`, `ResultScreen.cs`, `App/Meta/CloudSave.cs`, `Core/ChainGame.cs`.*
2. **Les Mots Mêlés, niveau 1.**
   - Grille de 6 x 6, 5 mots, ni diagonale ni mot à l'envers, sans défaite, avec une aide après 20 s d'hésitation.
   - Il montre tout de suite un autre plaisir que les nombres.
   - Fiche réduite au nom, à une phrase et à « JOUER ».
   - *Petit : `FirstSession.Modes`, `GameScreen.cs`.*
3. **Passage direct au puzzle du jour.**
   - Sur la deuxième victoire : « Vous êtes prête pour le puzzle du jour. Le même pour toutes, chaque jour. », bouton « JOUER LE PUZZLE DU JOUR ».
   - Les 30 pièces sont créditées là, et la fenêtre d'ouverture est marquée comme vue.
   - Le puzzle du jour et les amies passent de 3 à 2 victoires.
   - *Moyen : `Core/Meta/OpenConfig.cs:28-29`, `ResultScreen.cs`, `OpeningMoment.cs`, `Tests/EditMode/HomeV02Tests.cs`.*
4. **Calendrier choisi à la main pour les 8 premières semaines.**
   - Jeux de 60 à 90 s, sans son obligatoire, compris en une phrase, jamais deux du même genre de suite.
   - Le puzzle reste le même pour toutes : la comparaison entre amies tient.
   - *Petit : table de dates dans `ModeCatalog.Today`, avec un test.*
5. **La promesse, après le cadeau du puzzle du jour.**
   - Carte : « Demain : *nom du jeu*. Un coffre vous attend à votre première victoire. »
   - Pour que ce soit toujours vrai, passer `SurpriseFromWins` de 5 à 4 (`Core/Meta/MetaConfig.cs:200`).
   - *Petit à moyen : `ResultScreen.cs`.*
6. **La question des rappels, au retour à l'accueil juste après.**
   - Titre : « On vous prévient demain ? »
   - Texte : « Un message quand le nouveau puzzle est prêt. Un seul par jour, au plus. »
   - Boutons : « Oui, prévenez-moi » et « Non merci ». La demande Android ne suit qu'un oui.
   - *Petit : `MinStreakToAsk = 1` et textes dans `Reminders.cs`.*
7. **Si elle continue le premier jour :** Le Puzzle, niveau 1 (photo en 9 pièces, sans défaite). « Inviter une amie » reste visible, mais en second. *Petit : `HomeMain.cs`.*
8. **Retour à J1.**
   - Rappel à son heure de jeu : « Le puzzle du jour est prêt : *nom du jeu*. »
   - L'accueil montre le puzzle, puis viennent la victoire, le coffre, « Série : 2 jours » et la promesse suivante.
   - *Petit : `Reminders.cs`.*

La méta cachée le reste.

## d. Ce qu'il faut mesurer
**Déjà là :** premier jour, sessions, secondes, parties, victoires, puzzle du jour. `Tools/meta/mesures.py` calcule la rétention.

**À ajouter**, un envoi par étape et par appareil, plus un envoi à la mise en pause :
`ouverture`, `jeu1_debut`, `jeu1_premier_toucher`, `jeu1_fin` (gagné ou perdu), `jeu2_debut`, `jeu2_fin`, `jour_debut`, `jour_fin`, `promesse_vue`, `rappel_question`, `rappel_reponse`, `rappel_android`, `retour_par_rappel`, `j1_jour_gagne`.

*Moyen : `Metrics.cs`, une migration SQL, `mesures.py`.*

**Combien de nouvelles joueuses** (seuil 5 %, puissance 80 %) :

| Question | Nombre |
|---|---|
| Distinguer 40 % de 50 % entre deux versions | environ 390 par version |
| Comparer une seule version à 40 % | environ 190 |
| Distinguer 40 % de 45 % | environ 1 530 par version |
| Marge d'erreur avec 100 joueuses | ± 10 points |

Avec 500 à 2 000 installations prévues, une seule vraie comparaison est possible. Je publierais donc tout le nouveau parcours d'un bloc, en lisant les étapes pour trouver les fuites.

## e. Ce que veut dire 50 %
- **Tous genres, Europe :** médiane 22,2 %, meilleurs 10 % à 36,4 %, meilleur 1 % à 50,4 %.
- **Jeux de puzzle, France, joueuses venues par la publicité :** 32,2 % sur Android, 39,3 % sur iOS.
- **Quelques succès du puzzle :** 39 à 47 %.

Mes repères sur Android en France : 32 % est normal, 40 % très bon, 50 % exceptionnel. Les amies invitées reviendront sans doute plus que les autres : il faut les compter à part, sinon une petite cohorte de proches fera croire que l'objectif est atteint.

## f. Décisions pour Wael
1. **Deux jeux guidés au lieu de trois**, avec Les Mots Mêlés à la place de Cascade et de L'Insertion ? Je recommande oui.
2. **Un calendrier choisi à la main** pour les 8 premières semaines ? Je recommande oui.
3. **Objectif 40 %, ambition 50 %**, jugés à partir de 200 nouvelles joueuses hors proches ? Je recommande oui.

**Ordre conseillé :** les mesures (d), puis les points 6, 5 et 4, puis 1 à 3.

## Sources

**Pages ou rapports lus**
- [GameAnalytics 2026](https://investgame.net/wp-content/uploads/2026/01/2026-01-27-2026-mobile-pc-benchmarks_compressed.pdf) : 16 262 jeux, données 2025, tous genres. Son tableau mondial donne 64 à 68 % au meilleur 1 %, contre 50,4 % dans le tableau Europe ; j'ai retenu l'Europe.
- [AppsFlyer, T3 2026](https://www.appsflyer.com/blog/measurement-analytics/gaming-app-market-benchmarks-q3/) : puzzle par pays, joueuses payées seulement.
- [Sensor Tower, septembre 2023](https://sensortower.com/blog/unveiling-the-new-puzzle-landscape) : quatre jeux à 39-47 %, a priori aux États-Unis.
- [Duolingo, 2020](https://blog.duolingo.com/improving-the-streak) : une série plus facile à tenir donne +3,3 % de rétention à J14, en relatif. Ce n'est pas un jeu.

**Vus seulement en résumé de recherche**
- [Cookie Cats](https://nbviewer.org/github/robguilarr/ab_testing_cookie_cats/blob/main/notebook.ipynb) : jeu de puzzle à environ 44,8 % à J1, 90 189 joueuses.
- [Adjust](https://www.adjust.com/blog/puzzle-games-trends-strategies/) : puzzle à 20 % en 2024. Les sources divergent beaucoup.
- [Game Developer](https://gamedeveloper.com/business/how-to-optimize-the-tutorial-for-your-game) : un tutoriel retravaillé, +10 % à J1, cas unique.
- [Royal Match, par Gamigion](https://www.gamigion.com/?p=33195) : premiers niveaux rapides et faciles, premier niveau difficile au 39.
- [Android](https://source.android.com/docs/core/display/notification-perm) : autorisation obligatoire depuis Android 13. [OneSignal](https://onesignal.com/blog/android-13-whats-changing-and-how-to-stay-in-touch-with-your-users/) (vendeur) conseille d'expliquer avant de demander.

**Rien trouvé de fiable sur :** la J1 des jeux quotidiens, le meilleur moment pour demander les rappels dans un jeu, l'effet chiffré d'une première défaite. Sur ces points, le plan repose sur mon raisonnement.

## Risques et restes
- **Rappels à essayer sur un vrai téléphone.** Les alarmes sont imprécises et silencieuses, et je n'ai pas vu de reprogrammation après un redémarrage.
- **Les durées des jeux sont des estimations**, jamais mesurées. Avant la sortie, regarder cinq femmes de la cible jouer sans aide apprendra plus que tout réglage.
- **Vie privée :** les nouvelles étapes envoyées doivent figurer dans `Core/LegalText.cs`.
