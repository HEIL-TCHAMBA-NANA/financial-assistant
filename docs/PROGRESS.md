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
- Hypothèse provisoire : borne 10^15 appliquée à toute valeur Money (ADR-052, en attente).
- Prochaine étape : US-009–014 (comptes, écritures, soldes dérivés, contrepassation, atomicité, idempotence) — premier schéma SQL, à présenter avant implémentation.
