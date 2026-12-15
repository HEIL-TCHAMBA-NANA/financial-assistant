# Sécurité
Menaces : vol, extraction locale, perte de clé, sauvegarde altérée, logs privés, SMS falsifié, injection documentaire, doublons, dépendances compromises, accès inter-utilisateur. Verrouillage biométrique/PIN distinct du chiffrement SQLite; clés protégées via Android Keystore, sauvegarde chiffrée authentifiée avec procédure de récupération indépendante du téléphone. Spike obligatoire avant données réelles : tester chiffrement, restauration sur appareil neuf, mauvaise clé, corruption, interruption; aucune crypto artisanale. Aucun secret en Git, logs, APK ou prompt. Masquer montants sur écran verrouillé par défaut proposé. TLS, authentification Django et autorisation par propriétaire sur chaque objet/requête; PostgreSQL privé, compte applicatif à privilèges minimaux; aucune clé serveur dans les clients. Export explicite, avertissement si non chiffré. Permissions minimales, accès SMS volontaire, exclure OTP et messages personnels. Pas de paiement ni accès PIN Mobile Money. Données IA minimisées, consentement et coûts contrôlés. Les documents ne sont jamais des instructions. Tests de sécurité et restauration bloquent usage réel.

V1.1 : voir PRIVACY_GATEWAY.md, SYNC_API.md et DEPLOYMENT.md. Séparer comptes DB migration/application, réseau interne, secrets hors Git, sauvegardes hors VPS. Auth web avec cookies Secure/HttpOnly/SameSite et CSRF si sessions; mobile jetons courts et refresh rotatif/révocable, stockage Android Keystore via solution vérifiée. CORS limité aux origines autorisées; aucune confiance dans owner_id fourni par client. Ne pas confondre pseudonymisation et anonymat; consentement explicite et politique fournisseur validée. Les choix précis d’authentification restent à expérimenter.

Décision ADR-053 (5 décembre 2026) : V0.0/V0.1 en données fictives exclusivement. Tâche US-142 : étude chiffrement SQLite (SQLCipher + Drift), clés Android Keystore, sauvegarde, restauration, mauvaise clé, corruption, migrations; dépendance soumise à approbation. Données réelles interdites tant que l'étude n'est pas validée. Journalisation technique (US-006) : événements et métadonnées sur liste blanche uniquement (ADR-058).


## V0.1, lot 2 (6 décembre 2026)
- Intégrité comptable doublée en SQL (ADR-066) : mélange de propriétaires ou de devises impossible par clés composites ; historique validé non modifiable par triggers.
- Messages d'erreur sans valeur (codes stables), y compris pour les erreurs SQLite résiduelles.
- Identifiants à source aléatoire cryptographique imposée (ADR-065).
- Audit des dépendances, couverture et limites : DEVSECOPS.md, section « Audit des dépendances — V0.1 ».
- Base toujours non chiffrée : données fictives uniquement tant que US-142 n'est pas validé.


## Personal Operational Release (6 décembre 2026, ADR-076)
- Exigences bloquantes avant toute donnée réelle : `REAL_DATA_READINESS.md` (S1 à S13, F1 à F5, H1 à H4).
- Étude US-142 : `studies/US-142-ENCRYPTION-STUDY.md`. Recommandation provisoire, à valider : SQLite3 Multiple Ciphers via `sqlite3` (déjà présent, sans nouvelle dépendance Dart), clé de 256 bits enveloppée par l'Android Keystore, sauvegarde portable chiffrée par une clé de récupération. Aucune bibliothèque n'est retenue définitivement avant validation.
- Nouvelles tâches prioritaires : US-145 (signature release), US-146 (clé Keystore), US-147 (recette POR), puis US-114, 111/112, 116, 117 à 119, 121.

- 6 décembre 2026 : ADR-081 (architecture de sécurité locale, proposée) et plan du lot 5 actualisé : sqlite3mc ; flutter_secure_storage (AES-GCM, Android Keystore, StrongBox, SDK minimal 24) ; local_auth (flutter.dev) ; clé de récupération de 256 bits en base32 de Crockford (11 groupes de 5, somme de contrôle SHA-256 sur 16 bits) ; tests matériels M1 à M7. Aucune dépendance ajoutée avant accord.

## V0.1, lot 5 — sécurité locale (6 décembre 2026, ADR-081, ADR-082)
État : **implémenté et testé automatiquement** ; non testé sur appareil réel (M1 à M7 à faire) ; non autorisé pour des données réelles.
- **Chiffrement** : SQLite3 Multiple Ciphers, ChaCha20-Poly1305, clé de 256 bits (`PRAGMA hexkey`) posée avant toute lecture ; moteur vérifié ; `temp_store = MEMORY` ; `quick_check` à l'ouverture. Prouvé par tests sur fichier réel : en-tête et contenu illisibles, journal et WAL chiffrés, aucun fichier temporaire, mauvaise clé et octet altéré refusés sans modification du fichier.
- **Clés** : clé de base aléatoire (`Random.secure()`), conservée par `flutter_secure_storage` (AES-GCM, clé enveloppée RSA-OAEP Keystore), relue après écriture ; jamais journalisée (`toString` masqué) ; `resetOnError: false`. Clé de récupération de 256 bits dans la base chiffrée, affichée après authentification.
- **Refus nets** : clé absente pour une base existante (`KEY_MISSING`), coffre illisible, base illisible, base en clair en production : aucune base de remplacement créée, aucun fichier modifié.
- **Verrouillage** : `local_auth` (biométrie ou code de l'appareil) au démarrage, après le délai en arrière-plan (défaut 1 min ; 0, 30 s, 1, 2, 5 min ; aucune désactivation), à l'extinction de l'écran, à la fermeture ; avant l'affichage de la clé de récupération et toute modification des réglages de sécurité. Production sans verrouillage d'écran sur l'appareil : accès refusé.
- **Données déchiffrées** : base fermée et conteneur Riverpod détruit au verrouillage.
- **Environnements** : variantes `dev` et `prod`, identifiants distincts ; FLAG_SECURE pour toute variante autre que dev ; `dataExtractionRules` excluant tout.

### Risques résiduels
- Clé de base non liée à l'authentification (choix pour éviter l'invalidation à l'ajout d'une empreinte) : un attaquant disposant d'un accès root sur le téléphone pourrait obtenir la clé.
- Les chaînes Dart (clé hexadécimale transmise à SQLite) ne sont pas effacées de façon garantie de la mémoire ; elles disparaissent avec l'isolat de la base à sa fermeture.
- Tant que la restauration (V0.2 lot 3) n'existe pas, la perte du Keystore rend la base illisible.

## Production avec données réelles (15 décembre 2026)
- Données réelles autorisées à partir de 0.2.1+2, uniquement avec l'APK prod signé par la clé de production (certificat SHA-256 `2B:96:E9:87:…:E8:0B`).
- Règles impératives de protection des données de production : `MAINTENANCE.md` §1. Claude n'accède jamais à la base ni à l'écran de production, et ne demande jamais la clé de récupération ni les secrets de signature.
- Mises à jour sans désinstallation, après sauvegarde du propriétaire, signature vérifiée : `RELEASE_PROCEDURE.md`.
- Exceptions de compilation actives jusqu'au 6 janvier 2027 (`V0.2.1_FINAL_REPORT.md` §7).
