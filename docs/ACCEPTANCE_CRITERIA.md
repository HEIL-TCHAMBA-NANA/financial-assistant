# Critères initiaux vérifiables
Chaque story possède un critère minimal; compléter cas limites et tests avant DoR.
- AC-001-01 (US-001): Projet compile sur Android et test smoke passe
- AC-002-01 (US-002): Modules respectent sens dépendances et analyse statique
- AC-003-01 (US-003): README permet reproduction outils et versions
- AC-004-01 (US-004): Git ignore secrets et artefacts; branche stable
- AC-005-01 (US-005): DB test isolée des données réelles
- AC-006-01 (US-006): Logs ne contiennent ni soldes ni secrets
- AC-007-01 (US-007): Money 537 XAF exact; devise obligatoire
- AC-008-01 (US-008): Addition 2+3=5; devises différentes refusées; débordement signalé
- AC-009-01 (US-009): Compte type et propriétaire valides; identifiant unique
- AC-010-01 (US-010): Débit 100 crédit 100 accepté; déséquilibre refusé
- AC-011-01 (US-011): Reconstruction depuis postings donne solde exact
- AC-012-01 (US-012): Contrepassation compense exactement et lie original
- AC-013-01 (US-013): Erreur injectée annule toutes écritures
- AC-014-01 (US-014): Même clé rejouée ne crée aucune seconde écriture
- AC-015-01 (US-015): 537 réparti en 215/161/54/54/53 selon ordre de référence
- AC-016-01 (US-016): Tests de propriétés vérifient conservation et équilibre
- AC-017-01 (US-017): Profil sauvegardé et modifiable hors ligne
- AC-018-01 (US-018): XAF défaut configurable; autres devises non prises en charge signalées
- AC-019-01 (US-019): Cycle 9–8 correct y compris changement année
- AC-020-01 (US-020): Préférence adaptative persistée
- AC-021-01 (US-021): Dimension spirituelle activable et désactivable
- AC-022-01 (US-022): Changement sans réécriture historique
- AC-023-01 (US-023): Wallet valide créé et accessible
- AC-024-01 (US-024): Solde ouverture 40000 ne crée ni revenu ni dîme
- AC-025-01 (US-025): Total exclut carte sans solde distinct et créances
- AC-026-01 (US-026): Historique filtré au portefeuille
- AC-027-01 (US-027): Transfert 10000 conserve total hors frais
- AC-028-01 (US-028): Frais 100 réduisent total de 100 seulement
- AC-029-01 (US-029): Solde réel comparé et écart affiché
- AC-030-01 (US-030): Ajustement justifié et auditable
- AC-031-01 (US-031): Archivage conserve historique; fonds non nuls nécessitent traitement
- AC-032-01 (US-032): Revenu confirmé augmente trésorerie une seule fois
- AC-033-01 (US-033): Dépense réelle hors budget enregistrée et signalée
- AC-034-01 (US-034): Remboursement ne déclenche pas répartition de revenu
- AC-035-01 (US-035): Catégorie valide sélectionnée ou non classée
- AC-036-01 (US-036): Note facultative persistée sans log privé
- AC-037-01 (US-037): Historique ordonné et distingue types
- AC-038-01 (US-038): Filtres période/type/catégorie renvoient résultats cohérents
- AC-039-01 (US-039): Correction par contrepassation et remplacement
- AC-040-01 (US-040): Annulation conserve historique et neutralise effet
- AC-041-01 (US-041): En mode avion opérations locales fonctionnent
- AC-042-01 (US-042): Enveloppe nom et destination configurables
- AC-043-01 (US-043): Total 10000 points de base obligatoire
- AC-044-01 (US-044): 60000 réparti 24000/18000/6000/6000/6000 atomiquement
- AC-045-01 (US-045): Soldes dérivés et non doublonnés
- AC-046-01 (US-046): Parent cyclique refusé; agrégation exacte
- AC-047-01 (US-047): Réaffectation conserve trésorerie et trace
- AC-048-01 (US-048): Retrait protégé hors objectif exige dérogation traçable
- AC-049-01 (US-049): Nouvelle version n'altère pas opérations anciennes
- AC-050-01 (US-050): Alternative expliquée, somme exacte, aucune application avant accord
- AC-051-01 (US-051): Règles report persistées par enveloppe
- AC-052-01 (US-052): Cycle sans chevauchement, début 9 fin 8
- AC-053-01 (US-053): Prévision ne modifie aucun solde
- AC-054-01 (US-054): Budget restant reflète dépenses et affectations
- AC-055-01 (US-055): Dépassement distingue urgence et budget insuffisant
- AC-056-01 (US-056): Proposition montre conséquences sans modifier soldes
- AC-057-01 (US-057): Accord applique une seule réaffectation atomique
- AC-058-01 (US-058): Clôture rejouée sans double report; bilan conservé
- AC-059-01 (US-059): 3500+4000 vers Savings si besoins couverts; Help/Tithe inchangés
- AC-060-01 (US-060): Bilan original et révisé consultables
- AC-061-01 (US-061): Objectif créé même si coût inconnu
- AC-062-01 (US-062): Cible positive; absence cible signalée
- AC-063-01 (US-063): Échéance facultative persistée
- AC-064-01 (US-064): Réserver fonds sans créer actif ni double réservation
- AC-065-01 (US-065): 45000/90000=50%; cible inconnue indéterminée
- AC-066-01 (US-066): Projection tient compte périodes sans revenu
- AC-067-01 (US-067): Modification/suspension conserve historique
- AC-068-01 (US-068): Clôture ne crée aucune dépense fictive
- AC-069-01 (US-069): Dette réelle augmente passif sans revenu artificiel
- AC-070-01 (US-070): Créance augmente actif non liquide selon contrepartie
- AC-071-01 (US-071): Échéance persistée et rappel possible
- AC-072-01 (US-072): Remboursement réduit montant dû sans nouveau revenu du principal
- AC-073-01 (US-073): Solde dû zéro; pas de double règlement
- AC-074-01 (US-074): Restant dû dérivé des remboursements
- AC-075-01 (US-075): Source et nature persistées
- AC-076-01 (US-076): Septembre–mai configurable, reprise non garantie
- AC-077-01 (US-077): Revenu attendu 60000 n augmente pas trésorerie
- AC-078-01 (US-078): Récurrence ne crée pas dépense réelle sans confirmation
- AC-079-01 (US-079): Calendrier distingue attendu et réalisé
- AC-080-01 (US-080): Cible 3 fois besoins mensuels; données inconnues signalées
- AC-081-01 (US-081): Scénarios arrêt/reprise sans modifier soldes
- AC-082-01 (US-082): Dashboard concorde avec registres
- AC-083-01 (US-083): Somme par catégorie concorde avec dépenses nettes
- AC-084-01 (US-084): Courbe exclut transferts et ouverture
- AC-085-01 (US-085): Dénominateur zéro indéterminé; distinguer taux affectation et épargne nette
- AC-086-01 (US-086): Liquidités+créances récupérables-dettes
- AC-087-01 (US-087): Réserves mobilisables/besoins; inconnus indéterminés
- AC-088-01 (US-088): Cycles comparables et versions identifiées
- AC-089-01 (US-089): Rapport calculable et exportable sans double comptage
- AC-090-01 (US-090): Intention ne modifie pas trésorerie
- AC-091-01 (US-091): 8000 sur 10000 affiche 80 %
- AC-092-01 (US-092): Priorité modifiable et persistée
- AC-093-01 (US-093): Recommandation explique budget et urgence
- AC-094-01 (US-094): Délai applicable aux non essentiels; urgence exemptée
- AC-095-01 (US-095): Décision persistée; achat effectif enregistré séparément
- AC-096-01 (US-096): Engagements actifs visibles
- AC-097-01 (US-097): Dépassement produit alerte explicable
- AC-098-01 (US-098): Signal potentiel et non diagnostic certain
- AC-099-01 (US-099): Dérogations et motifs consultables
- AC-100-01 (US-100): Vérification jour enregistrée sans inventer opérations
- AC-101-01 (US-101): Rapprochement hebdo et synthèse
- AC-102-01 (US-102): Bilan mensuel distinct de clôture comptable
- AC-103-01 (US-103): Indicateurs observables; score global facultatif différé
- AC-104-01 (US-104): Changement fondé sur comportement répété et expliqué
- AC-105-01 (US-105): Alerte présente données et hypothèses
- AC-106-01 (US-106): Rappel configurable et dédoublonné
- AC-107-01 (US-107): Rappel le 8 selon cycle configuré
- AC-108-01 (US-108): Dimanche rappel seulement si dîme restante
- AC-109-01 (US-109): Alerte ne bloque pas comptabilisation
- AC-110-01 (US-110): Catégories non essentielles désactivables
- AC-111-01 (US-111): Accès verrouillé après délai configuré
- AC-112-01 (US-112): Biométrie si disponible et repli sécurisé
- AC-113-01 (US-113): Masquage protège écran et notifications selon réglage
- AC-114-01 (US-114): Spike chiffrement et extraction testés avant données réelles
- AC-115-01 (US-115): Corrections et dérogations auditables
- AC-116-01 (US-116): Permissions minimales et refus géré
- AC-117-01 (US-117): Sauvegarde exportée sans données partielles
- AC-118-01 (US-118): Chiffrement authentifié; mauvaise clé refusée
- AC-119-01 (US-119): Restauration sur installation neuve vérifiée
- AC-120-01 (US-120): Export concorde avec journal et avertit confidentialité
- AC-121-01 (US-121): Corruption détectée avant remplacement
- AC-122-01 (US-122): Suite unit exécutable et échec visible
- AC-123-01 (US-123): Tests DB avec rollback et clés étrangères
- AC-124-01 (US-124): Propriétés conservation, équilibre, idempotence
- AC-125-01 (US-125): CI échec test bloque intégration
- AC-126-01 (US-126): Scan signale vulnérabilités; exceptions justifiées
- AC-127-01 (US-127): Scan secret avec fixture fictive détectée
- AC-128-01 (US-128): APK debug généré par CI
- AC-129-01 (US-129): Migration conserve soldes et historique
- AC-130-01 (US-130): Rapport CI contient résultats réels

