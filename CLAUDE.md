# Instructions permanentes
Lire README.md, docs/INDEX.md, BUSINESS_RULES, DOMAIN_MODEL, DATABASE_DESIGN, FINANCIAL_ALGORITHMS, SECURITY et le backlog avant toute modification. Les corrections d'audit et ADR 026–049 priment sur les propositions antérieures. En cas de conflit, signaler le conflit, ne pas inventer une règle.
- Flutter/Dart, Android-first, SQLite/Drift, Riverpod, GoRouter; monolithe modulaire pragmatique. Aucun réseau obligatoire.
- Travailler une story à la fois, proposer un plan et attendre validation humaine avant implémentation. Commencer par V0.0, puis V0.1. Ne pas anticiper les modules futurs.
- Argent entier en unités minimales, comptabilité en partie double, mouvements budgétaires atomiques, idempotence, historique immuable. Aucun accès direct de l'IA aux soldes.
- Tests unitaires, intégration et propriétés; ne jamais affirmer qu'un test passe sans l'exécuter. Ne pas masquer un échec.
- Pas de dépendance majeure, migration destructive, service payant, transmission de données, push ou changement de règles sans accord explicite. Pas de secrets ou données financières réelles dans le dépôt ou les logs.
- Après chaque story : fichiers modifiés, décisions, commandes réellement exécutées, résultats, limites et prochaine tâche; mettre à jour PROGRESS.md.
- Les points ouverts bloquent seulement les stories concernées. Ne pas les résoudre silencieusement. La validation finale appartient au propriétaire.

## Contraintes V1.1 documentaire
- ADR-038 à 049 priment sur les anciennes propositions cloud/IA; ADR-018 et 025 sont remplacés. Django REST + PostgreSQL sur Contabo, Docker Compose + Traefik, React/TypeScript futur. Ne pas installer le backend ni le web pendant V0.0/V0.1.
- Aucun Ollama ni LLM génératif auto-hébergé. API externe gratuite seulement, GroqCloud candidat à vérifier; aucune bascule payante. Toute sortie IA, y compris outils, historique et RAG, passe par Privacy Gateway (pseudonymisation et minimisation, refus par défaut). Ne jamais envoyer de données réelles pendant le développement.
- Respecter les jalons ROADMAP et les contrats PRIVACY_GATEWAY, SYNC_API et DEPLOYMENT. Les décisions proposées dans ces documents restent à vérifier par tests; pas de déploiement ni d’achat sans approbation.

## Repères du dépôt (5 décembre 2026)
- Flutter dans `mobile/`, scénarios JSON dans `contracts/scenarios/`; décisions de revue ADR-050–060. Avant de conclure une story : `mobile/tool/check.sh` exécuté et résultat rapporté.
- Logs uniquement via `TechLog` (liste blanche, ADR-058). Montants : entiers bornés à 10^15, aucun float (ADR-052).

## Production avec données réelles (depuis le 15 décembre 2026)
- Le téléphone du propriétaire contient des données financières réelles. Appliquer `docs/MAINTENANCE.md` §1 :
  - ne jamais accéder à la base ni à l'écran de production ;
  - ne jamais demander la clé de récupération ni les secrets de signature ;
  - ne jamais utiliser de données réelles dans les tests, captures ou documents ;
  - aucune désinstallation, réinitialisation ou modification de la production sans autorisation explicite.
- Développement : variante dev, émulateur ou second téléphone, données fictives. Livraison : `docs/RELEASE_PROCEDURE.md`, installation par-dessus, jamais de désinstallation.
- Phase d'observation : seuls des correctifs V0.2.x validés. V0.3 et suivantes, le backend, l'IA, le RAG et le web ne sont pas commencés.

## Mission 015 (15 décembre 2026, ADR-086)
Développement autonome encadré jusqu'à **V1.0** (plan `docs/plans/V1.0-GLOBAL-PLAN.md`) :
- une PR par lot ;
- la règle « une story à la fois, plan validé » s'applique par lot, avec un plan de lot écrit avant le code ;
- décisions métier ouvertes : `docs/DECISIONS_PENDING.md` ;
- arrêt à V1.0.
