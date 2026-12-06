# Étude US-142 — Chiffrement SQLite, clés, sauvegarde et restauration

Statut : **étude préliminaire du 6 décembre 2026**, à valider par le propriétaire. Aucune bibliothèque n'est retenue définitivement et rien n'est implémenté dans le dépôt. Les essais ont été faits sur une copie jetable du projet, avec des données fictives.

## 1. Objectifs (REAL_DATA_READINESS S1 à S13)
- Base locale chiffrée.
- Clé protégée par le matériel de l'appareil.
- Verrouillage de l'application.
- Sauvegarde chiffrée portable, restaurable après réinstallation et sur un autre appareil.
- Migrations testées.
- Aucune régression du moteur financier.

## 2. Chiffrement de la base
### Options
| Option | Provenance et maintenance | Compatibilité | Licence | Remarques |
|---|---|---|---|---|
| **A. `sqlite3` (déjà présent) avec `source: sqlite3mc`** (SQLite3 Multiple Ciphers) | Même paquet que l'actuel (simonbinder.eu, éditeur vérifié, auteur de Drift). Binaires précompilés en CI depuis les sources amont, **SHA-256 vérifiés** par le hook. sqlite3mc maintenu (U. Telle), version 2.7.1 | Même version de SQLite (3.54.1) que l'actuelle ; Drift inchangé | MIT | **Aucune nouvelle dépendance Dart** ; une option dans `pubspec.yaml` ; pas d'OpenSSL |
| B. `sqlite3` avec `source: sqlcipher` (SQLCipher Community) | Même paquet ; SQLCipher (Zetetic) très répandu | SQLite parfois plus ancien que le défaut ; lie OpenSSL sur Android | BSD (SQLCipher) et OpenSSL | Surface OpenSSL à surveiller ; `sqlcipher_export` disponible |
| C. `sqlcipher_flutter_libs` | **Fin de vie** (0.7.0+eol), remplacé par les hooks | — | — | **Écartée** |
| D. Chiffrement applicatif champ par champ | Code maison | Casse les requêtes SQL (sommes, index) | — | **Écartée** : complexe et risquée |

### Essai réalisé (option A, copie jetable, tests sur l'hôte Linux)
| Vérification | Résultat |
|---|---|
| Versions chargées | SQLite 3.54.1, « SQLite3 Multiple Ciphers 2.7.1 » |
| Chiffrement par défaut | ChaCha20-Poly1305 (`PRAGMA cipher` = chacha20) |
| Drift et grand livre réel (création de portefeuille, ouverture, soldes) | OK, après `PRAGMA key` dans `setup` |
| En-tête du fichier | **Non lisible** (pas « SQLite format 3 ») |
| Mauvaise clé | Erreur `SqliteException` à la première requête (à traduire en message clair) |
| Réouverture avec la bonne clé | Données et soldes identiques |
| `sqlcipher_export` | **Indisponible** dans sqlite3mc (propre à SQLCipher) |
| Sauvegarde portable | **OK** par `VACUUM INTO 'fichier'` (copie chiffrée avec la même clé), puis `PRAGMA rekey` de la copie avec la clé de sauvegarde ; la copie se rouvre avec cette seule clé |
| URI `file:...?key=` dans `VACUUM INTO` | Non disponible (URI désactivées) : sans importance, l'approche précédente suffit |
| Compilation Android release | OK (§8) |

**Recommandation provisoire : option A** (sqlite3mc), sous réserve de l'essai Android sur ton téléphone (§8).

## 3. Génération et protection des clés
- **Clé de base** : 256 bits aléatoires (`Random.secure()` côté Dart, ou `SecureRandom` côté Kotlin), générée à la première ouverture de l'environnement de production.
- **Protection** : la clé est **enveloppée** (chiffrée en AES-256-GCM) par une clé maître non exportable de l'**Android Keystore** (matérielle si l'appareil le permet : TEE ou StrongBox). Seul le blob enveloppé est stocké, dans le stockage privé de l'application. La clé en clair ne vit qu'en mémoire.
- **Mise en œuvre, deux options** :

| Option | Provenance | Pour | Contre |
|---|---|---|---|
| K1. Petit canal de plateforme Kotlin maison (environ 100 lignes : générer la clé Keystore, envelopper et désenvelopper) | Code du projet | Aucune dépendance ; contrôle total des paramètres (AES-GCM, sans authentification liée par défaut) | Code natif à écrire et à tester sur appareil |
| K2. `flutter_secure_storage` 11.2.0 | Éditeur vérifié tiers (steenbakker.dev), 6 sous-paquets de plateforme | Usage simple, très répandu | Dépendance supplémentaire ; historique d'évolutions du stockage Android (EncryptedSharedPreferences abandonné par Google) |

  Recommandation : **K1**, plus simple à auditer.
- **Liaison à l'authentification** : ne pas exiger l'authentification biométrique au niveau de la clé Keystore dans un premier temps. Un changement d'empreinte ou de mode de verrouillage invaliderait la clé, donc rendrait la base illisible. Le verrouillage est assuré par l'application (§4) ; la sauvegarde (§5) protège contre la perte de clé.
- **Risques** :
  - effacement du Keystore (réinitialisation, certains changements de sécurité) : la base devient illisible, d'où la sauvegarde obligatoire ;
  - implémentations Keystore défaillantes chez certains constructeurs. Ton premier téléphone a une puce MediaTek : à tester spécifiquement.