## Extensions v1.1
- AC-131-01 (US-131): Le backend valide une opération équilibrée et refuse une opération invalide ou cross-owner sans mutation.
- AC-132-01 (US-132): Deux push identiques produisent une seule écriture; payload différent avec même clé est rejeté; reprise après timeout sans doublon.
- AC-133-01 (US-133): Seuls HTTPS/HTTP et SSH restreint accessibles; DB privée; restauration hors VPS testée sur environnement vierge.
- AC-134-01 (US-134): Web authentifié lit les mêmes soldes que mobile après sync; aucune écriture avant validation concurrence.
- AC-135-01 (US-135): Mock fournisseur ne reçoit que champs autorisés, alias temporaires et données nécessaires; secrets et SMS bruts absents.
- AC-136-01 (US-136): Alias valide réintégré uniquement localement; alias inconnu, expiré ou cross-user refusé.
- AC-137-01 (US-137): Texte libre non filtrable, injection RAG, résultats outils sensibles ou consentement absent ne déclenchent aucun appel externe.
- AC-138-01 (US-138): Fournisseur non approuvé, modèle payant ou quota épuisé bloque appel; 429 produit fallback local sans bascule payante.
- AC-139-01 (US-139): Recherche retourne fragments autorisés et références; aucun document entier ou fragment privé non filtré ne sort.
- AC-140-01 (US-140): Activation bloquée sans fiche politique, disponibilité, quotas et ZDR vérifiés; aucun prompt brut dans logs.
- AC-141-01 (US-141): Fixtures Dart/Python concordantes; rapport RAM/CPU/latence et restauration produit avant mise en production.

