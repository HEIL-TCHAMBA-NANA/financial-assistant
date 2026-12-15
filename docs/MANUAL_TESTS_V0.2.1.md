# Recette générale V0.2.1 — Personal Operational Release (test sur téléphone)

Statut : **exécutée le 7 décembre 2026** sur le téléphone du propriétaire (résultats en fin de document). Initialement : Elle remplace l'exécution séparée des recettes des lots : toutes les vérifications sur téléphone (M1 à M7, S6, S7 et recette fonctionnelle) sont regroupées ici (décision du propriétaire, 6 décembre 2026).

**Données fictives uniquement.** N'utilise aucun montant, nom ou compte réel, y compris pour la clé de récupération et le fichier de sauvegarde produits pendant la recette.

## 0. Préparation
1. Téléphone Android 10 ou plus, avec un verrouillage d'écran (code, schéma ou empreinte) et le débogage USB activé.
2. Désinstalle toute ancienne installation `com.cloudnana.financialassistant` (lot 3, debug) : ce sont des données fictives.
3. Installe les deux APK fournis (dossier de livraison, point 16) :
   - `app-prod-release.apk` : « Financial Assistant », signé avec la clé de **débogage** (la clé de production n'existe pas encore) ;
   - `app-dev-debug.apk` : « Financial Assistant DEV ».
4. Dans Android, Réglages → Applications → Financial Assistant : version **0.2.1**.
5. Note pour chaque ligne : **OK**, **KO** (avec ce que tu as vu) ou **non fait**.

## 1. Recette V0.1 (parties A à D)
Exécute `MANUAL_TESTS_V0.1.md` :
- parties A à C sur la variante **dev** ;
- partie D (sécurité, S1 à S14, couvre M1 à M7) sur la variante **prod**.

À la fin de la partie D, la prod contient Caisse test (50 000), MoMo test (0) et Banque test (200 000), tous « non affectés ». La clé de récupération de la prod est **notée et confirmée** (S8).

Les parties suivantes se font sur la **prod**, dans l'ordre.
- **P** désigne une date du **cycle précédent**. Le cycle va du 9 au 8 : si on est le 20 décembre, le cycle en cours a commencé le 9 décembre et P vaut par exemple le 12 novembre.
- Les montants attendus supposent la politique par défaut (40 / 30 / 10 / 10 / 10) et l'enveloppe par défaut des dépenses (Personal Usage).

## H. Tableau de bord (départ)
| # | Action | Résultat attendu |
|---|---|---|
| H1 | Onglet Portefeuilles | Carte « Disponible courant » : **0 FCFA** ; protégé 0 · réservé 0 · non affecté 250 000 · trésorerie comptable 250 000 ; ligne du cycle en cours |

## F. Cycle financier (V0.2 lot 2)
| # | Action | Résultat attendu |
|---|---|---|
| F1 | Revenu sur MoMo test : 100 000, date P | Répartition : Savings 40 000, Personal Usage 30 000, Personal Help 10 000, Help 10 000, Tithe 10 000 |
| F2 | Dépense sur MoMo test : 5 000, date P + 1 jour (enveloppe par défaut) | Personal Usage 25 000 |
| F3 | Dépense sur MoMo test : 12 000, enveloppe **Help**, date P + 1 jour | Acceptée ; Help −2 000, affiché en déficit, jamais compensé |
| F4 | Accueil | Disponible **33 000** ; protégé 40 000 · réservé 10 000 · non affecté 250 000 · trésorerie 333 000 ; « Cycle du … à clôturer » |
| F5 | Enveloppes → carte Cycle → Clôturer | Propositions : MoMo test › Personal Usage **25 000**, MoMo test › Personal Help **10 000** ; déficit Help (−2 000) |
| F6 | Saisir 30 000 pour Personal Usage → Clôturer le cycle | Refus : « au plus égal au reste proposé » |
| F7 | Personal Usage 20 000, Personal Help 10 000, cause Help « Urgence » → Clôturer → confirmer | Message « 30 000 FCFA seront versés à Savings… La trésorerie ne change pas » ; « Cycle clôturé. » |
| F8 | Accueil | Disponible **3 000** ; protégé 70 000 · réservé 10 000 · non affecté 250 000 · trésorerie **333 000** (inchangée) |
| F9 | Écran Cycle → Cycles clôturés → le cycle P | Bilan figé : Personal Usage début 0, entrées 30 000, sorties 5 000, vers Savings 20 000, conservé 5 000 ; Help : dépassement urgence |
| F10 | Dépense sur MoMo test : 1 000, date P + 3 jours (opération tardive) | Cycle en cours : « 1 opération(s) tardive(s) » ; le bilan figé du cycle P est inchangé (sorties 5 000) ; un « Bilan révisé » l'accompagne (sorties 6 000) |
| F11 | Écran Cycle en cours | Carte « Dîme à verser » (rappel, sans blocage) |
| F12 | Dépense sur MoMo test : 10 000, enveloppe **Tithe**, aujourd'hui | Le rappel de dîme disparaît |
| F13 | Réaffecter : MoMo test, depuis Savings vers Personal Usage, 3 000 | Fenêtre « Sortie de Savings » : **Annuler** → rien n'est enregistré, Savings inchangé |
| F14 | Recommencer F13, justification « Test dérogation » → Confirmer la sortie | « Réaffectation enregistrée. » ; écran Cycle : « Dérogations Savings » liste « Test dérogation » 3 000 |
| F15 | Transfert MoMo test → Caisse test : 1 000, enveloppe **Savings**, sans frais | **Aucune** justification demandée (le transfert reste dans Savings) |
| F16 | Dépense sur Caisse test : 500, enveloppe **Savings**, justification « Test dépense Savings » | Justification demandée, puis dépense enregistrée (jamais bloquée) |
| F17 | Écran Cycle → icône Jour de début : 29, puis 15, puis 20 | 29 : refusé ; 15 : « Nouveau jour de début à partir du … » (début du prochain cycle) ; 20 : refusé (un changement est déjà en attente) |
| F18 | Accueil | Disponible **5 000** ; protégé 66 500 · réservé 0 · non affecté 250 000 · trésorerie **321 500** |

## E. Enveloppes et répartition (V0.2 lot 1)
| # | Action | Résultat attendu |
|---|---|---|
| E1 | Onglet Enveloppes | Savings (total) 66 500 ; Personal Usage 7 000 ; Personal Help 0 ; Help −2 000 (carte « en déficit ») ; Tithe 0 ; Non affecté 250 000 ; aucune carte « Écart » |
| E2 | Politique : Savings 50 %, Personal Usage 30 % (total 110 %) | Enregistrement refusé : le total doit faire 100 % |
| E3 | Politique : Savings 50 %, Personal Usage 20 % → Enregistrer | Nouvelle version active ; les répartitions passées ne changent pas |
| E4 | Revenu sur Banque test : 10 000 (répartition standard) | Savings +5 000, Personal Usage +2 000, Personal Help +1 000, Help +1 000, Tithe +1 000 |
| E5 | Revenu sur Caisse test : 3 000, « Fonds affectés » → Help | Help +3 000 en entier |
| E6 | Réaffecter : Banque test, Non affecté → Savings › Urgence, 50 000 | Aucune justification ; Savings (total) 121 500 ; non affecté 200 000 |
| E7 | Réaffecter : Banque test, Savings › Urgence → Savings, 10 000 | Aucune justification (mouvement interne) |
| E8 | Savings → Urgence → Archiver | Refusé : la sous-enveloppe n'est pas vide |
| E9 | Accueil | Disponible **12 000** ; protégé 121 500 · réservé 1 000 · non affecté 200 000 · trésorerie **334 500** |

## G. Sauvegarde et restauration (V0.2 lot 3)
| # | Action | Résultat attendu |
|---|---|---|
| G1 | Réglages → Créer une sauvegarde | Authentification ; sélecteur Android : enregistre `financial-assistant-prod-….fabackup` dans Téléchargements (ou sur une carte SD) ; message « Sauvegarde chiffrée et vérifiée (3 portefeuille(s), … opération(s)) » |
| G2 | Copie ce fichier sur un ordinateur (câble USB) | Deux exemplaires, en lieux distincts (H3) |
| G3 | Crée le portefeuille « Après sauvegarde », ouverture 1 000 | Visible ; trésorerie 335 500 |
| G4 | Réglages → Restaurer une sauvegarde → Continuer | L'application se **verrouille** ; écran « Restaurer une sauvegarde » |
| G5 | Restaurer sans fichier | « Choisissez d'abord le fichier » |
| G6 | Choisir le fichier de G1 ; saisir la clé avec **un caractère modifié** → Restaurer | « Clé mal recopiée » ou « Clé de récupération incorrecte » ; rien n'est modifié |
| G7 | Clé correcte → Restaurer → authentification | L'application s'ouvre : « Après sauvegarde » **absent** ; accueil identique à E9 |
| G8 | Variante dev : confirmer sa clé de récupération, créer une sauvegarde dev ; tenter de la restaurer dans la prod | Refus : « autre version (développement ou production) » ; la prod est inchangée |
| G9 | **Réinstallation (S6)** : désinstaller la prod (données fictives), réinstaller `app-prod-release.apk`, ouvrir | Authentification ; application vide |
| G10 | Écran verrouillé ou Réglages → Restaurer : fichier de G1 + clé | Données de E9 revenues ; ouvrir et fermer l'application : toujours présentes |
| G11 | Facultatif, **autre téléphone (S7)** : installer la prod, restaurer le fichier de G1 avec la clé | Données de E9 ; noter « non fait » si aucun second téléphone n'est disponible |
| G12 | Mode avion pendant G1 à G10 | Tout fonctionne : aucun réseau n'est utilisé |

## I. Contrôles finaux
| # | Action | Résultat attendu |
|---|---|---|
| I1 | Réglages Android → Applications → Financial Assistant → Autorisations | Aucune autorisation demandée (ni stockage, ni réseau, ni contacts) |
| I2 | Fermer, rouvrir la prod | Écran principal en moins de 2 s après l'authentification ; navigation fluide |
| I3 | Capture d'écran sur l'écran « Restaurer une sauvegarde » de la prod | Bloquée (FLAG_SECURE) |

## Après la recette
- Transmets le tableau OK / KO / non fait. Les défauts trouvés sont corrigés avant toute autorisation.
- L'autorisation d'utiliser des données réelles reste ta décision, après la création de la clé de signature de production (`SIGNING.md`) et la revue de `REAL_DATA_READINESS.md`.
- Désinstalle les deux variantes de recette avant la première mise en service réelle (`V0.2.1_DELIVERY.md`, point 24).

## Résultats de la recette du 7 décembre 2026
Téléphone : Pixel 4a (5G), Android 14, verrouillage par empreinte et code. APK 0.2.1 (versionCode 2), prod signée avec la clé de **débogage**. Données fictives uniquement.

**Mode d'exécution.** Le propriétaire a demandé que Claude pilote le téléphone. Les gestes et les lectures d'écran passent par adb : `input`, et l'arbre d'accessibilité `uiautomator`, lisible malgré FLAG_SECURE. Le propriétaire a fait lui-même :
- chaque authentification (empreinte ou code) ;
- le choix des fichiers dans le sélecteur Android ;
- le mode avion ;
- les observations visuelles (I2, S9).

Statut de chaque ligne : **testé sur appareil réel**. Ce n'est **pas** une autorisation pour des données réelles.

### Partie D de V0.1 (sécurité, prod)
| # | Résultat | Observation |
|---|---|---|
| S1 | OK | Authentification ; liste vide ; disponible 0 |
| S2 | OK | Arrêt complet puis réouverture : authentification, données présentes |
| S3 | OK | Redémarrage du téléphone : authentification, données présentes |
| S4 | OK | Annulation : « Authentification annulée ou refusée », bouton Déverrouiller, aucune donnée visible |
| S5 | OK | 30 s : pas de demande ; 70 s : authentification |
| S6 | OK | Écran éteint 5 s : authentification demandée dès le retour (journal système 08:33:26) |
| S7 | OK | Délai 30 s : authentification avant l'enregistrement ; 35 s → authentification ; aucune option « jamais » |
| S8 | OK | Authentification ; 11 groupes ; groupe faux refusé ; « Notée et confirmée » |
| S9 | OK, avec limitation L-1 | Capture refusée (prod, écran des récents). Miniature enregistrée dans les récents : vide. Limitation L-1 : l'application au premier plan reste affichée en direct dans les récents (comportement d'Android) |
| S10 | OK | Capture possible sur la dev |
| S11 | OK | « Caisse DEV » jamais visible dans la prod ; deux paquets distincts |
| S12 | Non fait | Abandon décidé par le propriétaire (recette courte) |
| S13 | Non fait | Abandon décidé par le propriétaire ; retirer le verrouillage efface les empreintes |
| S14 | OK | Voir I2 |

