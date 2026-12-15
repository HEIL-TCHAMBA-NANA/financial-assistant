# Vulnérabilités de l'environnement de compilation — analyse du 6 décembre 2026

Source : OSV-Scanner 2.7.1 sur `mobile/pubspec.lock` et sur les métadonnées de vérification Gradle, générées temporairement (`--write-verification-metadata sha256 buildEnvironment :app:dependencies`). Le rapport brut est produit à chaque CI (`build/security/build-vulnerabilities.md`, artefact `security-reports`).

**Chiffres.**
- La première étude (95 alertes) ne couvrait que les configurations de `:app`.
- Le classpath des greffons ajoute bouncycastle 1.80.2, bcpg et bcpkix 1.80, et commons-compress 1.21.
- Résultat : **101 alertes = 55 avis distincts sur 16 paquets**. Les doublons viennent de plusieurs versions d'un même paquet.
- **Aucune** alerte ne porte sur un composant distribué dans l'APK : les composants distribués sont analysés séparément, et ce scan est bloquant.
- Aucune alerte Dart.

## Exposition par famille
| Famille | Versions | Avis | Max CVSS | Origine | Exécuté ? | Exploitabilité dans notre chaîne | Correction disponible | Risque résiduel |
|---|---|---|---|---|---|---|---|---|
| Netty (codec, codec-http, codec-http2, handler, handler-proxy, common) | 4.1.93, 4.1.110 | 36 | 9.1 | Unified Test Platform d'AGP (gRPC vers l'appareil de test) | **Non** : aucun test instrumenté | Failles de serveurs et clients réseau (HTTP/2, TLS SNI, contrebande HTTP) : aucun pair réseau, outil non lancé | 4.1.137 : via une mise à jour d'AGP | Nul aujourd'hui ; à réévaluer si des tests instrumentés sont introduits |
| Guava | 32.0.1, 33.3.1 | 1 | 8.2 | Unified Test Platform | Non | Désérialisation de données hostiles : aucune | 33.7.2 via AGP | Nul |
| commons-lang3, httpclient | 3.16.0, 4.5.6 | 2 | 6.5 | Unified Test Platform | Non | Entrées hostiles nécessaires : aucune | via AGP | Nul |
| Bouncy Castle (bcprov, bcpkix) | 1.79 | 6 | 9.3 | Unified Test Platform | Non | aucune | via AGP | Nul |
| Bouncy Castle (bcprov, bcpkix, bcpg) | 1.80.2, 1.80 | 5 | 9.3 | AGP 9.1.0 (apkzlib, builder, sdk-common) | **Oui**, signature de l'APK, outils SDK | Les entrées sont notre magasin de clés et des fichiers SDK de Google (HTTPS). GHSA-9pwp exige une validation PKIX avec contraintes de noms sur une chaîne fournie par un tiers : non effectuée. ASN.1 et OpenPGP (déni de service) exigent un fichier piégé dans notre arbre ou un SDK compromis | 1.84 / 1.85 : via une future version d'AGP | Faible : supposerait une chaîne d'approvisionnement Google ou un poste déjà compromis |
| commons-compress | 1.21 | 2 | 6.7 | AGP (sdklib, repository) | Seulement à l'installation de composants SDK | Déni de service sur une archive Pack200 ou DUMP piégée venant du dépôt SDK | 1.26.0 via AGP | Faible |
| jose4j | 0.9.5 | 1 | 7.5 | bundletool (AAB) | Non pour `assemble*` (APK) | Aucun JWE traité | 0.9.6 via AGP | Nul |
| jdom2 | 2.0.6 | 1 | 7.5 | jetifier-processor | **Non** : Jetifier désactivé (`android.enableJetifier` absent) | XXE sur un XML piégé : non traité | 2.0.6.1 | Nul ; à réévaluer si Jetifier est activé |
| kotlin-gradle-plugin | 2.0.0, 2.2.20, 2.2.21 (greffon Flutter inclus), 2.4.0 (projet) | 1 | 6.7 | Gradle | Oui | Désérialisation dangereuse du cache de build Kotlin : exige d'écrire dans le cache local (aucun cache distant n'est utilisé), donc un poste déjà compromis | 2.4.20, seulement en bêta | Faible ; mise à jour quand une version stable sera supportée par Flutter |