## Ajouts revue du 5 décembre 2026
- AC-142-01 (US-142): Rapport présentant compatibilité Drift, gestion de clé, restauration appareil neuf, mauvaise clé, corruption, interruption et migration, avec tests exécutés; décision d'ajout de dépendance soumise au propriétaire
- AC-144-01 (US-144): Règle de compensation spécifiée et validée par le propriétaire; conservation exacte et écart cumulé borné vérifiés par tests de propriétés
- AC-145-01 (US-145): APK release signé avec une clé dédiée hors dépôt ; `apksigner verify` OK ; clé sauvegardée selon la procédure
- AC-146-01 (US-146): Clé de base de 256 bits enveloppée par l'Android Keystore ; jamais en clair sur disque ni dans les journaux ; perte ou effacement du Keystore détecté avec message clair et restauration proposée
- AC-147-01 (US-147): Protocole manuel POR complet OK sur le téléphone réel ; restauration réussie après réinstallation et sur un autre appareil ; REAL_DATA_READINESS entièrement satisfait et signé
- AC-149-01 (US-149): Remboursement de frais : diminution de FEES, lien vers l'opération d'origine, aucun revenu créé, plafond égal aux frais d'origine
- AC-148-01 (US-148): Positions d'enveloppes initialisées à partir de soldes vérifiés, somme égale à la trésorerie, sans réaffectation ni dîme rétroactive
- AC-143-01 (US-143): Format documenté; chaque scénario validé structurellement; montants en chaînes décimales bornées; scénarios exécutés par le moteur Dart dès sa story

