# Critères de mise en service avec des données financières réelles

Statut : défini le 6 décembre 2026 (ADR-076). Document de référence de la **Personal Operational Release (POR)**.

**Règle** : aucune donnée financière réelle — montants, soldes, noms d'établissements, notes personnelles — ne doit être saisie avant que **chaque** critère ci-dessous soit satisfait, avec sa preuve, et que le propriétaire ait signé la décision (§4). Tant que ce n'est pas le cas, l'application affiche « Version de test — données fictives uniquement ».

## 1. Critères bloquants : sécurité
| N° | Critère | Preuve attendue |
|---|---|---|
| S1 | Étude US-142 présentée et plan de sécurité validé par le propriétaire | étude et décision écrite |
| S2 | Base locale chiffrée (aucun fichier lisible en clair, en-tête non « SQLite format 3 ») | test automatisé et inspection du fichier sur l'appareil |
| S3 | Clé de base générée aléatoirement (256 bits) et protégée par Android Keystore ; jamais en clair sur le disque, dans les journaux ou dans une sauvegarde système | tests, revue de code, test « mauvaise clé » |
| S4 | Verrouillage de l'application (biométrie ou code de l'appareil) à l'ouverture et après mise en arrière-plan | test manuel sur téléphone |
| S5 | Sauvegarde chiffrée portable, protégée par une clé de récupération indépendante de l'appareil | test aller-retour automatisé |
| S6 | Restauration vérifiée après **désinstallation et réinstallation** | test manuel |
| S7 | Restauration vérifiée sur un **autre appareil** | test manuel |
| S8 | Mauvaise clé de récupération, fichier corrompu et restauration interrompue : refus net, base courante intacte | tests automatisés |
| S9 | APK release signé avec une clé de signature dédiée, conservée hors dépôt et sauvegardée | `apksigner verify`, procédure documentée |
| S10 | Aucune permission réseau ni dangereuse en release ; sauvegarde système et transfert d'appareil désactivés (`allowBackup=false`, `dataExtractionRules`) ; composants exportés contrôlés | `aapt2` et test du manifeste |
| S11 | Journaux sans montant, solde, note ni secret ; aucune donnée dans les rapports de plantage | tests TechLog et revue |
| S12 | Masquage de l'écran dans les applications récentes (FLAG_SECURE ou équivalent), à décider | test manuel |
| S13 | Scans de sécurité verts ; exceptions de compilation valides (non expirées) | CI |

## 2. Critères bloquants : fiabilité financière
| N° | Critère | Preuve |
|---|---|---|
| F1 | Périmètre financier POR complet (ADR-076) et critères d'acceptation correspondants satisfaits | ACCEPTANCE_CRITERIA |
| F2 | Invariants (balance nulle, conservation des répartitions, soldes dérivés, idempotence, atomicité) vérifiés par tests de propriétés | CI |
| F3 | Toutes les migrations testées depuis chaque version publiée, avec données fictives ; migration chiffrée testée | tests de migration |
| F4 | Scénarios JSON de référence verts | CI |
| F5 | Aucune anomalie bloquante ouverte | suivi des anomalies |

## 3. Critères bloquants : validation humaine
| N° | Critère | Preuve |
|---|---|---|
| H1 | Protocole manuel complet sur le téléphone réel du propriétaire, en mode avion, avec données fictives : tous les cas OK | protocole signé |
| H2 | Exercice de restauration réalisé par le propriétaire lui-même (réinstallation et autre appareil) | compte rendu |
| H3 | Clé de récupération et fichier de sauvegarde conservés par le propriétaire en deux lieux distincts | déclaration |
| H4 | CI verte sur le commit livré ; PR fusionnée avec validation humaine | GitHub |

## 4. Décision de mise en service
Le propriétaire signe, dans PROGRESS.md, une entrée datée : « Données réelles autorisées à partir de la version X, commit Y ». Après la mise en service :
- uniquement des APK release signés : jamais de build debug avec des données réelles ;
- sauvegarde chiffrée au moins hebdomadaire, plus une avant chaque mise à jour ;
- toute mise à jour passe par la CI et par un test de migration sur une copie de sauvegarde ;
- en cas d'incident (soupçon de perte de clé, corruption, comportement anormal) : arrêter la saisie, faire une sauvegarde, puis diagnostiquer sur une copie.

## 5. Hors critères (non requis pour la POR)
Backend, synchronisation, IA, RAG, web, objectifs, créances et dettes complètes, coach.

## État des critères (mis à jour le 6 décembre 2026, fin d'implémentation du lot 5)
Légende : **I** implémenté, **A** testé automatiquement, **CI** validé par la CI, **D** testé sur appareil réel, **V** validé par le propriétaire.
| Critère | État |
|---|---|
| S1 | Étude présentée ; plan accepté par la mission POR (ADR-081, ADR-082) — V |
| S2 | I, A (fichier, journal, WAL, altération) ; D à faire (recette S1–S3) |
| S3 | I, A (clé aléatoire, relecture, refus sans clé, mauvaise clé, `toString` masqué) ; revue du Keystore sur appareil à faire (M1) |
| S4 | I, A (session, délais, écran éteint) ; D à faire (recette S4–S7) |
| S5 | I, A (sauvegarde chiffrée par la clé de récupération, vérifiée ; ADR-085) |
| S6, S7 | I, A (restauration avec nouvelle clé d'appareil, base conservée) ; D à faire (réinstallation, autre appareil) |
| S8 | A : mauvaise clé, fichier altéré ou tronqué, variante, version, incohérence ; base courante et coffre intacts |
| S9 | Procédure à préparer ; clé de production à créer par le propriétaire |
| S10 | I, A (manifeste, `dataExtractionRules`) ; contrôle `aapt2` de l'APK prod au jalon |
| S11 | A (TechLog ; clés masquées) |
| S12 | I (FLAG_SECURE natif hors dev), A (source) ; D à faire (recette S9–S10) |
| S13 | Exceptions valides jusqu'au 6 janvier 2027 ; CI du lot 5 à venir |
| F1 à F5, H1 à H4 | À évaluer à V0.2.1 |
