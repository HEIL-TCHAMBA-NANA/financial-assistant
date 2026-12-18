# Roadmap canonique
V0.0 fondations et CI; V0.1 moteur comptable, wallets, opérations, historique et protection/sauvegarde minimale avant usage réel; V0.2 enveloppes et affectations; V0.3 cycle, clôture et rapprochement. Jalon MLP après V0.3 avec accès protégé et restauration testée. V0.4 objectifs, créances/dettes, saisonnalité et prévisions; V0.5 wishlist et coach; V1.0 MVP consolidé. V1.1 backend Django/PostgreSQL local puis déploiement Contabo approuvé, sauvegarde distante/sync facultative, SMS et voix; V1.2 LLM conversationnel externe gratuit avec Privacy Gateway; V1.3 RAG/pgvector/éducation; V1.4 web React/TypeScript (lecture d’abord, écritures après tests de concurrence); V2.0 patrimoine et diversification; V3.0 public, multidevise et conformité à évaluer. Pas de calendrier garanti. Estimation antérieure 128–192 h optimiste, à réviser après V0.0. Sécurité/test dès première version, jamais reportés à V1.0.

Jalons bloquants : chiffrement/restauration avant données réelles; contrat sync et tests Dart/Python avant cloud; validation confidentialité fournisseur et tests PRIV avant tout appel réel; web écritures seulement après résolution des conflits multi-clients. V0.0–V1.0 logiciel inchangés. Le numéro 1.1 du dossier n’avance pas le développement.

Précision 5 décembre 2026 : US-142 (étude chiffrement) est un prérequis à tout usage réel, positionnée après V0.1 et avant le jalon MLP; V0.0/V0.1 en données fictives (ADR-053).


## Réorganisation du 6 décembre 2026 — Personal Operational Release (ADR-076)
Objectif : une application **locale, sécurisée et utile au quotidien** au plus tôt, sans supprimer les fonctionnalités futures.