## Vérifications de clôture V0.0 (5 décembre 2026)
- AC-001-01 : compilation Android et test smoke automatisés réussis; **vérification manuelle sur téléphone Android réel effectuée par l'utilisateur** (installation et premier lancement, fermeture complète et réouverture, mode avion, arrière-plan et retour, redémarrage du téléphone et relance) : aucun crash ni dysfonctionnement constaté. Test manuel déclaré par l'utilisateur, non automatisé.
- AC-126-01 (partiel, local) : OSV-Scanner 2.7.1 sur 103 paquets de `pubspec.lock` : aucune vulnérabilité connue. Exécution en CI distante non réalisée.
- AC-127-01 (local) : Gitleaks 8.30.1 détecte un faux jeton dans un dépôt temporaire (1 fuite, code 1); historique du projet : aucune fuite.
- AC-125-01, AC-128-01, AC-130-01 : non satisfaits faute de dépôt distant; workflow validé par actionlint 1.7.12 et reproduit localement sur un clone propre.
- Mise à jour 5 décembre 2026 : AC-128-01 et AC-130-01 satisfaits (CI GitHub run 47577216382 : APK debug produit et publié en artefact, résultats réels des étapes). AC-125-01 partiellement : la CI s'exécute sur chaque PR, mais aucune protection de branche n'impose encore son succès avant fusion. AC-126-01 et AC-127-01 exécutés en CI.


## Vérifications V0.1, lot 2 (6 décembre 2026) — tests automatisés exécutés
- AC-009-01 : satisfait (`ledger_test.dart`, groupe US-009 ; famille et fonction valides, propriétaire existant, UUID v4 uniques, comptes génériques uniques par propriétaire et devise).
- AC-010-01 : satisfait (débit 100 / crédit 100 accepté ; déséquilibre, ligne unique, montant nul ou négatif, plus de 100 lignes, mélange de devises ou de propriétaires refusés, par le service et par SQL direct).
- AC-011-01 : satisfait (soldes reconstruits exactement depuis les lignes ; aucune colonne de solde ; exactitude au-delà de 10^15 et de 2^63).
- AC-012-01 : satisfait (contre-écriture exactement inverse, liée à l'original ; original toujours compté ; double contre-passation et contre-passation d'une contre-passation refusées).
- AC-013-01 : satisfait (interruption injectée à chaque étape d'une écriture et d'une contre-passation : aucune trace, reprise possible).
- AC-014-01 : satisfait (rejeu sans seconde écriture ; conflit si le contenu diffère ; 20 demandes concurrentes ; course entre deux connexions sur fichier).
- AC-016-01 : partiel (balance nulle et soldes égaux à un modèle indépendant sur suites aléatoires ; reste : invariants budgétaires de V0.2).
- AC-143-01 : satisfait pour `money_add`, `money_sum`, `allocation`, `ledger` et `canonical_hash` (22 scénarios ; 24 après les vérifications complémentaires).


