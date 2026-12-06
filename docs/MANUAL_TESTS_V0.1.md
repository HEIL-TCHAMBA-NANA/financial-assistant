# Recette consolidée V0.1 (lots 3, 4 et 5) — validation manuelle de la version

Statut : préparée le 6 décembre 2026 (ADR-080), partie D précisée après l'implémentation du lot 5. Avec la mission POR (ADR-082), elle est intégrée à la **recette globale de V0.2.1** ; elle peut aussi être exécutée seule, sur téléphone réel.
Elle remplace `MANUAL_TESTS_V0.1_LOT4.md` ; `MANUAL_TESTS_V0.1_LOT3.md` est déjà validé.
**Données fictives uniquement**, celles du tableau ci-dessous. Résultat de chaque cas : OK ou KO, avec une capture pour un KO.

## Préparation
- La variante dev porte désormais son propre identifiant (`com.cloudnana.financialassistant.dev`, nom « Financial Assistant DEV », icône à bandeau DEV) : elle **ne met pas à jour** l'installation du lot 3, qui reste à part.
- **Désinstalle l'ancienne version du lot 3** (« Financial Assistant », données fictives) avant d'installer la variante prod : sinon l'installation prod sera refusée (signature différente).
- Installe l'APK **dev**, puis l'APK **prod** (fournis à la fin du lot).
- Le téléphone doit avoir un verrouillage d'écran (code, schéma ou empreinte).
- Active le **mode avion** pour les parties A à C.
- Garde à portée une feuille pour noter la clé de récupération fictive (partie D).

## Jeu de données fictives
Les montants sont en FCFA et les dates dans le mois courant. Le « jour J » est le jour de la recette.

| Étape | Saisie | Solde attendu après l'étape |
|---|---|---|
| D1 | Portefeuille « Caisse test », Espèces, ouverture 50 000 | Caisse 50 000 |
| D2 | « MoMo test », Mobile Money, ouverture 0 | MoMo 0 ; trésorerie 50 000 |
| D3 | « Banque test », Compte bancaire, ouverture 200 000 | Trésorerie 250 000 |
| D4 | Revenu sur MoMo test : 85 000, catégorie Cours de soutien, date J−3, note « Élèves — test » | MoMo 85 000 |
| D5 | Dépense sur Caisse test : 12 500 + frais 100, Santé, date J−2, note « Pharmacie test » | Caisse 37 400 |
| D6 | Remboursement de D5 sur MoMo test : 5 000 | MoMo 90 000 ; reste remboursable 7 500 |
| D7 | Transfert Banque test → Caisse test : 20 000, frais 300 ajoutés au départ | Banque 179 700 ; Caisse 57 400 |
| D8 | Dépense sur Caisse test : 1 500, Transport, date J−1, note « Moto-taxi » | Caisse 55 900 |
| D9 | Correction de D8 : 1 000 | Caisse 56 400 ; D8 barrée « annulée » |

**Trésorerie attendue après D9 : 326 100 FCFA** (Caisse 56 400 + MoMo 90 000 + Banque 179 700).

## A. Finance (lots 3 et 4)
| N° | Action | Attendu |
|---|---|---|
| A1 | Créer D1 à D3 | Soldes et trésorerie du tableau ; aucun « revenu » créé par les ouvertures |
| A2 | Saisir D4 avec la date J−3 | Dans le détail : date réelle J−3, « Saisie le » = maintenant |
| A3 | Choisir une date future | Impossible dans le sélecteur |
| A4 | Saisir D5, puis D6 | « Remboursable 12 500 », « Reste 7 500 » ; le remboursement n'est pas un revenu |
| A5 | Tenter un remboursement de 8 000 sur D5 | Refus : dépasse le remboursable |
| A6 | Sur D5, Corriger ou Annuler | Boutons masqués, explication affichée |
| A7 | Sur D5, Modifier catégorie / note : catégorie Hygiène, note « Pharmacie test (modifiée) » | Aucun changement de solde ; « Modifications » liste les deux changements ; D6 passe aussi en Hygiène |
| A8 | Saisir D7 | Soldes D7 ; une seule écriture ; les frais apparaissent comme une charge |
| A9 | Saisir D8, puis la corriger (D9) | Soldes D9 ; l'original et la correction sont liés dans le détail |
| A10 | Frais isolés de 100 000 sur MoMo test | Fenêtre « solde négatif » ; **Annuler**, rien ne change |
| A11 | Instruments : ajouter « Carte virtuelle test » à MoMo test | Aucun numéro demandé ; trésorerie inchangée (326 100) |
| A12 | Rapprochement Caisse test : réel 56 000 → Comparer | Écart −400 |
| A13 | Pendant A12, saisir ailleurs une dépense de 1 sur la Caisse, puis revenir ajuster ; puis refaire le contrôle (réel 55 999), cocher la cause, choisir un motif, ajuster | Premier ajustement refusé (« le portefeuille a changé ») ; second contrôle : écart −400 ; après ajustement, Caisse 55 999 |
| A14 | Créer « Ancien test » sans ouverture, l'archiver, puis le réactiver | Disparaît, puis revient ; trace « Archivé / Réactivé » |
| A15 | Catégories : ajouter « Épargne école 🎒 » ; ajouter « TRANSPORT » ; archiver Loisirs | Ajout ; doublon refusé ; Loisirs n'est plus proposée |
| A16 | Recherche « eleves test » | D4 trouvée (sans accents) |
| A17 | Filtres : Ce mois, Caisse test, Dépense | Liste cohérente ; « Solde après la dernière opération » affiché |
| A18 | Annuler D7 depuis l'historique | « annulée » ; soldes revenus à l'état antérieur |
| A19 | Faire défiler l'historique jusqu'à la fin | Chargement progressif, puis « Fin de l'historique » |

