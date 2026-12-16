# Procédure de livraison et de mise à jour (à partir de 0.2.1)

S'applique à toute version installée sur le téléphone de production du propriétaire, qui contient des données réelles. Les règles de protection sont dans `MAINTENANCE.md` §1, la signature dans `security/RELEASE_SIGNING.md`.

## 1. Étapes obligatoires
| # | Étape | Preuve attendue | Par |
|---|---|---|---|
| 1 | Développement sur une branche, avec la variante dev, un émulateur ou un second téléphone ; données fictives uniquement | Branche, PR | Claude |
| 2 | Tests automatisés : `mobile/tool/check.sh` (format, analyse, tests, APK) | Résultat rapporté, 0 échec | Claude |
| 3 | Test des migrations sur des données fictives représentatives : base de la version installée (v7 pour 0.2.1, v8 pour 0.2.2, **v18 pour 1.0.0, en production**), remplie par les scénarios, migrée puis comparée ; reprise après interruption ; restauration d'une sauvegarde de l'ancienne version | `schema_migration_test.dart`, `backup_archive_test.dart` étendus | Claude |
| 4 | Invariants financiers : écritures équilibrées, enveloppes égales aux soldes, idempotence, scénarios JSON | Tests de propriétés et scénarios | Claude |
| 5 | Sécurité : `tool/security_scan.sh` (Gitleaks, OSV, SBOM) ; exceptions valides ; aucune permission INTERNET (`aapt2 dump badging`) | Rapport, liste des permissions | Claude |
| 6 | CI verte sur le dernier commit, PR fusionnée avec l'accord du propriétaire | Numéro de run | Claude, propriétaire |
| 7 | APK release prod compilé depuis `main` propre, `versionCode` **strictement supérieur** à celui installé ; tag Git `vX.Y.Z` sur le commit compilé | sha256 de l'APK, tag | Claude, propriétaire |
| 8 | Vérification de la signature : `apksigner verify --print-certs` ; empreinte SHA-256 identique à `2B:96:E9:87:…:E8:0B` (PROGRESS.md) | Sortie d'apksigner | Claude |
| 9 | **Sauvegarde chiffrée des données de production** (Réglages → Créer une sauvegarde), copiée hors du téléphone ; noter la date et l'heure | Fichier `.fabackup` présent sur l'ordinateur | Propriétaire |
| 10 | Installation **par-dessus**, sans désinstaller : `adb install -r app-prod-release.apk`, ou ouverture du fichier sur le téléphone | « Success » ; Réglages Android → version | Propriétaire, ou Claude avec son autorisation |
| 11 | Vérification après migration : déverrouillage, soldes de chaque portefeuille, total des enveloppes égal à la trésorerie (aucun « Écart entre enveloppes et soldes »), dernière opération présente, nouvelle sauvegarde réussie | Constat du propriétaire | Propriétaire |

Après l'étape 11, consigner la livraison dans `PROGRESS.md` et `CHANGELOG.md` : version, tag, sha256, empreinte, run de CI.

Interdits :
- désinstaller la production pour installer une mise à jour ;
- installer un APK debug ou signé par une autre clé ;
- livrer une migration destructive sans accord explicite ;
- sauter l'étape 9.

## 2. Contrôles avant l'étape 10 (liste courte)
- [ ] Le tag pointe sur le commit compilé (`git rev-parse vX.Y.Z^{commit}`).
- [ ] L'empreinte du certificat est identique.
- [ ] Le `versionCode` de l'APK est supérieur à celui installé (`adb shell dumpsys package com.cloudnana.financialassistant | grep versionCode`, lecture seule).
- [ ] La sauvegarde du jour est copiée hors du téléphone.

## 3. En cas d'échec de la mise à jour
**Principe : réinstaller une ancienne version ne ramène pas l'ancien schéma.**
- Android refuse d'installer une version plus ancienne par-dessus une plus récente.
- Une base migrée en schéma plus récent est refusée par une ancienne version : la base est déclarée illisible, sans modification.
- Une sauvegarde faite par une version plus récente est refusée par une ancienne (`BACKUP_TOO_NEW`).
- Seule la sauvegarde faite **avant** la mise à jour (étape 9) permet de revenir en arrière.

| Situation | Conduite à tenir |
|---|---|
| L'installation échoue (signature, version) | Rien n'a changé sur le téléphone. Corriger l'APK, puis recommencer à l'étape 7 |
| La migration échoue à l'ouverture | Chaque étape de version de schéma est atomique (une transaction par version) : la base reste cohérente, dans son état d'origine ou à une étape intermédiaire complète, jamais à moitié migrée. Ne rien désinstaller. Livrer un correctif (nouvelle version supérieure), testé sur une base fictive du même schéma |
| L'application s'ouvre mais une fonction est défaillante (P1 à P3) | Arrêter la saisie concernée, faire une sauvegarde, livrer un correctif 0.2.x par-dessus. Les données sont conservées |
| Données incohérentes après migration (P0) | Arrêter toute saisie. Faire une sauvegarde de l'état actuel, à conserver pour le diagnostic. Diagnostiquer sur données fictives et livrer un correctif. **En dernier recours seulement**, et avec l'autorisation explicite du propriétaire, procéder au retour arrière ci-dessous |

**Retour arrière, destructif, sur autorisation explicite :**
1. Garder une sauvegarde de l'état actuel et la sauvegarde d'avant la mise à jour.
2. Désinstaller la production.
3. Installer l'APK signé de la version précédente (tag précédent, même empreinte).
4. Restaurer la sauvegarde d'avant la mise à jour, avec la clé de récupération.
5. Ressaisir les opérations faites depuis cette sauvegarde.

Les APK signés de chaque version livrée sont conservés hors du dépôt, avec leur sha256, pour rendre ce retour possible.

## 4. Versions correctives V0.2.x
- Numérotation : `0.2.x+N` ; le `versionCode` N augmente à chaque livraison.
- Contenu : uniquement des corrections validées par le propriétaire (`MAINTENANCE.md` §3), sans fonctionnalité de V0.3 ou suivantes.
- Chaque version passe toutes les étapes du §1, même pour une correction d'un seul libellé.
