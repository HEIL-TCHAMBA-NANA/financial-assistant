# mobile — application Flutter

Voir le README et CLAUDE.md à la racine. Vérification complète : `tool/check.sh`.

- `lib/app/` : démarrage, thème, routage.
- `lib/core/` : transverse (environnement, base Drift, journalisation technique).
- `lib/features/<module>/{domain,application,infrastructure,presentation}` : créé par la story qui en a besoin; règles de dépendance vérifiées par `test/architecture/`.
- Données fictives uniquement tant que US-142 n'est pas validée.