| Étape | Contenu | Statut |
|---|---|---|
| V0.1 lots 1 à 3 | Money, registre comptable, portefeuilles | livrés |
| V0.1 lot 4 | Revenus, dépenses, remboursements de dépense, catégories, notes, dates réelles, historique paginé, filtres, corrections, contre-passations, hors ligne (US-032 à 041) | livré (PR #4) |
| V0.1 lot 5 — Sécurité | Après validation de l'étude US-142 : chiffrement effectif, clé Android Keystore, verrouillage, signature release, contrôles de confidentialité (US-114, US-111/112, US-145, US-116) | livré (PR #5) ; clé de signature de production à créer |
| V0.2 lot 1 — Enveloppes | 5 enveloppes configurables, politique versionnée, répartition automatique, compensation cumulative des arrondis, initialisation des affectations existantes (US-042 à 045, 049, 144, 148) | livré (PR #6) ; US-144 désactivée en attente de décision |
| V0.2 lot 2 — Méthode | Réaffectations, protection de Savings, déficits ; cycle du 9 au 8, budget restant, clôture, reports essentiels, surplus vers Savings (US-047, 048, 051, 019, 052, 054, 055, 058, 059), avancés depuis V0.3 | livré (PR #7) |
| V0.2 lot 3 — Sauvegarde | Sauvegarde chiffrée, restauration (réinstallation, autre appareil), vérification d'intégrité ; tableau de bord minimal (US-117 à 119, 121, 082 minimal) | livré (PR #8) |
| V0.2.1 — Stabilisation | Recette complète sur téléphone, corrections, revue des critères REAL_DATA_READINESS (US-147) | **validée le 15 décembre 2026** (`V0.2.1_FINAL_REPORT.md`) |
| **POR** | Mise en service avec données réelles, après signature du propriétaire | **atteint le 15 décembre 2026** (V0.2.1 validée, tag `v0.2.1`) |
| Après la POR | V0.3 rapprochement avancé et analyses ; V0.4 objectifs, créances et dettes, saisonnalité, prévisions ; V0.5 achats et coach ; V1.0 MVP consolidé ; V1.1 backend et sync ; V1.2 IA ; V1.3 RAG ; V1.4 web ; V2.0 patrimoine | inchangé, reporté après la POR |

Dépendances clés :
- US-142, puis chiffrement et clés (lot 5), puis sauvegarde et restauration (V0.2 lot 3), puis POR ;
- lot 4 (revenus datés), puis enveloppes et répartition (V0.2 lot 1), puis cycle et clôtures (V0.2 lot 2) ;
- chaque étape : schéma versionné et migration testée.
Le jalon MLP (après V0.3) est absorbé par la POR. Aucun calendrier garanti.


Mise à jour du 6 décembre 2026 (ADR-080) : chaque lot reçoit une validation technique, avec CI et autorisation de fusion. La recette manuelle se fait **une fois par version**, pour V0.1 en fin de lot 5. La POR V0.2.1 reste l'objectif prioritaire ; REAL_DATA_READINESS reste bloquant.

## Phase d'observation (à partir du 15 décembre 2026)
Utilisation réelle quotidienne pendant au moins un cycle complet (jusqu'au 8 février 2027). Seuls des correctifs **V0.2.x** validés par le propriétaire peuvent être livrés (`MAINTENANCE.md`, `RELEASE_PROCEDURE.md`).

Les étapes suivantes restent inchangées et **ne sont pas commencées** : V0.3, V0.4, V0.5, backend Django, synchronisation, IA, RAG, web. Leurs priorités seront revues avec les retours d'usage.

## Plan jusqu'à V1.0 — **validé** le 15 décembre 2026 (Missions 014 et 015, DM-01, ADR-086)
L'observation se poursuit en parallèle du développement : elle ne bloque plus. Détail : `plans/V1.0-GLOBAL-PLAN.md`.

| Étape | Contenu | Statut |
|---|---|---|
| V0.2.2 | MNT-007 (dépendances de compilation, avant le 6 janvier 2027), MNT-001 (bandeau), MNT-002 (renommage tracé), MNT-005 (rappel de sauvegarde in-app) | mis en production le 15 décembre 2026, remplacé par 1.0.0 |
| V0.2.3 | MNT-004 (copies de récupération, ADR-088) ; études MNT-003 et MNT-006 | **en production** (1.0.0) |
| V0.3 — Gestion budgétaire avancée | Plans et plafonds par cycle, suivi des consommations, prévisions, alertes, sources et saisonnalité des revenus, statistiques et rapports, écarts prévu/réalisé, rééquilibrage | **en production** (1.0.0) |
| V0.4 — Planification financière | Dettes, créances, récurrences, échéancier, objectifs et objectifs d'épargne, fonds d'urgence, périodes sans revenu, dépenses importantes, patrimoine net simple | **en production** (1.0.0) |
| V0.5 — Coach et discipline | Moteur de règles déterministe local (sans IA ni réseau), alertes, achats et délais de réflexion, habitudes, bilans, protection de l'épargne | **en production** (1.0.0) |
| V1.0 — MVP personnel complet | Navigation harmonisée, tableaux de bord, masquage, audit, export, performance, recette consolidée | **en production** (16 décembre 2026) |
| V1.1 à V1.4 | V1.1 backend et sync, V1.2 IA et Privacy Gateway, V1.3 RAG et éducation, V1.4 web | **à l'étude** (Mission 016, 16 décembre 2026) ; rien n'est commencé |
| Ensuite | V2.0 patrimoine, V3.0 public | inchangé, non commencé |

**Ce plan remplace** les définitions antérieures de cette page (contradictions C-1 à C-3) :
- V0.3 n'est plus « cycle, clôture et rapprochement » : livrés en V0.2 ;
- la saisonnalité des revenus passe en V0.3 ; les récurrences et prévisions de trésorerie restent en V0.4 ;
- les achats (wishlist) restent en V0.5, comme outil de discipline.

Le nombre de migrations (v8 à v16) est indicatif : il peut être adapté si c'est techniquement justifié, sans perte de données ni affaiblissement des invariants (DM-01).

## Après V1.0 (Mission 016, 16 décembre 2026)
- V1.0 est validée par le propriétaire. L'observation continue jusqu'au 8 février 2027, **en parallèle** de la préparation des versions suivantes.
- Prochain objectif majeur : V1.4, en passant par V1.1, V1.2 et V1.3.
- Aucun développement, déploiement ni achat avant la validation du plan et de ses décisions.