## B. Persistance et migrations
| N° | Action | Attendu |
|---|---|---|
| B1 | Mettre à jour la variante dev par un APK dev plus récent (fourni lors d'un lot suivant) | Données présentes, toujours chiffrées. La migration v3/v4 → v5 et la conversion en base chiffrée sont testées automatiquement |
| B2 | Fermer complètement l'application, rouvrir | Tout est identique |
| B3 | Redémarrer le téléphone, rouvrir | Tout est identique |

## C. Hors ligne
| N° | Action | Attendu |
|---|---|---|
| C1 | Parties A et B en mode avion | Tout fonctionne |
| C2 | Quitter le mode avion | Aucune différence de comportement |

## D. Sécurité (lot 5)
Tests matériels M1 à M7 du plan du lot 5 inclus. À faire sur la variante **prod**, sauf mention contraire.
| N° | Action | Attendu |
|---|---|---|
| S1 | Premier lancement de la prod | Demande d'authentification (empreinte ou code) ; puis liste des portefeuilles vide ; aucune donnée dev (M1, M6) |
| S2 | Saisir D1 à D3 ; fermer complètement ; rouvrir | Authentification ; données présentes (clé relue depuis le Keystore, M1) |
| S3 | Redémarrer le téléphone, rouvrir | Authentification ; données présentes (M1) |
| S4 | Annuler la demande d'authentification | « Authentification annulée ou refusée » ; bouton Déverrouiller ; aucune donnée visible (M3) |
| S5 | Arrière-plan 30 s, revenir ; puis arrière-plan 70 s, revenir | 30 s : pas de demande ; 70 s : authentification (délai par défaut 1 min, M4) |
| S6 | Éteindre l'écran 5 s, rallumer et revenir | Authentification (M4) |
| S7 | Réglages → Verrouillage en arrière-plan → 30 secondes | Authentification demandée avant l'enregistrement ; arrière-plan 35 s → authentification ; aucune option « jamais » |
| S8 | Réglages → Clé de récupération | Authentification ; 11 groupes de 5 caractères ; « J'ai noté la clé » ; saisie de 2 groupes demandés ; un groupe faux est refusé ; statut « Notée et confirmée ». **Clé fictive : ne la conserve pas comme une vraie** |
| S9 | Applications récentes ; tentative de capture d'écran ; partage d'écran | Prod : aperçu masqué, capture bloquée (M5) |
| S10 | Même chose sur la variante dev | Capture possible |
| S11 | Dev et prod installées côte à côte ; créer « Caisse DEV » en dev | La prod ne l'affiche jamais ; deux icônes et noms distincts (M6) |
| S12 | Ajouter une empreinte digitale dans les réglages Android, puis rouvrir la prod | Données toujours accessibles (M7) |
| S13 | Retirer puis remettre le verrouillage d'écran Android, rouvrir la prod | Noter le comportement exact (M7 : la clé peut devenir illisible ; dans ce cas l'écran « clé n'est plus disponible » doit s'afficher, sans base recréée) |
| S14 | Après toute la recette, fermer et rouvrir la prod | Écran principal en moins de 2 s après l'authentification ; navigation fluide (M2, ARM) |

Envoie la liste OK/KO. La version n'est validée qu'après ta confirmation (ADR-080).
