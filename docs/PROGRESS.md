# Progression au 2 décembre 2026
Étapes 1–9 : conception validée au niveau conceptuel par progression des échanges. Étape 10 : dossier v1.1 révisé, soumis à validation finale. Aucune implémentation ni test applicatif exécuté. Première mission Claude : revue en lecture seule. Points ouverts : chiffrement/clé/récupération avant données réelles; compensation cumulée des arrondis avant adoption; corrections tardives et reports avant V0.3; résolution sync avant V1.1; permissions SMS et voix; coûts/quotas et versions dépendances; montant charges et cibles Savings inconnus; traitement précis des dons affectés et dîme selon convictions; score global différé; marque non vérifiée; sources futures non fournies. Les critères AC sont minimaux, traçabilité fine et ADR détaillés à compléter; ne pas prétendre avoir validé le logiciel. Ne pas importer les vrais soldes dans le dépôt. Journal personnel non initialisé faute d'inventaire détaillé.

Révision 1.1 : Contabo/Django/PostgreSQL, web React, API IA gratuite externe, Privacy Gateway et ADR-038–049. Points ouverts ajoutés : offre Contabo et budget, benchmark, choix auth, contrats sync/rebase, disponibilité et conditions fournisseurs, modèle IA, tests de fuite, politique TTL et stockage, capacité RAG. Aucun code, achat, déploiement, appel API ou test logiciel effectué.

## V0.0 — Fondations (5 décembre 2026) : livrée, en attente de validation du propriétaire
Branche `feature/v0.0-fondations` (non fusionnée dans `main`). Données fictives uniquement; aucun dépôt distant, push, service payant ou appel externe.
- US-001 Initialiser Flutter : projet Android dans `mobile/`, applicationId `com.cloudnana.financialassistant` (provisoire, ADR-055), test smoke. AC-001-01 satisfait (APK debug compilé, smoke test exécuté).
- US-002 Architecture : `lib/app`, `lib/core`; analyse stricte; test des règles de dépendance, lui-même testé sur cas fictifs et vérifié par injection d'une violation. AC-002-01 satisfait.
- US-003 Outils : versions et commandes dans README; `mobile/tool/check.sh`. AC-003-01 satisfait.
- US-004 Git : dépôt local, `.gitignore` racine (secrets, bases, exports), détecteur de secrets minimal avec auto-test. AC-004-01 satisfait; Gitleaks non installé (accord requis).
- US-005 Environnements : `dev`/`test`, base en mémoire isolée, clés étrangères activées, rollback vérifié (ADR-060). AC-005-01 satisfait.
- US-006 Journalisation : `TechLog` sur liste blanche (ADR-058). AC-006-01 satisfait par tests.
- Préparations : format des scénarios JSON et 6 scénarios (US-143, structure seulement); CI GitHub Actions écrite mais non exécutée (US-125/128 partiels); sauvegarde Android automatique désactivée (ADR-059).
- Non fait : vérification sur appareil ou émulateur Android réel; CI distante; scan de vulnérabilités des dépendances (US-126).
Points ouverts nouveaux : alerte négative étendue à Mobile Money (ADR-051); borne 10^15 sur soldes et totaux (ADR-052); confirmation de l'applicationId; installation Gitleaks/OSV-Scanner; signature release (actuellement clé debug par défaut de Flutter, à remplacer avant toute distribution).
Prochaine étape proposée après validation : V0.1, en commençant par US-007/008 (Money).