### H, F, E (prod)
**Écart de saisie.** À F3, le script de pilotage a choisi par erreur Personal Help au lieu de Help. L'opération a été **annulée dans l'application** (contre-passation datée du jour, ADR-067), puis ressaisie sur Help. Conséquence : dans le cycle P, Personal Help finit à −2 000 au lieu de 10 000. À partir de F7, les valeurs attendues sont donc décalées de **Personal Help +10 000** et **Savings −10 000**. Toutes les valeurs observées correspondent à ce décalage, au franc près. La trésorerie n'est pas concernée.

| # | Résultat | Observation |
|---|---|---|
| H1 | OK | 0 ; protégé 0 · réservé 0 · non affecté 250 000 · trésorerie 250 000 |
| F1 | OK | 40 000 / 30 000 / 10 000 / 10 000 / 10 000 |
| F2 | OK | Personal Usage 25 000 |
| F3 | OK | Help −2 000, carte « en déficit » (après correction de la saisie, voir ci-dessus) |
| F4 | OK | 33 000 ; 40 000 · 10 000 · 250 000 · 333 000 ; « à clôturer » |
| F5 | OK (ajusté) | Proposition Personal Usage 25 000 ; déficits Personal Help −2 000 et Help −2 000 |
| F6 | OK | « …au plus égal au reste proposé » |
| F7 | OK (ajusté) | « 20 000 FCFA seront versés à Savings… La trésorerie ne change pas » |
| F8 | OK (ajusté) | 13 000 ; 60 000 · 10 000 · 250 000 · 333 000 |
| F9 | OK | Personal Usage : début 0, entrées 30 000, sorties 5 000, vers Savings 20 000, conservé 5 000 ; Help : « dépassement : urgence » |
| F10 | OK | « 1 opération(s) tardive(s) » ; bilan figé 5 000 ; bilan révisé 6 000 |
| F11 | OK | « Dîme à verser » |
| F12 | OK | Rappel disparu |
| F13 | OK | Annuler : rien d'enregistré, Savings 60 000 |
| F14 | OK | Réaffectation enregistrée ; « Dérogations Savings » : « Test derogation » 3 000 (pas d'accent : limite de la saisie par adb) |
| F15 | OK | Aucune justification ; MoMo 71 000, Caisse +1 000. **Défaut R-1** : libellé de l'historique à l'envers (corrigé) |
| F16 | OK | Justification demandée, dépense enregistrée |
| F17 | OK | 29 refusé ; 15 : « à partir du 9 déc. 2026 » ; 20 : « déjà prévu » |
| F18 | OK (ajusté) | 15 000 ; 56 500 · 0 · 250 000 · 321 500 |
| E1 | OK (ajusté) | Savings 56 500 ; PU 7 000 ; PH 10 000 ; Help −2 000 (carte déficit) ; Tithe 0 ; non affecté 250 000 ; aucun écart |
| E2 | OK | « …le total doit faire 100 % » |
| E3 | OK | Version 2 en vigueur ; « Les répartitions passées ne changent pas » |
| E4 | OK | +5 000 / +2 000 / +1 000 / +1 000 / +1 000 |
| E5 | OK | Help +3 000 en entier |
| E6 | OK (ajusté) | Aucune justification ; Savings (total) 111 500 ; non affecté 200 000 |
| E7 | OK | Aucune justification |
| E8 | OK | « Cette sous-enveloppe contient encore de l'argent : réaffectez-le d'abord. » |
| E9 | OK (ajusté) | 22 000 ; 111 500 · 1 000 · 200 000 · **334 500** (trésorerie exacte) |

### G. Sauvegarde et restauration
| # | Résultat | Observation |
|---|---|---|
| G1 | OK | `financial-assistant-prod-20261207-0911.fabackup` (488 Ko) dans Téléchargements. Message non vu (application reverrouillée entre-temps) ; vu à l'identique pour la dev : « Sauvegarde chiffrée et vérifiée (1 portefeuille(s), 1 opération(s)) » |
| G2 | OK | Copie sur l'ordinateur ; sha256 identique (6f46d947…772f) ; en-tête aléatoire, pas « SQLite format 3 » |
| G3 | OK | Trésorerie 335 500 |
| G4 | OK | Verrouillage, écran « Restaurer une sauvegarde », aucune donnée |
| G5 | OK | « Choisissez d'abord le fichier de sauvegarde. » |
| G6 | OK | « Clé mal recopiée : vérifiez chaque groupe. » (somme de contrôle) |
| G7 | OK | Authentification ; « Après sauvegarde » absent ; accueil identique à E9 |
| G8 | OK | « …autre version (développement ou production)… » ; prod inchangée |
| G9 | OK | Désinstallation et réinstallation : authentification, application vide |
| G10 | OK | Données de E9 revenues ; toujours présentes après fermeture et réouverture. Avant cela, un essai avec le fichier dev et la clé prod a été refusé : « Clé de récupération incorrecte, ou fichier endommagé. Rien n'a été modifié. » |
| G11 | Non fait | Pas de second téléphone |
| G12 | OK de G2 à G10 | Mode avion actif ; G1 lancé juste avant son activation |

### I. Contrôles finaux
| # | Résultat | Observation |
|---|---|---|
| I1 | OK | Demandées : USE_BIOMETRIC, USE_FINGERPRINT et la permission interne du récepteur ; aucune autorisation d'exécution |
| I2 | OK | Observé par le propriétaire (« oui ») ; démarrage de l'activité en 338 ms |
| I3 | OK | Capture refusée sur l'écran de restauration |

### Parties A à C de V0.1 (dev), version courte décidée par le propriétaire
| # | Résultat | Observation |
|---|---|---|
| A3 | OK | Date future impossible. **Défaut R-2** : calendrier en anglais (corrigé) |
| A5 | OK | « Le remboursement dépasse le montant encore remboursable. » |
| A10 | OK | « Le solde deviendra négatif » ; Annuler : MoMo inchangé. **Défaut R-3** : l'aperçu disait « Frais enregistrés » avant l'enregistrement (corrigé : « Frais à enregistrer ») |
| A12 | OK | Écart −400 |
| A16 | OK | « eleves test » trouve « ELEVES - TEST » (accents non saisissables par adb ; couverts par les tests) |
| A19 | OK | « Fin de l'historique » (chargement progressif non observable avec peu d'opérations) |
| B1 | OK | Mise à jour de la dev par l'APK corrigé : données conservées. Idem pour la prod (334 500) |
| B2, B3 | OK | Couverts par S2 et S3 (prod) |
| C1 | OK | Toute la recette G et la partie A en mode avion |
| A1, A2, A4, A6 à A9, A11, A13 à A15, A17, A18, C2 | Non fait | Recette courte ; couverts par les tests automatiques (TRACEABILITY_MATRIX) |

