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

## État des critères (évaluation V0.2.1, 7 décembre 2026, après la recette sur téléphone)
Légende : **I** implémenté, **A** testé automatiquement, **CI** validé par la CI, **D** testé sur appareil réel, **V** validé par le propriétaire. Recette : `MANUAL_TESTS_V0.2.1.md`, section « Résultats ».

| Critère | État | Satisfait ? |
|---|---|---|
| S1 | Étude présentée ; plan accepté par la mission POR (ADR-081, ADR-082) — V | **Oui** |
| S2 | I, A, CI ; D : en-tête de la sauvegarde aléatoire (G2). La base de travail n'est pas lisible par adb (prod non débogable), ce qui est attendu | **Oui** |
| S3 | I, A, CI ; D : clé relue depuis le Keystore après arrêt complet et redémarrage (S2, S3) | **Oui** |
| S4 | I, A, CI ; D : S4 à S7 OK | **Oui** |
| S5 | I, A, CI ; D : G1, G2 | **Oui** |
| S6 | I, A, CI ; D : G9, G10 (désinstallation, réinstallation, restauration) | **Oui** |
| S7 | I, A ; D : restauration sur un second téléphone (S20-3R, Android 8.1) le 15 décembre 2026 | **Oui** |
| S8 | A, CI ; D : clé mal recopiée (G6), fichier d'une autre variante (G8), fichier dev avec la clé prod (G10) | **Oui** |
| S9 | Clé de production créée par le propriétaire ; APK prod signé et vérifié par `apksigner` (empreinte `2B:96:E9:…:E8:0B`, PROGRESS) ; clé sauvegardée par le propriétaire (déclaration du 15 décembre 2026) | **Oui** |
| S10 | I, A, CI ; D : I1 (aucune autorisation d'exécution) | **Oui** |
| S11 | A, CI (TechLog, clés masquées) | **Oui** |
| S12 | I, A ; D : capture bloquée, miniature des récents vide (S9, I3). L-1 corrigée par un écran neutre (D-9) : A, et D le 15 décembre 2026 (écran vert dans les récents) | **Oui** |
| S13 | CI de la PR V0.2.1 ; exceptions valides jusqu'au **6 janvier 2027** | Voir CI de la PR |
| F1 | Périmètre POR implémenté ; décisions D-6 à D-8 prises le 7 décembre 2026 (H-1 à H-5 validées, arrondis simples, transition courte) | **Oui** |
| F2 | A, CI (propriétés, atomicité, idempotence) | **Oui** |
| F3 | A, CI : migrations v2 → v7 avec données, migration chiffrée ; D : mise à jour de la dev et de la prod sans perte (B1) | **Oui** |
| F4 | A, CI (scénarios WALLET, TXN, ENV, CYC, RECOVERY) | **Oui** |
| F5 | Défauts R-1 à R-3 (mineurs) corrigés ; aucune anomalie ouverte | **Oui** |
| H1 | Recettes du 7 et du 15 décembre 2026 sur le téléphone du propriétaire : sécurité, restauration, budget et cycle OK ; une partie des points A de V0.1 couverte par les seuls tests automatiques (décision du propriétaire) | **Oui, version courte acceptée par le propriétaire** |
| H2 | Réinstallation (G9, G10) et autre appareil (S7, 15 décembre 2026), avec le propriétaire | **Oui** |
| H3 | Déclaration du propriétaire le 15 décembre 2026 : « la clé est notée sur papier et ma sauvegarde est copiée ailleurs » (déclaratif, non vérifiable par Claude). Rappel : deux exemplaires papier en deux lieux, sauvegarde séparée de la clé | **Oui (déclaratif)** |
| H4 | PR #9 fusionnée, CI verte (run 49300713310) ; V0.2.1 validée par le propriétaire le 15 décembre 2026 | **Oui** |

**Conclusion (15 décembre 2026) : données réelles autorisées par le propriétaire (PROGRESS.md, « Autorisation des données réelles »), à partir de la version 0.2.1+2, commit 82fafa2.** Tous les critères techniques sont satisfaits. H3 se fait à la mise en service (clé de récupération réelle et première sauvegarde réelle en deux lieux).

## V1.0.0 en production (16 décembre 2026)
L'autorisation ci-dessus couvre la poursuite de l'usage réel ; la mise à jour 1.0.0+6 a eu son autorisation propre.

| Point | État |
|---|---|
| Installation par-dessus la 0.2.2, même certificat | Faite, constatée |
| Sauvegarde avant la mise à jour | Constatée sur le téléphone (16 décembre, 10 h 50) |
| Bon fonctionnement de la V1.0 | Confirmé par le propriétaire |
| Sauvegarde **après** la migration | **À confirmer par le propriétaire** |
| Contrôle détaillé des soldes | **À confirmer par le propriétaire** |
| S13, exceptions de compilation | Sans objet : les trois exceptions sont retirées (ADR-087) |

Ces critères portent sur une application **locale**. Un serveur, la synchronisation ou l'IA exigeront leurs propres critères avant toute donnée réelle.
