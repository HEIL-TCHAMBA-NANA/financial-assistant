# Contrat de synchronisation — proposition à valider avant V1.1 logicielle
Django REST API versionnée /api/v1/. Mobile local d’abord; outbox durable créée atomiquement avec opération locale; serveur référence des opérations acceptées, pas des brouillons hors ligne. Première version : un appareil mobile actif; web écriture différée jusqu’à validation concurrence, lecture seule possible. Aucun last-write-wins sur soldes.
- Push : POST /sync/operations avec UUID, clé idempotence, type, version schéma, date métier, dépendances et payload; authentification, propriétaire dérivé côté serveur. Validation métier et autorisation atomiques. Même clé/même payload retourne même résultat; même clé/payload différent retourne conflit. Réponse par opération : accepted, duplicate, rejected, conflict avec code et séquence serveur. Pas d’accusé avant commit.
- Pull : GET /sync/operations?after=cursor ; séquence serveur stable par propriétaire, pagination, application locale idempotente sans réexécuter une opération déjà connue. Curseur avancé uniquement après commit local. Reprise après interruption.
- Conflits : pas de suppression silencieuse; conserver opérations locales et raison du rejet, bloquer les opérations dépendantes, présenter rapprochement et résolution explicite. L’algorithme de rebase/compensation et correction des cycles doit être validé avant activation; pas de sync production tant qu’il manque.
- Contrats REST pour wallets, transactions, envelopes, goals, reports et assistant ajoutés par jalon; toutes écritures passent par commandes métier, jamais CRUD direct des postings. Fixtures partagées Dart/Python, OpenAPI à générer et tester.
- Tests : timeout après commit, double push, ordre inversé, dépendance rejetée, coupure réseau, deux appareils, cross-owner, version non supportée, reprise et reconstruction des soldes. Aucun serveur requis pour le MVP local.

Décision ADR-052 (5 décembre 2026) : tout montant monétaire est sérialisé en chaîne décimale entière (ex. `"537"`), jamais en nombre JSON.


Décision ADR-068 (6 décembre 2026) : l'empreinte d'une opération est le SHA-256 de sa représentation canonique (JSON compact, clés triées, chaînes ASCII, montants et dates en chaînes décimales), identique en Dart et en Python (`json.dumps(v, sort_keys=True, separators=(",", ":"), ensure_ascii=True)`). Vecteurs partagés : `contracts/scenarios/canonical/`.