## Vérifications V0.1, lot 3 (6 décembre 2026) — tests automatisés exécutés
- AC-023-01 : satisfait (`wallet_service_test.dart`, `wallet_ui_test.dart` : création par l'interface, libellé Unicode).
- AC-024-01 : satisfait (ouverture de 40 000 vers OPENING_EQUITY, aucune ligne de produit ; solde nul sans écriture ; négatif refusé ; correction par contre-passation).
- AC-025-01 : satisfait (trésorerie = portefeuilles actifs ; une carte liée n'ajoute rien ; aucune créance en V0.1).
- AC-026-01 : satisfait (historique filtré au portefeuille, solde cumulé exact, contrepartie lisible).
- AC-027-01 : satisfait (transfert de 10 000 : total conservé ; propriété sur suites aléatoires).
- AC-028-01 : satisfait (frais de 100 : le total baisse de 100 seulement ; frais au départ, à l'arrivée et isolés).
- AC-029-01 : satisfait (contrôle sans effet comptable, écart affiché).
- AC-030-01 : satisfait (cause recherchée, confirmation et motif exigés ; écriture de gain ou perte séparée ; contrôle obsolète refusé ; atomique).
- AC-031-01 : satisfait (archivage à solde nul seulement ; historique conservé ; opérations et contre-passations refusées ; réactivation tracée).
- Vérifications manuelles sur téléphone : **réussies, confirmées par l'utilisateur le 6 décembre 2026** (protocole `MANUAL_TESTS_V0.1_LOT3.md`).

## Compléments du lot 3 (6 décembre 2026)
- Comptes WALLET orphelins : signalés avec leur solde, sans modification (tests service et interface).
- ADR-075, reçus : aucun reçu après un échec ; rejeu sans effet (tests).
- Les vérifications manuelles sur téléphone ne sont pas encore faites ; elles ne seront comptées réussies qu'après confirmation du propriétaire.

## Vérifications V0.1, lot 4 (6 décembre 2026) — tests automatisés exécutés
- AC-032-01 : satisfait (revenu rejoué sans double effet ; tests de service, d'interface, TXN-001).
- AC-033-01 : satisfait (dépense enregistrée même négative, après confirmation ; frais séparés).
- AC-034-01 : satisfait (remboursement : ni revenu ni répartition ; partiels et multiples plafonnés ; TXN-002).
- AC-035-01 : satisfait (catégorie valide ou « non classée » ; archivée conservée dans l'historique).
- AC-036-01 : satisfait (note Unicode persistée ; jamais journalisée).
- AC-037-01 : satisfait (ordre déterministe, types distingués, pagination sans omission ni doublon).
- AC-038-01 : satisfait (filtres période, portefeuille, type, catégorie ; recherche sans accents).
- AC-039-01 : satisfait (contre-passation et remplacement atomiques, liens ; TXN-003).
- AC-040-01 : satisfait (annulation conservant l'historique).
- AC-041-01 : satisfait automatiquement (aucune permission ni dépendance réseau) ; vérification manuelle en mode avion à faire par le propriétaire.
- Tests manuels du lot 4 : **reportés à la recette consolidée de V0.1** (ADR-080, `MANUAL_TESTS_V0.1.md`) ; non exécutés à ce jour.
- Métadonnées modifiables avec trace (ADR-079, précision) : tests de service et d'interface.

## État V0.2 lot 1 (6 décembre 2026)
Statut des critères :
- **Testés automatiquement, non testés sur appareil réel :** AC-042-01, AC-043-01, AC-044-01, AC-045-01, AC-047-01, AC-049-01 et AC-148-01.
- **AC-144-01 :** méthode implémentée et testée. Le propriétaire a décidé de **ne pas l'activer** (D-7, 7 décembre 2026) : la méthode des plus forts restes est conservée.
- **Hors lot 1 :** AC-046-01 (US-046 reportée ; seules les sous-enveloppes de Savings, à un niveau, sont livrées) et AC-048-01 (dérogations, V0.2 lot 2).

## État V0.2 lot 2 (7 décembre 2026)
- **Testés automatiquement, non testés sur appareil réel :** AC-019-01, AC-048-01, AC-051-01, AC-052-01, AC-054-01, AC-055-01, AC-058-01 et AC-059-01.
- AC-051-01 : règles persistées ; leur modification n'est pas proposée en POR (ADR-084).

## État V0.2 lot 3 (7 décembre 2026)
- **Testés automatiquement, non testés sur appareil réel :** AC-082-01, AC-117-01, AC-118-01, AC-119-01 et AC-121-01.
- AC-119-01 exige aussi un exercice réel (réinstallation, autre appareil) : prévu au test général de V0.2.1.