### Clôture V0.0 (5 décembre 2026)
- Vérification Android **manuelle effectuée par l'utilisateur** sur téléphone réel avec l'APK debug : installation et premier lancement, fermeture complète et réouverture, mode avion, arrière-plan et retour, redémarrage et relance — aucun crash ni dysfonctionnement. Test manuel déclaré, non automatisé.
- Sécurité : Gitleaks (historique : aucune fuite; faux secret détecté), OSV-Scanner (103 paquets, aucune vulnérabilité connue), APK release sans permission réseau, `allowBackup=false` vérifié dans l'APK fusionné, seul composant exporté hors lanceur protégé par `DUMP` (ADR-061, ADR-062). Test de non-régression du manifeste ajouté.
- CI : actions épinglées par SHA, scans intégrés, workflow validé par actionlint; reproduction locale sur clone propre. Exécution GitHub réelle en attente d'un dépôt distant autorisé.
- Dépendances transitives verrouillées sur des versions antérieures (dont `sqlite3` 3.5.2, dernière 3.9.2) : aucune vulnérabilité connue; mise à jour proposée en début de V0.1, avant la première table.
- Reste ouvert : validation de clôture et autorisation de fusion; points ADR-051, ADR-052, ADR-055; création du dépôt GitHub privé; US-142.
- CI GitHub (5 décembre 2026) : première exécution réussie sur la PR #1 (run 47577216382, commit 5c1561b, ~8 min) — pub get, `tool/check.sh` (tests, analyse, APK debug), `tool/security_scan.sh`, artefact `apk-debug` publié. Dépôt privé `HEIL-TCHAMBA-NANA/financial-assistant`. Fusion de V0.0 dans `main` autorisée par le propriétaire.

## V0.1 — en cours (branche `feature/v0.1-money-allocation`)
- Chore : dépendances transitives mises à jour (`sqlite3` 3.5.2 → 3.9.2), tests verts.
- US-007/US-008 Money et arithmétique : AC-007-01 et AC-008-01 satisfaits; TEST-018, VAL-002 couverts (ADR-063).
- US-015 Répartition exacte : AC-015-01 satisfait; TEST-001/002/003 couverts.
- US-016 (partiel) : générateur maison (ADR-054) — propriétés de conservation, borne, commutativité, aller-retour décimal, écart < 1 unité; vérifié par mutation (suppression de la distribution des restes → 6 échecs avec graine et entrée). Équilibre des écritures et idempotence viendront avec US-010/014.
- US-143 : scénarios MONEY-001–003 et ALLOC-001–005 exécutés par le moteur Dart.
- Hypothèse provisoire : borne 10^15 appliquée à toute valeur Money (ADR-052, en attente) — remplacée le 6 décembre par ADR-063 révisé.
- Lot 1 accepté par le propriétaire le 6 décembre 2026, sous réserve des corrections du lot 2.

### V0.1, lot 2 — base comptable (6 décembre 2026, en attente de validation)
Données fictives uniquement ; commits locaux 732bfc8 et 28a7d09 ; aucun push.
- Corrections du lot 1 : ADR-063 révisé (Money borné, MoneyAggregate exact non borné) ; compensation cumulative des arrondis non implémentée et sortie en tâche distincte US-144.
- US-009 comptes (familles et fonctions, ADR-064) : AC-009-01 satisfait.
- US-010 écritures équilibrées : AC-010-01 satisfait.
- US-011 soldes dérivés, exacts au-delà de 2^63 (ADR-069) : AC-011-01 satisfait.
- US-012 contre-passation (ADR-067) : AC-012-01 satisfait.
- US-013 atomicité (interruption à chaque étape) : AC-013-01 satisfait.
- US-014 idempotence et concurrence (ADR-068) : AC-014-01 satisfait.
- US-016 : partiel (balance nulle et modèle indépendant sur suites aléatoires).
- US-143 : 22 scénarios, 24 après les vérifications complémentaires (money_add, money_sum, allocation, ledger, canonical_hash).
- Schéma v2 et migrations : ACCOUNTING_SCHEMA.md, ADR-066.
- Résultats : 221 tests automatisés exécutés et réussis (`tool/check.sh --no-apk`), analyse et formatage propres ; 3 mutations détectées ; test de concurrence entre deux connexions réussi 10 fois sur 10 ; scans OK (voir DEVSECOPS) ; APK release sans permission réseau.
- Décisions du propriétaire intégrées : ADR-051 (Mobile Money et cartes prépayées), ADR-055 conservé provisoirement, ADR-058 à 060 validés.
- Reste ouvert : validation d'ADR-061, 062, 066 et 069 ; US-142 ; signature release ; protection de la branche `main` ; scan des dépendances Gradle et natives.