## 4. Verrouillage de l'application
- `local_auth` 3.0.2 (publié par **flutter.dev**, l'équipe Flutter), biométrie ou code de l'appareil.
- Verrouillage à l'ouverture et après N minutes en arrière-plan (valeur à décider).
- Écran masqué dans les applications récentes (FLAG_SECURE, à décider : il empêche aussi les captures d'écran).
- **Dépendance nouvelle : à approuver.** Alternative sans dépendance : code PIN propre à l'application, haché avec un sel. C'est moins pratique, et on garde la responsabilité du stockage.

## 5. Sauvegarde portable chiffrée et récupération
- **Format** : copie de la base chiffrée avec une **clé de sauvegarde** dérivée d'une **clé de récupération** (24 mots ou 32 caractères base32, générée par l'application et affichée une seule fois). Elle est indépendante de l'appareil et du Keystore. Un en-tête de manifeste accompagne la copie : version du schéma, date, empreinte SHA-256, nombre de transactions, totaux de contrôle.
- **Exportation** : sélecteur de documents Android (`ACTION_CREATE_DOCUMENT`). L'utilisateur choisit l'emplacement : PC, clé USB, Drive de son choix. **Aucune permission réseau** n'est nécessaire.
- **Restauration** :
  1. ouverture du fichier choisi ;
  2. saisie de la clé de récupération ;
  3. ouverture de la copie ;
  4. contrôles : `PRAGMA integrity_check`, version du schéma (migration si plus ancienne, refus si plus récente), manifeste, balance nulle, scénarios de cohérence ;
  5. création d'une nouvelle clé de base locale (Keystore de l'appareil) avec `PRAGMA rekey` ;
  6. remplacement atomique de la base courante, après conservation de l'ancienne jusqu'à confirmation.
- **Perte du téléphone** : la restauration exige le fichier de sauvegarde **et** la clé de récupération. Sans eux, les données sont perdues, par conception. C'est à dire clairement à l'utilisateur, avec un rappel de sauvegarde régulière.
- **Transfert Android automatique** : `allowBackup=false` est déjà en place ; ajouter `dataExtractionRules` (Android 12+) qui exclut tout.

## 6. Migration de la base de développement vers une base chiffrée
- Les bases actuelles (dev et test) ne contiennent que des données fictives : **pas de migration de données réelles**.
- Proposition :
  - un environnement **prod** distinct, chiffré dès sa création (nouveau fichier) ;
  - la base dev reste en clair, explicitement fictive ;
  - si nécessaire, conversion d'une base en clair par `PRAGMA rekey` sur une copie (supporté par sqlite3mc), à tester ;
  - les données réelles n'entrent jamais dans une base en clair.
- Les migrations de schéma (v3 vers v4…) s'exécutent à l'identique sur une base chiffrée, une fois la clé fournie dans `setup`.

## 7. Tests de non-régression prévus
- Toute la suite actuelle (354 tests), exécutée **contre la build sqlite3mc**, en CI et sur l'hôte.
- Tests dédiés :
  - en-tête chiffré ;
  - mauvaise clé, clé absente, Keystore effacé (simulé) ;
  - rekey interrompu ;
  - sauvegarde et restauration aller-retour ;
  - restauration d'une sauvegarde d'un schéma plus ancien ;
  - refus d'un schéma plus récent ;
  - fichier corrompu ou tronqué ;
  - restauration interrompue (base courante intacte) ;
  - performance (10 000 transactions).
- Tests manuels : réinstallation, autre appareil, changement de verrouillage de l'appareil, redémarrage.
- APK release : taille, permissions, présence de sqlite3mc dans `libsqlite3.so`.

## 8. Essai de compilation Android (copie jetable)
Compilation release réussie, le 6 décembre 2026, avec `source: sqlite3mc` :
- binaires téléchargés par le hook et vérifiés par SHA-256 ;
- `libsqlite3mc.so` embarquée pour arm64-v8a (2,0 Mo), armeabi-v7a (2,1 Mo) et x86_64 (2,2 Mo), à la place de `libsqlite3.so` ; les routines ChaCha20 y sont présentes ;
- APK release : 60,7 Mo contre 59,5 Mo sans chiffrement (**+1,2 Mo**).
**Non encore vérifié** : exécution sur un appareil réel, en particulier ton téléphone MediaTek. Ce sera fait au lot 5, après validation de l'étude.

## 9. Décisions demandées
1. Moteur : **sqlite3mc** (recommandé) ou SQLCipher ?
2. Clés : canal Kotlin maison **K1** (recommandé) ou `flutter_secure_storage` (K2) ?
3. Verrouillage : `local_auth` (nouvelle dépendance flutter.dev, recommandé) ou PIN maison ? Délai de verrouillage ? FLAG_SECURE ?
4. Clé de récupération : générée par l'application (recommandé) ou phrase de passe choisie (alors avec exigences de robustesse) ?
5. Environnement prod séparé, chiffré dès sa création (recommandé) ?
6. Mise à jour de `sqlite3` 3.9.2 vers 3.9.3 (publiée aujourd'hui) avant le lot 5 ?