### Défauts trouvés et corrigés
| Défaut | Gravité | Correction | Vérification |
|---|---|---|---|
| R-1 | Mineur (affichage) | `movementsText` : de la source vers la destination | `labels_test.dart` ; téléphone : « MoMo test → Caisse test » |
| R-2 | Mineur (langue) | `flutter_localizations` (SDK Flutter) ; interface Material en français | suite complète ; téléphone : « lun. 7 déc. », « Aujourd'hui » |
| R-3 | Mineur (libellé) | « Frais à enregistrer » | revue |

Aucun défaut sur les montants, les soldes, les invariants, le chiffrement ou la restauration.

### Incident pendant la recette
Une notification SMS a intercepté un tap. La lecture d'écran suivante a donc porté une fois sur la messagerie du propriétaire, qui contient des données réelles. Ces données n'ont été ni enregistrées ni reprises. Le fichier temporaire a été supprimé du téléphone. Depuis, la lecture d'écran est limitée au paquet Financial Assistant.

### Limitation constatée
- **L-1** : l'application au premier plan reste visible en direct dans l'écran des applications récentes. La protection FLAG_SECURE bloque les captures, pas cet affichage. Un masquage dès la sortie de l'application est possible ; c'est une décision du propriétaire.

## Recette complémentaire du 15 décembre 2026 (APK prod signé avec la clé de production)
APK 0.2.1+2 signé par la clé du propriétaire (empreinte `2B:96:E9:…:E8:0B`, vérifiée par `apksigner`). Données fictives. Pilotage par Claude via adb ; authentifications, réglages Android et choix de fichiers faits par le propriétaire.