## Alertes critiques (CVSS ≥ 9.0) et exceptions
Exceptions définies dans `mobile/tool/security/build-vuln-exceptions.json`, chacune avec justification, analyse d'exploitabilité, mesures compensatoires et date d'expiration (champs exigés par la CI). Chacune vise un avis **et** des versions de paquets précises ; la même faille dans un autre composant reste bloquante. Réévaluation au plus tard le **6 janvier 2027** ; au-delà, la CI échoue.
| Avis | Composant | Exposition | Motif de l'exception |
|---|---|---|---|
| GHSA-574f-3g2m-x479 (CVE-2025-14813) | bcprov 1.79 | Unified Test Platform, non exécutée | algorithme GOST inutilisé, composant non exécuté |
| GHSA-9pwp-9qqc-pr26 (CVE-2026-8763) | bcprov 1.79 et **1.80.2** (AGP, exécuté) | signature de l'APK | aucune validation de chaîne tierce avec contraintes de noms |
| GHSA-c4c3-7fpv-j4q5 (CVE-2026-75595) | netty-handler 4.1.93 et 4.1.110 | Unified Test Platform, non exécutée | aucun serveur TLS |

## MNT-007 — correction des dépendances (15 décembre 2026, V0.2.2)
- Versions imposées dans l'outillage (`android/settings.gradle.kts` et `android/build.gradle.kts`) : bcprov, bcpkix, bcutil **1.87** ; Netty **4.1.142.Final**.
- Compilation réelle (`assembleProdRelease`) : seules ces versions sont résolues, y compris pour signer l'APK.
- Non-régression : APK recompilé avec les mêmes 442 entrées et la même signature v2. Seul diffère le bloc d'informations de dépendances qu'AGP ajoute à l'APK.
- Disparues du scan : bcprov 1.81, netty 4.1.93.
- **Reste** : bcprov 1.79 et 1.80.2, netty 4.1.110. Ils ne viennent que de la compilation incluse du SDK Flutter (`flutter_tools/gradle`) :
  - configurations `testRuntimeClasspath` et `kotlinBouncyCastleConfiguration` ;
  - jamais résolues lors d'une compilation de l'application ;
  - signalées parce que le scan résout toutes les configurations.
  Flutter 3.50.3 n'y change rien.
- Exceptions resserrées à ces versions, **échéance inchangée** (6 janvier 2027). Aucune exception ajoutée ni renouvelée.
- **Décision du propriétaire requise avant le 6 janvier 2027.** Options :
  1. limiter le scan de l'environnement de compilation aux configurations réellement utilisées par nos compilations (recommandé, documenté) ;
  2. nouvelle exception étroite pour ces configurations internes de Flutter ;
  3. attendre une mise à jour de Flutter.

## Réévaluation programmée (décision du 15 décembre 2026)
- Date : **2 janvier 2027**, avant l'échéance du 6 janvier 2027 (MNT-007).
- Option privilégiée : corriger les dépendances concernées (BouncyCastle, Netty).
- **Aucun renouvellement automatique** : toute prolongation exige une décision explicite du propriétaire.

## Politique (ADR-071)
- Composant distribué : toute vulnérabilité connue bloque.
- Environnement de compilation :
  - tout est rapporté ;
  - une alerte critique bloque sauf exception justifiée, limitée à des versions précises et datée ;
  - une exception expirée ou mal formée bloque ;
  - aucune exemption générale.
- Les alertes non critiques sont triées dans ce document à chaque réévaluation mensuelle (DEVSECOPS, procédure de mise à jour).

## Action corrective principale
Presque toutes les corrections arrivent avec une version plus récente d'AGP (et de sa Unified Test Platform). Proposition, à valider : évaluer la dernière version d'AGP compatible avec Flutter 3.47 lors de la prochaine mise à jour de Flutter, puis régénérer le verrou Gradle.

## 6 décembre 2026 — extension validée (lot 5)
BouncyCastle `bcprov-jdk18on` **1.81** apparaît dans l'environnement de compilation après l'ajout de `local_auth` (absent de l'APK : scan distribué propre). Une tentative d'alignement sur 1.85 dans les scripts de compilation des plugins n'a pas retiré la 1.81 et a été annulée. Le propriétaire a **validé l'extension** des exceptions GHSA-574f-3g2m-x479 et GHSA-9pwp-9qqc-pr26 à cette version (ADR-082), **sans prolongation** : échéance inchangée au 6 janvier 2027.
