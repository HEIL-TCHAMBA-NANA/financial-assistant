# Financial Assistant — dossier de conception v1.1

> **État au 15 décembre 2026 :** version **0.2.1** (tag `v0.2.1`) en **usage réel** sur le téléphone du propriétaire. Application Android locale, hors ligne, chiffrée. Phase d'observation en cours ; aucune nouvelle fonctionnalité en développement.
> Références : `docs/V0.2.1_FINAL_REPORT.md` (bilan), `docs/USER_GUIDE.md` (utilisation), `docs/KNOWN_ISSUES.md`, `docs/MAINTENANCE.md`, `docs/RELEASE_PROCEDURE.md`.
> Le paragraphe historique ci-dessous (« Aucun code applicatif livré ») date de la conception.
Application Android personnelle, locale d'abord, en XAF. Aucun code applicatif livré. Lire CLAUDE.md puis docs/INDEX.md. Les données de test sont fictives; ne jamais déposer les soldes réels, SMS privés ou secrets dans Git. Les paramètres personnels sont des modèles configurables, pas des valeurs universelles. Les décisions conceptuelles sont validées; les expérimentations et arbitrages techniques signalés restent ouverts.

## Révision 1.1 (2 décembre 2026)
Backend Django REST Framework et PostgreSQL auto-hébergés sur VPS Contabo; web React/TypeScript en perspective. Mobile toujours offline-first. IA externe gratuite uniquement, pseudonymisation et minimisation obligatoires, aucun LLM génératif local. Le VPS est payant; développement local et IA sans coût supplémentaire visé. Voir docs/CHANGELOG.md et docs/PRIVACY_GATEWAY.md. La version documentaire 1.1 ne correspond pas à la version logicielle V1.1.

## Structure du dépôt (ADR-056)
```
CLAUDE.md, README.md, START_CLAUDE.md   instructions et présentation
docs/                                    référentiel de conception, ADR
contracts/scenarios/                     scénarios financiers JSON (ADR-057)
mobile/                                  application Flutter Android
.github/workflows/                       CI préparée, non exécutée (pas de dépôt distant)
```

## Outils (versions utilisées en V0.0)
| Outil | Version |
|---|---|
| Flutter | 3.47.2 (stable) |
| Dart | 3.13.2 |
| JDK | OpenJDK 17 |
| Android SDK | plateformes 31–37, build-tools 36.0.0 |
| Paquets | drift 2.35, drift_flutter 0.3, flutter_riverpod 3.5, go_router 18.1, uuid 4.6, crypto 3.0 (versions exactes : `mobile/pubspec.lock`) |

## Commandes
```bash
cd mobile
flutter pub get
tool/check.sh            # secrets, format, analyse, tests, APK debug
tool/check.sh --no-apk   # idem sans compilation Android
tool/security_scan.sh    # Gitleaks + OSV-Scanner (Docker requis)
dart run build_runner build   # après modification d'une table Drift
flutter run --flavor dev   # variante dev (données fictives), base chiffrée
flutter run --flavor dev --dart-define=DEV_DB_ENCRYPTED=false   # dev en clair (diagnostic)
flutter build apk --release --flavor prod   # variante prod (FLAG_SECURE, chiffrement imposé)
```
