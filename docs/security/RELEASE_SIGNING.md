# Signature release Android (US-145)

Statut : procédure préparée le 6 décembre 2026. **La clé de production n'existe pas encore** : sa création revient au propriétaire (ADR-082). Sans elle, l'APK release est signé avec la clé de debug et ne doit jamais recevoir de données réelles.

## Pourquoi c'est important
Android n'accepte une mise à jour que si elle est signée avec la **même clé** que l'application installée. Perdre cette clé empêche toute mise à jour de la variante prod : il faudrait la désinstaller, donc restaurer une sauvegarde. La clé doit donc être sauvegardée comme la clé de récupération.

## 1. Créer la clé (une seule fois, sur ton poste, hors du dépôt)
```bash
mkdir -p ~/financial-assistant-signing && chmod 700 ~/financial-assistant-signing
keytool -genkeypair -v \
  -keystore ~/financial-assistant-signing/release.jks \
  -storetype PKCS12 -keyalg RSA -keysize 4096 -validity 10000 \
  -alias financial-assistant
```
Choisis un mot de passe long (au moins 16 caractères), différent de tes autres mots de passe.

## 2. Déclarer la clé à la compilation
Crée `mobile/android/key.properties` (ignoré par Git, vérifié par Gitleaks) :
```properties
storeFile=/home/<toi>/financial-assistant-signing/release.jks
storePassword=<mot de passe>
keyAlias=financial-assistant
keyPassword=<mot de passe>
```
Ne le copie jamais dans un message, un ticket ou le dépôt.

## 3. Compiler et vérifier
```bash
cd mobile
flutter build apk --release --flavor prod
$ANDROID_HOME/build-tools/<version>/apksigner verify --print-certs \
  build/app/outputs/flutter-apk/app-prod-release.apk
```
Attendu : « Verified using v2 scheme… true » et l'empreinte SHA-256 du certificat. **Note cette empreinte** dans PROGRESS.md (elle n'est pas secrète) : elle permet de vérifier chaque APK futur.

## 4. Sauvegarder la clé
- Copie `release.jks` sur deux supports hors ligne distincts (par exemple deux clés USB), dans deux lieux.
- Conserve le mot de passe séparément (papier ou gestionnaire de mots de passe).
- Teste la sauvegarde : `keytool -list -keystore <copie>/release.jks` doit afficher l'alias.

## 5. Règles
- Jamais de clé ni de `key.properties` dans le dépôt, la CI ou un service en ligne.
- La CI compile en debug et ne signe jamais en release.
- Avant toute mise à jour réelle : `apksigner verify --print-certs` et comparaison de l'empreinte notée.
