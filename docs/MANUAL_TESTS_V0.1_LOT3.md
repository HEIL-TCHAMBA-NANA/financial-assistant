# Protocole de tests manuels — V0.1 lot 3 (portefeuilles)

Ce protocole s'applique au téléphone Android du propriétaire, avec l'APK debug du lot 3.
**Données fictives uniquement** : ne saisis aucun vrai solde ni aucun vrai nom de compte. La base n'est pas chiffrée (US-142).

## Préparation
1. Si une ancienne version est installée, désinstalle « Financial Assistant ». La base de la version précédente (schéma v1, vide) migrerait sans perte, mais on part d'une installation propre.
2. Installe l'APK debug, par exemple avec `adb install -r app-debug.apk`, ou copie-le sur le téléphone puis ouvre-le.
3. Active le **mode avion** : tout le protocole se fait hors ligne.

Pour chaque cas, note **OK** ou **KO**. Pour un KO, note ce que tu as vu et fais une capture d'écran.

| N° | Action | Résultat attendu |
|---|---|---|
| 1 | Ouvrir l'application | Écran « Portefeuilles », bandeau « données fictives », Trésorerie 0 FCFA, message « Aucun portefeuille » |
| 2 | Nouveau portefeuille : « Caisse », type Espèces, ouverture `40000` | Retour à la liste ; Caisse 40 000 FCFA ; Trésorerie 40 000 FCFA |
| 3 | Nouveau portefeuille : « Épargne – tontine », type Mobile Money, sans ouverture | Solde 0 FCFA ; dans son détail, l'historique est vide |
| 4 | Nouveau portefeuille avec libellé vide, puis ouverture `12,5` | Messages clairs ; aucun portefeuille créé |
| 5 | Caisse → Transfert / frais : vers « Épargne – tontine », `10000`, frais `100`, « payés en plus par la source » | Aperçu « Débité : 10 100 · Reçu : 10 000 · Frais : 100 » ; après validation : Caisse 29 900, Épargne 10 000, Trésorerie 39 900 |
| 6 | Même chose avec frais `150` « retenus sur le montant reçu », montant `1000` | Caisse −1 000 ; Épargne +850 ; Trésorerie −150 |
| 7 | Épargne → Frais isolés : `20000` (plus que le solde) | Fenêtre « Le solde deviendra négatif » ; **Annuler** : rien ne change |
| 8 | Refaire 7 et **Confirmer l'opération** | Solde négatif en rouge avec une icône ; bandeau d'alerte « … est négatif » sur la liste ; aucune autre écriture créée |
| 9 | Épargne → Rapprocher : réel `0` → Comparer | Écart affiché ; le bouton « Demander l'ajustement » reste inactif tant que la case n'est pas cochée |
| 10 | Cocher la case, choisir un motif, note « Vérifié — reste en caisse » (avec accents), Demander l'ajustement, Ajuster | Solde 0 ; l'alerte disparaît ; l'historique montre « Ajustement de rapprochement (gain) » |
| 11 | Caisse → Rapprocher : réel `29000` → Comparer ; **sans fermer**, ouvrir dans un autre écran un transfert depuis la Caisse, puis revenir et ajuster | Refus : « Le portefeuille a changé depuis ce contrôle » |
| 12 | Caisse → menu ⋮ → Corriger le solde d'ouverture → confirmer | Historique : ouverture barrée « annulée » et « Contre-passation » ; solde diminué de 40 000 |
| 13 | Menu ⋮ → Saisir le solde d'ouverture : `45000` | Nouvelle ouverture ; solde augmenté de 45 000 |
| 14 | Épargne → Cartes liées → + : type Carte virtuelle, libellé « Carte virtuelle » | Aucun champ de numéro, code ou PIN ; la carte apparaît ; la **trésorerie ne change pas** |
| 15 | Créer « Vieille tirelire » sans ouverture, puis menu ⋮ → Archiver | Elle disparaît de la liste ; elle apparaît dans « Portefeuilles archivés » (icône en haut à droite) |
| 16 | Tenter d'archiver la Caisse (solde non nul) | Refus : « Le solde doit être nul pour archiver » |
| 17 | Archivés → Réactiver « Vieille tirelire » | Elle revient dans la liste ; son détail montre « Archivé » puis « Réactivé » |
| 18 | Libellé « محفظة 💰 » ou « E + accent » sur un nouveau portefeuille | Affiché exactement comme saisi |
| 19 | Fermer complètement l'application (balayer), la rouvrir | Tous les soldes, historiques, cartes et alertes identiques |
| 20 | Redémarrer le téléphone, rouvrir | Données identiques |
| 21 | Double appui rapide sur « Créer le portefeuille » ou « Enregistrer » | Une seule création ou opération |
| 22 | Rotation de l'écran et police système agrandie | Montants lisibles, aucun texte coupé de façon gênante |
| 23 | Quitter le mode avion | Aucune différence de comportement (aucun appel réseau) |

## Après les tests
- Pour repartir de zéro : Paramètres Android → Applications → Financial Assistant → Stockage → Effacer les données.
- Envoie la liste OK/KO, avec des captures pour les KO.