### V0.1, lot 2 — vérifications complémentaires (6 décembre 2026)
- Lot 2 accepté par le propriétaire sous réserve de ces vérifications.
- ADR validés : 061 (procédure de mise à jour des scanners ajoutée), 062 (absence de permission réseau ≠ garantie absolue, contrôles complémentaires maintenus), 066 (cardinalité 0..1 documentée comme simplification), 069 (cohérence et déterminisme démontrés).
- Nouveaux tests : agrégation par paquets (frontières, débits et crédits, écriture concurrente), persistance après réouverture, contre-passations concurrentes avec la même clé, canonicalisation Unicode, des dates et des montants, limite de lecture de 40 chiffres. Correspondance exigences ↔ tests : TESTING_STRATEGY.
- Seul changement de code de production : taille des paquets paramétrable pour les tests (1 à 9 000, vérifiée aussi en release) et commentaires.
- Étude Gradle/AndroidX/SBOM réalisée sur une copie du projet : DEVSECOPS. Décisions en attente.
- Protection de `main` indisponible sur ce dépôt privé sans GitHub Pro (constat API).
- Plan du lot 3 (US-023 à US-031) : `docs/plans/V0.1-LOT3-WALLETS.md`, non implémenté.

### Clôture du lot 2 et préparation du lot 3 (6 décembre 2026)
- PR #2 poussée sur autorisation ; CI verte sur a66e782 (run 47613229880, 8 min 12 s, artefact apk-debug).
- ADR-071 (chaîne d'approvisionnement) : composants distribués verrouillés et bloquants, compilation rapportée avec blocage des alertes critiques non justifiées, SBOM en artefact ; exceptions réévaluées au plus tard le 6 janvier 2027.
- ADR-070 (texte libre Unicode) : sans normalisation, échappement identique à Python ; scénarios CANON-006 à 011.
- Lot 3 (US-023 à 031) : plan accepté avec précisions ; implémentation après validation de la clôture du lot 2.

## V0.1, lot 2 — clôturé et fusionné (6 décembre 2026)
- Clôture technique validée par le propriétaire. PR #2 fusionnée dans `main` (commit 934bd03) après vérification : dernier commit 712b01f, CI verte (run 47658830794 : 274 tests, scans OK), aucun conflit, arbre propre, exceptions de sécurité complètes (justification, exploitabilité, mesures compensatoires, expiration au 6 janvier 2027).

## V0.1, lot 3 — portefeuilles (US-023 à US-031) : en cours
Branche `feature/v0.1-wallet-management`, plan `plans/V0.1-LOT3-WALLETS.md` complété par les décisions du propriétaire du 6 décembre 2026 (« Mission 005 »).
- 6 décembre 2026 : US-023 à US-031 implémentées (schéma v3, module Wallet délégant au registre, écrans Material 3). 354 tests réussis ; scans OK ; APK release sans permission réseau. ADR-072 à 075. Reste : tests manuels sur téléphone, push et CI après autorisation, validation du propriétaire.

### Lot 3 — compléments (6 décembre 2026)
- ADR-070 à 075 validés par le propriétaire. PR #3 ouverte ; CI en cours.
- Comptes WALLET orphelins : détection et affichage, sans modification. Reçus de commandes : atomicité et rejeu sans effet, vérifiés.
- Tests manuels sur téléphone : **en attente de la confirmation du propriétaire** (ne pas considérer comme réussis).
- Captures `screenshots/v0.1-lot3/` : **rendu automatisé par tests**, pas des captures d'appareil.

## Réorganisation : Personal Operational Release (ADR-076, 6 décembre 2026)
- ROADMAP et BACKLOG repriorisés ; critères de mise en service avec données réelles : `REAL_DATA_READINESS.md`.
- Étude US-142 préliminaire : `studies/US-142-ENCRYPTION-STUDY.md` (essai sqlite3mc concluant sur l'hôte).
- Plan du lot 4 : `plans/V0.1-LOT4-TRANSACTIONS.md` (non implémenté).

## V0.1, lot 3 — clôturé et fusionné (6 décembre 2026)
- **Tests manuels Android réussis, confirmés par l'utilisateur** sur son téléphone, avec des données fictives (protocole `MANUAL_TESTS_V0.1_LOT3.md`).
- Lot 3 validé définitivement. PR #3 fusionnée dans `main` (commit bc2e18c) après vérification : dernier commit 0d8771d, CI verte (run 47668791908 : 361 tests, scans OK), exceptions valides jusqu'au 6 janvier 2027, aucun conflit, arbre propre.

## V0.1, lot 4 — opérations (US-032 à US-041) : en cours
Branche `feature/v0.1-transaction-management`. Décisions de la « Mission 008 » appliquées ; questions restantes présentées avant les règles concernées.
- 6 décembre 2026 : CI de `main` après fusion du lot 3 verte (run 47673831690).
- `sqlite3` 3.9.3 (commit distinct ea68e7b) : disponibilité et SHA-256 vérifiés, non-régression verte.
- Lot 4 implémenté : US-032 à US-040, plus US-041 vérifié automatiquement.
  - Schéma v4 : dates civiles figées, catégories, détails ; migration v3 → v4 avec données testée.
  - ADR-077 à 079.
  - Résultats : 401 tests réussis (2 ignorés : captures à la demande) ; analyse propre ; scans OK ; APK release sans permission réseau.
- Restent : tests manuels du lot 4 sur téléphone (protocole `MANUAL_TESTS_V0.1_LOT4.md`), push et CI (autorisation requise), validation du propriétaire.
- Plan du lot 5 (sécurité) : `plans/V0.1-LOT5-SECURITY.md`, non implémenté.

### Lot 4 — précisions du propriétaire intégrées (6 décembre 2026)
- ADR-077 à 079 validés. Métadonnées (catégorie, note) modifiables sans contre-passation, avec trace ; catégories des remboursements alignées sur la dépense. 405 tests réussis.
- Nouvelle stratégie de validation (ADR-080) : validation technique par lot, recette manuelle par version, autorisation de mise en service distincte. Les tests manuels du lot 4 sont reportés à la recette consolidée de V0.1 (`MANUAL_TESTS_V0.1.md`).
- Lot 5 préparé : étude des bibliothèques, ADR-081 (proposé), plan actualisé, tests matériels M1 à M7 identifiés. Non commencé.

## Mission globale POR (ADR-082, 6 décembre 2026)
Autonomie encadrée jusqu'à V0.2.1. Suivi détaillé : `EXECUTION_CHECKPOINT.md`.

### V0.1, lot 4 — fusionné
PR #4 fusionnée le 6 décembre 2026 (merge 71325f5) après vérification : commit 2b46fc5 validé par la CI (run 47687733661), aucun conflit, exceptions valides jusqu'au 6 janvier 2027. Tests manuels du lot 4 : **non exécutés**, intégrés à la recette consolidée.

### V0.1, lot 5 — sécurité (branche `feature/v0.1-security`)
- Implémenté et testé automatiquement : chiffrement sqlite3mc ChaCha20-Poly1305, portier de base (refus nets), clé de base dans le Keystore, `local_auth`, verrouillage (délais, écran éteint, fermeture), cycle de vie des données déchiffrées, clé de récupération (format Crockford, confirmation), réglages, schéma v5, variantes dev/prod, FLAG_SECURE, `dataExtractionRules`.
- **Non testé sur appareil réel** : M1 à M7 (recette `MANUAL_TESTS_V0.1.md`, partie D).

### V0.1, lot 5 — fusionné
PR #5 fusionnée le 6 décembre 2026 (merge 5a205f8, tête af495ea validée par la CI). La CI de `main` après fusion a échoué une fois sur le test de concurrence à deux connexions (run 47704072241) ; relancée, elle est verte. Cause trouvée et corrigée dans le lot suivant (sqlite3mc n'honore pas `busy_timeout`).

### V0.2, lot 1 — enveloppes et répartition (branche `feature/v0.2-envelopes`)
- **Implémenté et testé automatiquement :**
  - registre budgétaire v6 (ADR-083) ;
  - 5 enveloppes et sous-enveloppes de Savings ;
  - politique versionnée et répartition automatique des revenus libres ;
  - revenus affectés ;
  - affectation de chaque opération dans la même transaction que l'écriture ;
  - initialisation des soldes existants (non affectés) et réaffectation ;
  - déficits affichés ;
  - onglet Enveloppes, politique et champ Enveloppe dans les formulaires ;
  - scénarios ENV-001 à 004.
- **Compensation cumulative des arrondis :** implémentée mais désactivée, en attente du propriétaire (AC-144-01).
- **Résultats :** 509 tests réussis (2 ignorés) ; analyse propre.
- **Non testé sur appareil réel** (test général prévu à la fin de V0.2.1).
- **Décisions à valider à la recette :** hypothèses H-1 à H-5.

### V0.2, lot 1 — fusionné
PR #6 fusionnée (merge 6334b12) ; CI de `main` verte (run 47709948313).

### Clôture technique de V0.1 (étape C)
Rapport : `V0.1_TECHNICAL_CLOSURE.md`. Recette consolidée prête, **non exécutée** (test général à la fin de V0.2.1).

### V0.2, lot 2 — cycle financier (branche `feature/v0.2-cycle`)
- **Implémenté et testé automatiquement :**
  - schéma v7 (ADR-084) : réglages de cycle, règles de report, clôtures figées, dérogations ;
  - calendrier configurable (jour 1 à 28, non rétroactif) ;
  - bilan par enveloppe et par cycle, déficits, causes de dépassement ;
  - clôture idempotente : restes de Personal Usage / Personal Help proposés vers Savings, part conservée (D-1), déficits reportés (D-2) ;
  - opérations tardives et bilan révisé (D-3) ; dérogations Savings justifiées (D-4) ; rappel de dîme ;
  - écrans Cycle, Clôture et cycles clôturés ; justification demandée dans les formulaires ;
  - scénarios CYC-001 à 003.
- **Résultats :** 533 tests réussis (2 ignorés) ; analyse propre.
- **Non testé sur appareil réel.**

### V0.2, lot 2 — fusionné
PR #7 fusionnée (merge 6b7e35b) ; CI de `main` verte (run 47765377213).

### V0.2, lot 3 — sauvegarde, restauration, tableau de bord (branche `feature/v0.2-backup`)
- **Implémenté et testé automatiquement :**
  - sauvegarde chiffrée par la clé de récupération, vérifiée, enregistrée hors du téléphone par le sélecteur de documents ;
  - restauration (écran verrouillé ou Réglages) avec authentification, contrôles d'intégrité et de cohérence, nouvelle clé d'appareil si besoin ;
  - ancienne base conservée ; base courante intacte en cas d'échec ;
  - tableau de bord : disponible courant (D-5), protégé, réservé, non affecté, trésorerie comptable, cycle.
- **Résultats :** 548 tests réussis (2 ignorés) ; analyse propre.
- **Non testé sur appareil réel** (sélecteur de documents, réinstallation, autre appareil).

### V0.2, lot 3 — fusionné
PR #8 fusionnée (merge 717bbd1). La CI de `main` a échoué ensuite (run 47771118138) sur un test intermittent à deux connexions (SQLITE_BUSY), corrigé dans V0.2.1.

### V0.2.1 — stabilisation et recette POR (branche `feature/v0.2.1-por`)
- **Recette sur appareil réel** (7 décembre 2026, Pixel 4a 5G, Android 14), pilotée par Claude via adb ; authentifications et choix de fichiers faits par le propriétaire.
  - **OK** : S1 à S11, S14, H, F, E, G1 à G10, G12, I ; une partie de A, B et C.
  - **Non fait** : S12, S13, G11, le reste de A.
  - Détail : `MANUAL_TESTS_V0.2.1.md`.
- **Défauts corrigés** : R-1 (sens des transferts), R-2 (interface en français), R-3 (libellé des frais) ; vérifiés sur le téléphone.
- **Résultats** : 551 tests réussis (3 ignorés : captures) ; analyse propre.
- **Dossier** : `V0.2.1_DELIVERY.md`.
- **Données réelles : non autorisées.** Restent S7, S9, H1 à H4, les décisions de F1 et la réserve L-1 (REAL_DATA_READINESS).

### Clé de signature de production (US-145), 14 décembre 2026
- Clé créée par le propriétaire le 7 décembre 2026 : `~/financial-assistant-signing/release.jks`, RSA 4096, valable jusqu'au 24 avril 2054, hors dépôt.
- Empreinte SHA-256 du certificat (publique, à comparer avant chaque mise à jour) : `2B:96:E9:87:16:11:2B:33:5B:99:A4:7B:9B:71:10:FB:94:F8:CE:E2:3D:82:97:C1:59:65:44:AA:32:35:E8:0B`.
- APK prod 0.2.1+2 signé, vérifié par `apksigner verify --print-certs` (schéma v2, un signataire, empreinte identique).
- Reste au propriétaire : sauvegarder la clé sur deux supports en deux lieux, et garder le mot de passe séparément.

### Recette complémentaire (15 décembre 2026)
Avec l'APK prod signé par la clé de production : S12, S13, L-1 et la restauration sur un second téléphone (S7/G11, S20-3R, Android 8.1) sont OK. Le propriétaire déclare avoir sauvegardé la clé de signature. REAL_DATA_READINESS : il ne reste que H3 (à la mise en service) et la décision écrite du propriétaire.

### Autorisation des données réelles (15 décembre 2026)
- **Décision écrite du propriétaire**, 15 décembre 2026 : « fusionne la 11 et aussi je veux déjà pouvoir saisir mes vraies soldes ».
- Portée : **données réelles autorisées à partir de la version 0.2.1+2, commit 82fafa2** (APK prod signé par la clé de production, empreinte ci-dessus). Aucun build debug avec des données réelles.
- H3 se fait à la mise en service (V0.2.1_DELIVERY §24) : clé de récupération réelle notée sur papier en deux lieux, première sauvegarde réelle copiée hors du téléphone.

### Clôture de la Mission 011 (15 décembre 2026)
- V0.2.1 **validée par le propriétaire** ; PR #12 fusionnée (`1901c22`).
- Mise en service sur le Pixel 4a : variantes de test et sauvegardes fictives supprimées, APK prod signé 0.2.1+2 installé. Saisie des données réelles par le propriétaire seul : Claude ne lit plus l'écran de production.
- Correspondance APK et source prouvée : recompilation identique octet pour octet ; tag `v0.2.1` → `6dbea9f` (local). Copie de l'APK conservée hors dépôt.
- CI de `main` : deux échecs d'origine réseau (erreur 429 de Maven Central, tests tous réussis) sur 3647315 et 1901c22 ; le second, relancé, est vert (run 49511553103).
- Nouveaux documents :
  - `V0.2.1_FINAL_REPORT.md` (bilan officiel) ;
  - `USER_GUIDE.md` ;
  - `KNOWN_ISSUES.md` ;
  - `MAINTENANCE.md` ;
  - `RELEASE_PROCEDURE.md`.
- Phase d'observation ouverte jusqu'au 8 février 2027 au moins. V0.3 non commencée.
- H3 confirmé par le propriétaire le 15 décembre 2026 : clé de récupération notée sur papier, première sauvegarde copiée hors du téléphone.
- S20-3R nettoyé le 15 décembre 2026 avec l'accord du propriétaire : prod de test (données fictives) désinstallée, sauvegarde fictive supprimée.

### Passage en maintenance et observation (15 décembre 2026)
- Clôture de la V0.2.1 validée par le propriétaire. PR #13 et #14 fusionnées, CI verte (`main` à `e4e37f0`).
- Phase d'observation validée jusqu'au 8 février 2027. Aucun nouveau développement ; V0.3 non commencée.
- Backlog de maintenance MNT-001 à MNT-007 enregistré (`BACKLOG.md`), sans implémentation autorisée.
- Exceptions de sécurité : réévaluation le 2 janvier 2027, correction des dépendances privilégiée, aucun renouvellement automatique.

### Mission 014 — plan jusqu'à V1.0 (15 décembre 2026)
- Audit de la documentation, du backlog et du code : implémenté, partiel (US-046, 060, 083 à 089, 097, 099, 108, 113, 115), restant ; contradictions C-1 à C-11.
- Plan proposé : `plans/V1.0-GLOBAL-PLAN.md` (V0.2.2 et V0.2.3 de maintenance, V0.3, V0.4, V0.5, V1.0 ; migrations v8 à v16 indicatives ; décisions DM-01 à DM-20 ; autonomie par ADR-086 à rédiger).
- Aucun code applicatif modifié. En attente de validation.

### Mission 015 — démarrage (15 décembre 2026)
- Plan V1.0 validé ; ADR-086 (autonomie encadrée jusqu'à V1.0).
- DM-01 validée (découpage). DM-15 définitive : identifiants `com.cloudnana.financialassistant` et `.dev`, vérifiés dans Gradle et dans l'APK de production (ADR-055).
- Contradictions C-1 à C-11 résolues :
  - ROADMAP, ADR-031, ADR-055 ;
  - DOMAIN_MODEL, DATABASE_DESIGN, UI_UX ;
  - BACKLOG, CLAUDE.md.
- 8 US partielles identifiées (BACKLOG).
- Décisions restantes consolidées dans `DECISIONS_PENDING.md`, en 5 groupes.

### V0.2.2 — maintenance (15 décembre 2026)
- MNT-007, MNT-001, MNT-002, MNT-005 implémentés sur `feature/v0.2.2-maintenance` ; schéma v8.
- Version 0.2.2+3. Candidate **non installée** en production.

### V0.2.2 — mise en service (15 décembre 2026)
- Sauvegarde du jour (11 h 27) présente sur l'ordinateur avant l'installation.
- APK 0.2.2+3 installé par-dessus la 0.2.1 sur le Pixel du propriétaire à 21 h 46, sans désinstallation ni ouverture par Claude. sha256 `7301553c…8a2a`, certificat identique, tag `v0.2.2` → `0646a3e`.
- Vérification après migration v7 → v8 faite par le propriétaire : « tout est bon ».

### V0.2.3 — copies de récupération (15 décembre 2026)
- MNT-004 implémenté sur `feat/v0.2.3-recovery-copies` (ADR-088) ; études MNT-003 et MNT-006 rédigées.
- Version 0.2.3+4, schéma v8 inchangé. **Non installée** en production. Non testée sur un vrai téléphone : à inclure dans la recette V1.0.

### V0.3 lot 1, partie A — plans et plafonds (15 décembre 2026)
- V0.2.3 fusionnée (PR #20).
- Écran « Budget du cycle », alertes sur l'accueil, seuils réglables, catégories essentielles (US-053, US-054 complété, US-055 ; ADR-089).
- Reste dans le lot : rééquilibrage (US-056, 057), répartition alternative (US-050), profil, devise et préférences (US-017, 018, 022).
- Non testé sur un vrai téléphone.

### V0.3 lot 1, partie B (15 décembre 2026)
- Partie A fusionnée (PR #21).
- Rééquilibrage (US-056, 057), répartition alternative (US-050), profil, devise et préférences (US-017, 018, 022) ; ADR-090.
- Non testé sur un vrai téléphone.

### V0.3 lot 2 (15 décembre 2026)
- Partie B du lot 1 fusionnée (PR #22).
- Sources et saisonnalité (US-075, 076), revenus attendus (US-077), estimation de fin de cycle (EF-046, EF-048) ; ADR-091.
- Non testé sur un vrai téléphone.

### V0.3 lot 3 (15 décembre 2026)
- Statistiques, rapport et comparaison de cycles (US-083, 084, 085, 088, 089) ; ADR-092. Export du rapport : en attente de DM-20.
- Version 0.3.0+5. Non testé sur un vrai téléphone.

### V0.4 lot 1 (16 décembre 2026)
- V0.3 complète et fusionnée (PR #22, #23, #24).
- Dettes et créances : emprunts, prêts, remboursements, échéances, passage en perte (US-069 à 074) ; ADR-093, schéma v12.
- Non testé sur un vrai téléphone.

### V0.4 lot 2 (16 décembre 2026)
- Lot 1 fusionné (PR #25).
- Récurrences de revenus et de dépenses, confirmées une par une ; échéancier unique (US-078, 079) ; ADR-094, schéma v13.
- Non testé sur un vrai téléphone.

### V0.4 lot 3 (16 décembre 2026)
- Lot 2 fusionné (PR #26).
- Objectifs : cible, échéance, priorité, réservation, suspension, clôture (US-061 à 065, 067, 068) ; fonds d'urgence de 3 mois réglable (US-080 en partie) ; ADR-095, schéma v14.
- US-066 en partie : contribution par cycle. Les périodes sans revenu sont pour le lot 4.
- Non testé sur un vrai téléphone.

### V0.4 lot 4 (16 décembre 2026)
- Lot 3 fusionné (PR #27).
- Autonomie, fonds de transition, scénarios, patrimoine net (US-080, 081, 086, 087) ; objectifs tenant compte des périodes sans revenu (US-066) ; ADR-096, sans migration.
- DM-21 (réserves mobilisables) à valider avant la fusion.
- Non testé sur un vrai téléphone.

### V0.5 lot 1 (16 décembre 2026)
- V0.4 complète et fusionnée (PR #25 à #28).
- Centre d'alertes : 13 règles expliquées, lecture, réglages, dimension spirituelle (US-021, 097, 105 à 110) ; ADR-097, schéma v15.
- US-020 (niveau de coaching) : fait au lot 3.
- Non testé sur un vrai téléphone.

### V0.5 lot 2 (16 décembre 2026)
- Lot 1 fusionné (PR #29).
- Achats envisagés : évaluation, priorité, délai, décision (US-090 à 095) ; ADR-098, schéma v16. Formulaire de dépense prérempli après la décision.
- Non testé sur un vrai téléphone.

### V0.5 lot 3 (16 décembre 2026)
- Lot 2 fusionné (PR #30).
- Habitudes, engagements, niveau du coach, dérogations, bilans du jour, de la semaine et du mois (US-020, 096, 098 à 104) ; ADR-099, schéma v17. V0.5 complète dans le code.
- Non testé sur un vrai téléphone.

### V1.0 lot 1 (16 décembre 2026)
- V0.5 lot 3 fusionné (PR #31) ; V0.5 complète.
- Navigation à cinq onglets, accueil, premiers pas, saisie rapide (DM-12) ; ADR-100. Aucune migration.
- Non testé sur un vrai téléphone.

### V1.0 lot 2 (16 décembre 2026)
- V1.0 lot 1 fusionné (PR #32).
- Remboursement de frais, masquage des montants, historique des modifications, export chiffré ou CSV (US-149, 113, 115, 120, et export d'US-089) ; ADR-101, schéma v18.
- Non testé sur un vrai téléphone : le sélecteur Android avec un fichier `.csv` est à vérifier pendant la recette V1.0.

### V1.0 lot 3 (16 décembre 2026)
- V1.0 lot 2 fusionné (PR #33).
- Mesure avec trois ans de données fictives, lectures lentes corrigées, revue de sécurité ; ADR-102. Aucune migration.
- DM-16 à décider par le propriétaire ; ADR-081 reste appliqué.
- Mesuré sur l'ordinateur seulement : les seuils du Pixel 4a sont à vérifier pendant la recette V1.0.

### V1.0 lot 4 (16 décembre 2026)
- V1.0 lot 3 fusionné (PR #34).
- Recette sur le Pixel 4a avec la variante dev et des données fictives : cinq défauts mineurs corrigés, quatre seuils de performance tenus. La variante dev a été retirée.
- DM-16 décidée par le propriétaire : ADR-081 conservé.
- Version 1.0.0+6, **non installée en production**.

### Mise en service de V1.0.0 (16 décembre 2026)
- V1.0 lot 4 fusionné (PR #35). V1.0 validée par le propriétaire.
- APK 1.0.0+6 installé par-dessus la 0.2.2 sur le Pixel du propriétaire à 12 h 51, sans désinstallation ni ouverture par Claude. sha256 `0b8b9721…c58e`, certificat identique, tag `v1.0.0` → `efa9b8f`, CI 49787117185 verte.
- Sauvegarde de production du même jour (10 h 50) constatée sur le téléphone avant l'installation.
- Après la mise à jour, le propriétaire a confirmé que tout est bon.
- Mission 015 terminée.

### Validation de V1.0 et clôture de la Mission 015 (16 décembre 2026, Mission 016)
- Le propriétaire confirme que la V1.0 installée sur son téléphone fonctionne correctement et valide le résultat général de la Mission 015.
- **À confirmer séparément**, non déclarés réussis :
  - sauvegarde faite après la migration ;
  - contrôle détaillé des soldes.
- DM-09 validée (graphiques sans bibliothèque). DM-14 reste ouverte, non bloquante. DM-16 conservée ; limites détaillées dans `KNOWN_ISSUES.md`.
- L'observation, jusqu'au 8 février 2027, et le développement des versions suivantes avancent en parallèle.
- Mission 016 : étude et planification de V1.1 à V1.4 seulement.