| # | Téléphone | Résultat | Observation |
|---|---|---|---|
| Installation | Pixel 4a (5G), Android 14 | OK | Prod de recette (clé de débogage) désinstallée ; prod signée installée ; ouverture vide |
| S8 | Pixel | OK | Clé de récupération de test confirmée (groupes 3 et 11) |
| G1 | Pixel | OK | « Sauvegarde chiffrée et vérifiée (2 portefeuille(s), 2 opération(s)) » ; copie sur l'ordinateur |
| L-1 | Pixel | OK | Application au premier plan : écran vert uni dans les récents (observé par le propriétaire) |
| S12 | Pixel | OK | Empreinte ajoutée dans Android : données toujours accessibles |
| S13 | Pixel | OK | Verrouillage retiré puis remis, empreintes réenregistrées : authentification demandée, données intactes ; la clé a survécu |
| S7 / G11 | S20-3R, Android 8.1, 32 bits | OK | Ancienne version de test 0.0.1 désinstallée (accord du propriétaire). Prod signée installée, ouverture vide (sqlite3mc fonctionne en armeabi-v7a). Restauration du fichier du Pixel avec la clé : 50 000 + 25 000 = 75 000. Données toujours présentes après fermeture et réouverture ; capture d'écran vide |

Avec la recette du 7 décembre, tous les points de sécurité et de restauration sont testés sur appareil réel. Seule une partie des points A de V0.1 n'a pas été rejouée sur téléphone ; ils sont couverts par les tests automatiques.
